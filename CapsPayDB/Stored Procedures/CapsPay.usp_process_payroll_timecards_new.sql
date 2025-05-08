SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_process_payroll_timecards_new
    (
        @P_Payroll_Input_Id BIGINT,
        @P_Batch_Id         BIGINT,
        @P_User_Id          INT
    )
AS
    BEGIN
        /*
EXEC CapsPay.usp_process_payroll_timecards_new @P_Payroll_Input_Id = 482010, -- bigint
                                               @P_Batch_Id = 1688787,         -- bigint
                                               @P_User_Id = 0           -- int
											   */

        --DECLARE @P_Payroll_Input_Id BIGINT = 458136,
        --        @P_Batch_Id BIGINT = 1668283,
        --        @P_User_Id INT;
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        BEGIN TRY
            DECLARE @json VARCHAR(MAX) =
                        (
                            SELECT
                                Payroll_Input
                            FROM
                                CapsPay.Payroll_Input
                            WHERE
                                Payroll_Input_Id = @P_Payroll_Input_Id
                        );

            DECLARE @batchId INT;
            DECLARE @source VARCHAR(200);
            DECLARE @updateUser INT;

            SELECT
                @batchId    = batchId,
                @source     = source,
                @updateUser = updateUser
            FROM
                OPENJSON(@json)
                    WITH
                        (
                            batchId INT '$.batchId',
                            emptyFileKey VARCHAR(200) '$.emptyFileKey',
                            PackageTrackingId VARCHAR(200) '$.PackageTrackingId',
                            payrollInputId VARCHAR(200) '$.PackageTrackingId',
                            payrollInputType VARCHAR(200) '$.PackageTrackingId',
                            source VARCHAR(200) '$.source',
                            updateUser VARCHAR(200) '$.updateUser'
                        );

            IF OBJECT_ID('tempdb..#timecard_details') IS NOT NULL
                DROP TABLE #timecard_details;

            CREATE TABLE #timecard_details
                (
                    id                                   INT            IDENTITY(1, 1),
                    eorId                                TINYINT,
                    timecardHeaderId                     BIGINT,
                    timecardDayId                        BIGINT,
                    timecardTypeId                       TINYINT,
                    timecardType                         VARCHAR(5),
                    startOfWeek                          DATE,
                    ssn                                  VARCHAR(20),
                    eorEmployeeId                        INT,
                    employeeId                           INT,
                    employeeTypeId                       INT,
                    empType                              VARCHAR(20),
                    firstName                            VARCHAR(50),
                    lastName                             VARCHAR(50),
                    loanOutId                            INT,
                    loanOutName                          VARCHAR(200),
                    middleName                           VARCHAR(50),
                    batchId                              BIGINT,
                    batchStatus                          VARCHAR(20),
                    batchType                            VARCHAR(20),
                    clientId                             INT,
                    clientType                           VARCHAR(30),
                    projectId                            INT,
                    projectLocationID                    INT,
                    locationId                           INT,
                    workStatus                           VARCHAR(20),
                    workZone                             VARCHAR(20),
                    geocode                              VARCHAR(50),
                    locationCode                         VARCHAR(20),
                    unionLocalId                         INT,
                    unionId                              VARCHAR(20),
                    contractType                         VARCHAR(40),
                    occupationCode                       VARCHAR(20),
                    dayOccupationCode                    VARCHAR(20),
                    updateUser                           INT,
                    isClientUser                         BIT            NOT NULL
                        DEFAULT ((0)),
                    hireLocationId                       SMALLINT       NULL,
                    negotiationRate                      DECIMAL(16, 6),
                    dmnegotiationRate                    DECIMAL(16, 6),
                    rateUnit                             VARCHAR(3),
                    guaranteeHours                       DECIMAL(5, 2),
                    dmguaranteeHours                     DECIMAL(5, 2),
                    guaranteeDays                        INT,
                    hourlyPayRate                        DECIMAL(1, 1),
                    hourlyOTRate                         DECIMAL(1, 1),
                    isPayPremiumOt                       BIT            NOT NULL
                        DEFAULT ((0)),
                    isAllowPartialWorkWeek               BIT            NOT NULL
                        DEFAULT ((0)),
                    isCfwtExempt                         BIT            NOT NULL
                        DEFAULT ((0)),
                    isDeductionCalculated                BIT            NOT NULL
                        DEFAULT ((0)),
                    estimatedGross                       DECIMAL(32, 2) NOT NULL
                        DEFAULT ((0)),
                    contractId                           INT,
                    gridDate                             DATE,
                    gridIndex                            TINYINT,
                    timeIn                               DECIMAL(9, 2)  NULL,
                    timeOut                              DECIMAL(9, 2)  NULL,
                    tk1value                             VARCHAR(20),
                    tk2value                             VARCHAR(20),
                    tk3value                             VARCHAR(20),
                    tk4value                             VARCHAR(20),
                    tk5value                             VARCHAR(20),
                    tk6value                             VARCHAR(20),
                    tk7value                             VARCHAR(20),
                    tk8value                             VARCHAR(20),
                    tk9value                             VARCHAR(20),
                    tk10value                            VARCHAR(20),
                    unPaidTravelHoursFrom                DECIMAL(9, 2),
                    unPaidTravelHoursTo                  DECIMAL(9, 2),
                    travelHours                          DECIMAL(9, 2),
                    isNdb                                BIT            NOT NULL
                        DEFAULT ((0)),
                    isHalfDay                            BIT            NOT NULL
                        DEFAULT ((0)),
                    NDBTimeOut                           DECIMAL(9, 2)  NULL,
                    NDBTimeIn                            DECIMAL(9, 2)  NULL,
                    meal1TimeOut                         DECIMAL(9, 2)  NULL,
                    meal1TimeIn                          DECIMAL(9, 2)  NULL,
                    meal2TimeOut                         DECIMAL(9, 2)  NULL,
                    meal2TimeIn                          DECIMAL(9, 2)  NULL,
                    isApplyGracePeriod1                  BIT            NOT NULL
                        DEFAULT ((0)),
                    isApplyGracePeriod2                  BIT            NOT NULL
                        DEFAULT ((0)),
                    isApplyWrapPeriod                    BIT            NOT NULL
                        DEFAULT ((0)),
                    isWalkingMeal1                       BIT            NOT NULL
                        DEFAULT ((0)),
                    minimumCallHours                     DECIMAL(1, 1)  NOT NULL
                        DEFAULT ((0)),
                    totalGross                           DECIMAL(1, 1)  NOT NULL
                        DEFAULT ((0)),
                    isdeleted                            BIT            NOT NULL
                        DEFAULT ((0)),
                    updateCount                          SMALLINT       NOT NULL
                        DEFAULT ((0)),
                    updatedOn                            DATETIME       NOT NULL
                        DEFAULT ((GETDATE())),
                    updatedBy                            INT,
                    timecardTrackingId                   VARCHAR(100)   NULL,
                    timecardDayTrackingId                VARCHAR(300)   NULL,
                    zipCode                              VARCHAR(20)    NULL,
                    tcDocumentPageNumbers                VARCHAR(20),
                    defaultMsgs                          VARCHAR(8000)  NULL,
                    isErrored                            BIT            NOT NULL
                        DEFAULT ((0)),
                    projectEmployeeId                    INT            NULL,
                    occupationId                         INT            NULL,
                    dayOccupationId                      INT            NULL,
                    contractUnionScheduleOccupationId    INT            NULL,
                    dayContractUnionScheduleOccupationId INT            NULL,
                    jobTitle                             VARCHAR(255)   NULL,
                    dayJobTitle                          VARCHAR(255)   NULL,
                    employeeName                         VARCHAR(500)   NULL,
                    isexpense                            BIT            NOT NULL
                        DEFAULT ((0)),
                    Dayrate                              DECIMAL(32, 6),
                    mTimeIn                              DECIMAL(9, 2),
                    mTimeOut                             DECIMAL(9, 2),
                    mNDBTimeOut                          DECIMAL(9, 2),
                    mNDBTimeIn                           DECIMAL(9, 2),
                    mMeal1TimeOut                        DECIMAL(9, 2),
                    mMeal1TimeIn                         DECIMAL(9, 2),
                    mMeal2TimeOut                        DECIMAL(9, 2),
                    mMeal2TimeIn                         DECIMAL(9, 2),
                    taxId                                VARCHAR(50),
                    isMaskSSN                            BIT            NOT NULL
                        DEFAULT ((0)),
                    isfirstlastname                      BIT            NOT NULL
                        DEFAULT ((0)),
                    isMilitaryTime                       INT            NOT NULL
                        DEFAULT ((0)),
                    source                               VARCHAR(200),
                    unionContractId                      INT,
                    scheduleId                           INT,
                    dayScheduleId                        INT,
                    timecardDetailsprojectLocationId     INT,
                    comment                              VARCHAR(MAX),
                    timecardDetailsLocationId            INT,
                    isHoliday                            BIT            NOT NULL
                        DEFAULT ((0))
                );

            INSERT INTO #timecard_details
                (
                    eorId,
                    timecardHeaderId,
                    timecardDayId,
                    timecardTypeId,
                    timecardType,
                    startOfWeek,
                    ssn,
                    eorEmployeeId,
                    employeeId,
                    employeeTypeId,
                    empType,
                    firstName,
                    lastName,
                    loanOutId,
                    loanOutName,
                    middleName,
                    batchId,
                    batchStatus,
                    batchType,
                    clientId,
                    clientType,
                    projectId,
                    projectLocationID,
                    locationId,
                    workStatus,
                    workZone,
                    geocode,
                    locationCode,
                    unionLocalId,
                    unionId,
                    contractType,
                    occupationCode,
                    dayOccupationCode,
                    updateUser,
                    isClientUser,
                    hireLocationId,
                    negotiationRate,
                    dmnegotiationRate,
                    rateUnit,
                    guaranteeHours,
                    dmguaranteeHours,
                    guaranteeDays,
                    hourlyPayRate,
                    hourlyOTRate,
                    isPayPremiumOt,
                    isAllowPartialWorkWeek,
                    isCfwtExempt,
                    isDeductionCalculated,
                    estimatedGross,
                    contractId,
                    gridDate,
                    gridIndex,
                    timeIn,
                    timeOut,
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
                    unPaidTravelHoursFrom,
                    unPaidTravelHoursTo,
                    travelHours,
                    isNdb,
                    isHalfDay,
                    NDBTimeOut,
                    NDBTimeIn,
                    meal1TimeOut,
                    meal1TimeIn,
                    meal2TimeOut,
                    meal2TimeIn,
                    isApplyGracePeriod1,
                    isApplyGracePeriod2,
                    isApplyWrapPeriod,
                    isWalkingMeal1,
                    minimumCallHours,
                    totalGross,
                    isdeleted,
                    updateCount,
                    updatedOn,
                    updatedBy,
                    timecardTrackingId,
                    timecardDayTrackingId,
                    zipCode,
                    tcDocumentPageNumbers,
                    jobTitle,
                    dayJobTitle,
                    employeeName,
                    isMaskSSN,
                    isfirstlastname,
                    isMilitaryTime,
                    source,
                    timecardDetailsprojectLocationId,
                    comment,
                    isHoliday
                )
                        SELECT DISTINCT
                               eorId,
                               timecardHeaderId                                                                           AS timecardheaderId,
                               timecardDetailsTimecardDayId                                                               AS timeCardDayId,
                               3                                                                                          AS timecardTypeId,
                               'CREW'                                                                                     AS timecardType,
                               startOfWeek,
                               REPLACE(REPLACE(ssn, '-', ''), ' ', '')                                                    AS ssn,
                               eorEmployeeId                                                                              AS eorEmployeeId,
                               NULL                                                                                       AS employeeId,
                               employeeTypeId                                                                             AS employeeTypeId,
                               empType,
                               firstName                                                                                  AS firstName,
                               lastName                                                                                   AS lastName,
                               loanOutId                                                                                  AS taxId,
                               loanOutName                                                                                AS loanOutName,
                               middleName                                                                                 AS middleName,
                               ISNULL(@batchId, @P_Batch_Id)                                                              AS batchId,
                               NULL                                                                                       AS batchStatus,
                               NULL                                                                                       AS batchType,
                               clientId                                                                                   AS clientId,
                               NULL                                                                                       AS clientType,
                               projectId                                                                                  AS projectId,
                               projectLocationId                                                                          AS projectLocationId,
                               NULL                                                                                       AS locationId,
                               timecardDetailsWorkStatus                                                                  AS workStatus,
                               timecardDetailsWorkZone                                                                    AS workZone,
                               NULL                                                                                       AS geocode,
                               NULL                                                                                       AS locationCode,
                               unionLocalId                                                                               AS unionlocalId,
                               unionId                                                                                    AS unionId,
                               NULL                                                                                       AS contractType,
                               occCode                                                                                    AS occupationCode,
                               dayOccCode                                                                                 AS dayOccupationCode,
                               ISNULL(@updateUser, @P_User_Id)                                                            AS updateUser,
                               0                                                                                          AS isClientUser,
                               hireLocationId                                                                             AS hireLocationId,
                               negotiationRate                                                                            AS negotiationRate,
                               dmnegotiationRate                                                                          AS negotiationRate,
                               IIF(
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
                                                        IIF(rateUnit = 'SA', 'SA', IIF(rateUnit = 'A', 'A', NULL))))))))) AS rateUnit,
                               guaranteeHours                                                                             AS guaranteeHours,
                               dmGuaranteedHours                                                                          AS guaranteeHours,
                               dmGuaranteedDays                                                                           AS guaranteeDays,
                               0                                                                                          AS hourlyPayRate,
                               0                                                                                          AS hourlyOTRate,
                               isPayPremiumOt                                                                             AS isPayPremiumOt,
                               0                                                                                          AS isAllowPartialWorkWeek,
                               0                                                                                          AS isCfwtExempt,
                               0                                                                                          AS isDeductionCalculated,
                               0                                                                                          AS estimatedGross,
                               NULL                                                                                       AS contractId,
                               IIF(
                                   TRY_CONVERT(DATE, REPLACE(
                                                                REPLACE(
                                                                           REPLACE(
                                                                                      REPLACE(
                                                                                                 timecardDetailsGridDate,
                                                                                                 ' ', ''
                                                                                             ), '-O', '-'
                                                                                  ), '-U', '-'
                                                                       ), 'M20', ''
                                                            )) IS NOT NULL,
                                   REPLACE(
                                              REPLACE(
                                                         REPLACE(REPLACE(timecardDetailsGridDate, ' ', ''), '-O', '-'),
                                                         '-U', '-'
                                                     ), 'M20', ''
                                          ),
                                   NULL)                                                                                  AS gridDate,
                               0                                                                                          AS gridIndex,
                               timecardDetailsTimeIn                                                                      AS timeIn,
                               timecardDetailsTimeOut                                                                     AS [timeOut],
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
                               timecardDetailsUnPaidTravelHoursFrom                                                       AS unPaidTravelHoursFrom,
                               timecardDetailsUnPaidTravelHoursTo                                                         AS unPaidTravelHoursTo,
                               travelHours                                                                                AS travelHours,
                               timecardDetailsIsNdb                                                                       AS isNdb,
                               timecardDetailsIsHalfDay                                                                   AS isHalfDay,
                               timecardDetailsNDBOut                                                                      AS NDBTimeOut,
                               timecardDetailsNDBIn                                                                       AS NDBTimeIn,
                               timecardDetailsMeal1TimeOut                                                                AS meal1TimeOut,
                               timecardDetailsMeal1TimeIn                                                                 AS meal1TimeIn,
                               timecardDetailsMeal2TimeOut                                                                AS meal2TimeOut,
                               timecardDetailsMeal2TimeIn                                                                 AS meal2TimeIn,
                               timecardDetailsIsApplyGracePeriod1                                                         AS isApplyGracePeriod1,
                               timecardDetailsIsApplyGracePeriod2                                                         AS isApplyGracePeriod2,
                               timecardDetailsIsApplyWrapPeriod                                                           AS isApplyWrapPeriod,
                               timecardDetailsIsWalkingMeal1                                                              AS isWalkingMeal1,
                               0                                                                                          AS minimumCallHours,
                               0                                                                                          AS totalGross,
                               0                                                                                          AS isdeleted,
                               0                                                                                          AS updateCount,
                               GETDATE()                                                                                  AS updatedOn,
                               ISNULL(@updateUser, @P_User_Id)                                                            AS updatedBy,
                               timecardTrackingId,
                               timecardDayTrackingId,
                               NULL                                                                                       AS zipCode,
                               tcDocumentPageNumbers,
                               jobtitle                                                                                   AS jobTitle,
                               IIF(ISNULL(dayJobTitle, '') = '', NULL, dayJobTitle)                                       AS dayJobTitle,
                               employeeName,
                               CASE
                                   WHEN
                                       (
                                           TRY_PARSE(LEFT(ssn, 3)AS INT) IS NULL
                                           OR LEN(ssn) < 9
                                       )
                                       THEN
                                       1
                                   ELSE
                                       0
                               END                                                                                        AS isMaskSSN,
                               0                                                                                          AS isfirstlastname,
                               IIF(ISNULL(timecardDetailsStandardTime, 0) = 1, 0, 1)                                      AS isMilitaryTime,
                               @source                                                                                    AS source,
                               timecardDetailsprojectLocationId,
                               comment,
                               ISNULL(timecardDetailsIsHoliday, 0)                                                        AS isHoliday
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
                                           tcDocumentPageNumbers NVARCHAR(10) '$.tcDocumentPageNumbers',
                                           startOfWeek DATE '$.startOfWeek',
                                           clientId INT '$.clientId',
                                           projectId INT '$.projectId',
                                           comment VARCHAR(MAX) '$.notes',
                                           isCfwtExempt VARCHAR(3) '$.isCfwtExempt',
                                           isPayPremiumOt VARCHAR(30) '$.isPayPremiumOt',
                                           projectLocationId INT '$.projectLocationId',
                                           hireLocationId SMALLINT '$.hireLocationId',
                                           rateUnit VARCHAR(3) '$.rateUnit',
                                           dmGuaranteedDays INT '$.guaranteeDays',
                                           employee NVARCHAR(MAX) '$.employee' AS JSON,
                                           occupation NVARCHAR(MAX) '$.occupation' AS JSON,
                                           [union] NVARCHAR(MAX) '$.union' AS JSON,
                                           dealmemo NVARCHAR(MAX) '$.dealMemo' AS JSON,
                                           timecardDetails NVARCHAR(MAX) '$.timecardDetails' AS JSON
                                       )
                            CROSS APPLY
                               OPENJSON(employee)
                                   WITH
                                       (
                                           eorId VARCHAR(5) '$.eorId',
                                           employeeTypeId VARCHAR(20) '$.employeeTypeId',
                                           empType VARCHAR(20) '$.empType',
                                           eorEmployeeId VARCHAR(20) '$.eorEmployeeId',
                                           ssn VARCHAR(20) '$.Code',
                                           firstName VARCHAR(50) '$.firstName',
                                           lastName VARCHAR(50) '$.lastName',
                                           middleName VARCHAR(50) '$.middleName',
                                           loanOutName VARCHAR(200) '$.loanOutName',
                                           loanOutId INT '$.loanOutId',
                                           employeeName VARCHAR(200) '$.employeeName'
                                       )
                            CROSS APPLY
                               OPENJSON(dealmemo)
                                   WITH
                                       (
                                           guaranteeHours DECIMAL(5, 2) '$.guaranteeHours',
                                           negotiationRate DECIMAL(16, 6) '$.negotiationRate'
                                       )
                            CROSS APPLY
                               OPENJSON(occupation)
                                   WITH
                                       (
                                           occCode VARCHAR(200) '$.occCode',
                                           jobtitle VARCHAR(255) '$.occDesc'
                                       )
                            CROSS APPLY
                               OPENJSON([union])
                                   WITH
                                       (
                                           unionId VARCHAR(20) '$.unionId',
                                           unionLocalId INT '$.unionLocalId'
                                       )
                            CROSS APPLY
                               OPENJSON(timecardDetails)
                                   WITH
                                       (
                                           timecardDetailsTimecardDayId BIGINT '$.timecardDayId',
                                           timecardDayTrackingId VARCHAR(100) '$.lineItemId',
                                           timecardDetailsTimecardHeaderId BIGINT '$.timecardHeaderId',
                                           timecardDetailsGridDate VARCHAR(50) '$.gridDate',
                                           timecardDetailsIsHalfDay VARCHAR(3) '$.isHalfDay',
                                           timecardDetailsTimeIn DECIMAL(9, 2) '$.timeIn',
                                           timecardDetailsIsNdb BIT '$.isNdb',
                                           timecardDetailsNDBOut DECIMAL(9, 2) '$.ndbOut',
                                           timecardDetailsNDBIn DECIMAL(9, 2) '$.ndbIn',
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
                                           timecardDetailsprojectLocationId INT '$.projectLocationId',
                                           timecardDetailsWorkStatus VARCHAR(20) '$.workStatus',
                                           timecardDetailsWorkZone VARCHAR(20) '$.workZone',
                                           timecardDetailsUnPaidTravelHoursFrom DECIMAL(9, 2) '$.unPaidTravelHoursFrom',
                                           timecardDetailsUnPaidTravelHoursTo DECIMAL(9, 2) '$.unPaidTravelHoursTo',
                                           travelHours DECIMAL(9, 2) '$.travelHours',
                                           timecardDetailsOccupation NVARCHAR(MAX) '$.occupation' AS JSON,
                                           timecardDetailsDealMemo NVARCHAR(MAX) '$.dealMemo' AS JSON,
                                           timecardDetailsStandardTime INT '$.standardTime',
                                           timecardDetailsIsApplyGracePeriod1 VARCHAR(3) '$.isApplyGracePeriod1',
                                           timecardDetailsIsApplyGracePeriod2 VARCHAR(3) '$.isApplyGracePeriod2',
                                           timecardDetailsIsApplyWrapPeriod VARCHAR(3) '$.isApplyWrapPeriod',
                                           timecardDetailsIsWalkingMeal1 VARCHAR(3) '$.isWalkingMeal1',
                                           timecardDetailsIsHoliday BIT '$.isHoliday'
                                       )
                            CROSS APPLY
                               OPENJSON(timecardDetailsOccupation)
                                   WITH
                                       (
                                           dayOccCode VARCHAR(500) '$.occCode',
                                           dayJobTitle VARCHAR(255) '$.occDesc'
                                       )
                            CROSS APPLY
                               OPENJSON(timecardDetailsDealMemo)
                                   WITH
                                       (
                                           dmGuaranteedHours DECIMAL(18, 6) '$.guaranteeHours',
                                           dmnegotiationRate DECIMAL(16, 6) '$.negotiationRate'
                                       );
            --ORDER BY startOfWeek;





            DROP TABLE IF EXISTS #timecard_expenses_details;

            CREATE TABLE #timecard_expenses_details
                (
                    id                       INT            IDENTITY(1, 1),
                    timecardExpenseId        BIGINT,
                    timecardHeaderId         BIGINT,
                    expenseAcct              VARCHAR(20)    NULL,
                    expenseDate              DATE           NULL,
                    expenseId                INT            NULL,
                    expenseName              VARCHAR(50)    NULL,
                    expenseRate              DECIMAL(16, 6) NULL,
                    expenseTrackingId        VARCHAR(200)   NULL,
                    eorEmployeeId            INT,
                    expenseQuantity          DECIMAL(13, 4) NULL,
                    isdeleted                BIT            NULL
                        DEFAULT ((0)),
                    expenseProjectLocationId INT,
                    expenselocationId        INT,
                    rentalDays               VARCHAR(MAX)   NULL
                );

            INSERT INTO #timecard_expenses_details
                (
                    timecardExpenseId,
                    timecardHeaderId,
                    expenseAcct,
                    expenseDate,
                    expenseId,
                    expenseName,
                    expenseRate,
                    expenseTrackingId,
                    eorEmployeeId,
                    expenseQuantity,
                    isdeleted,
                    expenseProjectLocationId,
                    expenselocationId,
                    rentalDays
                )
                        SELECT
                            timecardExpenseId,
                            timecardHeaderId,
                            expenseAcct,
                            expenseDate,
                            expenseId,
                            expenseName,
                            expenseRate,
                            expenseTrackingId,
                            eorEmployeeId,
                            expenseQuantity,
                            isdeleted,
                            expenseProjectLocationId,
                            NULL AS expenselocationId,
                            (
                                SELECT
                                    '[' + STRING_AGG('"' + rentalDays + '"', ',') + ']'
                                FROM
                                    OPENJSON(rental)
                                        WITH
                                            (
                                                rentalDays VARCHAR(MAX) '$'
                                            )
                            )    AS rentalDays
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
                                        expenses NVARCHAR(MAX) '$.reimbursements' AS JSON,
                                        employee NVARCHAR(MAX) '$.employee' AS JSON
                                    )
                            CROSS APPLY
                            OPENJSON(expenses)
                                WITH
                                    (
                                        timecardExpenseId BIGINT '$.timecardExpenseId',
                                        expenseTrackingId VARCHAR(100) '$.expenseItemId',
                                        expenseName VARCHAR(50) '$.expenseName',
                                        expenseId SMALLINT '$.expenseDefId',
                                        expenseRate DECIMAL(16, 6) '$.expenseRate',
                                        expenseDate DATE '$.expenseDate',
                                        expenseAcct VARCHAR(20) '$.expenseTK1',
                                        expenseQuantity DECIMAL(13, 4) '$.expenseQuantity',
                                        isdeleted VARCHAR(3) '$.isDeleted',
                                        expenseProjectLocationId INT '$.projectLocationId',
                                        rental NVARCHAR(MAX) '$.rentalDays' AS JSON
                                    )
                            CROSS APPLY
                            OPENJSON(employee)
                                WITH
                                    (
                                        eorEmployeeId VARCHAR(20) '$.eorEmployeeId',
                                        ssn VARCHAR(20) '$.Code'
                                    );

            -- Declare cursor
            DECLARE expense_cursor CURSOR FOR
                SELECT
                    id,
                    expenseId,
                    rentalDays
                FROM
                    #timecard_expenses_details;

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
                                #timecard_expenses_details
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
                                #timecard_expenses_details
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


            UPDATE
                    tch
            SET
                    tch.Batch_Id = ISNULL(@batchId, @P_Batch_Id)
            FROM
                    #timecard_details          t
                JOIN
                    CapsPay.Tc_Timecard_Header tch
                        ON tch.Timecard_Header_Id = t.timecardHeaderId
            --AND tch.Is_Deleted=
            WHERE
                    tch.Batch_Id != ISNULL(@batchId, @P_Batch_Id);


            /*****eor id mapping******************************************************/

            UPDATE
                    tc
            SET
                    tc.eorId = cl.Eor_Id
            FROM
                    #timecard_details tc
                JOIN
                    CapsPay.Cl_Client cl
                        ON tc.clientId = cl.Client_Id
                           AND cl.Is_Deleted = 0;

            UPDATE
                    tc
            SET
                    tc.clientId = cli.Client_Id,
                    tc.eorId = cli.Eor_Id
            FROM
                    #timecard_details  tc
                JOIN
                    CapsPay.Cl_Project proj
                        ON tc.projectId = proj.Project_Id
                INNER JOIN
                    CapsPay.Cl_Client  cli
                        ON cli.Client_Id = proj.Client_Id
                           AND cli.Is_Deleted = 0
            WHERE
                    proj.Is_Deleted = 0
                    AND tc.clientId IS NULL
                    AND eorId IS NULL;

            UPDATE
                    tc
            SET
                    tc.ssn = empm.SSN,
                    tc.isMaskSSN = 0,
                    tc.employeeId = cl_emp.Employee_Id,
                    tc.firstName = ISNULL(tc.firstName, cl_emp.First_Name),
                    tc.lastName = ISNULL(tc.firstName, cl_emp.Last_Name)
            FROM
                    #timecard_details              tc
                JOIN
                    CapsPay.Eo_Eor_Employee        emp
                        ON tc.eorEmployeeId = emp.Eor_Employee_Id
                           AND emp.Is_Deleted = 0
                JOIN
                    CapsPay.Eo_Eor_Employee_Master empm
                        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                           AND empm.Is_Deleted = 0
                LEFT JOIN
                    CapsPay.Em_Employee            cl_emp
                        ON cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                           AND empm.Is_Deleted = 0
                           AND cl_emp.Client_Id = tc.clientId
                           AND
                               (
                                   tc.ssn IS NULL
                                   OR tc.isMaskSSN = 1
                               );

            UPDATE
                    tc
            SET
                    tc.ssn = cl_emp.Ssn,
                    tc.isMaskSSN = 0,
                    tc.employeeId = cl_emp.Employee_Id
            FROM
                    #timecard_details   tc
                JOIN
                    CapsPay.Em_Employee cl_emp
                        ON RIGHT(tc.ssn, 4) = RIGHT(cl_emp.Ssn, 4)
                           AND ISNULL(tc.ssn, '') != ''
                           AND cl_emp.Client_Id = tc.clientId
            WHERE
                    tc.isMaskSSN = 1
                    AND tc.taxId IS NOT NULL
                    AND ISNULL(tc.taxId, '') != 'N/A'
                    AND
                        (
                            (
                                cl_emp.Is_Corp_Ind = 1
                                AND cl_emp.Eor_Employee_Id IS NULL
                            )
                            OR
                                (
                                    cl_emp.Eor_Employee_Id IS NOT NULL
                                    AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Eo_Eor_Employee emp
                    WHERE
                        emp.Employee_Type_Id = 2
                        AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                        AND tc.eorId = emp.Eor_Id
                )
                                )
                        )
                    AND cl_emp.Is_Deleted = 0
                    AND
                        (
                            REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '') = REPLACE(
                                                                                                                REPLACE(
                                                                                                                           REPLACE(
                                                                                                                                      CONCAT(
                                                                                                                                                cl_emp.Last_Name,
                                                                                                                                                cl_emp.First_Name
                                                                                                                                            ),
                                                                                                                                      ',',
                                                                                                                                      ''
                                                                                                                                  ),
                                                                                                                           ' ',
                                                                                                                           ''
                                                                                                                       ),
                                                                                                                '''', ''
                                                                                                            )
                            OR REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '') = REPLACE(
                                                                                                                   REPLACE(
                                                                                                                              REPLACE(
                                                                                                                                         CONCAT(
                                                                                                                                                   cl_emp.First_Name,
                                                                                                                                                   cl_emp.Last_Name
                                                                                                                                               ),
                                                                                                                                         ',',
                                                                                                                                         ''
                                                                                                                                     ),
                                                                                                                              ' ',
                                                                                                                              ''
                                                                                                                          ),
                                                                                                                   '''', ''
                                                                                                               )
                        );

            UPDATE
                    tc
            SET
                    tc.ssn = cl_emp.Ssn,
                    tc.isMaskSSN = 0,
                    tc.employeeId = cl_emp.Employee_Id
            FROM
                    #timecard_details   tc
                JOIN
                    CapsPay.Em_Employee cl_emp
                        ON RIGHT(tc.ssn, 4) = RIGHT(cl_emp.Ssn, 4)
                           AND cl_emp.Client_Id = tc.clientId
                           AND ISNULL(tc.ssn, '') != ''
            WHERE
                    tc.isMaskSSN = 1
                    AND
                        (
                            tc.taxId IS NULL
                            OR ISNULL(tc.taxId, '') = 'N/A'
                        )
                    AND
                        (
                            (
                                cl_emp.Is_Corp_Ind = 0
                                AND cl_emp.Eor_Employee_Id IS NULL
                            )
                            OR
                                (
                                    cl_emp.Eor_Employee_Id IS NOT NULL
                                    AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Eo_Eor_Employee emp
                    WHERE
                        emp.Employee_Type_Id != 2
                        AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                        AND tc.eorId = emp.Eor_Id
                )
                                )
                        )
                    AND cl_emp.Is_Deleted = 0
                    AND
                        (
                            REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '') = REPLACE(
                                                                                                                REPLACE(
                                                                                                                           REPLACE(
                                                                                                                                      CONCAT(
                                                                                                                                                cl_emp.Last_Name,
                                                                                                                                                cl_emp.First_Name
                                                                                                                                            ),
                                                                                                                                      ',',
                                                                                                                                      ''
                                                                                                                                  ),
                                                                                                                           ' ',
                                                                                                                           ''
                                                                                                                       ),
                                                                                                                '''', ''
                                                                                                            )
                            OR REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '') = REPLACE(
                                                                                                                   REPLACE(
                                                                                                                              REPLACE(
                                                                                                                                         CONCAT(
                                                                                                                                                   cl_emp.First_Name,
                                                                                                                                                   cl_emp.Last_Name
                                                                                                                                               ),
                                                                                                                                         ',',
                                                                                                                                         ''
                                                                                                                                     ),
                                                                                                                              ' ',
                                                                                                                              ''
                                                                                                                          ),
                                                                                                                   '''', ''
                                                                                                               )
                        );

            UPDATE
                    tc
            SET
                    tc.ssn = cl_emp.SSN,
                    tc.isMaskSSN = 0
            FROM
                    #timecard_details              tc
                JOIN
                    CapsPay.Eo_Eor_Employee_Master cl_emp
                        ON RIGHT(tc.ssn, 4) = RIGHT(cl_emp.SSN, 4)
            WHERE
                    tc.isMaskSSN = 1
                    AND ISNULL(tc.ssn, '') != ''
                    AND REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '') = REPLACE(
                                                                                                            REPLACE(
                                                                                                                       REPLACE(
                                                                                                                                  CONCAT(
                                                                                                                                            cl_emp.Last_Name,
                                                                                                                                            cl_emp.First_Name
                                                                                                                                        ),
                                                                                                                                  ',',
                                                                                                                                  ''
                                                                                                                              ),
                                                                                                                       ' ',
                                                                                                                       ''
                                                                                                                   ), '''',
                                                                                                            ''
                                                                                                        );

            UPDATE
                    tc
            SET
                    tc.ssn = cl_emp.SSN,
                    tc.isMaskSSN = 0
            FROM
                    #timecard_details              tc
                JOIN
                    CapsPay.Eo_Eor_Employee_Master cl_emp
                        ON RIGHT(tc.ssn, 4) = RIGHT(cl_emp.SSN, 4)
                           AND ISNULL(tc.ssn, '') != ''
            WHERE
                    tc.isMaskSSN = 1
                    AND REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '') = REPLACE(
                                                                                                            REPLACE(
                                                                                                                       REPLACE(
                                                                                                                                  CONCAT(
                                                                                                                                            cl_emp.First_Name,
                                                                                                                                            cl_emp.Last_Name
                                                                                                                                        ),
                                                                                                                                  ',',
                                                                                                                                  ''
                                                                                                                              ),
                                                                                                                       ' ',
                                                                                                                       ''
                                                                                                                   ), '''',
                                                                                                            ''
                                                                                                        );


            UPDATE
                    tc
            SET
                    tc.ssn = cl_emp.Ssn,
                    tc.isMaskSSN = 0,
                    tc.employeeId = cl_emp.Employee_Id
            FROM
                    #timecard_details   tc
                JOIN
                    CapsPay.Em_Employee cl_emp
                        ON ISNULL(tc.ssn, '') = ''
                           AND cl_emp.Client_Id = tc.clientId
            WHERE
                    tc.isMaskSSN = 1
                    AND tc.taxId IS NOT NULL
                    AND ISNULL(tc.taxId, '') != 'N/A'
                    AND
                        (
                            (
                                cl_emp.Is_Corp_Ind = 1
                                AND cl_emp.Eor_Employee_Id IS NULL
                            )
                            OR
                                (
                                    cl_emp.Eor_Employee_Id IS NOT NULL
                                    AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Eo_Eor_Employee emp
                    WHERE
                        emp.Employee_Type_Id = 2
                        AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                        AND tc.eorId = emp.Eor_Id
                )
                                )
                        )
                    AND cl_emp.Is_Deleted = 0
                    AND
                        (
                            REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '') = REPLACE(
                                                                                                                REPLACE(
                                                                                                                           REPLACE(
                                                                                                                                      CONCAT(
                                                                                                                                                cl_emp.Last_Name,
                                                                                                                                                cl_emp.First_Name
                                                                                                                                            ),
                                                                                                                                      ',',
                                                                                                                                      ''
                                                                                                                                  ),
                                                                                                                           ' ',
                                                                                                                           ''
                                                                                                                       ),
                                                                                                                '''', ''
                                                                                                            )
                            OR REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '') = REPLACE(
                                                                                                                   REPLACE(
                                                                                                                              REPLACE(
                                                                                                                                         CONCAT(
                                                                                                                                                   cl_emp.First_Name,
                                                                                                                                                   cl_emp.Last_Name
                                                                                                                                               ),
                                                                                                                                         ',',
                                                                                                                                         ''
                                                                                                                                     ),
                                                                                                                              ' ',
                                                                                                                              ''
                                                                                                                          ),
                                                                                                                   '''', ''
                                                                                                               )
                        );

            UPDATE
                    tc
            SET
                    tc.ssn = cl_emp.Ssn,
                    tc.isMaskSSN = 0,
                    tc.employeeId = cl_emp.Employee_Id
            FROM
                    #timecard_details   tc
                JOIN
                    CapsPay.Em_Employee cl_emp
                        ON cl_emp.Client_Id = tc.clientId
                           AND ISNULL(tc.ssn, '') = ''
            WHERE
                    tc.isMaskSSN = 1
                    AND
                        (
                            tc.taxId IS NULL
                            OR ISNULL(tc.taxId, '') = 'N/A'
                        )
                    AND
                        (
                            (
                                cl_emp.Is_Corp_Ind = 0
                                AND cl_emp.Eor_Employee_Id IS NULL
                            )
                            OR
                                (
                                    cl_emp.Eor_Employee_Id IS NOT NULL
                                    AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Eo_Eor_Employee emp
                    WHERE
                        emp.Employee_Type_Id != 2
                        AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                        AND tc.eorId = emp.Eor_Id
                )
                                )
                        )
                    AND cl_emp.Is_Deleted = 0
                    AND
                        (
                            REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '') = REPLACE(
                                                                                                                REPLACE(
                                                                                                                           REPLACE(
                                                                                                                                      CONCAT(
                                                                                                                                                cl_emp.Last_Name,
                                                                                                                                                cl_emp.First_Name
                                                                                                                                            ),
                                                                                                                                      ',',
                                                                                                                                      ''
                                                                                                                                  ),
                                                                                                                           ' ',
                                                                                                                           ''
                                                                                                                       ),
                                                                                                                '''', ''
                                                                                                            )
                            OR REPLACE(REPLACE(REPLACE(tc.employeeName, ',', ''), ' ', ''), '''', '') = REPLACE(
                                                                                                                   REPLACE(
                                                                                                                              REPLACE(
                                                                                                                                         CONCAT(
                                                                                                                                                   cl_emp.First_Name,
                                                                                                                                                   cl_emp.Last_Name
                                                                                                                                               ),
                                                                                                                                         ',',
                                                                                                                                         ''
                                                                                                                                     ),
                                                                                                                              ' ',
                                                                                                                              ''
                                                                                                                          ),
                                                                                                                   '''', ''
                                                                                                               )
                        );

            -------MILITARY TIME LOGIC START---------  
            UPDATE
                tc
            SET
                tc.mTimeIn = CONVERT(INT, tc.timeIn)
                             + (CONVERT(DECIMAL(4, 2), tc.timeIn - CONVERT(INT, tc.timeIn)) / 0.6)
            FROM
                #timecard_details tc
            WHERE
                tc.timeIn IS NOT NULL
                AND NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );

            --already in miltry time
            UPDATE
                tc
            SET
                tc.mTimeIn = tc.timeIn
            FROM
                #timecard_details tc
            WHERE
                tc.timeIn IS NOT NULL
                AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );

            UPDATE
                tc
            SET
                tc.mNDBTimeOut = IIF(tc.NDBTimeOut < tc.timeIn, 24, 0)
                                 + (CONVERT(INT, tc.NDBTimeOut)
                                    + (CONVERT(DECIMAL(4, 2), tc.NDBTimeOut - CONVERT(INT, tc.NDBTimeOut)) / 0.6)
                                   )
            FROM
                #timecard_details tc
            WHERE
                tc.NDBTimeOut IS NOT NULL
                AND NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );

            --already in miltry time
            UPDATE
                tc
            SET
                tc.mNDBTimeOut = tc.NDBTimeOut
            FROM
                #timecard_details tc
            WHERE
                tc.NDBTimeOut IS NOT NULL
                AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );

            UPDATE
                tc
            SET
                tc.mNDBTimeIn = IIF((tc.NDBTimeIn < COALESCE(tc.NDBTimeOut, tc.timeIn) OR tc.NDBTimeIn < tc.timeIn),
                                    24,
                                    0)
                                + (CONVERT(INT, tc.NDBTimeIn)
                                   + (CONVERT(DECIMAL(4, 2), tc.NDBTimeIn - CONVERT(INT, tc.NDBTimeIn)) / 0.6)
                                  )
            FROM
                #timecard_details tc
            WHERE
                tc.NDBTimeIn IS NOT NULL
                AND NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );

            --already in miltry time
            UPDATE
                tc
            SET
                tc.mNDBTimeIn = tc.NDBTimeIn
            FROM
                #timecard_details tc
            WHERE
                tc.NDBTimeIn IS NOT NULL
                AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );

            UPDATE
                tc
            SET
                tc.mMeal1TimeOut = IIF(
                                       (
                                           tc.meal1TimeOut < COALESCE(tc.NDBTimeIn, tc.NDBTimeOut, tc.timeIn)
                                           OR tc.meal1TimeOut < tc.NDBTimeOut
                                           OR tc.meal1TimeOut < tc.timeIn
                                       ),
                                       24,
                                       0)
                                   + (CONVERT(INT, tc.meal1TimeOut)
                                      + (CONVERT(DECIMAL(4, 2), tc.meal1TimeOut - CONVERT(INT, tc.meal1TimeOut)) / 0.6)
                                     )
            FROM
                #timecard_details tc
            WHERE
                meal1TimeOut IS NOT NULL
                AND NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );

            --already in miltry time
            UPDATE
                tc
            SET
                tc.mMeal1TimeOut = tc.meal1TimeOut
            FROM
                #timecard_details tc
            WHERE
                meal1TimeOut IS NOT NULL
                AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );



            UPDATE
                tc
            SET
                tc.mMeal1TimeIn = IIF(
                                      (
                                          tc.meal1TimeIn < COALESCE(
                                                                       tc.meal1TimeOut, tc.NDBTimeIn, tc.NDBTimeOut,
                                                                       tc.timeIn
                                                                   )
                                          OR tc.meal1TimeIn < tc.NDBTimeIn
                                          OR tc.meal1TimeIn < tc.NDBTimeOut
                                          OR tc.meal1TimeIn < tc.timeIn
                                      ),
                                      24,
                                      0)
                                  + (CONVERT(INT, tc.meal1TimeIn)
                                     + (CONVERT(DECIMAL(4, 2), tc.meal1TimeIn - CONVERT(INT, tc.meal1TimeIn)) / 0.6)
                                    )
            FROM
                #timecard_details tc
            WHERE
                tc.meal1TimeIn IS NOT NULL
                AND NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );

            --already in miltry time
            UPDATE
                tc
            SET
                tc.mMeal1TimeIn = tc.meal1TimeIn
            FROM
                #timecard_details tc
            WHERE
                tc.meal1TimeIn IS NOT NULL
                AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );


            UPDATE
                tc
            SET
                tc.mMeal2TimeOut = IIF(
                                       (
                                           tc.meal2TimeOut < COALESCE(
                                                                         tc.meal1TimeIn, tc.meal1TimeOut, tc.NDBTimeIn,
                                                                         tc.NDBTimeOut, tc.timeIn
                                                                     )
                                           OR tc.meal2TimeOut < tc.meal1TimeOut
                                           OR tc.meal2TimeOut < tc.NDBTimeIn
                                           OR tc.meal2TimeOut < tc.NDBTimeOut
                                           OR tc.meal2TimeOut < tc.timeIn
                                       ),
                                       24,
                                       0)
                                   + (CONVERT(INT, tc.meal2TimeOut)
                                      + (CONVERT(DECIMAL(4, 2), tc.meal2TimeOut - CONVERT(INT, tc.meal2TimeOut)) / 0.6)
                                     )
            FROM
                #timecard_details tc
            WHERE
                tc.meal2TimeOut IS NOT NULL
                AND NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );

            --already in miltry time
            UPDATE
                tc
            SET
                tc.mMeal2TimeOut = tc.meal2TimeOut
            FROM
                #timecard_details tc
            WHERE
                tc.meal2TimeOut IS NOT NULL
                AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );


            UPDATE
                tc
            SET
                tc.mMeal2TimeIn = IIF(
                                      (
                                          tc.meal2TimeIn < COALESCE(
                                                                       tc.meal2TimeOut, tc.meal1TimeIn,
                                                                       tc.meal1TimeOut, tc.NDBTimeIn, tc.NDBTimeOut,
                                                                       tc.timeIn
                                                                   )
                                          OR tc.meal2TimeIn < tc.meal1TimeIn
                                          OR tc.meal2TimeIn < tc.meal1TimeOut
                                          OR tc.meal2TimeIn < tc.NDBTimeIn
                                          OR tc.meal2TimeIn < tc.NDBTimeOut
                                          OR tc.meal2TimeIn < tc.timeIn
                                      ),
                                      24,
                                      0)
                                  + (CONVERT(INT, tc.meal2TimeIn)
                                     + (CONVERT(DECIMAL(4, 2), tc.meal2TimeIn - CONVERT(INT, tc.meal2TimeIn)) / 0.6)
                                    )
            FROM
                #timecard_details tc
            WHERE
                tc.meal2TimeIn IS NOT NULL
                AND NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );

            --already in miltry time
            UPDATE
                tc
            SET
                tc.mMeal2TimeIn = tc.meal2TimeIn
            FROM
                #timecard_details tc
            WHERE
                tc.meal2TimeIn IS NOT NULL
                AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );

            UPDATE
                tc
            SET
                tc.mTimeOut = IIF(
                                  (
                                      tc.timeOut < COALESCE(
                                                               tc.meal2TimeIn, tc.meal2TimeOut, tc.meal1TimeIn,
                                                               tc.meal1TimeOut, tc.NDBTimeIn, tc.NDBTimeOut, tc.timeIn
                                                           )
                                      OR tc.timeOut < tc.meal2TimeOut
                                      OR tc.timeOut < tc.meal1TimeIn
                                      OR tc.timeOut < tc.meal1TimeOut
                                      OR tc.timeOut < tc.NDBTimeIn
                                      OR tc.timeOut < tc.NDBTimeOut
                                      OR tc.timeOut < tc.timeIn
                                  ),
                                  24,
                                  0)
                              + (CONVERT(INT, tc.timeOut)
                                 + (CONVERT(DECIMAL(4, 2), tc.timeOut - CONVERT(INT, tc.timeOut)) / 0.6)
                                )
            FROM
                #timecard_details tc
            WHERE
                tc.timeOut IS NOT NULL
                AND NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );

            --already in miltry time
            UPDATE
                tc
            SET
                tc.mTimeOut = tc.timeOut
            FROM
                #timecard_details tc
            WHERE
                tc.timeOut IS NOT NULL
                AND EXISTS
                (
                    SELECT
                        1
                    FROM
                        #timecard_details itc
                    WHERE
                        tc.timecardTrackingId = itc.timecardTrackingId
                        AND itc.isMilitaryTime = 1
                );

            -------MILITARY TIME LOGIC END---------  

            DROP TABLE IF EXISTS #startOfWeeks;

            CREATE TABLE #startOfWeeks
                (
                    id          INT IDENTITY(0, 1),
                    startOfWeek DATE
                );

            INSERT INTO #startOfWeeks
                (
                    startOfWeek
                )
                        SELECT DISTINCT
                               startOfWeek
                        FROM
                               #timecard_details
                        WHERE
                               startOfWeek IS NOT NULL;

            DROP TABLE IF EXISTS #griddates;

            CREATE TABLE #griddates
                (
                    startOfWeek DATE,
                    gridDate    DATE,
                    gridIndex   TINYINT
                );

            DECLARE @startWeekCount INT =
                        (
                            SELECT
                                COUNT(DISTINCT startOfWeek)
                            FROM
                                #timecard_details
                        );
            DECLARE @i TINYINT = 0;
            DECLARE @j INT = 0;
            WHILE (@j < @startWeekCount)
                BEGIN

                    WHILE (@i < 7)
                        BEGIN
                            INSERT INTO #griddates
                                (
                                    startOfWeek,
                                    gridDate,
                                    gridIndex
                                )
                                        SELECT
                                            st.startOfWeek,
                                            DATEADD(DAY, @i, st.startOfWeek),
                                            @i
                                        FROM
                                            #startOfWeeks st
                                        WHERE
                                            st.id = @j;
                            SET @i = @i + 1;
                        END;
                    SET @i = 0;
                    SET @j = @j + 1;
                END;
            UPDATE
                tc
            SET
                defaultMsgs = ''
            FROM
                #timecard_details tc;
            UPDATE
                tc
            SET
                tc.isErrored = 1,
                tc.defaultMsgs = defaultMsgs + 'input earned date is null or not in date format; '
            FROM
                #timecard_details tc
            WHERE
                tc.gridDate IS NULL;

            UPDATE
                tc
            SET
                tc.isErrored = 1,
                tc.defaultMsgs = defaultMsgs + 'start of week is null or not in date format; '
            FROM
                #timecard_details tc
            WHERE
                tc.startOfWeek IS NULL;

            UPDATE
                    tc
            SET
                    tc.gridIndex = gi.gridIndex
            FROM
                    #timecard_details tc
                JOIN
                    #griddates        gi
                        ON gi.startOfWeek = tc.startOfWeek
                           AND gi.gridDate = tc.gridDate;




            UPDATE
                    tc
            SET
                    tc.contractType = conttype.Contract_Type
            FROM
                    CapsPay.Cl_Project       proj
                JOIN
                    #timecard_details        tc
                        ON proj.Project_Id = tc.projectId
                JOIN
                    CapsPay.Hg_Contract_Type conttype
                        ON conttype.Contract_Type_Id = proj.Contract_Type_Id
            WHERE
                    tc.contractType IS NULL;

            UPDATE
                    tc
            SET
                    tc.clientType = cltype.Client_Type
            FROM
                    CapsPay.Cl_Client      cl
                JOIN
                    #timecard_details      tc
                        ON cl.Client_Id = tc.clientId
                JOIN
                    CapsPay.Cl_Client_Type cltype
                        ON cltype.Client_Type_Id = cl.Client_Type_Id;

            UPDATE
                    tc
            SET
                    tc.batchStatus = pb.Batch_Status,
                    tc.batchType = pb.Batch_Type
            FROM
                    #timecard_details tc
                JOIN
                    CapsPay.Pa_Batch  pb
                        ON tc.batchId = pb.Batch_Id;

            UPDATE
                    tc
            SET
                    tc.projectLocationID = ISNULL(tc.projectLocationID, projloc.Project_Location_Id)
            FROM
                    #timecard_details           tc
                JOIN
                    CapsPay.Cl_Project_Location projloc
                        ON tc.projectId = projloc.Project_Id
                           AND projloc.Is_Deleted = 0
                JOIN
                    CapsPay.Su_Location         loc
                        ON loc.Location_Id = projloc.Location_Id
                           AND loc.Is_Deleted = 0;


            UPDATE
                    tc
            SET
                    tc.locationId = ISNULL(projloc.Location_Id, loc.Location_Id),
                    tc.geocode = ISNULL(projloc.Geocode, loc.Geocode),
                    tc.locationCode = loc.Loc_Code,
                    tc.zipCode = ISNULL(projloc.Zip, loc.Zip)
            FROM
                    #timecard_details           tc
                JOIN
                    CapsPay.Cl_Project_Location projloc
                        ON tc.projectId = projloc.Project_Id
                           AND tc.projectLocationID = projloc.Project_Location_Id
                           AND projloc.Is_Deleted = 0
                JOIN
                    CapsPay.Su_Location         loc
                        ON loc.Location_Id = projloc.Location_Id
                           AND loc.Is_Deleted = 0;

            UPDATE
                    tc
            SET
                    tc.timecardDetailsLocationId = ISNULL(projloc.Location_Id, loc.Location_Id)
            FROM
                    #timecard_details           tc
                JOIN
                    CapsPay.Cl_Project_Location projloc
                        ON tc.projectId = projloc.Project_Id
                           AND tc.timecardDetailsprojectLocationId = projloc.Project_Location_Id
                           AND projloc.Is_Deleted = 0
                JOIN
                    CapsPay.Su_Location         loc
                        ON loc.Location_Id = projloc.Location_Id
                           AND loc.Is_Deleted = 0;

            UPDATE
                    tc
            SET
                    tc.batchStatus = pb.Batch_Status,
                    tc.batchType = pb.Batch_Type
            FROM
                    #timecard_details tc
                JOIN
                    CapsPay.Pa_Batch  pb
                        ON tc.batchId = pb.Batch_Id;

            WITH minProjectLocation
            AS (   SELECT
                           tc.timecardTrackingId,
                           MIN(projloc.Project_Location_Id) AS project_location_id
                   FROM
                           #timecard_details           tc
                       JOIN
                           CapsPay.Cl_Project_Location projloc
                               ON tc.projectId = projloc.Project_Id
                                  AND projloc.Is_Deleted = 0
                   GROUP BY
                           tc.timecardTrackingId),
                 defaultLocationDetails
            AS (   SELECT
                           mprojloc.timecardTrackingId,
                           mprojloc.project_location_id,
                           projloc.Location_Id,
                           loc.Loc_State,
                           loc.Loc_Code,
                           projloc.Geocode
                   FROM
                           minProjectLocation          mprojloc
                       JOIN
                           CapsPay.Cl_Project_Location projloc
                               ON mprojloc.project_location_id = projloc.Project_Location_Id
                                  AND projloc.Is_Deleted = 0
                       JOIN
                           CapsPay.Su_Location         loc
                               ON projloc.Location_Id = loc.Location_Id
                                  AND loc.Is_Deleted = 0)
            UPDATE
                    tc
            SET
                    isErrored = 1,
                    tc.projectLocationID = defloc.project_location_id,
                    tc.locationId = defloc.Location_Id,
                    tc.geocode = defloc.Geocode,
                    tc.locationCode = defloc.Loc_Code,
                    tc.defaultMsgs = defaultMsgs + 'Location details defaulted for the date '
                                     + CONVERT(VARCHAR(50), tc.gridDate) + '; '
            FROM
                    #timecard_details      tc
                JOIN
                    defaultLocationDetails defloc
                        ON ISNULL(tc.timecardTrackingId, tc.projectLocationID) = ISNULL(
                                                                                           defloc.timecardTrackingId,
                                                                                           defloc.project_location_id
                                                                                       )
            WHERE
                    tc.projectLocationID IS NULL
                    AND tc.gridDate IS NOT NULL;

            UPDATE
                    tc
            SET
                    tc.firstName = cl_emp.First_Name,
                    tc.lastName = cl_emp.Last_Name,
                    tc.employeeId = cl_emp.Employee_Id
            FROM
                    #timecard_details   tc
                JOIN
                    CapsPay.Em_Employee cl_emp
                        ON tc.ssn = cl_emp.Ssn
                           AND ISNULL(tc.ssn, '') != ''
                           AND tc.taxId IS NOT NULL
                           AND ISNULL(tc.taxId, '') != 'N/A'
                           AND
                               (
                                   (
                                       cl_emp.Is_Corp_Ind = 1
                                       AND cl_emp.Eor_Employee_Id IS NULL
                                   )
                                   OR
                                       (
                                           cl_emp.Eor_Employee_Id IS NOT NULL
                                           AND EXISTS
                                                   (
                                                       SELECT
                                                           1
                                                       FROM
                                                           CapsPay.Eo_Eor_Employee emp
                                                       WHERE
                                                           emp.Employee_Type_Id = 2
                                                           AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                                           AND tc.eorId = emp.Eor_Id
                                                   )
                                       )
                               )
                           AND cl_emp.Is_Deleted = 0
            WHERE
                    tc.clientId = cl_emp.Client_Id
                    AND tc.employeeId IS NULL;


            UPDATE
                    tc
            SET
                    tc.firstName = cl_emp.First_Name,
                    tc.lastName = cl_emp.Last_Name,
                    tc.employeeId = cl_emp.Employee_Id
            FROM
                    #timecard_details   tc
                JOIN
                    CapsPay.Em_Employee cl_emp
                        ON tc.ssn = cl_emp.Ssn
                           AND ISNULL(tc.ssn, '') != ''
                           AND
                               (
                                   tc.taxId IS NULL
                                   OR ISNULL(tc.taxId, '') = 'N/A'
                               )
                           AND
                               (
                                   (
                                       cl_emp.Is_Corp_Ind = 0
                                       AND cl_emp.Eor_Employee_Id IS NULL
                                   )
                                   OR
                                       (
                                           cl_emp.Eor_Employee_Id IS NOT NULL
                                           AND EXISTS
                                                   (
                                                       SELECT
                                                           1
                                                       FROM
                                                           CapsPay.Eo_Eor_Employee emp
                                                       WHERE
                                                           emp.Employee_Type_Id != 2
                                                           AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                                           AND tc.eorId = emp.Eor_Id
                                                   )
                                       )
                               )
                           AND cl_emp.Is_Deleted = 0
            WHERE
                    tc.clientId = cl_emp.Client_Id
                    AND tc.employeeId IS NULL;

            DROP TABLE IF EXISTS #defaultUnions;
            SELECT  DISTINCT
                    ISNULL(tc.unionId, un.Union_Id)            AS unionId,
                    cont.Contract_Id,
                    ISNULL(tc.unionLocalId, un.Union_Local_Id) AS unionLocalId,
                    un.Description                             AS description,
                    un.Is_Non_Union                            AS isNonUnion,
                    un.Is_Allow_Ot_Premium                     AS isAllowOtPremium,
                    cont.Is_Hide_Drive_Time                    AS isHideDriveTime,
                    cont.Is_Hide_Unpaid_Travel                 AS isHideUnpaidTravel,
                    projloc.Project_Location_Id                AS projectLocationID,
                    un.Union_Local_Id,
                    projemp.Project_Employee_Id,
                    occ.Occupation_Id,
                    schedocc.Schedule_Occupation_Id,
                    sched.Schedule_Id,
                    tc.timecardTrackingId,
                    un.Union_Id                                AS Union_Id,
                    contworkloc.Contract_Work_Location_Id,
                    sched.Union_Contract_Id
            INTO
                    #defaultUnions
            FROM
                    CapsPay.Em_Project_Employee       projemp
                JOIN
                    CapsPay.Cl_Project                proj
                        ON proj.Project_Id = projemp.Project_Id
                           AND proj.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Employee               clemp
                        ON clemp.Employee_Id = projemp.Employee_Id
                           AND clemp.Is_Deleted = 0
                           AND clemp.Client_Id = proj.Client_Id
                JOIN
                    CapsPay.Hg_Union_Contract         uncont
                        ON uncont.Union_Contract_Id = projemp.Union_Contract_Id
                           AND uncont.Is_Deleted = 0
                JOIN
                    CapsPay.Hg_Contract               cont
                        ON cont.Contract_Id = uncont.Contract_Id
                           AND cont.Is_Deleted = 0
                           AND cont.Contract_Type_Id = proj.Contract_Type_Id
                JOIN
                    CapsPay.Ax_Union_Local            un
                        ON un.Union_Local_Id = uncont.Union_Local_Id
                           AND un.Is_Deleted = 0
                JOIN
                    CapsPay.Cl_Client                 cl
                        ON cl.Client_Id = proj.Client_Id
                           AND cl.Is_Deleted = 0
                LEFT JOIN
                    CapsPay.Cl_Project_Contract       projcont
                        ON projcont.Project_Id = proj.Project_Id
                           AND projcont.Contract_Id = cont.Contract_Id
                           AND projcont.Is_Deleted = 0
                JOIN
                    CapsPay.Cl_Client_Contract        clcont
                        ON clcont.Contract_Id = cont.Contract_Id
                           AND clcont.Client_Id = cl.Client_Id
                           AND clcont.Is_Deleted = 0
                           AND ISNULL(projcont.Contract_Id, clcont.Contract_Id) = cont.Contract_Id
                JOIN
                    CapsPay.Hg_Contract_Work_Location contworkloc
                        ON contworkloc.Contract_Id = cont.Contract_Id
                           AND contworkloc.Is_Deleted = 0
                JOIN
                    CapsPay.Cl_Project_Location       projloc
                        ON projloc.Project_Id = proj.Project_Id
                           AND projloc.Is_Deleted = 0
                           AND projloc.Location_Id = contworkloc.Location_Id
                JOIN
                    CapsPay.Hg_Schedule               sched
                        ON sched.Union_Contract_Id = uncont.Union_Contract_Id
                           AND sched.Is_Deleted = 0
                JOIN
                    CapsPay.Hg_Schedule_Occupation    schedocc
                        ON schedocc.Schedule_Id = sched.Schedule_Id
                           AND schedocc.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Occupation             occ
                        ON occ.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
                           AND occ.Project_Employee_Id = projemp.Project_Employee_Id
                           AND occ.Is_Deleted = 0
                JOIN
                    #timecard_details                 tc
                        ON projemp.Project_Id = tc.projectId
                           AND
                               (
                                   tc.occupationCode = schedocc.Occ_Code
                                   OR tc.jobTitle = schedocc.Description
                               )
                           AND
                               (
                                   un.Union_Local_Id = tc.unionLocalId
                                   OR un.Union_Id = tc.unionId
                               )
                           AND clemp.Eor_Employee_Id = tc.eorEmployeeId
            WHERE
                    projemp.Is_Deleted = 0;

            --IF NOT EXISTS(SELECT 1 FROM #defaultUnions)
            --BEGIN
            DROP TABLE IF EXISTS #defaultUnions2;
            SELECT  DISTINCT
                    ISNULL(tc.unionId, t2.Union_Id)            AS unionId,
                    t2.Description                             AS description,
                    ISNULL(tc.unionLocalId, t2.Union_Local_Id) AS unionLocalId,
                    t2.Is_Non_Union                            AS isNonUnion,
                    t2.Is_Allow_Ot_Premium                     AS isAllowOtPremium,
                    co.Is_Hide_Drive_Time                      AS isHideDriveTime,
                    co.Is_Hide_Unpaid_Travel                   AS isHideUnpaidTravel,
                    tc.projectLocationID,
                    s.Schedule_Id,
                    s.Union_Contract_Id,
                    tc.timecardTrackingId,
                    schedocc.Schedule_Occupation_Id,
                    t2.Union_Id                                AS Union_Id,
                    t1.Contract_Id,
                    contworkloc.Contract_Work_Location_Id
            INTO
                    #defaultUnions2
            FROM
                    #timecard_details                 tc
                INNER JOIN
                    CapsPay.Cl_Project_Location       projloc
                        ON (
                               projloc.Zip = tc.zipCode
                               OR LEFT(projloc.Zip, 5) = tc.zipCode
                           )
                           AND tc.projectId = projloc.Project_Id
                           AND projloc.Is_Deleted = 0
                           AND projloc.Project_Location_Id = tc.projectLocationID
                INNER JOIN
                    CapsPay.Hg_Contract_Work_Location contworkloc WITH (NOLOCK)
                        ON projloc.Location_Id = contworkloc.Location_Id
                           AND contworkloc.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Hg_Union_Contract         t1 WITH (NOLOCK)
                        ON contworkloc.Contract_Id = t1.Contract_Id
                           AND t1.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Ax_Union_Local            t2 WITH (NOLOCK)
                        ON t1.Union_Local_Id = t2.Union_Local_Id
                           AND t2.Is_Deleted = 0
                           AND
                               (
                                   t2.Union_Local_Id = tc.unionLocalId
                                   OR t2.Union_Id = tc.unionId
                               )
                --INNER JOIN CapsPay.Hg_Contract_Work_Location t4  WITH (NOLOCK) ON t4.Contract_Id = t1.Contract_Id AND t4.Is_Deleted = 0  
                INNER JOIN
                    CapsPay.Hg_Contract               co WITH (NOLOCK)
                        ON co.Contract_Id = t1.Contract_Id
                           AND co.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Hg_Schedule               s WITH (NOLOCK)
                        ON s.Union_Contract_Id = t1.Union_Contract_Id
                           AND s.Is_Deleted = 0
                JOIN
                    CapsPay.Hg_Schedule_Occupation    schedocc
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
                LEFT JOIN
                    CapsPay.Hg_Contract_Hire_Location conthireloc
                        ON conthireloc.Contract_Id = co.Contract_Id
                           AND cc.Is_Deleted = 0
            WHERE
                    t1.Is_Deleted = 0
                    AND cont_type.Contract_Type = tc.contractType
                    AND
                        (
                            cc.Contract_Id IS NOT NULL
                            OR prc.Contract_Id IS NOT NULL
                        )
                    AND (s.Timecard_Type_Id != 5)
                    AND
                        (
                            tc.hireLocationId IS NULL
                            OR conthireloc.Hire_Location_Id = tc.hireLocationId
                        );
            --END


            UPDATE
                    tc
            SET
                    tc.projectEmployeeId = projemp.Project_Employee_Id,
                    tc.eorEmployeeId = ISNULL(tc.eorEmployeeId, cl_emp.Eor_Employee_Id)
            FROM
                    #timecard_details           tc
                JOIN
                    CapsPay.Em_Employee         cl_emp
                        ON tc.clientId = cl_emp.Client_Id
                           AND cl_emp.Is_Deleted = 0
                           AND tc.ssn = cl_emp.Ssn
                           AND tc.employeeId = cl_emp.Employee_Id
                           AND cl_emp.Is_Deleted = 0
                           AND ISNULL(tc.ssn, '') != ''
                JOIN
                    CapsPay.Em_Project_Employee projemp
                        ON cl_emp.Employee_Id = projemp.Employee_Id
                           AND projemp.Project_Id = tc.projectId
                           AND projemp.Is_Deleted = 0
                JOIN
                    #defaultUnions              un
                        ON un.Project_Employee_Id = projemp.Project_Employee_Id;
            --AND	projemp.Is_Draft = 1;

            UPDATE
                    tc
            SET
                    tc.projectEmployeeId = projemp.Project_Employee_Id,
                    tc.eorEmployeeId = ISNULL(tc.eorEmployeeId, cl_emp.Eor_Employee_Id)
            FROM
                    #timecard_details           tc
                JOIN
                    CapsPay.Em_Employee         cl_emp
                        ON tc.clientId = cl_emp.Client_Id
                           AND cl_emp.Is_Deleted = 0
                           AND tc.employeeId = cl_emp.Employee_Id
                           AND cl_emp.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Project_Employee projemp
                        ON cl_emp.Employee_Id = projemp.Employee_Id
                           AND projemp.Project_Id = tc.projectId
                           AND projemp.Is_Deleted = 0
            --AND	projemp.Is_Draft = 1
            WHERE
                    tc.projectEmployeeId IS NULL;

            UPDATE
                    tc
            SET
                    tc.firstName = empm.First_Name,
                    tc.lastName = empm.Last_Name
            FROM
                    #timecard_details              tc
                JOIN
                    CapsPay.Eo_Eor_Employee_Master empm
                        ON tc.ssn = empm.SSN
                           AND empm.Is_Deleted = 0
                           AND ISNULL(tc.ssn, '') != '';

            UPDATE
                    tc
            SET
                    tc.isErrored = 1,
                    tc.defaultMsgs = CONCAT(defaultMsgs, 'Employee SSN is masked;'),
                    tc.eorEmployeeId = ISNULL(tc.eorEmployeeId, cl_emp.Eor_Employee_Id),
                    tc.employeeId = cl_emp.Employee_Id,
                    tc.firstName = cl_emp.First_Name,
                    tc.lastName = cl_emp.Last_Name,
                    tc.projectEmployeeId = projemp.Project_Employee_Id,
                    tc.ssn = cl_emp.Ssn
            FROM
                    #timecard_details           tc
                JOIN
                    CapsPay.Em_Employee         cl_emp
                        ON tc.clientId = cl_emp.Client_Id
                           AND cl_emp.Is_Deleted = 0
                           AND RIGHT(tc.ssn, 4) = RIGHT(cl_emp.Ssn, 4)
                           AND tc.clientId = cl_emp.Client_Id
                           AND ISNULL(tc.ssn, '') != ''
                           AND
                               (
                                   (tc.employeeName = CONCAT(cl_emp.First_Name, ' ', cl_emp.Last_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ' ', cl_emp.First_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.First_Name, ',', cl_emp.Last_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ',', cl_emp.First_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.First_Name, ', ', cl_emp.Last_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ', ', cl_emp.First_Name))
                                   OR (tc.employeeName = REPLACE(
                                                                    REPLACE(
                                                                               CONCAT(
                                                                                         TRIM(cl_emp.First_Name),
                                                                                         TRIM(cl_emp.Last_Name)
                                                                                     ), ' ', ''
                                                                           ), ',', ''
                                                                )
                                      )
                                   OR (tc.employeeName = REPLACE(
                                                                    REPLACE(
                                                                               CONCAT(
                                                                                         TRIM(cl_emp.Last_Name),
                                                                                         TRIM(cl_emp.First_Name)
                                                                                     ), ' ', ''
                                                                           ), ',', ''
                                                                )
                                      )
                               )
                           AND tc.taxId IS NOT NULL
                           AND ISNULL(tc.taxId, '') != 'N/A'
                           AND
                               (
                                   (
                                       cl_emp.Is_Corp_Ind = 1
                                       AND cl_emp.Eor_Employee_Id IS NULL
                                   )
                                   OR
                                       (
                                           cl_emp.Eor_Employee_Id IS NOT NULL
                                           AND EXISTS
                                                   (
                                                       SELECT
                                                           1
                                                       FROM
                                                           CapsPay.Eo_Eor_Employee emp
                                                       WHERE
                                                           emp.Employee_Type_Id = 2
                                                           AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                                           AND tc.eorId = emp.Eor_Id
                                                   )
                                       )
                               )
                           AND cl_emp.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Project_Employee projemp
                        ON cl_emp.Employee_Id = projemp.Employee_Id
                           AND projemp.Project_Id = tc.projectId
                           AND projemp.Is_Deleted = 0
            WHERE
                    (
                        tc.projectEmployeeId IS NULL
                        OR tc.employeeId IS NULL
                    );


            UPDATE
                    tc
            SET
                    tc.isErrored = 1,
                    tc.defaultMsgs = CONCAT(defaultMsgs, 'Employee SSN is masked;'),
                    tc.eorEmployeeId = ISNULL(tc.eorEmployeeId, cl_emp.Eor_Employee_Id),
                    tc.employeeId = cl_emp.Employee_Id,
                    tc.firstName = cl_emp.First_Name,
                    tc.lastName = cl_emp.Last_Name,
                    tc.projectEmployeeId = projemp.Project_Employee_Id,
                    tc.ssn = cl_emp.Ssn
            FROM
                    #timecard_details           tc
                JOIN
                    CapsPay.Em_Employee         cl_emp
                        ON tc.clientId = cl_emp.Client_Id
                           AND cl_emp.Is_Deleted = 0
                           AND RIGHT(tc.ssn, 4) = RIGHT(cl_emp.Ssn, 4)
                           AND tc.clientId = cl_emp.Client_Id
                           AND ISNULL(tc.ssn, '') != ''
                           AND
                               (
                                   (tc.employeeName = CONCAT(cl_emp.First_Name, ' ', cl_emp.Last_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ' ', cl_emp.First_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.First_Name, ',', cl_emp.Last_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ',', cl_emp.First_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.First_Name, ', ', cl_emp.Last_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ', ', cl_emp.First_Name))
                                   OR (tc.employeeName = REPLACE(
                                                                    REPLACE(
                                                                               CONCAT(
                                                                                         TRIM(cl_emp.First_Name),
                                                                                         TRIM(cl_emp.Last_Name)
                                                                                     ), ' ', ''
                                                                           ), ',', ''
                                                                )
                                      )
                                   OR (tc.employeeName = REPLACE(
                                                                    REPLACE(
                                                                               CONCAT(
                                                                                         TRIM(cl_emp.Last_Name),
                                                                                         TRIM(cl_emp.First_Name)
                                                                                     ), ' ', ''
                                                                           ), ',', ''
                                                                )
                                      )
                               )
                           AND
                               (
                                   tc.taxId IS NULL
                                   OR ISNULL(tc.taxId, '') = 'N/A'
                               )
                           AND
                               (
                                   (
                                       cl_emp.Is_Corp_Ind = 0
                                       AND cl_emp.Eor_Employee_Id IS NULL
                                   )
                                   OR
                                       (
                                           cl_emp.Eor_Employee_Id IS NOT NULL
                                           AND EXISTS
                                                   (
                                                       SELECT
                                                           1
                                                       FROM
                                                           CapsPay.Eo_Eor_Employee emp
                                                       WHERE
                                                           emp.Employee_Type_Id != 2
                                                           AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                                           AND tc.eorId = emp.Eor_Id
                                                   )
                                       )
                               )
                           AND cl_emp.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Project_Employee projemp
                        ON cl_emp.Employee_Id = projemp.Employee_Id
                           AND projemp.Project_Id = tc.projectId
                           AND projemp.Is_Deleted = 0
            WHERE
                    (
                        tc.projectEmployeeId IS NULL
                        OR tc.employeeId IS NULL
                    );

            UPDATE
                    tc
            SET
                    tc.isErrored = 1,
                    tc.defaultMsgs = CONCAT(defaultMsgs, 'Client Employee SSN is masked;'),
                    tc.eorEmployeeId = ISNULL(tc.eorEmployeeId, cl_emp.Eor_Employee_Id),
                    tc.employeeId = cl_emp.Employee_Id,
                    tc.firstName = cl_emp.First_Name,
                    tc.lastName = cl_emp.Last_Name,
                    tc.ssn = cl_emp.Ssn
            FROM
                    #timecard_details   tc
                JOIN
                    CapsPay.Em_Employee cl_emp
                        ON tc.clientId = cl_emp.Client_Id
                           AND cl_emp.Is_Deleted = 0
                           AND RIGHT(tc.ssn, 4) = RIGHT(cl_emp.Ssn, 4)
                           AND tc.clientId = cl_emp.Client_Id
                           AND ISNULL(tc.ssn, '') != ''
                           AND
                               (
                                   (tc.employeeName = CONCAT(cl_emp.First_Name, ' ', cl_emp.Last_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ' ', cl_emp.First_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.First_Name, ',', cl_emp.Last_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ',', cl_emp.First_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.First_Name, ', ', cl_emp.Last_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ', ', cl_emp.First_Name))
                                   OR (tc.employeeName = REPLACE(
                                                                    REPLACE(
                                                                               CONCAT(
                                                                                         TRIM(cl_emp.First_Name),
                                                                                         TRIM(cl_emp.Last_Name)
                                                                                     ), ' ', ''
                                                                           ), ',', ''
                                                                )
                                      )
                                   OR (tc.employeeName = REPLACE(
                                                                    REPLACE(
                                                                               CONCAT(
                                                                                         TRIM(cl_emp.Last_Name),
                                                                                         TRIM(cl_emp.First_Name)
                                                                                     ), ' ', ''
                                                                           ), ',', ''
                                                                )
                                      )
                               )
                           AND tc.taxId IS NOT NULL
                           AND ISNULL(tc.taxId, '') != 'N/A'
                           AND
                               (
                                   (
                                       cl_emp.Is_Corp_Ind = 1
                                       AND cl_emp.Eor_Employee_Id IS NULL
                                   )
                                   OR
                                       (
                                           cl_emp.Eor_Employee_Id IS NOT NULL
                                           AND EXISTS
                                                   (
                                                       SELECT
                                                           1
                                                       FROM
                                                           CapsPay.Eo_Eor_Employee emp
                                                       WHERE
                                                           emp.Employee_Type_Id = 2
                                                           AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                                           AND tc.eorId = emp.Eor_Id
                                                   )
                                       )
                               )
                           AND cl_emp.Is_Deleted = 0
            WHERE
                    tc.employeeId IS NULL;

            UPDATE
                    tc
            SET
                    tc.isErrored = 1,
                    tc.defaultMsgs = CONCAT(defaultMsgs, 'Client Employee SSN is masked;'),
                    tc.eorEmployeeId = ISNULL(tc.eorEmployeeId, cl_emp.Eor_Employee_Id),
                    tc.employeeId = cl_emp.Employee_Id,
                    tc.firstName = cl_emp.First_Name,
                    tc.lastName = cl_emp.Last_Name,
                    tc.ssn = cl_emp.Ssn
            FROM
                    #timecard_details   tc
                JOIN
                    CapsPay.Em_Employee cl_emp
                        ON tc.clientId = cl_emp.Client_Id
                           AND cl_emp.Is_Deleted = 0
                           AND RIGHT(tc.ssn, 4) = RIGHT(cl_emp.Ssn, 4)
                           AND tc.clientId = cl_emp.Client_Id
                           AND ISNULL(tc.ssn, '') != ''
                           AND
                               (
                                   (tc.employeeName = CONCAT(cl_emp.First_Name, ' ', cl_emp.Last_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ' ', cl_emp.First_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.First_Name, ',', cl_emp.Last_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ',', cl_emp.First_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.First_Name, ', ', cl_emp.Last_Name))
                                   OR (tc.employeeName = CONCAT(cl_emp.Last_Name, ', ', cl_emp.First_Name))
                                   OR (tc.employeeName = REPLACE(
                                                                    REPLACE(
                                                                               CONCAT(
                                                                                         TRIM(cl_emp.First_Name),
                                                                                         TRIM(cl_emp.Last_Name)
                                                                                     ), ' ', ''
                                                                           ), ',', ''
                                                                )
                                      )
                                   OR (tc.employeeName = REPLACE(
                                                                    REPLACE(
                                                                               CONCAT(
                                                                                         TRIM(cl_emp.Last_Name),
                                                                                         TRIM(cl_emp.First_Name)
                                                                                     ), ' ', ''
                                                                           ), ',', ''
                                                                )
                                      )
                               )
                           AND
                               (
                                   tc.taxId IS NULL
                                   OR ISNULL(tc.taxId, '') = 'N/A'
                               )
                           AND
                               (
                                   (
                                       cl_emp.Is_Corp_Ind = 0
                                       AND cl_emp.Eor_Employee_Id IS NULL
                                   )
                                   OR
                                       (
                                           cl_emp.Eor_Employee_Id IS NOT NULL
                                           AND EXISTS
                                                   (
                                                       SELECT
                                                           1
                                                       FROM
                                                           CapsPay.Eo_Eor_Employee emp
                                                       WHERE
                                                           emp.Employee_Type_Id != 2
                                                           AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                                           AND tc.eorId = emp.Eor_Id
                                                   )
                                       )
                               )
                           AND cl_emp.Is_Deleted = 0
            WHERE
                    tc.employeeId IS NULL;

            --    DROP TABLE IF EXISTS #defaultUnions;
            --    SELECT DISTINCT
            --           ISNULL(tc.unionId, t2.Union_Id) AS unionId,
            --           t2.Description AS description,
            --           ISNULL(tc.unionLocalId, t2.Union_Local_Id) AS unionLocalId,
            --           t2.Is_Non_Union AS isNonUnion,
            --           t2.Is_Allow_Ot_Premium AS isAllowOtPremium,
            --           co.Is_Hide_Drive_Time AS isHideDriveTime,
            --           co.Is_Hide_Unpaid_Travel AS isHideUnpaidTravel,
            --           tc.projectLocationID,
            --           s.Schedule_Id,
            --           s.Union_Contract_Id,
            --           tc.timecardTrackingId,
            --  schedocc.Schedule_Occupation_Id,
            --  t2.Union_Id AS Union_Id,
            --  t1.Contract_Id,
            --  contworkloc.Contract_Work_Location_Id
            --        INTO #defaultUnions
            --    FROM #timecard_details tc
            --        INNER JOIN CapsPay.Cl_Project_Location projloc
            --ON (
            --                   projloc.Zip = tc.zipCode
            --                   OR LEFT(projloc.Zip, 5) = tc.zipCode
            --               )
            --               AND tc.projectId = projloc.Project_Id
            --               AND projloc.Is_Deleted = 0
            --   AND projloc.Project_Location_Id = tc.projectLocationID
            --        INNER JOIN CapsPay.Hg_Contract_Work_Location contworkloc WITH (NOLOCK)
            --            ON projloc.Location_Id = contworkloc.Location_Id
            --               AND contworkloc.Is_Deleted = 0
            --        INNER JOIN CapsPay.Hg_Union_Contract t1 WITH (NOLOCK)
            --            ON contworkloc.Contract_Id = t1.Contract_Id
            --               AND t1.Is_Deleted = 0
            --        INNER JOIN CapsPay.Ax_Union_Local t2 WITH (NOLOCK)
            --            ON t1.Union_Local_Id = t2.Union_Local_Id
            --               AND t2.Is_Deleted = 0 AND (t2.Union_Local_Id=tc.unionlocalid OR t2.Union_Id=tc.unionid)
            --        --INNER JOIN CapsPay.Hg_Contract_Work_Location t4  WITH (NOLOCK) ON t4.Contract_Id = t1.Contract_Id AND t4.Is_Deleted = 0  
            --        INNER JOIN CapsPay.Hg_Contract co WITH (NOLOCK)
            --            ON co.Contract_Id = t1.Contract_Id
            --               AND co.Is_Deleted = 0
            --        INNER JOIN CapsPay.Hg_Schedule s WITH (NOLOCK)
            --            ON s.Union_Contract_Id = t1.Union_Contract_Id  
            --               AND s.Is_Deleted = 0
            --   JOIN CapsPay.Hg_Schedule_Occupation schedocc ON schedocc.Schedule_Id = s.Schedule_Id AND schedocc.Is_Deleted = 0  
            --   AND schedocc.Is_Active= 1 
            --   AND ( tc.occupationCode = schedocc.Occ_Code OR tc.jobTitle = schedocc.Description)
            --        LEFT OUTER JOIN CapsPay.Cl_Client_Contract cc WITH (NOLOCK)
            --            ON cc.Contract_Id = t1.Contract_Id
            --               AND cc.Is_Deleted = 0
            --               AND cc.Client_Id = tc.clientId
            --        LEFT OUTER JOIN CapsPay.Cl_Project_Contract prc WITH (NOLOCK)
            --            ON prc.Contract_Id = t1.Contract_Id
            --               AND prc.Is_Deleted = 0
            --               AND prc.Project_Id = tc.projectId
            --        INNER JOIN CapsPay.Hg_Contract_Type cont_type WITH (NOLOCK)
            --            ON cont_type.Contract_Type_Id = co.Contract_Type_Id
            --    WHERE t1.Is_Deleted = 0
            --          AND cont_type.Contract_Type = tc.contractType
            --          AND
            --          (
            --              cc.Contract_Id IS NOT NULL
            --              OR prc.Contract_Id IS NOT NULL
            --          )
            --          AND (s.Timecard_Type_Id != 5);

            UPDATE
                tc --222
            SET
                dayOccupationCode = occupationCode,
                dayJobTitle = jobTitle
            FROM
                #timecard_details tc
            WHERE
                ISNULL(dayOccupationCode, '') = ''
                AND ISNULL(dayJobTitle, '') = '';

            ----Updation for daylevel occupdation----
            IF EXISTS
                (
                    SELECT
                        dayOccupationCode
                    FROM
                        #timecard_details
                    WHERE
                        ISNULL(dayOccupationCode, '') != ''
                    UNION ALL
                    SELECT
                        dayJobTitle
                    FROM
                        #timecard_details
                    WHERE
                        ISNULL(dayJobTitle, '') != ''
                )
                BEGIN
                    --DROP TABLE IF EXISTS #defaultUnionsfordaylevel;
                    --      SELECT DISTINCT
                    --             ISNULL(tc.unionId, t2.Union_Id) AS unionId,
                    --             t2.Description AS description,
                    --             ISNULL(tc.unionLocalId, t2.Union_Local_Id) AS unionLocalId,
                    --             t2.Is_Non_Union AS isNonUnion,
                    --             t2.Is_Allow_Ot_Premium AS isAllowOtPremium,
                    --             co.Is_Hide_Drive_Time AS isHideDriveTime,
                    --             co.Is_Hide_Unpaid_Travel AS isHideUnpaidTravel,
                    --             tc.timecardDetailsprojectLocationId,
                    --             s.Schedule_Id,
                    --             s.Union_Contract_Id,
                    --             tc.timecardTrackingId,
                    --	   schedocc.Schedule_Occupation_Id,
                    --	   t2.Union_Id AS Union_Id,
                    --	   t1.Contract_Id
                    --          INTO #defaultUnionsfordaylevel
                    --      FROM #timecard_details tc
                    --          INNER JOIN CapsPay.Cl_Project_Location projloc
                    --                 ON tc.projectId = projloc.Project_Id
                    --                 AND projloc.Is_Deleted = 0
                    --		   AND projloc.Project_Location_Id = tc.timecardDetailsprojectLocationId
                    --          INNER JOIN CapsPay.Hg_Contract_Work_Location contworkloc WITH (NOLOCK)
                    --              ON projloc.Location_Id = contworkloc.Location_Id
                    --                 AND contworkloc.Is_Deleted = 0
                    --          INNER JOIN CapsPay.Hg_Union_Contract t1 WITH (NOLOCK)
                    --              ON contworkloc.Contract_Id = t1.Contract_Id
                    --                 AND t1.Is_Deleted = 0
                    --          INNER JOIN CapsPay.Ax_Union_Local t2 WITH (NOLOCK)
                    --              ON t1.Union_Local_Id = t2.Union_Local_Id
                    --                 AND t2.Is_Deleted = 0
                    --          --INNER JOIN CapsPay.Hg_Contract_Work_Location t4  WITH (NOLOCK) ON t4.Contract_Id = t1.Contract_Id AND t4.Is_Deleted = 0  
                    --          INNER JOIN CapsPay.Hg_Contract co WITH (NOLOCK)
                    --              ON co.Contract_Id = t1.Contract_Id
                    --                 AND co.Is_Deleted = 0
                    --          INNER JOIN CapsPay.Hg_Schedule s WITH (NOLOCK)
                    --              ON s.Union_Contract_Id = t1.Union_Contract_Id  
                    --                 AND s.Is_Deleted = 0
                    --		   JOIN CapsPay.Hg_Schedule_Occupation schedocc ON schedocc.Schedule_Id = s.Schedule_Id AND schedocc.Is_Deleted = 0  
                    --		   AND schedocc.Is_Active= 1 
                    --		   AND ( tc.dayOccupationCode = schedocc.Occ_Code OR tc.dayJobTitle = schedocc.Description)
                    --          LEFT OUTER JOIN CapsPay.Cl_Client_Contract cc WITH (NOLOCK)
                    --              ON cc.Contract_Id = t1.Contract_Id
                    --                 AND cc.Is_Deleted = 0
                    --                 AND cc.Client_Id = tc.clientId
                    --          LEFT OUTER JOIN CapsPay.Cl_Project_Contract prc WITH (NOLOCK)
                    --              ON prc.Contract_Id = t1.Contract_Id
                    --                 AND prc.Is_Deleted = 0
                    --                 AND prc.Project_Id = tc.projectId
                    --          INNER JOIN CapsPay.Hg_Contract_Type cont_type WITH (NOLOCK)
                    --              ON cont_type.Contract_Type_Id = co.Contract_Type_Id
                    --      WHERE t1.Is_Deleted = 0
                    --            AND cont_type.Contract_Type = tc.contractType
                    --            AND
                    --            (
                    --                cc.Contract_Id IS NOT NULL
                    --                OR prc.Contract_Id IS NOT NULL
                    --            )
                    --            AND (s.Timecard_Type_Id != 5);

                    DROP TABLE IF EXISTS #defaultUnionsfordaylevel;
                    SELECT  DISTINCT
                            ISNULL(tc.unionId, un.Union_Id)            AS unionId,
                            cont.Contract_Id,
                            ISNULL(tc.unionLocalId, un.Union_Local_Id) AS unionLocalId,
                            un.Description                             AS description,
                            un.Is_Non_Union                            AS isNonUnion,
                            un.Is_Allow_Ot_Premium                     AS isAllowOtPremium,
                            cont.Is_Hide_Drive_Time                    AS isHideDriveTime,
                            cont.Is_Hide_Unpaid_Travel                 AS isHideUnpaidTravel,
                            projloc.Project_Location_Id                AS projectLocationID,
                            tc.timecardDetailsprojectLocationId,
                            un.Union_Local_Id,
                            projemp.Project_Employee_Id,
                            occ.Occupation_Id,
                            schedocc.Schedule_Occupation_Id,
                            sched.Schedule_Id,
                            tc.timecardTrackingId,
                            un.Union_Id                                AS Union_Id,
                            contworkloc.Contract_Work_Location_Id,
                            sched.Union_Contract_Id
                    INTO
                            #defaultUnionsfordaylevel
                    FROM
                            CapsPay.Em_Project_Employee       projemp
                        JOIN
                            CapsPay.Cl_Project                proj
                                ON proj.Project_Id = projemp.Project_Id
                                   AND proj.Is_Deleted = 0
                        JOIN
                            CapsPay.Em_Employee               clemp
                                ON clemp.Employee_Id = projemp.Employee_Id
                                   AND clemp.Is_Deleted = 0
                                   AND clemp.Client_Id = proj.Client_Id
                        JOIN
                            CapsPay.Hg_Union_Contract         uncont
                                ON uncont.Union_Contract_Id = projemp.Union_Contract_Id
                                   AND uncont.Is_Deleted = 0
                        JOIN
                            CapsPay.Hg_Contract               cont
                                ON cont.Contract_Id = uncont.Contract_Id
                                   AND cont.Is_Deleted = 0
                                   AND cont.Contract_Type_Id = proj.Contract_Type_Id
                        JOIN
                            CapsPay.Ax_Union_Local            un
                                ON un.Union_Local_Id = uncont.Union_Local_Id
                                   AND un.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Client                 cl
                                ON cl.Client_Id = proj.Client_Id
                                   AND cl.Is_Deleted = 0
                        LEFT JOIN
                            CapsPay.Cl_Project_Contract       projcont
                                ON projcont.Project_Id = proj.Project_Id
                                   AND projcont.Contract_Id = cont.Contract_Id
                                   AND projcont.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Client_Contract        clcont
                                ON clcont.Contract_Id = cont.Contract_Id
                                   AND clcont.Client_Id = cl.Client_Id
                                   AND clcont.Is_Deleted = 0
                                   AND ISNULL(projcont.Contract_Id, clcont.Contract_Id) = cont.Contract_Id
                        JOIN
                            CapsPay.Hg_Contract_Work_Location contworkloc
                                ON contworkloc.Contract_Id = cont.Contract_Id
                                   AND contworkloc.Is_Deleted = 0
                        JOIN
                            CapsPay.Cl_Project_Location       projloc
                                ON projloc.Project_Id = proj.Project_Id
                                   AND projloc.Is_Deleted = 0
                                   AND projloc.Location_Id = contworkloc.Location_Id
                        JOIN
                            CapsPay.Hg_Schedule               sched
                                ON sched.Union_Contract_Id = uncont.Union_Contract_Id
                                   AND sched.Is_Deleted = 0
                        JOIN
                            CapsPay.Hg_Schedule_Occupation    schedocc
                                ON schedocc.Schedule_Id = sched.Schedule_Id
                                   AND schedocc.Is_Deleted = 0
                        JOIN
                            CapsPay.Em_Occupation             occ
                                ON occ.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
                                   AND occ.Project_Employee_Id = projemp.Project_Employee_Id
                                   AND occ.Is_Deleted = 0
                        JOIN
                            #timecard_details                 tc
                                ON projemp.Project_Id = tc.projectId
                                   AND
                                       (
                                           tc.dayOccupationCode = schedocc.Occ_Code
                                           AND tc.dayJobTitle = schedocc.Description
                                       )
                                   AND
                                       (
                                           un.Union_Local_Id = tc.unionLocalId
                                           OR un.Union_Id = tc.unionId
                                       )
                                   AND clemp.Eor_Employee_Id = tc.eorEmployeeId
                    WHERE
                            projemp.Is_Deleted = 0;

                    --IF NOT EXISTS(SELECT 1 FROM #defaultUnions)
                    --BEGIN
                    DROP TABLE IF EXISTS #defaultUnionsfordaylevel2;
                    SELECT  DISTINCT
                            ISNULL(tc.unionId, t2.Union_Id)            AS unionId,
                            t2.Description                             AS description,
                            ISNULL(tc.unionLocalId, t2.Union_Local_Id) AS unionLocalId,
                            t2.Is_Non_Union                            AS isNonUnion,
                            t2.Is_Allow_Ot_Premium                     AS isAllowOtPremium,
                            co.Is_Hide_Drive_Time                      AS isHideDriveTime,
                            co.Is_Hide_Unpaid_Travel                   AS isHideUnpaidTravel,
                            tc.timecardDetailsprojectLocationId,
                            s.Schedule_Id,
                            s.Union_Contract_Id,
                            tc.timecardTrackingId,
                            schedocc.Schedule_Occupation_Id,
                            t2.Union_Id                                AS Union_Id,
                            t1.Contract_Id,
                            contworkloc.Contract_Work_Location_Id
                    INTO
                            #defaultUnionsfordaylevel2
                    FROM
                            #timecard_details                 tc
                        INNER JOIN
                            CapsPay.Cl_Project_Location       projloc
                                ON (
                                       projloc.Zip = tc.zipCode
                                       OR LEFT(projloc.Zip, 5) = tc.zipCode
                                   )
                                   AND tc.projectId = projloc.Project_Id
                                   AND projloc.Is_Deleted = 0
                                   AND projloc.Project_Location_Id = tc.timecardDetailsprojectLocationId
                        INNER JOIN
                            CapsPay.Hg_Contract_Work_Location contworkloc WITH (NOLOCK)
                                ON projloc.Location_Id = contworkloc.Location_Id
                                   AND contworkloc.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Union_Contract         t1 WITH (NOLOCK)
                                ON contworkloc.Contract_Id = t1.Contract_Id
                                   AND t1.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Ax_Union_Local            t2 WITH (NOLOCK)
                                ON t1.Union_Local_Id = t2.Union_Local_Id
                                   AND t2.Is_Deleted = 0
                                   AND
                                       (
                                           t2.Union_Local_Id = tc.unionLocalId
                                           OR t2.Union_Id = tc.unionId
                                       )
                        --INNER JOIN CapsPay.Hg_Contract_Work_Location t4  WITH (NOLOCK) ON t4.Contract_Id = t1.Contract_Id AND t4.Is_Deleted = 0  
                        INNER JOIN
                            CapsPay.Hg_Contract               co WITH (NOLOCK)
                                ON co.Contract_Id = t1.Contract_Id
                                   AND co.Is_Deleted = 0
                        INNER JOIN
                            CapsPay.Hg_Schedule               s WITH (NOLOCK)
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
                                           AND tc.dayJobTitle = schedocc.Description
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
                        LEFT JOIN
                            CapsPay.Hg_Contract_Hire_Location conthireloc
                                ON conthireloc.Contract_Id = co.Contract_Id
                                   AND cc.Is_Deleted = 0
                    WHERE
                            t1.Is_Deleted = 0
                            AND cont_type.Contract_Type = tc.contractType
                            AND
                                (
                                    cc.Contract_Id IS NOT NULL
                                    OR prc.Contract_Id IS NOT NULL
                                )
                            AND (s.Timecard_Type_Id != 5);
                    -- AND (tc.hireLocationId IS NULL OR conthireloc.Hire_Location_Id=tc.hireLocationId)


                    UPDATE
                            tc
                    SET
                            tc.dayContractUnionScheduleOccupationId = em.Schedule_Occupation_Id,
                            tc.dayJobTitle = schedocc.Description
                    FROM
                            #timecard_details              tc
                        JOIN
                            #defaultUnionsfordaylevel      def
                                ON def.timecardTrackingId = tc.timecardTrackingId
                        JOIN
                            CapsPay.Hg_Schedule_Occupation schedocc
                                ON schedocc.Schedule_Id = def.Schedule_Id
                                   AND schedocc.Is_Deleted = 0
                        JOIN
                            CapsPay.Em_Occupation          em
                                ON em.Project_Employee_Id = tc.projectEmployeeId
                                   AND em.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
                                   AND em.Is_Deleted = 0
                    WHERE
                            (
                                tc.dayOccupationCode = schedocc.Occ_Code
                                OR tc.dayOccupationCode = schedocc.Description
                            )
                            AND tc.unionLocalId = def.unionLocalId
                            AND tc.dayContractUnionScheduleOccupationId IS NULL;


                    UPDATE
                            tc
                    SET
                            tc.dayContractUnionScheduleOccupationId = em.Schedule_Occupation_Id,
                            tc.dayJobTitle = schedocc.Description
                    FROM
                            #timecard_details              tc
                        JOIN
                            #defaultUnionsfordaylevel2     def
                                ON def.timecardTrackingId = tc.timecardTrackingId
                        JOIN
                            CapsPay.Hg_Schedule_Occupation schedocc
                                ON schedocc.Schedule_Id = def.Schedule_Id
                                   AND schedocc.Is_Deleted = 0
                        JOIN
                            CapsPay.Em_Occupation          em
                                ON em.Project_Employee_Id = tc.projectEmployeeId
                                   AND em.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
                                   AND em.Is_Deleted = 0
                    WHERE
                            (
                                tc.dayOccupationCode = schedocc.Occ_Code
                                OR tc.dayOccupationCode = schedocc.Description
                            )
                            AND tc.unionLocalId = def.unionLocalId
                            AND tc.dayContractUnionScheduleOccupationId IS NULL;


                    UPDATE
                            tc
                    SET
                            tc.dayContractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
                            tc.dayJobTitle = schedocc.Description
                    FROM
                            #timecard_details              tc
                        JOIN
                            #defaultUnionsfordaylevel      def
                                ON def.timecardTrackingId = tc.timecardTrackingId
                        JOIN
                            CapsPay.Hg_Schedule_Occupation schedocc
                                ON schedocc.Schedule_Id = def.Schedule_Id
                                   AND schedocc.Is_Deleted = 0
                    WHERE
                            (
                                tc.dayOccupationCode = schedocc.Occ_Code
                                OR tc.dayOccupationCode = schedocc.Description
                            )
                            AND tc.unionLocalId = def.unionLocalId
                            AND tc.dayContractUnionScheduleOccupationId IS NULL;


                    UPDATE
                            tc
                    SET
                            tc.dayContractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
                            tc.dayJobTitle = schedocc.Description
                    FROM
                            #timecard_details              tc
                        JOIN
                            #defaultUnionsfordaylevel2     def
                                ON def.timecardTrackingId = tc.timecardTrackingId
                        JOIN
                            CapsPay.Hg_Schedule_Occupation schedocc
                                ON schedocc.Schedule_Id = def.Schedule_Id
                                   AND schedocc.Is_Deleted = 0
                    WHERE
                            (
                                tc.dayOccupationCode = schedocc.Occ_Code
                                OR tc.dayOccupationCode = schedocc.Description
                            )
                            AND tc.unionLocalId = def.unionLocalId
                            AND tc.dayContractUnionScheduleOccupationId IS NULL;

                    UPDATE
                            tc
                    SET
                            tc.dayScheduleId = def.Schedule_Id
                    FROM
                            #timecard_details         tc
                        JOIN
                            #defaultUnionsfordaylevel def
                                ON tc.unionId = def.unionId
                                   AND def.timecardDetailsprojectLocationId = tc.timecardDetailsprojectLocationId
                                   AND def.timecardTrackingId = tc.timecardTrackingId
                    WHERE
                            tc.dayScheduleId IS NULL;

                    UPDATE
                            tc
                    SET
                            tc.dayScheduleId = def.Schedule_Id
                    FROM
                            #timecard_details          tc
                        JOIN
                            #defaultUnionsfordaylevel2 def
                                ON tc.unionId = def.unionId
                                   AND def.timecardDetailsprojectLocationId = tc.timecardDetailsprojectLocationId
                                   AND def.timecardTrackingId = tc.timecardTrackingId
                    WHERE
                            tc.dayScheduleId IS NULL;


                    UPDATE
                            tc
                    SET
                            tc.dayContractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
                            tc.dayJobTitle = schedocc.Description
                    FROM
                            #timecard_details              tc
                        JOIN
                            #defaultUnionsfordaylevel      def
                                ON def.timecardTrackingId = tc.timecardTrackingId
                        JOIN
                            CapsPay.Hg_Schedule_Occupation schedocc
                                ON schedocc.Schedule_Id = def.Schedule_Id
                                   AND schedocc.Is_Deleted = 0
                    WHERE
                            (
                                REPLACE(tc.dayOccupationCode, ' ', '') = REPLACE(schedocc.Occ_Code, ' ', '')
                                OR REPLACE(tc.dayOccupationCode, ' ', '') = REPLACE(schedocc.Description, ' ', '')
                            )
                            AND tc.unionLocalId = def.unionLocalId
                            AND tc.dayContractUnionScheduleOccupationId IS NULL;

                    UPDATE
                            tc
                    SET
                            tc.dayContractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
                            tc.dayJobTitle = schedocc.Description
                    FROM
                            #timecard_details              tc
                        JOIN
                            #defaultUnionsfordaylevel2     def
                                ON def.timecardTrackingId = tc.timecardTrackingId
                        JOIN
                            CapsPay.Hg_Schedule_Occupation schedocc
                                ON schedocc.Schedule_Id = def.Schedule_Id
                                   AND schedocc.Is_Deleted = 0
                    WHERE
                            (
                                REPLACE(tc.dayOccupationCode, ' ', '') = REPLACE(schedocc.Occ_Code, ' ', '')
                                OR REPLACE(tc.dayOccupationCode, ' ', '') = REPLACE(schedocc.Description, ' ', '')
                            )
                            AND tc.unionLocalId = def.unionLocalId
                            AND tc.dayContractUnionScheduleOccupationId IS NULL;

                    UPDATE
                            tc
                    SET
                            tc.dayContractUnionScheduleOccupationId = em.Schedule_Occupation_Id
                    FROM
                            #timecard_details     tc
                        JOIN
                            CapsPay.Em_Occupation em
                                ON em.Project_Employee_Id = tc.projectEmployeeId
                                   AND em.Is_Deleted = 0
                    WHERE
                            tc.dayContractUnionScheduleOccupationId IS NULL;

                    UPDATE
                            tc
                    SET
                            tc.dayOccupationId = occ.Occupation_Id
                    FROM
                            #timecard_details     tc
                        JOIN
                            CapsPay.Em_Occupation occ
                                ON tc.projectEmployeeId = occ.Project_Employee_Id
                                   AND tc.dayContractUnionScheduleOccupationId = occ.Schedule_Occupation_Id
                                   AND occ.Is_Deleted = 0;
                END;

            UPDATE
                    tc
            SET
                    tc.unionLocalId = def.unionLocalId,
                    tc.contractId = def.Contract_Id,
                    tc.unionContractId = def.Union_Contract_Id,
                    tc.scheduleId = def.Schedule_Id
            FROM
                    #timecard_details tc
                JOIN
                    #defaultUnions    def
                        ON tc.unionId = def.unionId
                           AND def.projectLocationID = tc.projectLocationID
                           AND def.timecardTrackingId = tc.timecardTrackingId
            WHERE
                    tc.unionId IS NOT NULL;


            UPDATE
                    tc
            SET
                    tc.unionLocalId = def.unionLocalId,
                    tc.contractId = def.Contract_Id,
                    tc.unionContractId = def.Union_Contract_Id,
                    tc.scheduleId = def.Schedule_Id
            --SELECT def.unionLocalId,def.Contract_Id,def.Union_Contract_Id,def.Schedule_Id
            FROM
                    #timecard_details tc
                JOIN
                    #defaultUnions2   def
                        ON tc.unionId = def.unionId
                           AND def.projectLocationID = tc.projectLocationID
                           AND def.timecardTrackingId = tc.timecardTrackingId
            WHERE
                    tc.unionId IS NOT NULL
                    AND
                        (
                            tc.unionLocalId IS NULL
                            OR tc.contractId IS NULL
                            OR tc.unionContractId IS NULL
                            OR tc.scheduleId IS NULL
                        );

            UPDATE
                    tc
            SET
                    tc.contractUnionScheduleOccupationId = def.Schedule_Occupation_Id
            FROM
                    #timecard_details tc
                JOIN
                    #defaultUnions    def
                        ON tc.unionId = def.unionId
                           AND def.projectLocationID = tc.projectLocationID
                           AND def.timecardTrackingId = tc.timecardTrackingId
            WHERE
                    tc.contractUnionScheduleOccupationId IS NULL;

            UPDATE
                    tc
            SET
                    tc.contractUnionScheduleOccupationId = def.Schedule_Occupation_Id
            FROM
                    #timecard_details tc
                JOIN
                    #defaultUnions2   def
                        ON tc.unionId = def.unionId
                           AND def.projectLocationID = tc.projectLocationID
                           AND def.timecardTrackingId = tc.timecardTrackingId
            WHERE
                    tc.contractUnionScheduleOccupationId IS NULL;



            UPDATE
                    tc
            SET
                    tc.contractUnionScheduleOccupationId = em.Schedule_Occupation_Id,
                    tc.jobTitle = schedocc.Description
            FROM
                    #timecard_details              tc
                JOIN
                    #defaultUnions                 def
                        ON def.timecardTrackingId = tc.timecardTrackingId
                JOIN
                    CapsPay.Hg_Schedule_Occupation schedocc
                        ON schedocc.Schedule_Id = def.Schedule_Id
                           AND schedocc.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Occupation          em
                        ON em.Project_Employee_Id = tc.projectEmployeeId
                           AND em.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
                           AND em.Is_Deleted = 0
            WHERE
                    (
                        tc.occupationCode = schedocc.Occ_Code
                        OR tc.occupationCode = schedocc.Description
                    )
                    AND tc.unionLocalId = def.unionLocalId
                    AND tc.contractUnionScheduleOccupationId IS NULL;

            UPDATE
                    tc
            SET
                    tc.contractUnionScheduleOccupationId = em.Schedule_Occupation_Id,
                    tc.jobTitle = schedocc.Description
            FROM
                    #timecard_details              tc
                JOIN
                    #defaultUnions2                def
                        ON def.timecardTrackingId = tc.timecardTrackingId
                JOIN
                    CapsPay.Hg_Schedule_Occupation schedocc
                        ON schedocc.Schedule_Id = def.Schedule_Id
                           AND schedocc.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Occupation          em
                        ON em.Project_Employee_Id = tc.projectEmployeeId
                           AND em.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
                           AND em.Is_Deleted = 0
            WHERE
                    (
                        tc.occupationCode = schedocc.Occ_Code
                        OR tc.occupationCode = schedocc.Description
                    )
                    AND tc.unionLocalId = def.unionLocalId
                    AND tc.contractUnionScheduleOccupationId IS NULL;



            UPDATE
                    tc
            SET
                    tc.contractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
                    tc.jobTitle = schedocc.Description
            FROM
                    #timecard_details              tc
                JOIN
                    #defaultUnions                 def
                        ON def.timecardTrackingId = tc.timecardTrackingId
                JOIN
                    CapsPay.Hg_Schedule_Occupation schedocc
                        ON schedocc.Schedule_Id = def.Schedule_Id
                           AND schedocc.Is_Deleted = 0
            WHERE
                    (
                        tc.occupationCode = schedocc.Occ_Code
                        OR tc.occupationCode = schedocc.Description
                    )
                    AND tc.unionLocalId = def.unionLocalId
                    AND tc.contractUnionScheduleOccupationId IS NULL;

            UPDATE
                    tc
            SET
                    tc.contractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
                    tc.jobTitle = schedocc.Description
            FROM
                    #timecard_details              tc
                JOIN
                    #defaultUnions2                def
                        ON def.timecardTrackingId = tc.timecardTrackingId
                JOIN
                    CapsPay.Hg_Schedule_Occupation schedocc
                        ON schedocc.Schedule_Id = def.Schedule_Id
                           AND schedocc.Is_Deleted = 0
            WHERE
                    (
                        tc.occupationCode = schedocc.Occ_Code
                        OR tc.occupationCode = schedocc.Description
                    )
                    AND tc.unionLocalId = def.unionLocalId
                    AND tc.contractUnionScheduleOccupationId IS NULL;

            UPDATE
                    tc
            SET
                    tc.contractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
                    tc.jobTitle = schedocc.Description
            FROM
                    #timecard_details              tc
                JOIN
                    #defaultUnions                 def
                        ON def.timecardTrackingId = tc.timecardTrackingId
                JOIN
                    CapsPay.Hg_Schedule_Occupation schedocc
                        ON schedocc.Schedule_Id = def.Schedule_Id
                           AND schedocc.Is_Deleted = 0
            WHERE
                    (
                        REPLACE(tc.occupationCode, ' ', '') = REPLACE(schedocc.Occ_Code, ' ', '')
                        OR REPLACE(tc.occupationCode, ' ', '') = REPLACE(schedocc.Description, ' ', '')
                    )
                    AND tc.unionLocalId = def.unionLocalId
                    AND tc.contractUnionScheduleOccupationId IS NULL;

            UPDATE
                    tc
            SET
                    tc.contractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
                    tc.jobTitle = schedocc.Description
            FROM
                    #timecard_details              tc
                JOIN
                    #defaultUnions2                def
                        ON def.timecardTrackingId = tc.timecardTrackingId
                JOIN
                    CapsPay.Hg_Schedule_Occupation schedocc
                        ON schedocc.Schedule_Id = def.Schedule_Id
                           AND schedocc.Is_Deleted = 0
            WHERE
                    (
                        REPLACE(tc.occupationCode, ' ', '') = REPLACE(schedocc.Occ_Code, ' ', '')
                        OR REPLACE(tc.occupationCode, ' ', '') = REPLACE(schedocc.Description, ' ', '')
                    )
                    AND tc.unionLocalId = def.unionLocalId
                    AND tc.contractUnionScheduleOccupationId IS NULL;



            UPDATE
                    tc
            SET
                    tc.contractUnionScheduleOccupationId = em.Schedule_Occupation_Id
            FROM
                    #timecard_details     tc
                JOIN
                    CapsPay.Em_Occupation em
                        ON em.Project_Employee_Id = tc.projectEmployeeId
                           AND em.Is_Deleted = 0
            WHERE
                    tc.contractUnionScheduleOccupationId IS NULL;

            --UPDATE tc
            --SET tc.isErrored = 1,
            --    tc.defaultMsgs = CONCAT(defaultMsgs, 'Union details defaulted; '),
            --    tc.unionLocalId = def.unionLocalId,
            --    tc.unionId = def.unionId
            --FROM #timecard_details tc
            --    JOIN #defaultUnions def
            --        ON def.timecardTrackingId = tc.timecardTrackingId
            --WHERE tc.unionLocalId IS NULL;

            --UPDATE tc
            --SET tc.isErrored = 1,
            --    tc.defaultMsgs = CONCAT(defaultMsgs, 'Union details defaulted; '),
            --    tc.unionLocalId = def.unionLocalId,
            --    tc.unionId = def.unionId
            --FROM #timecard_details tc
            --    JOIN #defaultUnions def
            --        ON def.timecardTrackingId = tc.timecardTrackingId
            --WHERE tc.unionId != def.unionId
            --      AND tc.unionId IS NULL;

            --UPDATE tc
            --SET tc.isErrored = 1,
            --    tc.defaultMsgs = CONCAT(defaultMsgs, 'Union is not mapped with the available setup; ')
            --FROM #timecard_details tc
            --    JOIN CapsPay.Ax_Union_Local AS aul
            --        ON tc.unionId = aul.Union_Id
            --WHERE tc.unionLocalId IS NULL;

            UPDATE
                    tc
            SET
                    tc.occupationId = occ.Occupation_Id
            FROM
                    #timecard_details     tc
                JOIN
                    CapsPay.Em_Occupation occ
                        ON tc.projectEmployeeId = occ.Project_Employee_Id
                           AND tc.contractUnionScheduleOccupationId = occ.Schedule_Occupation_Id
                           AND occ.Is_Deleted = 0;




            UPDATE
                    tc
            SET
                    tc.contractUnionScheduleOccupationId = Hso.Schedule_Occupation_Id,
                    tc.occupationId = Eo.Occupation_Id
            FROM
                    #timecard_details              tc
                JOIN
                    CapsPay.Em_Employee            cl_emp
                        ON tc.clientId = cl_emp.Client_Id
                           AND tc.ssn = cl_emp.Ssn
                           AND cl_emp.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Project_Employee    projemp
                        ON cl_emp.Employee_Id = projemp.Employee_Id
                           AND projemp.Project_Id = tc.projectId
                           AND projemp.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Occupation          Eo
                        ON Eo.Project_Employee_Id = projemp.Project_Employee_Id
                           AND Eo.Is_Deleted = 0
                JOIN
                    CapsPay.Hg_Schedule_Occupation Hso
                        ON Hso.Schedule_Occupation_Id = Eo.Schedule_Occupation_Id
                JOIN
                    CapsPay.Hg_Schedule            AS hs
                        ON hs.Schedule_Id = Hso.Schedule_Id
                           AND hs.Is_Deleted = 0
                JOIN
                    CapsPay.Hg_Union_Contract      AS huc
                        ON huc.Union_Contract_Id = projemp.Union_Contract_Id
                           AND hs.Union_Contract_Id = huc.Union_Contract_Id
                           AND hs.Is_Deleted = 0
                JOIN
                    CapsPay.Ax_Union_Local         AS aul
                        ON aul.Union_Local_Id = huc.Union_Local_Id
                           AND aul.Is_Deleted = 0
            WHERE
                    tc.unionId = aul.Union_Id
                    AND
                        (
                            tc.occupationCode = Hso.Occ_Code
                            OR tc.occupationCode = Hso.Description
                        )
                    AND tc.contractUnionScheduleOccupationId IS NULL;


            UPDATE
                    tc
            SET
                    tc.dayContractUnionScheduleOccupationId = Hso.Schedule_Occupation_Id,
                    tc.dayOccupationId = Eo.Occupation_Id
            FROM
                    #timecard_details              tc
                JOIN
                    CapsPay.Em_Employee            cl_emp
                        ON tc.clientId = cl_emp.Client_Id
                           AND tc.ssn = cl_emp.Ssn
                           AND cl_emp.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Project_Employee    projemp
                        ON cl_emp.Employee_Id = projemp.Employee_Id
                           AND projemp.Project_Id = tc.projectId
                           AND projemp.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Occupation          Eo
                        ON Eo.Project_Employee_Id = projemp.Project_Employee_Id
                           AND Eo.Is_Deleted = 0
                JOIN
                    CapsPay.Hg_Schedule_Occupation Hso
                        ON Hso.Schedule_Occupation_Id = Eo.Schedule_Occupation_Id
                JOIN
                    CapsPay.Hg_Schedule            AS hs
                        ON hs.Schedule_Id = Hso.Schedule_Id
                           AND hs.Is_Deleted = 0
                JOIN
                    CapsPay.Hg_Union_Contract      AS huc
                        ON huc.Union_Contract_Id = projemp.Union_Contract_Id
                           AND hs.Union_Contract_Id = huc.Union_Contract_Id
                           AND hs.Is_Deleted = 0
                JOIN
                    CapsPay.Ax_Union_Local         AS aul
                        ON aul.Union_Local_Id = huc.Union_Local_Id
                           AND aul.Is_Deleted = 0
            WHERE
                    tc.unionId = aul.Union_Id
                    AND
                        (
                            tc.dayOccupationCode = Hso.Occ_Code
                            OR tc.dayOccupationCode = Hso.Description
                        )
                    AND tc.dayContractUnionScheduleOccupationId IS NULL;


            UPDATE
                    tc
            SET
                    tc.contractUnionScheduleOccupationId = Hso.Schedule_Occupation_Id,
                    tc.occupationId = Eo.Occupation_Id
            FROM
                    #timecard_details              tc
                JOIN
                    CapsPay.Em_Employee            cl_emp
                        ON tc.clientId = cl_emp.Client_Id
                           AND tc.ssn = cl_emp.Ssn
                           AND cl_emp.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Project_Employee    projemp
                        ON cl_emp.Employee_Id = projemp.Employee_Id
                           AND projemp.Project_Id = tc.projectId
                           AND projemp.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Occupation          Eo
                        ON Eo.Project_Employee_Id = projemp.Project_Employee_Id
                           AND Eo.Is_Deleted = 0
                JOIN
                    CapsPay.Hg_Schedule_Occupation Hso
                        ON Hso.Schedule_Occupation_Id = Eo.Schedule_Occupation_Id
                JOIN
                    CapsPay.Hg_Schedule            AS hs
                        ON hs.Schedule_Id = Hso.Schedule_Id
                           AND hs.Is_Deleted = 0
                JOIN
                    CapsPay.Hg_Union_Contract      AS huc
                        ON huc.Union_Contract_Id = projemp.Union_Contract_Id
                           AND hs.Union_Contract_Id = huc.Union_Contract_Id
                           AND hs.Is_Deleted = 0
                JOIN
                    CapsPay.Ax_Union_Local         AS aul
                        ON aul.Union_Local_Id = huc.Union_Local_Id
                           AND aul.Is_Deleted = 0
            WHERE
                    tc.unionId = aul.Union_Id
                    AND
                        (
                            REPLACE(tc.occupationCode, ' ', '') = REPLACE(Hso.Occ_Code, ' ', '')
                            OR REPLACE(tc.occupationCode, ' ', '') = REPLACE(Hso.Description, ' ', '')
                        )
                    AND tc.contractUnionScheduleOccupationId IS NULL;
            --WITH distinctOccupationCodes
            --AS (SELECT DISTINCT
            --           Occ_Code,
            --           Description AS occDescription
            --    FROM CapsPay.Hg_Schedule_Occupation schedocc)
            --UPDATE tc
            --SET tc.isErrored = IIF(defschedocc.Occ_Code IS NULL, 1, isErrored),
            --    tc.defaultMsgs = CONCAT(defaultMsgs, 'Occupation details not matching; ')
            --FROM #timecard_details tc
            --    LEFT JOIN distinctOccupationCodes defschedocc
            --        ON tc.occupationCode = defschedocc.Occ_Code
            --WHERE contractUnionScheduleOccupationId IS NULL;

            --UPDATE tc
            --SET tc.isErrored = 1,
            --    tc.defaultMsgs = CONCAT(
            --                               defaultMsgs,
            --                               'There is no occupation mapping for given project employee and occupation code; '
            --                           )
            --FROM #timecard_details tc
            --WHERE tc.occupationId IS NULL;

            UPDATE
                tc
            SET
                tc.isErrored = 1,
                tc.rateUnit = 'H',
                tc.defaultMsgs = CONCAT(defaultMsgs, 'There is no rate unit, defaulted to hourly; ')
            FROM
                #timecard_details tc
            WHERE
                tc.rateUnit IS NULL;

            UPDATE
                tc
            SET
                tc.isErrored = 1,
                tc.defaultMsgs = CONCAT(defaultMsgs, 'There is no negotiation rate; ')
            FROM
                #timecard_details tc
            WHERE
                tc.negotiationRate IS NULL;

            UPDATE
                    tc
            SET
                    tc.startOfWeek = pb.Work_Start_Date
            FROM
                    #timecard_details tc
                JOIN
                    CapsPay.Pa_Batch  pb
                        ON tc.batchId = pb.Batch_Id
            WHERE
                    tc.startOfWeek IS NULL;


            UPDATE
                tc
            SET
                tc.isfirstlastname = 1
            FROM
                #timecard_details tc
            WHERE
                tc.employeeName LIKE '%,%'
                AND tc.lastName IS NULL
                AND tc.firstName IS NULL;


            UPDATE
                tc
            SET
                tc.firstName = (CONCAT(
                                          PARSENAME(
                                                       REPLACE(
                                                                  REPLACE(
                                                                             REPLACE(
                                                                                        REPLACE(
                                                                                                   REPLACE(
                                                                                                              REPLACE(
                                                                                                                         tc.employeeName,
                                                                                                                         '.',
                                                                                                                         ''
                                                                                                                     ),
                                                                                                              ',', ' '
                                                                                                          ), ' ', '<>'
                                                                                               ), '><', ''
                                                                                    ), '<>', ' '
                                                                         ), ' ', '.'
                                                              ),
                                                       LEN(REPLACE(
                                                                      REPLACE(
                                                                                 REPLACE(
                                                                                            REPLACE(
                                                                                                       REPLACE(
                                                                                                                  REPLACE(
                                                                                                                             tc.employeeName,
                                                                                                                             '.',
                                                                                                                             ''
                                                                                                                         ),
                                                                                                                  ',',
                                                                                                                  ' '
                                                                                                              ), ' ',
                                                                                                       '<>'
                                                                                                   ), '><', ''
                                                                                        ), '<>', ' '
                                                                             ), ' ', '.'
                                                                  )
                                                          )
                                                       - LEN(REPLACE(
                                                                        REPLACE(
                                                                                   REPLACE(
                                                                                              REPLACE(
                                                                                                         REPLACE(
                                                                                                                    REPLACE(
                                                                                                                               REPLACE(
                                                                                                                                          tc.employeeName,
                                                                                                                                          '.',
                                                                                                                                          ''
                                                                                                                                      ),
                                                                                                                               ',',
                                                                                                                               ' '
                                                                                                                           ),
                                                                                                                    ' ',
                                                                                                                    '<>'
                                                                                                                ),
                                                                                                         '><', ''
                                                                                                     ), '<>', ' '
                                                                                          ), ' ', '.'
                                                                               ), '.', ''
                                                                    )
                                                            )
                                                   ), ' ',
                                          PARSENAME(
                                                       REPLACE(
                                                                  REPLACE(
                                                                             REPLACE(
                                                                                        REPLACE(
                                                                                                   REPLACE(
                                                                                                              REPLACE(
                                                                                                                         tc.employeeName,
                                                                                                                         '.',
                                                                                                                         ''
                                                                                                                     ),
                                                                                                              ',', ' '
                                                                                                          ), ' ', '<>'
                                                                                               ), '><', ''
                                                                                    ), '<>', ' '
                                                                         ), ' ', '.'
                                                              ),
                                                       LEN(REPLACE(
                                                                      REPLACE(
                                                                                 REPLACE(
                                                                                            REPLACE(
                                                                                                       REPLACE(
                                                                                                                  REPLACE(
                                                                                                                             tc.employeeName,
                                                                                                                             '.',
                                                                                                                             ''
                                                                                                                         ),
                                                                                                                  ',',
                                                                                                                  ' '
                                                                                                              ), ' ',
                                                                                                       '<>'
                                                                                                   ), '><', ''
                                                                                        ), '<>', ' '
                                                                             ), ' ', '.'
                                                                  )
                                                          )
                                                       - LEN(REPLACE(
                                                                        REPLACE(
                                                                                   REPLACE(
                                                                                              REPLACE(
                                                                                                         REPLACE(
                                                                                                                    REPLACE(
                                                                                                                               REPLACE(
                                                                                                                                          tc.employeeName,
                                                                                                                                          '.',
                                                                                                                                          ''
                                                                                                                                      ),
                                                                                                                               ',',
                                                                                                                               ' '
                                                                                                                           ),
                                                                                                                    ' ',
                                                                                                                    '<>'
                                                                                                                ),
                                                                                                         '><', ''
                                                                                                     ), '<>', ' '
                                                                                          ), ' ', '.'
                                                                               ), '.', ''
                                                                    )
                                                            ) - 1
                                                   ), ' ',
                                          PARSENAME(
                                                       REPLACE(
                                                                  REPLACE(
                                                                             REPLACE(
                                                                                        REPLACE(
                                                                                                   REPLACE(
                                                                                                              REPLACE(
                                                                                                                         tc.employeeName,
                                                                                                                         '.',
                                                                                                                         ''
                                                                                                                     ),
                                                                                                              ',', ' '
                                                                                                          ), ' ', '<>'
                                                                                               ), '><', ''
                                                                                    ), '<>', ' '
                                                                         ), ' ', '.'
                                                              ),
                                                       LEN(REPLACE(
                                                                      REPLACE(
                                                                                 REPLACE(
                                                                                            REPLACE(
                                                                                                       REPLACE(
                                                                                                                  REPLACE(
                                                                                                                             tc.employeeName,
                                                                                                                             '.',
                                                                                                                             ''
                                                                                                                         ),
                                                                                                                  ',',
                                                                                                                  ' '
                                                                                                              ), ' ',
                                                                                                       '<>'
                                                                                                   ), '><', ''
                                                                                        ), '<>', ' '
                                                                             ), ' ', '.'
                                                                  )
                                                          )
                                                       - LEN(REPLACE(
                                                                        REPLACE(
                                                                                   REPLACE(
                                                                                              REPLACE(
                                                                                                         REPLACE(
                                                                                                                    REPLACE(
                                                                                                                               REPLACE(
                                                                                                                                          tc.employeeName,
                                                                                                                                          '.',
                                                                                                                                          ''
                                                                                                                                      ),
                                                                                                                               ',',
                                                                                                                               ' '
                                                                                                                           ),
                                                                                                                    ' ',
                                                                                                                    '<>'
                                                                                                                ),
                                                                                                         '><', ''
                                                                                                     ), '<>', ' '
                                                                                          ), ' ', '.'
                                                                               ), '.', ''
                                                                    )
                                                            ) - 2
                                                   )
                                      )
                               )
            FROM
                #timecard_details tc
            WHERE
                tc.firstName IS NULL
                AND tc.isfirstlastname = 1;

            UPDATE
                tc
            SET
                tc.lastName = PARSENAME(
                                           REPLACE(
                                                      REPLACE(
                                                                 REPLACE(
                                                                            REPLACE(
                                                                                       REPLACE(
                                                                                                  REPLACE(
                                                                                                             tc.employeeName,
                                                                                                             '.', ''
                                                                                                         ), ',', ' '
                                                                                              ), ' ', '<>'
                                                                                   ), '><', ''
                                                                        ), '<>', ' '
                                                             ), ' ', '.'
                                                  ),
                                           LEN(REPLACE(
                                                          REPLACE(
                                                                     REPLACE(
                                                                                REPLACE(
                                                                                           REPLACE(
                                                                                                      REPLACE(
                                                                                                                 tc.employeeName,
                                                                                                                 '.',
                                                                                                                 ''
                                                                                                             ), ',',
                                                                                                      ' '
                                                                                                  ), ' ', '<>'
                                                                                       ), '><', ''
                                                                            ), '<>', ' '
                                                                 ), ' ', '.'
                                                      )
                                              )
                                           - LEN(REPLACE(
                                                            REPLACE(
                                                                       REPLACE(
                                                                                  REPLACE(
                                                                                             REPLACE(
                                                                                                        REPLACE(
                                                                                                                   REPLACE(
                                                                                                                              tc.employeeName,
                                                                                                                              '.',
                                                                                                                              ''
                                                                                                                          ),
                                                                                                                   ',',
                                                                                                                   ' '
                                                                                                               ), ' ',
                                                                                                        '<>'
                                                                                                    ), '><', ''
                                                                                         ), '<>', ' '
                                                                              ), ' ', '.'
                                                                   ), '.', ''
                                                        )
                                                ) + 1
                                       )
            FROM
                #timecard_details tc
            WHERE
                tc.lastName IS NULL
                AND tc.isfirstlastname = 1;

            UPDATE
                tc
            SET
                tc.lastName = (CONCAT(
                                         PARSENAME(
                                                      REPLACE(
                                                                 REPLACE(
                                                                            REPLACE(
                                                                                       REPLACE(
                                                                                                  REPLACE(
                                                                                                             REPLACE(
                                                                                                                        tc.employeeName,
                                                                                                                        '.',
                                                                                                                        ''
                                                                                                                    ),
                                                                                                             ',', ' '
                                                                                                         ), ' ', '<>'
                                                                                              ), '><', ''
                                                                                   ), '<>', ' '
                                                                        ), ' ', '.'
                                                             ),
                                                      LEN(REPLACE(
                                                                     REPLACE(
                                                                                REPLACE(
                                                                                           REPLACE(
                                                                                                      REPLACE(
                                                                                                                 REPLACE(
                                                                                                                            tc.employeeName,
                                                                                                                            '.',
                                                                                                                            ''
                                                                                                                        ),
                                                                                                                 ',',
                                                                                                                 ' '
                                                                                                             ), ' ',
                                                                                                      '<>'
                                                                                                  ), '><', ''
                                                                                       ), '<>', ' '
                                                                            ), ' ', '.'
                                                                 )
                                                         )
                                                      - LEN(REPLACE(
                                                                       REPLACE(
                                                                                  REPLACE(
                                                                                             REPLACE(
                                                                                                        REPLACE(
                                                                                                                   REPLACE(
                                                                                                                              REPLACE(
                                                                                                                                         tc.employeeName,
                                                                                                                                         '.',
                                                                                                                                         ''
                                                                                                                                     ),
                                                                                                                              ',',
                                                                                                                              ' '
                                                                                                                          ),
                                                                                                                   ' ',
                                                                                                                   '<>'
                                                                                                               ), '><',
                                                                                                        ''
                                                                                                    ), '<>', ' '
                                                                                         ), ' ', '.'
                                                                              ), '.', ''
                                                                   )
                                                           )
                                                  ), ' ',
                                         PARSENAME(
                                                      REPLACE(
                                                                 REPLACE(
                                                                            REPLACE(
                                                                                       REPLACE(
                                                                                                  REPLACE(
                                                                                                             REPLACE(
                                                                                                                        tc.employeeName,
                                                                                                                        '.',
                                                                                                                        ''
                                                                                                                    ),
                                                                                                             ',', ' '
                                                                                                         ), ' ', '<>'
                                                                                              ), '><', ''
                                                                                   ), '<>', ' '
                                                                        ), ' ', '.'
                                                             ),
                                                      LEN(REPLACE(
                                                                     REPLACE(
                                                                                REPLACE(
                                                                                           REPLACE(
                                                                                                      REPLACE(
                                                                                                                 REPLACE(
                                                                                                                            tc.employeeName,
                                                                                                                            '.',
                                                                                                                            ''
                                                                                                                        ),
                                                                                                                 ',',
                                                                                                                 ' '
                                                                                                             ), ' ',
                                                                                                      '<>'
                                                                                                  ), '><', ''
                                                                                       ), '<>', ' '
                                                                            ), ' ', '.'
                                                                 )
                                                         )
                                                      - LEN(REPLACE(
                                                                       REPLACE(
                                                                                  REPLACE(
                                                                                             REPLACE(
                                                                                                        REPLACE(
                                                                                                                   REPLACE(
                                                                                                                              REPLACE(
                                                                                                                                         tc.employeeName,
                                                                                                                                         '.',
                                                                                                                                         ''
                                                                                                                                     ),
                                                                                                                              ',',
                                                                                                                              ' '
                                                                                                                          ),
                                                                                                                   ' ',
                                                                                                                   '<>'
                                                                                                               ), '><',
                                                                                                        ''
                                                                                                    ), '<>', ' '
                                                                                         ), ' ', '.'
                                                                              ), '.', ''
                                                                   )
                                                           ) - 1
                                                  ), ' ',
                                         PARSENAME(
                                                      REPLACE(
                                                                 REPLACE(
                                                                            REPLACE(
                                                                                       REPLACE(
                                                                                                  REPLACE(
                                                                                                             REPLACE(
                                                                                                                        tc.employeeName,
                                                                                                                        '.',
                                                                                                                        ''
                                                                                                                    ),
                                                                                                             ',', ' '
                                                                                                         ), ' ', '<>'
                                                                                              ), '><', ''
                                                                                   ), '<>', ' '
                                                                        ), ' ', '.'
                                                             ),
                                                      LEN(REPLACE(
                                                                     REPLACE(
                                                                                REPLACE(
                                                                                           REPLACE(
                                                                                                      REPLACE(
                                                                                                                 REPLACE(
                                                                                                                            tc.employeeName,
                                                                                                                            '.',
                                                                                                                            ''
                                                                                                                        ),
                                                                                                                 ',',
                                                                                                                 ' '
                                                                                                             ), ' ',
                                                                                                      '<>'
                                                                                                  ), '><', ''
                                                                                       ), '<>', ' '
                                                                            ), ' ', '.'
                                                                 )
                                                         )
                                                      - LEN(REPLACE(
                                                                       REPLACE(
                                                                                  REPLACE(
                                                                                             REPLACE(
                                                                                                        REPLACE(
                                                                                                                   REPLACE(
                                                                                                                              REPLACE(
                                                                                                                                         tc.employeeName,
                                                                                                                                         '.',
                                                                                                                                         ''
                                                                                                                                     ),
                                                                                                                              ',',
                                                                                                                              ' '
                                                                                                                          ),
                                                                                                                   ' ',
                                                                                                                   '<>'
                                                                                                               ), '><',
                                                                                                        ''
                                                                                                    ), '<>', ' '
                                                                                         ), ' ', '.'
                                                                              ), '.', ''
                                                                   )
                                                           ) - 2
                                                  )
                                     )
                              )
            FROM
                #timecard_details tc
            WHERE
                tc.lastName IS NULL
                AND tc.isfirstlastname = 0;

            UPDATE
                tc
            SET
                tc.firstName = PARSENAME(
                                            REPLACE(
                                                       REPLACE(
                                                                  REPLACE(
                                                                             REPLACE(
                                                                                        REPLACE(
                                                                                                   REPLACE(
                                                                                                              tc.employeeName,
                                                                                                              '.', ''
                                                                                                          ), ',', ' '
                                                                                               ), ' ', '<>'
                                                                                    ), '><', ''
                                                                         ), '<>', ' '
                                                              ), ' ', '.'
                                                   ),
                                            LEN(REPLACE(
                                                           REPLACE(
                                                                      REPLACE(
                                                                                 REPLACE(
                                                                                            REPLACE(
                                                                                                       REPLACE(
                                                                                                                  tc.employeeName,
                                                                                                                  '.',
                                                                                                                  ''
                                                                                                              ), ',',
                                                                                                       ' '
                                                                                                   ), ' ', '<>'
                                                                                        ), '><', ''
                                                                             ), '<>', ' '
                                                                  ), ' ', '.'
                                                       )
                                               )
                                            - LEN(REPLACE(
                                                             REPLACE(
                                                                        REPLACE(
                                                                                   REPLACE(
                                                                                              REPLACE(
                                                                                                         REPLACE(
                                                                                                                    REPLACE(
                                                                                                                               tc.employeeName,
                                                                                                                               '.',
                                                                                                                               ''
                                                                                                                           ),
                                                                                                                    ',',
                                                                                                                    ' '
                                                                                                                ), ' ',
                                                                                                         '<>'
                                                                                                     ), '><', ''
                                                                                          ), '<>', ' '
                                                                               ), ' ', '.'
                                                                    ), '.', ''
                                                         )
                                                 ) + 1
                                        )
            FROM
                #timecard_details tc
            WHERE
                tc.firstName IS NULL
                AND tc.isfirstlastname = 0;

            UPDATE
                    tc
            SET
                    tc.projectEmployeeId = NULL
            FROM
                    #timecard_details           tc
                JOIN
                    CapsPay.Em_Project_Employee projemp
                        ON tc.projectEmployeeId = projemp.Project_Employee_Id
            WHERE
                    tc.contractId != projemp.Contract_Id;

            INSERT INTO CapsPay.Em_Employee
                (
                    Client_Id,
                    Last_Name,
                    First_Name,
                    Ssn,
                    Wcomp_Type_Code,
                    Am_Employee_Num,
                    Email,
                    Suta_State,
                    Is_Corp_Ind,
                    Is_Deleted,
                    Update_Count,
                    Updated_On,
                    Updated_By,
                    Eor_Employee_Id,
                    Source,
                    Is_Draft,
					Client_Employee_Alternate_Id
                )
                        SELECT DISTINCT
                               tc.clientId                           AS Client_Id,
                               tc.lastName                           AS Last_Name,
                               tc.firstName                          AS First_Name,
                               tc.ssn                                AS Ssn,
                               'Crew'                                AS Wcomp_Type_Code,
                               tc.ssn                                AS Am_Employee_Num,
                               NULL                                  AS Email,
                               NULL                                  AS Suta_State,
                               IIF(tc.loanOutName IS NOT NULL, 1, 0) AS Is_Corp_Ind,
                               0                                     AS Is_Deleted,
                               0                                     AS Update_Count,
                               GETDATE()                             AS Updated_On,
                               ISNULL(tc.updateUser, @P_User_Id)     AS Updated_By,
                               tc.eorEmployeeId                      AS Eor_Employee_Id,
                               tc.source                             AS Source,
                               1                                     AS Is_Draft,
							   eec.Client_Employee_Alternate_Id
                        FROM
                               #timecard_details tc
							   inner join capspay.Eo_Eor_Employee_Client eec 
							                on eec.eor_employee_id=tc.eorEmployeeId
							                  and eec.client_id=tc.clientId 
				                               and eec.is_deleted=0
																   
                        WHERE
                               tc.employeeId IS NULL;

            UPDATE
                    tc
            SET
                    tc.employeeId = cl_emp.Employee_Id
            FROM
                    #timecard_details   tc
                JOIN
                    CapsPay.Em_Employee cl_emp
                        ON cl_emp.Ssn = tc.ssn
                           AND cl_emp.Is_Draft = 1
                           AND cl_emp.Is_Deleted = 0
                           AND ISNULL(tc.ssn, '') != '';

            UPDATE
                    tc
            SET
                    tc.employeeId = cl_emp.Employee_Id
            FROM
                    #timecard_details   tc
                JOIN
                    CapsPay.Em_Employee cl_emp
                        ON cl_emp.Last_Name = tc.lastName
                           AND cl_emp.First_Name = tc.firstName
                           AND cl_emp.Client_Id = tc.clientId
                           AND cl_emp.Is_Draft = 1
                           AND cl_emp.Is_Deleted = 0
            WHERE
                    ISNULL(tc.ssn, '') = ''
                    AND tc.employeeId IS NULL;




            UPDATE
                    proj_emp
            SET
                    proj_emp.Project_Id = tc.projectId,
                    proj_emp.Employee_Id = tc.employeeId,
                    proj_emp.Contract_Id = tc.contractId,
                    proj_emp.Union_Contract_Id = tc.unionContractId,
                    proj_emp.Schedule_Id = tc.scheduleId,
                    proj_emp.Updated_On = GETDATE(),
                    proj_emp.Updated_By = tc.updateUser,
                    proj_emp.Source = tc.source
            FROM
                    #timecard_details           tc
                JOIN
                    CapsPay.Em_Project_Employee proj_emp
                        ON proj_emp.Employee_Id = tc.employeeId
                           AND proj_emp.Project_Id = tc.projectId
                           AND proj_emp.Is_Deleted = 0
            WHERE
                    proj_emp.Is_Draft = 1
                    AND tc.projectEmployeeId IS NOT NULL;


            --	 UPDATE tc
            --SET tc.hireLocationId = ISNULL(hire_loc.Hire_Location_Id, proj_emp.Hire_Location_Id)
            --FROM #timecard_details tc
            --    JOIN CapsPay.Em_Project_Employee proj_emp
            --        ON proj_emp.Employee_Id = tc.employeeId
            --           AND proj_emp.Project_Id = tc.projectId
            --           AND proj_emp.Is_Deleted = 0
            --    INNER JOIN CapsPay.Em_Employee ee
            --        ON tc.employeeId = ee.Employee_Id
            --           AND ee.Is_Deleted = 0
            --    LEFT JOIN CapsPay.Su_Hire_Location hire_loc
            --        ON hire_loc.Hire_Location_Id = proj_emp.Hire_Location_Id
            --           AND hire_loc.Is_Deleted = 0
            --WHERE tc.hireLocationId IS NULL;


            --UPDATE tc
            --SET tc.hireLocationId = hire_loc.Hire_Location_Id
            -- FROM #timecard_details tc
            --    JOIN CapsPay.Su_Hire_Location hire_loc
            --        ON tc.locationCode = hire_loc.Hire_Location_Code
            --WHERE hire_loc.Is_Deleted = 0
            --      AND tc.hireLocationId IS NULL;

            INSERT INTO CapsPay.Em_Project_Employee
                (
                    Project_Id,
                    Employee_Id,
                    Contract_Id,
                    Union_Contract_Id,
                    Schedule_Id,
                    Hire_Location_Id,
                    Wcomp_Type_Code,
                    Is_On_Producer_Week,
                    Is_Overtime_Exempt,
                    Is_Restrict_To_8_Per_Day,
                    Is_Allow_Pay_Below_Scale,
                    Accrual_Paid_Unworked_Hol,
                    Card_Number,
                    Is_Active,
                    Is_Pay_Expense_Sep_Check,
                    Is_Deleted,
                    Update_Count,
                    Updated_On,
                    Updated_By,
                    Department_Id,
                    Source,
                    Notes,
                    Agent_Id,
                    Is_Pay_To_Agent,
                    Agent_Num,
                    Is_Draft
                )
                        SELECT DISTINCT
                               tc.projectId                      AS Project_Id,
                               tc.employeeId                     AS Employee_Id,
                               tc.contractId                     AS Contract_Id,
                               tc.unionContractId                AS Union_Contract_Id,
                               tc.scheduleId                     AS Schedule_Id,
                               tc.hireLocationId                 AS Hire_Location_Id,
                               'Crew'                            AS Wcomp_Type_Code,
                               0                                 AS Is_On_Producer_Week,
                               0                                 AS Is_Overtime_Exempt,
                               0                                 AS Is_Restrict_To_8_Per_Day,
                               0                                 AS Is_Allow_Pay_Below_Scale,
                               NULL                              AS Accrual_Paid_Unworked_Hol,
                               NULL                              AS Card_Number,
                               1                                 AS Is_Active,
                               0                                 AS Is_Pay_Expense_Sep_Check,
                               0                                 AS Is_Deleted,
                               0                                 AS Update_Count,
                               GETDATE()                         AS Updated_On,
                               ISNULL(tc.updateUser, @P_User_Id) AS Updated_By,
                               NULL                              AS Department_Id,
                               tc.source                         AS Source,
                               NULL                              AS Notes,
                               NULL                              AS Agent_Id,
                               0                                 AS Is_Pay_To_Agent,
                               NULL                              AS Agent_Num,
                               1                                 AS Is_Draft
                        FROM
                               #timecard_details tc
                        WHERE
                               tc.projectEmployeeId IS NULL;

            UPDATE
                    tc
            SET
                    tc.projectEmployeeId = proj_emp.Project_Employee_Id
            FROM
                    #timecard_details           tc
                JOIN
                    CapsPay.Em_Project_Employee proj_emp
                        ON proj_emp.Employee_Id = tc.employeeId
                           AND proj_emp.Project_Id = tc.projectId
                           AND proj_emp.Is_Deleted = 0
            WHERE
                    proj_emp.Is_Draft = 1
                    AND tc.projectEmployeeId IS NULL;

            UPDATE
                    occ
            SET
                    occ.Pay_Rate = tc.negotiationRate,
                    occ.Distant_Pay_Rate = 0,
                    occ.Rate_Units = tc.rateUnit,
                    occ.Hourly_Pay_Rate = tc.hourlyPayRate,
                    occ.Distant_Hourly_Pay_Rate = 0,
                    occ.Is_Pay_Premium_Ot = tc.isPayPremiumOt,
                    occ.Ot_Premium_Based_On = 0,
                    occ.Distant_Ot_Premium_Based_On = 0,
                    occ.Hourly_Ot_Rate = tc.hourlyOTRate,
                    occ.Distant_Hourly_Ot_Rate = 0,
                    occ.Min_Call_Hrs = 0,
                    occ.Guarantee_Hours = tc.guaranteeHours,
                    occ.Distant_Guarantee_Hours = 0,
                    occ.Guarantee_Days = ISNULL(tc.guaranteeDays, 0),
                    occ.Distant_Guarantee_Days = 0,
                    occ.Prod_Fee = 0,
                    occ.Distant_Prod_Fee = 0,
                    occ.Prod_Fee_Cap = 0,
                    occ.Distant_Prod_Fee_Cap = 0,
                    occ.Prod_Fee_Units = 0,
                    occ.Tk1_Default = NULL,
                    occ.Tk2_Default = NULL,
                    occ.Tk3_Default = NULL,
                    occ.Tk4_Default = NULL,
                    occ.Tk5_Default = NULL,
                    occ.Tk6_Default = NULL,
                    occ.Tk7_Default = NULL,
                    occ.Tk8_Default = NULL,
                    occ.Tk9_Default = NULL,
                    occ.Tk10_Default = NULL,
                    occ.Distant_Tk1_Default = NULL,
                    occ.Distant_Tk2_Default = NULL,
                    occ.Distant_Tk3_Default = NULL,
                    occ.Distant_Tk4_Default = NULL,
                    occ.Distant_Tk5_Default = NULL,
                    occ.Distant_Tk6_Default = NULL,
                    occ.Distant_Tk7_Default = NULL,
                    occ.Distant_Tk8_Default = NULL,
                    occ.Distant_Tk9_Default = NULL,
                    occ.Distant_Tk10_Default = NULL,
                    occ.Is_Deleted = 0,
                    occ.Update_Count = occ.Update_Count + 1,
                    occ.Updated_On = GETDATE(),
                    occ.Updated_By = ISNULL(tc.updateUser, @P_User_Id)
            FROM
                    CapsPay.Em_Occupation       occ
                JOIN
                    #timecard_details           tc
                        ON occ.Project_Employee_Id = tc.projectEmployeeId
                           AND occ.Schedule_Occupation_Id = tc.contractUnionScheduleOccupationId
                JOIN
                    CapsPay.Em_Project_Employee proj_emp
                        ON proj_emp.Employee_Id = tc.employeeId
                           AND proj_emp.Project_Id = tc.projectId
                           AND proj_emp.Is_Deleted = 0
            WHERE
                    occ.Is_Deleted = 0
                    AND tc.projectEmployeeId IS NOT NULL
                    AND tc.contractUnionScheduleOccupationId IS NOT NULL;

            -- Assuming @P_User_Id is a parameter you pass in

            UPDATE
                    occ
            SET
                    occ.Pay_Rate = ISNULL(tc.dmnegotiationRate, tc.negotiationRate),
                    occ.Distant_Pay_Rate = 0,
                    occ.Rate_Units = tc.rateUnit,
                    occ.Hourly_Pay_Rate = tc.hourlyPayRate,
                    occ.Distant_Hourly_Pay_Rate = 0,
                    occ.Is_Pay_Premium_Ot = tc.isPayPremiumOt,
                    occ.Ot_Premium_Based_On = 0,
                    occ.Distant_Ot_Premium_Based_On = 0,
                    occ.Hourly_Ot_Rate = tc.hourlyOTRate,
                    occ.Distant_Hourly_Ot_Rate = 0,
                    occ.Min_Call_Hrs = 0,
                    occ.Guarantee_Hours = ISNULL(tc.dmguaranteeHours, tc.guaranteeHours),
                    occ.Distant_Guarantee_Hours = 0,
                    occ.Guarantee_Days = ISNULL(tc.guaranteeDays, 0),
                    occ.Distant_Guarantee_Days = 0,
                    occ.Prod_Fee = 0,
                    occ.Distant_Prod_Fee = 0,
                    occ.Prod_Fee_Cap = 0,
                    occ.Distant_Prod_Fee_Cap = 0,
                    occ.Prod_Fee_Units = 0,
                    occ.Tk1_Default = NULL,
                    occ.Tk2_Default = NULL,
                    occ.Tk3_Default = NULL,
                    occ.Tk4_Default = NULL,
                    occ.Tk5_Default = NULL,
                    occ.Tk6_Default = NULL,
                    occ.Tk7_Default = NULL,
                    occ.Tk8_Default = NULL,
                    occ.Tk9_Default = NULL,
                    occ.Tk10_Default = NULL,
                    occ.Distant_Tk1_Default = NULL,
                    occ.Distant_Tk2_Default = NULL,
                    occ.Distant_Tk3_Default = NULL,
                    occ.Distant_Tk4_Default = NULL,
                    occ.Distant_Tk5_Default = NULL,
                    occ.Distant_Tk6_Default = NULL,
                    occ.Distant_Tk7_Default = NULL,
                    occ.Distant_Tk8_Default = NULL,
                    occ.Distant_Tk9_Default = NULL,
                    occ.Distant_Tk10_Default = NULL,
                    occ.Is_Deleted = 0,
                    occ.Update_Count = occ.Update_Count + 1,
                    occ.Updated_On = GETDATE(),
                    occ.Updated_By = ISNULL(tc.updateUser, @P_User_Id)
            FROM
                    CapsPay.Em_Occupation       occ
                JOIN
                    #timecard_details           tc
                        ON occ.Project_Employee_Id = tc.projectEmployeeId
                           AND occ.Schedule_Occupation_Id = tc.dayContractUnionScheduleOccupationId
                JOIN
                    CapsPay.Em_Project_Employee proj_emp
                        ON proj_emp.Employee_Id = tc.employeeId
                           AND proj_emp.Project_Id = tc.projectId
                           AND proj_emp.Is_Deleted = 0
            WHERE
                    occ.Is_Deleted = 0
                    AND tc.projectEmployeeId IS NOT NULL
                    AND tc.dayContractUnionScheduleOccupationId IS NOT NULL;



            INSERT INTO CapsPay.Em_Occupation
                (
                    Project_Employee_Id,
                    Schedule_Occupation_Id,
                    Effective_Date,
                    Pay_Rate,
                    Distant_Pay_Rate,
                    Rate_Units,
                    Hourly_Pay_Rate,
                    Distant_Hourly_Pay_Rate,
                    Is_Pay_Premium_Ot,
                    Ot_Premium_Based_On,
                    Distant_Ot_Premium_Based_On,
                    Hourly_Ot_Rate,
                    Distant_Hourly_Ot_Rate,
                    Min_Call_Hrs,
                    Guarantee_Hours,
                    Distant_Guarantee_Hours,
                    Guarantee_Days,
                    Distant_Guarantee_Days,
                    Prod_Fee,
                    Distant_Prod_Fee,
                    Prod_Fee_Cap,
                    Distant_Prod_Fee_Cap,
                    Prod_Fee_Units,
                    Tk1_Default,
                    Tk2_Default,
                    Tk3_Default,
                    Tk4_Default,
                    Tk5_Default,
                    Tk6_Default,
                    Tk7_Default,
                    Tk8_Default,
                    Tk9_Default,
                    Tk10_Default,
                    Distant_Tk1_Default,
                    Distant_Tk2_Default,
                    Distant_Tk3_Default,
                    Distant_Tk4_Default,
                    Distant_Tk5_Default,
                    Distant_Tk6_Default,
                    Distant_Tk7_Default,
                    Distant_Tk8_Default,
                    Distant_Tk9_Default,
                    Distant_Tk10_Default,
                    Is_Deleted,
                    Update_Count,
                    Updated_On,
                    Updated_By
                )
                        SELECT  DISTINCT
                                tc.projectEmployeeId                 AS Project_Employee_Id,
                                tc.contractUnionScheduleOccupationId AS Schedule_Occupation_Id,
                                GETDATE()                            AS Effective_Date,
                                tc.negotiationRate                   AS Pay_Rate,
                                0                                    AS Distant_Pay_Rate,
                                tc.rateUnit                          AS Rate_Units,
                                tc.hourlyPayRate                     AS Hourly_Pay_Rate,
                                0                                    AS Distant_Hourly_Pay_Rate,
                                tc.isPayPremiumOt                    AS Is_Pay_Premium_Ot,
                                0                                    AS Ot_Premium_Based_On,
                                0                                    AS Distant_Ot_Premium_Based_On,
                                tc.hourlyOTRate                      AS Hourly_Ot_Rate,
                                0                                    AS Distant_Hourly_Ot_Rate,
                                0                                    AS Min_Call_Hrs,
                                tc.guaranteeHours                    AS Guarantee_Hours,
                                0                                    AS Distant_Guarantee_Hours,
                                ISNULL(tc.guaranteeDays, 0)          AS Guarantee_Days,
                                0                                    AS Distant_Guarantee_Days,
                                0                                    AS Prod_Fee,
                                0                                    AS Distant_Prod_Fee,
                                0                                    AS Prod_Fee_Cap,
                                0                                    AS Distant_Prod_Fee_Cap,
                                0                                    AS Prod_Fee_Units,
                                NULL                                 AS Tk1_Default,
                                NULL                                 AS Tk2_Default,
                                NULL                                 AS Tk3_Default,
                                NULL                                 AS Tk4_Default,
                                NULL                                 AS Tk5_Default,
                                NULL                                 AS Tk6_Default,
                                NULL                                 AS Tk7_Default,
                                NULL                                 AS Tk8_Default,
                                NULL                                 AS Tk9_Default,
                                NULL                                 AS Tk10_Default,
                                NULL                                 AS Distant_Tk1_Default,
                                NULL                                 AS Distant_Tk2_Default,
                                NULL                                 AS Distant_Tk3_Default,
                                NULL                                 AS Distant_Tk4_Default,
                                NULL                                 AS Distant_Tk5_Default,
                                NULL                                 AS Distant_Tk6_Default,
                                NULL                                 AS Distant_Tk7_Default,
                                NULL                                 AS Distant_Tk8_Default,
                                NULL                                 AS Distant_Tk9_Default,
                                NULL                                 AS Distant_Tk10_Default,
                                0                                    AS Is_Deleted,
                                0                                    AS Update_Count,
                                GETDATE()                            AS Updated_On,
                                ISNULL(tc.updateUser, @P_User_Id)    AS Updated_By
                        FROM
                                #timecard_details           tc
                            JOIN
                                CapsPay.Em_Project_Employee proj_emp
                                    ON proj_emp.Employee_Id = tc.employeeId
                                       AND proj_emp.Project_Id = tc.projectId
                                       AND proj_emp.Is_Deleted = 0
                        WHERE
                                tc.projectEmployeeId IS NOT NULL
                                AND tc.contractUnionScheduleOccupationId IS NOT NULL
                                -- AND proj_emp.Is_Draft = 1
                                AND NOT EXISTS
                            (
                                SELECT
                                    1
                                FROM
                                    CapsPay.Em_Occupation occ
                                WHERE
                                    occ.Project_Employee_Id = tc.projectEmployeeId
                                    AND occ.Schedule_Occupation_Id = tc.contractUnionScheduleOccupationId
                                    AND occ.Is_Deleted = 0
                            );


            INSERT INTO CapsPay.Em_Occupation
                (
                    Project_Employee_Id,
                    Schedule_Occupation_Id,
                    Effective_Date,
                    Pay_Rate,
                    Distant_Pay_Rate,
                    Rate_Units,
                    Hourly_Pay_Rate,
                    Distant_Hourly_Pay_Rate,
                    Is_Pay_Premium_Ot,
                    Ot_Premium_Based_On,
                    Distant_Ot_Premium_Based_On,
                    Hourly_Ot_Rate,
                    Distant_Hourly_Ot_Rate,
                    Min_Call_Hrs,
                    Guarantee_Hours,
                    Distant_Guarantee_Hours,
                    Guarantee_Days,
                    Distant_Guarantee_Days,
                    Prod_Fee,
                    Distant_Prod_Fee,
                    Prod_Fee_Cap,
                    Distant_Prod_Fee_Cap,
                    Prod_Fee_Units,
                    Tk1_Default,
                    Tk2_Default,
                    Tk3_Default,
                    Tk4_Default,
                    Tk5_Default,
                    Tk6_Default,
                    Tk7_Default,
                    Tk8_Default,
                    Tk9_Default,
                    Tk10_Default,
                    Distant_Tk1_Default,
                    Distant_Tk2_Default,
                    Distant_Tk3_Default,
                    Distant_Tk4_Default,
                    Distant_Tk5_Default,
                    Distant_Tk6_Default,
                    Distant_Tk7_Default,
                    Distant_Tk8_Default,
                    Distant_Tk9_Default,
                    Distant_Tk10_Default,
                    Is_Deleted,
                    Update_Count,
                    Updated_On,
                    Updated_By
                )
                        SELECT  DISTINCT
                                tc.projectEmployeeId                    AS Project_Employee_Id,
                                tc.dayContractUnionScheduleOccupationId AS Schedule_Occupation_Id,
                                GETDATE()                               AS Effective_Date,
                                tc.negotiationRate                      AS Pay_Rate,
                                0                                       AS Distant_Pay_Rate,
                                tc.rateUnit                             AS Rate_Units,
                                tc.hourlyPayRate                        AS Hourly_Pay_Rate,
                                0                                       AS Distant_Hourly_Pay_Rate,
                                tc.isPayPremiumOt                       AS Is_Pay_Premium_Ot,
                                0                                       AS Ot_Premium_Based_On,
                                0                                       AS Distant_Ot_Premium_Based_On,
                                tc.hourlyOTRate                         AS Hourly_Ot_Rate,
                                0                                       AS Distant_Hourly_Ot_Rate,
                                0                                       AS Min_Call_Hrs,
                                tc.guaranteeHours                       AS Guarantee_Hours,
                                0                                       AS Distant_Guarantee_Hours,
                                ISNULL(tc.guaranteeDays, 0)             AS Guarantee_Days,
                                0                                       AS Distant_Guarantee_Days,
                                0                                       AS Prod_Fee,
                                0                                       AS Distant_Prod_Fee,
                                0                                       AS Prod_Fee_Cap,
                                0                                       AS Distant_Prod_Fee_Cap,
                                0                                       AS Prod_Fee_Units,
                                NULL                                    AS Tk1_Default,
                                NULL                                    AS Tk2_Default,
                                NULL                                    AS Tk3_Default,
                                NULL                                    AS Tk4_Default,
                                NULL                                    AS Tk5_Default,
                                NULL                                    AS Tk6_Default,
                                NULL                                    AS Tk7_Default,
                                NULL                                    AS Tk8_Default,
                                NULL                                    AS Tk9_Default,
                                NULL                                    AS Tk10_Default,
                                NULL                                    AS Distant_Tk1_Default,
                                NULL                                    AS Distant_Tk2_Default,
                                NULL                                    AS Distant_Tk3_Default,
                                NULL                                    AS Distant_Tk4_Default,
                                NULL                                    AS Distant_Tk5_Default,
                                NULL                                    AS Distant_Tk6_Default,
                                NULL                                    AS Distant_Tk7_Default,
                                NULL                                    AS Distant_Tk8_Default,
                                NULL                                    AS Distant_Tk9_Default,
                                NULL                                    AS Distant_Tk10_Default,
                                0                                       AS Is_Deleted,
                                0                                       AS Update_Count,
                                GETDATE()                               AS Updated_On,
                                ISNULL(tc.updateUser, @P_User_Id)       AS Updated_By
                        FROM
                                #timecard_details           tc
                            JOIN
                                CapsPay.Em_Project_Employee proj_emp
                                    ON proj_emp.Employee_Id = tc.employeeId
                                       AND proj_emp.Project_Id = tc.projectId
                                       AND proj_emp.Is_Deleted = 0
                        WHERE
                                tc.projectEmployeeId IS NOT NULL
                                AND tc.dayContractUnionScheduleOccupationId IS NOT NULL
                                AND NOT EXISTS
                            (
                                SELECT
                                    1
                                FROM
                                    CapsPay.Em_Occupation occ
                                WHERE
                                    occ.Project_Employee_Id = tc.projectEmployeeId
                                    AND occ.Schedule_Occupation_Id = tc.dayContractUnionScheduleOccupationId
                                    AND occ.Is_Deleted = 0
                            );




            UPDATE
                    tc
            SET
                    tc.occupationId = OCC.Occupation_Id
            FROM
                    #timecard_details     tc
                JOIN
                    CapsPay.Em_Occupation OCC
                        ON OCC.Project_Employee_Id = tc.projectEmployeeId
                           AND OCC.Schedule_Occupation_Id = tc.contractUnionScheduleOccupationId
                           AND OCC.Is_Deleted = 0;

            UPDATE
                    tc
            SET
                    tc.dayOccupationId = occ.Occupation_Id
            FROM
                    #timecard_details     tc
                JOIN
                    CapsPay.Em_Occupation occ
                        ON tc.projectEmployeeId = occ.Project_Employee_Id
                           AND tc.dayContractUnionScheduleOccupationId = occ.Schedule_Occupation_Id
                           AND occ.Is_Deleted = 0;



            BEGIN TRY
                BEGIN TRANSACTION timecard;

                INSERT INTO CapsPay.Tc_Timecard_Header
                    (
                        Location_Id,
                        Project_Location_Id,
                        Client_Prod_Job_Num_Id,
                        Created_By,
                        Start_Of_Week,
                        Contract_Id,
                        Is_No_Pension,
                        Occupation_Id,
                        Pay_Rate,
                        Rate_Units,
                        Hourly_Pay_Rate,
                        Is_Pay_Premium_Ot,
                        Ot_Premium_Based_On,
                        Hourly_Ot_Rate,
                        Prior_Period_Work_Days,
                        Is_Override_Consec_Days,
                        Guarantee_Hours,
                        Guarantee_Days,
                        Min_Call_Hrs,
                        Is_Payout_Holiday,
                        Is_Payout_Vacation,
                        Is_Payout_Ot_Only,
                        Is_Payout_St_Only,
                        Total_Gross,
                        Total_Expenses,
                        Total_Otherpay,
                        Estimated_Gross,
                        Pay_Freq,
                        Voucher_Number,
                        Is_New_Commercial,
                        Hire_Location_Id,
                        Is_Allow_Partial_Work_Week,
                        Pay_Sheet_Id,
                        Is_Deductions_Calced,
                        Is_Fringes_Calced,
                        Is_Deleted,
                        Update_Count,
                        Updated_On,
                        Updated_By,
                        Batch_Id,
                        Project_Employee_Id,
                        Eor_Employee_Id,
                        Timecard_Header_Adjusted_From_Id,
                        Is_Reduce_Fwt_To_Avoid_Recoup,
                        Is_Reduce_Swt_To_Avoid_Recoup,
                        Resident_Geocode,
                        Work_Period_D,
                        Work_Period_W,
                        Work_Period_Bw,
                        Work_Period_Sm,
                        Work_Period_M,
                        Work_Period_Q,
                        Work_Period_Sa,
                        Work_Period_A,
                        Check_Memo,
                        Is_Flagged,
                        Is_Cfwt_Exempt,
                        Is_Sick_Time_Accrual,
                        Union_Local_Id,
                        Timecard_Type_Id,
                        Prev_Timecard_Type_Id,
                        Is_Calc_Error,
                        Timecard_Header_Overriden_From_Id,
                        Is_Sick_Time_Processed,
                        Created_On,
                        Is_Auto,
                        Tc_Automation_Tracking_Id,
                        Tc_Doc_Page_Num,
                        Ssn,
                        First_Name,
                        Last_Name,
                        Source,
						Payroll_Source
                    )
                            SELECT
                                    MAX(locationId)                           AS Location_Id,
                                    MAX(projectLocationID)                    AS Project_Location_Id,
                                    NULL                                      AS Client_Prod_Job_Num_Id,
                                    MAX(updatedBy)                            AS Created_By,
                                    startOfWeek                               AS Start_Of_Week,
                                    tc.contractId                             AS Contract_Id,
                                    0                                         AS Is_No_Pension,
                                    MAX(occupationId)                         AS Occupation_Id,
                                    MAX(negotiationRate)                      AS Pay_Rate,
                                    MAX(tc.rateUnit)                          AS Rate_Units,
                                    MAX(hourlyPayRate)                        AS Hourly_Pay_Rate,
                                    MAX(CONVERT(INT, tc.isPayPremiumOt))      AS Is_Pay_Premium_Ot,
                                    0                                         AS Ot_Premium_Based_On,
                                    0                                         AS Hourly_Ot_Rate,
                                    NULL                                      AS Prior_Period_Work_Days,
                                    0                                         AS Is_Override_Consec_Days,
                                    MAX(guaranteeHours)                       AS Guarantee_Hours,
                                    MAX(guaranteeDays)                        AS Guarantee_Days,
                                    MAX(minimumCallHours)                     AS Min_Call_Hrs,
                                    0                                         AS Is_Payout_Holiday,
                                    0                                         AS Is_Payout_Vacation,
                                    0                                         AS Is_Payout_Ot_Only,
                                    0                                         AS Is_Payout_St_Only,
                                    MAX(totalGross)                           AS Total_Gross,
                                    0                                         AS Total_Expenses,
                                    0                                         AS Total_Otherpay,
                                    MAX(estimatedGross)                       AS Estimated_Gross,
                                    NULL                                      AS Pay_Freq,
                                    NULL                                      AS Voucher_Number,
                                    0                                         AS Is_New_Commercial,
                                    MAX(hireLocationId)                       AS Hire_Location_Id,
                                    MAX(CONVERT(INT, isAllowPartialWorkWeek)) AS Is_Allow_Partial_Work_Week,
                                    NULL                                      AS Pay_Sheet_Id,
                                    MAX(CONVERT(INT, isDeductionCalculated))  AS Is_Deductions_Calced,
                                    0                                         AS Is_Fringes_Calced,
                                    MAX(CONVERT(INT, isdeleted))              AS Is_Deleted,
                                    MAX(updateCount)                          AS Update_Count,
                                    NULL                                      AS Updated_On,
                                    MAX(updatedBy)                            AS Updated_By,
                                    batchId                                   AS Batch_Id,
                                    MAX(projectEmployeeId)                    AS Project_Employee_Id,
                                    MAX(eorEmployeeId)                        AS Eor_Employee_Id,
                                    NULL                                      AS Timecard_Header_Adjusted_From_Id,
                                    0                                         AS Is_Reduce_Fwt_To_Avoid_Recoup,
                                    0                                         AS Is_Reduce_Swt_To_Avoid_Recoup,
                                    NULL                                      AS Resident_Geocode,
                                    NULL                                      AS Work_Period_D,
                                    NULL                                      AS Work_Period_W,
                                    NULL                                      AS Work_Period_Bw,
                                    NULL                                      AS Work_Period_Sm,
                                    NULL                                      AS Work_Period_M,
                                    NULL                                      AS Work_Period_Q,
                                    NULL                                      AS Work_Period_Sa,
                                    NULL                                      AS Work_Period_A,
                                    NULL                                      AS Check_Memo,
                                    0                                         AS Is_Flagged,
                                    ISNULL(tc.isCfwtExempt, 0)                AS Is_Cfwt_Exempt,
                                    0                                         AS Is_Sick_Time_Accrual,
                                    MAX(unionLocalId)                         AS Union_Local_Id,
                                    timecardTypeId                            AS Timecard_Type_Id,
                                    NULL                                      AS Prev_Timecard_Type_Id,
                                    MAX(CONVERT(INT, isErrored))              AS Is_Calc_Error,
                                    NULL                                      AS Timecard_Header_Overriden_From_Id,
                                    0                                         AS Is_Sick_Time_Processed,
                                    GETDATE()                                 AS Created_On,
                                    0                                         AS Is_Auto,
                                    timecardTrackingId                        AS Tc_Automation_Tracking_Id,
                                    MAX(tcDocumentPageNumbers)                AS Tc_Doc_Page_Num,
                                    tc.ssn                                    AS ssn,
                                    tc.firstName                              AS First_Name,
                                    tc.lastName                               AS Last_Name,
                                    LEFT(tc.source, 10),
									'FPS'
                            FROM
                                    #timecard_details     tc
                                LEFT JOIN
                                    CapsPay.Em_Occupation OCC
                                        ON OCC.Project_Employee_Id = tc.projectEmployeeId
                                           AND OCC.Schedule_Occupation_Id = tc.contractUnionScheduleOccupationId
                                           AND OCC.Is_Deleted = 0
                            WHERE
                                    tc.timecardHeaderId IS NULL
                            GROUP BY
                                    LEFT(tc.source, 10),
                                    tc.startOfWeek,
                                    tc.contractId,
                                    tc.batchId,
                                    tc.timecardTypeId,
                                    tc.timecardTrackingId,
                                    tc.ssn,
                                    tc.firstName,
                                    tc.lastName,
                                    tc.isCfwtExempt
                            ORDER BY
                                    Eor_Employee_Id,
                                    Project_Employee_Id,
                                    Start_Of_Week,
                                    Tc_Automation_Tracking_Id;


                UPDATE
                        tch
                SET
                        tch.Location_Id = tk.locationId,
                        tch.Project_Location_Id = tk.projectLocationID,
                        tch.Created_By = tk.updatedBy,
                        tch.Start_Of_Week = tk.startOfWeek,
                        tch.Contract_Id = tk.contractId,
                        tch.Occupation_Id = tk.occupationId,
                        tch.Pay_Rate = tk.negotiationRate,
                        tch.Rate_Units = tk.rateUnit,
                        -- tch.Hourly_Pay_Rate = tk.hourlyPayRate,
                        tch.Is_Pay_Premium_Ot = tk.isPayPremiumOt,
                        -- tch.Hourly_Ot_Rate = tk.hourlyOTRate,
                        tch.Guarantee_Hours = tk.guaranteeHours,
                        tch.Guarantee_Days = tk.guaranteeDays,
                        tch.Min_Call_Hrs = tk.minimumCallHours,
                        -- tch.Total_Gross = tch.Total_Gross,
                        -- tch.Estimated_Gross = tch.Estimated_Gross
                        tch.Hire_Location_Id = tk.hireLocationId,
                        tch.Is_Allow_Partial_Work_Week = tk.isAllowPartialWorkWeek,
                        tch.Is_Deductions_Calced = tk.isDeductionCalculated,
                        tch.Is_Deleted = tk.isdeleted,
                        -- tch.Update_Count = tk.updateCount,
                        tch.Updated_On = tk.updatedOn,
                        tch.Updated_By = tk.updatedBy,
                        tch.Batch_Id = tk.batchId,
                        tch.Project_Employee_Id = tk.projectEmployeeId,
                        tch.Eor_Employee_Id = tk.eorEmployeeId,
                        tch.Union_Local_Id = tk.unionLocalId,
                        tch.Timecard_Type_Id = tk.timecardTypeId,
                        tch.Is_Calc_Error = tk.isErrored,
                        --tch.Created_On = tk.updatedOn,
                        tch.Tc_Automation_Tracking_Id = tk.timecardTrackingId,
                        tch.Tc_Doc_Page_Num = tk.tcDocumentPageNumbers,
                        tch.Ssn = tk.ssn,
                        tch.First_Name = tk.firstName,
                        tch.Last_Name = tk.lastName
                FROM
                        CapsPay.Tc_Timecard_Header tch
                    JOIN
                        #timecard_details          tk
                            ON tk.timecardHeaderId = tch.Timecard_Header_Id
                               AND tch.Tc_Automation_Tracking_Id = tk.timecardTrackingId
                               AND tch.Batch_Id = tk.batchId
                               AND tch.Is_Deleted = 0
                WHERE
                        tk.timecardHeaderId IS NOT NULL;

                --UPDATE tk
                --SET tk.totalGross = tch.Total_Gross,tk.estimatedGross =tch.Estimated_Gross
                --FROM CapsPay.Tc_Timecard_Header tch
                --             JOIN #timecard_details tk
                --                 ON tk.timecardHeaderId = tch.Timecard_Header_Id
                --		AND tch.Tc_Automation_Tracking_Id = tk.timecardTrackingId
                --		AND tch.Batch_Id = tk.batchId
                --                    AND tch.Is_Deleted = 0
                --         WHERE tk.timecardHeaderId IS NOT NULL;

                UPDATE
                        tc
                SET
                        tc.timecardHeaderId = tch.Timecard_Header_Id
                FROM
                        #timecard_details          tc
                    JOIN
                        CapsPay.Tc_Timecard_Header tch
                            ON tch.Eor_Employee_Id = tc.eorEmployeeId
                               AND COALESCE(tc.ssn, tc.projectEmployeeId) = COALESCE(tch.Ssn, tch.Project_Employee_Id)
                               AND tc.timecardTrackingId = tch.Tc_Automation_Tracking_Id
                               AND tch.Is_Deleted = 0
                WHERE
                        tch.Batch_Id = tc.batchId
                        AND tc.timecardHeaderId IS NULL;

                UPDATE
                        pb
                SET
                        pb.Location_Id = ISNULL(tc.locationId, pb.Location_Id)
                FROM
                        CapsPay.Pa_Batch           pb
                    JOIN
                        #timecard_details          tc
                            ON pb.Batch_Id = tc.batchId
                    JOIN
                        CapsPay.Tc_Timecard_Header tch
                            ON tch.Eor_Employee_Id = tc.eorEmployeeId
                               AND COALESCE(tc.ssn, tc.projectEmployeeId) = COALESCE(tch.Ssn, tch.Project_Employee_Id)
                               AND tc.timecardTrackingId = tch.Tc_Automation_Tracking_Id
                               AND tch.Batch_Id = pb.Batch_Id
                WHERE
                        pb.Is_Deleted = 0
                        AND tch.Is_Deleted = 0;


                --		UPDATE tc
                --SET tc.timecardDayId = tcd.Timecard_Day_Id
                --FROM #timecard_details tc
                --    JOIN CapsPay.Tc_Timecard_Day tcd
                --        ON tc.timecardHeaderId = tcd.Timecard_Header_Id
                --           AND tcd.G_Date = tc.gridDate
                --           AND tcd.Is_Deleted = 0
                --WHERE tc.timecardHeaderId IS NOT NULL;

                /*update tcd1
        SET tcd1.isHoliday=0
        FROM #timecard_details tcd1
			where NOT EXISTS
			(select 1 
			from #timecard_details tcd 
			join CapsPay.Ax_Union_Holiday uh
			on tcd.contractId=uh.contract_id
			and tcd.unionLocalId=uh.union_local_id
			and uh.is_deleted=0
			  INNER JOIN CapsPay.Su_Holiday_Date hd
                    ON hd.Holiday_Def_Id = uh.Holiday_Def_Id
                       AND hd.Is_Deleted = 0
					   AND tcd.isHoliday=1 
					   WHERE tcd.gridDate=hd.holiday_date);*/

                INSERT INTO CapsPay.Tc_Timecard_Day
                    (
                        Timecard_Header_Id,
                        G_Grid_Index,
                        Tk1_Val,
                        Tk2_Val,
                        Tk3_Val,
                        Tk4_Val,
                        Tk5_Val,
                        Tk6_Val,
                        Tk7_Val,
                        Tk8_Val,
                        Tk9_Val,
                        Tk10_Val,
                        Location_Id,
                        Project_Location_Id,
                        Client_Prod_Job_Num_Id,
                        Occupation_Id,
                        Schedule_Occupation_Id,
                        G_Date,
                        G_Day_Of_Week,
                        G_Work_Day_Num,
                        Work_Status,
                        Pay_Rate,
                        Hourly_Pay_Rate,
                        Ot_Premium_Based_On,
                        Hourly_Ot_Rate,
                        G_Guarantee_Hours,
                        G_Is_Waive_Mp1,
                        G_Is_Waive_Mp2,
                        G_Is_Apply_Grace_Period_1,
                        G_Is_Apply_Grace_Period_2,
                        G_Is_Apply_Wrap_Period,
                        G_Is_Work,
                        G_Is_On_Prod,
                        G_Is_Idle,
                        G_Is_Holiday,
                        G_Is_Travel,
                        G_Work_Zone,
                        Travel_To_Leave,
                        Travel_To_Arrive,
                        G_Unpaid_Travel_Hours_To,
                        Sag_Makeup_Ward_To_In,
                        Sag_Makeup_Ward_To_Out,
                        G_Time_In,
                        G_Is_Ndb,
                        G_Is_Half_Day,
                        G_Time_Ndb_In,
                        G_Time_Ndb_Out,
                        G_Time_M1_Out,
                        G_Time_M1_In,
                        G_Is_Walking_M1,
                        G_Time_M2_Out,
                        G_Time_M2_In,
                        G_Is_Walking_M2,
                        G_Time_Set_Dismissal,
                        G_Time_Out,
                        G_Travel_Hours,
                        G_Unpaid_Travel_Hours_From,
                        Sag_Makeup_Ward_From_In,
                        Sag_Makeup_Ward_From_Out,
                        Travel_From_Leave,
                        Travel_From_Arrive,
                        Sag_Wardrobe,
                        Sag_Stunt_Adj,
                        Sag_Smoke_Pay,
                        Sag_Wet_Pay,
                        Sag_Nude_Pay,
                        OT_rule_name,
                        MP_rule_name,
                        CD_rule_name,
                        RV_rule_name,
                        COD_rule_name,
                        Rv_Hours,
                        Rv_Hours_Override,
                        NP_rule_name,
                        G_Is_Wet,
                        G_Is_Smoke,
                        G_Is_Dust,
                        G_Is_Snow,
                        G_Is_Wig,
                        G_Is_Makeup,
                        G_Is_Additional_Spot,
                        G_Is_Photodouble,
                        G_Is_Integration,
                        G_Is_Foreign_Use,
                        G_Bump,
                        G_Allowance,
                        G_Other_Adjustment,
                        G_Stunt_Adjustment,
                        Is_Day_Ended_In_Gold,
                        G_Pension_Hours,
                        Actual_Unpaid_Travel_Hours,
                        G_Is_Calc_Prod_Fee,
                        Unworked_Paid_Hrs,
                        Is_Wk_Tot_Include_Travel,
                        Venue_High_Hours,
                        Venue_High_Maint,
                        Venue_Construct_Hours,
                        Venue_Construct_Maint,
                        Venue_Rigging_Hours,
                        Venue_Rigging_Maint,
                        Venue_Loading_100,
                        Venue_Loading_150,
                        Venue_Loading_200,
                        Is_Truck_Loading_Bump,
                        Job_100,
                        Job_150,
                        Job_200,
                        G_Punch_Time_In,
                        G_Punch_Time_M1_Out,
                        G_Punch_Time_M1_In,
                        G_Punch_Time_Out,
                        Is_Venue_Meal_Paid,
                        Venue_Base_Maint_100,
                        Venue_Base_Maint_150,
                        Venue_Base_Maint_200,
                        Worked_1X_Hours,
                        Worked_All_Hours,
                        Paid_1X_Hours,
                        Paid_All_Hours,
                        Is_Hourcard_Day,
                        Is_Deleted,
                        Update_Count,
                        Updated_On,
                        Updated_By,
                        Sick_Or_Vacation,
                        Sick_Or_Vacation_Hrs,
                        Ot_Rule_Id,
                        Meal_Penalty_Id,
                        Hg_Consec_Day_Rule_Id,
                        Hg_Change_Of_Day_Rule_Id,
                        Hg_Rest_Violation_Rule_Id,
                        Night_Premium_Id,
                        G_Pension_Gross,
                        G_Pension_Units,
                        Is_Disallow_InOut_Times,
                        Spread_Of_Hours_Rule_Id,
                        SOH_Rule_Name
                    )
                            SELECT  DISTINCT
                                    tch.Timecard_Header_Id                                                                AS Timecard_Header_Id,
                                    gridIndex                                                                             AS G_Grid_Index,
                                    UPPER(tk1value)                                                                       AS Tk1_Val,
                                    UPPER(tk2value)                                                                       AS Tk2_Val,
                                    UPPER(tk3value)                                                                       AS Tk3_Val,
                                    UPPER(tk4value)                                                                       AS Tk4_Val,
                                    UPPER(tk5value)                                                                       AS Tk5_Val,
                                    UPPER(tk6value)                                                                       AS Tk6_Val,
                                    UPPER(tk7value)                                                                       AS Tk7_Val,
                                    UPPER(tk8value)                                                                       AS Tk8_Val,
                                    UPPER(tk9value)                                                                       AS Tk9_Val,
                                    UPPER(tk10value)                                                                      AS Tk10_Val,
                                    ISNULL(tc.timecardDetailsLocationId, tc.locationId)                                   AS Location_Id,
                                    ISNULL(tc.timecardDetailsprojectLocationId, tc.projectLocationID)                     AS Project_Location_Id,
                                    NULL                                                                                  AS Client_Prod_Job_Num_Id,
                                    ISNULL(tc.dayOccupationId, tc.occupationId)                                           AS Occupation_Id,
                                    ISNULL(tc.dayContractUnionScheduleOccupationId, tc.contractUnionScheduleOccupationId) AS Schedule_Occupation_Id,
                                    gridDate                                                                              AS G_Date,
                                    tc.gridIndex                                                                          AS G_Day_Of_Week,
                                    NULL                                                                                  AS G_Work_Day_Num,
                                    tc.workStatus                                                                         AS Work_Status,
                                    ISNULL(tc.dmnegotiationRate, tc.negotiationRate)                                      AS Pay_Rate,
                                    hourlyPayRate                                                                         AS Hourly_Pay_Rate,
                                    NULL                                                                                  AS Ot_Premium_Based_On,
                                    hourlyOTRate                                                                          AS Hourly_Ot_Rate,
                                    ISNULL(tc.dmguaranteeHours, tc.guaranteeHours)                                        AS G_Guarantee_Hours,
                                    0                                                                                     AS G_Is_Waive_Mp1,
                                    0                                                                                     AS G_Is_Waive_Mp2,
                                    ISNULL(tc.isApplyGracePeriod1, 0)                                                     AS G_Is_Apply_Grace_Period_1,
                                    ISNULL(tc.isApplyGracePeriod2, 0)                                                     AS G_Is_Apply_Grace_Period_2,
                                    ISNULL(tc.isApplyWrapPeriod, 0)                                                       AS G_Is_Apply_Wrap_Period,
                                    1                                                                                     AS G_Is_Work,
                                    0                                                                                     AS G_Is_On_Prod,
                                    0                                                                                     AS G_Is_Idle,
                                    ISNULL(tc.isHoliday, 0)                                                               AS G_Is_Holiday,
                                    0                                                                                     AS G_Is_Travel,
                                    tc.workZone                                                                           AS G_Work_Zone,
                                    NULL                                                                                  AS Travel_To_Leave,
                                    NULL                                                                                  AS Travel_To_Arrive,
                                    tc.unPaidTravelHoursTo                                                                AS G_Unpaid_Travel_Hours_To,
                                    NULL                                                                                  AS Sag_Makeup_Ward_To_In,
                                    NULL                                                                                  AS Sag_Makeup_Ward_To_Out,
                                    tc.mTimeIn                                                                            AS G_Time_In,
                                    isNdb                                                                                 AS G_Is_Ndb,
                                    tc.isHalfDay                                                                          AS G_Is_Half_Day,
                                    tc.mNDBTimeIn                                                                         AS G_Time_Ndb_In,
                                    tc.mNDBTimeOut                                                                        AS G_Time_Ndb_Out,
                                    tc.mMeal1TimeOut                                                                      AS G_Time_M1_Out,
                                    tc.mMeal1TimeIn                                                                       AS G_Time_M1_In,
                                    tc.isWalkingMeal1                                                                     AS G_Is_Walking_M1,
                                    tc.mMeal2TimeOut                                                                      AS G_Time_M2_Out,
                                    tc.mMeal2TimeIn                                                                       AS G_Time_M2_In,
                                    ISNULL(tc.isWalkingMeal1, 0)                                                          AS G_Is_Walking_M2,
                                    NULL                                                                                  AS G_Time_Set_Dismissal,
                                    tc.mTimeOut                                                                           AS G_Time_Out,
                                    tc.travelHours                                                                        AS G_Travel_Hours,
                                    tc.unPaidTravelHoursFrom                                                              AS G_Unpaid_Travel_Hours_From,
                                    NULL                                                                                  AS Sag_Makeup_Ward_From_In,
                                    NULL                                                                                  AS Sag_Makeup_Ward_From_Out,
                                    NULL                                                                                  AS Travel_From_Leave,
                                    NULL                                                                                  AS Travel_From_Arrive,
                                    NULL                                                                                  AS Sag_Wardrobe,
                                    NULL                                                                                  AS Sag_Stunt_Adj,
                                    NULL                                                                                  AS Sag_Smoke_Pay,
                                    NULL                                                                                  AS Sag_Wet_Pay,
                                    NULL                                                                                  AS Sag_Nude_Pay,
                                    NULL                                                                                  AS OT_rule_name,
                                    NULL                                                                                  AS MP_rule_name,
                                    NULL                                                                                  AS CD_rule_name,
                                    NULL                                                                                  AS RV_rule_name,
                                    NULL                                                                                  AS COD_rule_name,
                                    NULL                                                                                  AS Rv_Hours,
                                    NULL                                                                                  AS Rv_Hours_Override,
                                    NULL                                                                                  AS NP_rule_name,
                                    0                                                                                     AS G_Is_Wet,
                                    0                                                                                     AS G_Is_Smoke,
                                    0                                                                                     AS G_Is_Dust,
                                    0                                                                                     AS G_Is_Snow,
                                    0                                                                                     AS G_Is_Wig,
                                    0                                                                                     AS G_Is_Makeup,
                                    0                                                                                     AS G_Is_Additional_Spot,
                                    0                                                                                     AS G_Is_Photodouble,
                                    0                                                                                     AS G_Is_Integration,
                                    0                                                                                     AS G_Is_Foreign_Use,
                                    0                                                                                     AS G_Bump,
                                    0                                                                                     AS G_Allowance,
                                    0                                                                                     AS G_Other_Adjustment,
                                    0                                                                                     AS G_Stunt_Adjustment,
                                    0                                                                                     AS Is_Day_Ended_In_Gold,
                                    0                                                                                     AS G_Pension_Hours,
                                    0                                                                                     AS Actual_Unpaid_Travel_Hours,
                                    0                                                                                     AS G_Is_Calc_Prod_Fee,
                                    0                                                                                     AS Unworked_Paid_Hrs,
                                    0                                                                                     AS Is_Wk_Tot_Include_Travel,
                                    0                                                                                     AS Venue_High_Hours,
                                    0                                                                                     AS Venue_High_Maint,
                                    0                                                                                     AS Venue_Construct_Hours,
                                    0                                                                                     AS Venue_Construct_Maint,
                                    0                                                                                     AS Venue_Rigging_Hours,
                                    0                                                                                     AS Venue_Rigging_Maint,
                                    0                                                                                     AS Venue_Loading_100,
                                    0                                                                                     AS Venue_Loading_150,
                                    0                                                                                     AS Venue_Loading_200,
                                    0                                                                                     AS Is_Truck_Loading_Bump,
                                    0                                                                                     AS Job_100,
                                    0                                                                                     AS Job_150,
                                    0                                                                                     AS Job_200,
                                    0                                                                                     AS G_Punch_Time_In,
                                    0                                                                                     AS G_Punch_Time_M1_Out,
                                    0                                                                                     AS G_Punch_Time_M1_In,
                                    0                                                                                     AS G_Punch_Time_Out,
                                    0                                                                                     AS Is_Venue_Meal_Paid,
                                    0                                                                                     AS Venue_Base_Maint_100,
                                    0                                                                                     AS Venue_Base_Maint_150,
                                    0                                                                                     AS Venue_Base_Maint_200,
                                    0                                                                                     AS Worked_1X_Hours,
                                    0                                                                                     AS Worked_All_Hours,
                                    0                                                                                     AS Paid_1X_Hours,
                                    0                                                                                     AS Paid_All_Hours,
                                    0                                                                                     AS Is_Hourcard_Day,
                                    ISNULL(tc.isdeleted, 0)                                                               AS Is_Deleted,
                                    0                                                                                     AS Update_Count,
                                    GETDATE()                                                                             AS Updated_On,
                                    updatedBy                                                                             AS Updated_By,
                                    NULL                                                                                  AS Sick_Or_Vacation,
                                    0                                                                                     AS Sick_Or_Vacation_Hrs,
                                    NULL                                                                                  AS Ot_Rule_Id,
                                    NULL                                                                                  AS Meal_Penalty_Id,
                                    NULL                                                                                  AS Hg_Consec_Day_Rule_Id,
                                    NULL                                                                                  AS Hg_Change_Of_Day_Rule_Id,
                                    NULL                                                                                  AS Hg_Rest_Violation_Rule_Id,
                                    NULL                                                                                  AS Night_Premium_Id,
                                    0                                                                                     AS G_Pension_Gross,
                                    0                                                                                     AS G_Pension_Units,
                                    0                                                                                     AS Is_Disallow_InOut_Times,
                                    NULL                                                                                  AS Spread_Of_Hours_Rule_Id,
                                    NULL                                                                                  AS SOH_Rule_Name
                            FROM
                                    #timecard_details          tc
                                JOIN
                                    CapsPay.Tc_Timecard_Header tch
                                        ON tc.timecardTrackingId = tch.Tc_Automation_Tracking_Id
                                           --ON tch.Timecard_Header_Id = tc.timecardHeaderId
                                           AND tch.Is_Deleted = 0
                                           AND tch.Batch_Id = tc.batchId
                                           AND tc.gridDate IS NOT NULL
                            WHERE
                                    tc.timecardDayId IS NULL;

                UPDATE
                        tcd
                SET
                        tcd.Timecard_Header_Id = tk.timecardHeaderId,
                        tcd.G_Grid_Index = tk.gridIndex,
                        tcd.Tk1_Val = UPPER(tk.tk1value),
                        tcd.Tk2_Val = UPPER(tk.tk2value),
                        tcd.Tk3_Val = UPPER(tk.tk3value),
                        tcd.Tk4_Val = UPPER(tk.tk4value),
                        tcd.Tk5_Val = UPPER(tk.tk5value),
                        tcd.Tk6_Val = UPPER(tk.tk6value),
                        tcd.Tk7_Val = UPPER(tk.tk7value),
                        tcd.Tk8_Val = UPPER(tk.tk8value),
                        tcd.Tk9_Val = UPPER(tk.tk9value),
                        tcd.Tk10_Val = UPPER(tk.tk10value),
                        tcd.Location_Id = ISNULL(tk.timecardDetailsLocationId, tk.locationId),
                        tcd.Project_Location_Id = ISNULL(tk.timecardDetailsprojectLocationId, tk.projectLocationID),
                        tcd.Occupation_Id = ISNULL(tk.dayOccupationId, tk.occupationId),
                        tcd.Schedule_Occupation_Id = ISNULL(
                                                               tk.dayContractUnionScheduleOccupationId,
                                                               tk.contractUnionScheduleOccupationId
                                                           ),
                        tcd.G_Date = tk.gridDate,
                        tcd.G_Day_Of_Week = tk.gridIndex,
                        tcd.Work_Status = tk.workStatus,
                        tcd.G_Work_Zone = tk.workZone,
                        tcd.Pay_Rate = ISNULL(tk.dmnegotiationRate, tk.negotiationRate),
                        --   tcd.Hourly_Pay_Rate = hourlyPayRate,
                        --    tcd.Hourly_Ot_Rate = hourlyOTRate,
                        tcd.G_Guarantee_Hours = ISNULL(tk.dmguaranteeHours, tk.guaranteeHours),
                        tcd.G_Is_Apply_Grace_Period_1 = tk.isApplyGracePeriod1,
                        tcd.G_Is_Apply_Grace_Period_2 = tk.isApplyGracePeriod2,
                        tcd.G_Is_Apply_Wrap_Period = tk.isApplyWrapPeriod,
                        tcd.G_Is_Walking_M1 = tk.isWalkingMeal1,
                        tcd.G_Is_Walking_M2 = tk.isWalkingMeal1,
                        tcd.G_Time_In = mTimeIn,
                        tcd.G_Is_Ndb = isNdb,
                        tcd.G_Time_Ndb_In = tk.mNDBTimeIn,
                        tcd.G_Time_Ndb_Out = tk.mNDBTimeOut,
                        tcd.G_Time_M1_Out = tk.mMeal1TimeOut,
                        tcd.G_Time_M1_In = tk.mMeal1TimeIn,
                        tcd.G_Time_M2_Out = tk.mMeal2TimeOut,
                        tcd.G_Time_M2_In = tk.mMeal2TimeIn,
                        tcd.G_Time_Out = tk.mTimeOut,
                        tcd.Is_Deleted = tk.isdeleted,
                        tcd.Update_Count = tk.updateCount,
                        tcd.Updated_On = GETDATE(),
                        tcd.Updated_By = tk.updatedBy,
                        tcd.G_Is_Half_Day = tk.isHalfDay,
                        tcd.G_Unpaid_Travel_Hours_To = tk.unPaidTravelHoursTo,
                        tcd.G_Unpaid_Travel_Hours_From = tk.unPaidTravelHoursFrom,
                        tcd.G_Travel_Hours = tk.travelHours
                FROM
                        #timecard_details       tk
                    JOIN
                        CapsPay.Tc_Timecard_Day tcd
                            ON tcd.Timecard_Day_Id = tk.timecardDayId
                               AND tcd.Is_Deleted = 0
                WHERE
                        tk.timecardDayId IS NOT NULL;

                COMMIT TRANSACTION timecard;

            END TRY
            BEGIN CATCH
                ROLLBACK TRANSACTION timecard;
                THROW;
            END CATCH;


            UPDATE
                    tc
            SET
                    tc.timecardDayId = tcd.Timecard_Day_Id
            FROM
                    #timecard_details       tc
                JOIN
                    CapsPay.Tc_Timecard_Day tcd
                        ON tc.timecardHeaderId = tcd.Timecard_Header_Id
                           AND tc.gridDate = tcd.G_Date
                           AND tcd.Is_Deleted = 0
            WHERE
                    tc.timecardDayId IS NULL;

            UPDATE
                    tc
            SET
                    tc.expenselocationId = loc.Location_Id
            FROM
                    #timecard_expenses_details  tc
                JOIN
                    #timecard_details           tch
                        ON tch.eorEmployeeId = tc.eorEmployeeId
                JOIN
                    CapsPay.Cl_Project_Location projloc
                        ON tch.projectId = projloc.Project_Id
                           AND tc.expenseProjectLocationId = projloc.Project_Location_Id
                           AND projloc.Is_Deleted = 0
                JOIN
                    CapsPay.Su_Location         loc
                        ON loc.Location_Id = projloc.Location_Id
                           AND loc.Is_Deleted = 0;


            --     			UPDATE tc
            --	SET tc.timecardExpenseId = tce.Timecard_Expense_Id
            --FROM #timecard_expenses_details tc
            --	    JOIN CapsPay.Tc_Expense tce
            --		ON tc.timecardHeaderId = tce.Timecard_Header_Id
            --		and COALESCE(tc.ssn,tc.projectEmployeeId) = COALESCE(tch.SSN,tch.Project_Employee_Id)
            --	        AND	 tc.timecardTrackingId = tch.Tc_Automation_Tracking_Id
            --	           AND tch.Is_Deleted = 0
            --	WHERE tch.Batch_Id = @P_Batch_Id
            --	      AND tc.timecardHeaderId IS NULL;


            DROP TABLE IF EXISTS #maxdatebytc;

            SELECT
                timecardHeaderId,
                MAX(projectLocationID) AS projectLocationID,
                MAX(locationId)        AS locationId,
                eorEmployeeId
            INTO
                #maxdatebytc
            FROM
                #timecard_details
            GROUP BY
                timecardHeaderId,
                eorEmployeeId;

            DROP TABLE IF EXISTS #earnings;
            CREATE TABLE #earnings
                (
                    id                INT            IDENTITY(1, 1),
                    timecardExpenseId BIGINT,
                    expenseDate       DATE           NULL,
                    expenseAcct       VARCHAR(20)    NULL,
                    expenseId         INT            NULL,
                    expenseName       VARCHAR(50)    NULL,
                    expenseRate       DECIMAL(16, 6) NULL,
                    projectLocationID INT,
                    locationId        INT,
                    eorEmployeeId     INT,
                    timecardHeaderId  BIGINT,
                    expenseTrackingId VARCHAR(200)   NULL,
                    expenseQuantity   DECIMAL(13, 4) NULL,
                    isdeleted         BIT            NULL
                        DEFAULT ((0)),
                    rentalDays        VARCHAR(MAX)   NULL
                );
            INSERT INTO #earnings
                (
                    timecardExpenseId,
                    expenseDate,
                    expenseAcct,
                    expenseId,
                    expenseName,
                    expenseRate,
                    projectLocationID,
                    locationId,
                    eorEmployeeId,
                    timecardHeaderId,
                    expenseTrackingId,
                    expenseQuantity,
                    isdeleted,
                    rentalDays
                )
                        SELECT  DISTINCT
                                tce.timecardExpenseId,
                                tce.expenseDate                                             AS expenseDate,
                                tce.expenseAcct,
                                tce.expenseId,
                                tce.expenseName,
                                tce.expenseRate,
                                ISNULL(tce.expenseProjectLocationId, mtc.projectLocationID) AS projectLocationID,
                                ISNULL(tce.expenselocationId, mtc.locationId)               AS locationId,
                                tce.eorEmployeeId,
                                mtc.timecardHeaderId,
                                tce.expenseTrackingId,
                                tce.expenseQuantity,
                                tce.isdeleted,
                                tce.rentalDays
                        FROM
                                #maxdatebytc               mtc
                            JOIN
                                #timecard_expenses_details tce
                                    ON mtc.eorEmployeeId = tce.eorEmployeeId;

            BEGIN TRY

                BEGIN TRANSACTION expenses;

                INSERT INTO CapsPay.Tc_Expense
                    (
                        Expense_Definition_Id,
                        Timecard_Header_Id,
                        Client_Prod_Job_Num_Id,
                        Tk1_Val,
                        Tk2_Val,
                        Tk3_Val,
                        Tk4_Val,
                        Tk5_Val,
                        Tk6_Val,
                        Tk7_Val,
                        Tk8_Val,
                        Tk9_Val,
                        Tk10_Val,
                        Expense_Date,
                        Expense_Rate,
                        Location_Id,
                        Expense_Quantity,
                        Expense_Amount,
                        Is_Deleted,
                        Update_Count,
                        Updated_On,
                        Updated_By,
                        Expense_Location,
                        Project_Location_Id,
                        Is_Split,
                        Schedule_Occupation_Id,
                        Work_State,
                        Sort_Order,
                        Is_Multiple,
                        Is_Usage,
                        Is_Session,
                        Scale,
                        Is_Vacation,
                        Is_Holiday,
                        Is_Misc,
                        Is_Expense,
                        Is_Taxable,
                        Is_Compable,
                        Is_Fringeable,
                        Is_Commissionable,
                        Is_Feesable,
                        Rev_Mask,
                        Exp_Mask,
                        Rev_Mask_Corp,
                        Exp_Mask_Corp,
                        Is_Supplemental_Pay,
                        Pay_Type_Id,
                        is_worked_hours,
                        project_employee_expense_id,
                        Expense_Tracking_Id,
                        Rental_Days
                    )
                            SELECT
                                a.expenseDefinitionId                                                     Expense_Definition_Id,
                                a.timecardHeaderId                                                        AS Timecard_Header_Id,
                                NULL                                                                      AS Client_Prod_Job_Num_Id,
                                UPPER(a.tk1Val)                                                           AS Tk1_Val,
                                NULL                                                                      AS Tk2_Val,
                                NULL                                                                      AS Tk3_Val,
                                NULL                                                                      AS Tk4_Val,
                                NULL                                                                      AS Tk5_Val,
                                NULL                                                                      AS Tk6_Val,
                                NULL                                                                      AS Tk7_Val,
                                NULL                                                                      AS Tk8_Val,
                                NULL                                                                      AS Tk9_Val,
                                NULL                                                                      AS Tk10_Val,
                                a.expenseDate                                                             AS Expense_Date,
                                a.expenseRate                                                             Expense_Rate,
                                a.locationId                                                              AS Location_Id,
                                ISNULL(a.expenseQuantity, 1)                                              AS Expense_Quantity,
                                ROUND((ISNULL(a.expenseRate, 0.00) * ISNULL(a.expenseQuantity, 0.00)), 2) AS Expense_Amount,
                                ISNULL(a.isdeleted, 0)                                                    AS Is_Deleted,
                                1                                                                         AS Update_Count,
                                GETDATE()                                                                 AS Updated_On,
                                @P_User_Id                                                                AS Updated_By,
                                NULL                                                                      AS Expense_Location,
                                a.projectLocationID                                                       AS Project_Location_Id,
                                NULL                                                                      AS Is_Split,
                                a.occupationId                                                            AS Schedule_Occupation_Id,
                                NULL                                                                      AS Work_State,
                                NULL                                                                      AS Sort_Order,
                                NULL                                                                      AS Is_Multiple,
                                NULL                                                                      AS Is_Usage,
                                NULL                                                                      AS Is_Session,
                                NULL                                                                      AS Scale,
                                NULL                                                                      AS Is_Vacation,
                                NULL                                                                      AS Is_Holiday,
                                NULL                                                                      AS Is_Misc,
                                a.isexpense                                                               AS Is_Expense,
                                NULL                                                                      AS Is_Taxable,
                                NULL                                                                      AS Is_Compable,
                                NULL                                                                      AS Is_Fringeable,
                                NULL                                                                      AS Is_Commissionable,
                                NULL                                                                      AS Is_Feesable,
                                NULL                                                                      AS Rev_Mask,
                                NULL                                                                      AS Exp_Mask,
                                NULL                                                                      AS Rev_Mask_Corp,
                                NULL                                                                      AS Exp_Mask_Corp,
                                NULL                                                                      AS Is_Supplemental_Pay,
                                NULL                                                                      AS Pay_Type_Id,
                                0                                                                         AS is_worked_hours,
                                NULL                                                                      AS project_employee_expense_id,
                                a.expenseTrackingId,
                                a.rentalDays
                            FROM
                                (
                                    SELECT  DISTINCT
                                            e.timecardExpenseId,
                                            e.expenseDate,
                                            e.expenseAcct                tk1Val,
                                            e.expenseRate                expenseRate,
                                            expdef.Expense_Definition_Id AS expenseDefinitionId,
                                            e.projectLocationID,
                                            e.locationId,
                                            e.expenseQuantity,
                                            e.isdeleted,
                                            tc.timecardHeaderId,
                                            tc.occupationId,
                                            tc.isexpense,
                                            e.expenseTrackingId,
                                            e.rentalDays
                                    FROM
                                            #earnings                     e
                                        JOIN
                                            CapsPay.As_Expense_Definition expdef
                                                ON e.expenseId = expdef.Expense_Definition_Id
                                        JOIN
                                            #timecard_details             tc
                                                ON tc.eorEmployeeId = e.eorEmployeeId
                                    WHERE
                                            expdef.Is_Active = 1
                                            AND e.timecardExpenseId IS NULL
                                            AND ISNULL(e.expenseRate, 0) != 0
                                ) AS a;

                UPDATE
                        tce
                SET
                        tce.Expense_Definition_Id = a.expenseId,
                        tce.Timecard_Header_Id = a.timecardHeaderId,
                        tce.Tk1_Val = UPPER(a.expenseAcct),
                        tce.Expense_Date = a.expenseDate,
                        tce.Expense_Rate = a.expenseRate,
                        tce.Location_Id = a.locationId,
                        tce.Expense_Quantity = a.expenseQuantity,
                        tce.Is_Deleted = ISNULL(a.isdeleted, 0),
                        tce.Update_Count = 1,
                        tce.Updated_On = GETDATE(),
                        tce.Updated_By = @P_User_Id,
                        tce.Project_Location_Id = a.projectLocationID,
                        tce.Expense_Amount = ROUND((ISNULL(a.expenseRate, 0.00) * ISNULL(a.expenseQuantity, 0.00)), 2),
                        tce.Rental_Days = a.rentalDays
                FROM
                        #earnings          a
                    JOIN
                        CapsPay.Tc_Expense tce
                            ON tce.Timecard_Expense_Id = a.timecardExpenseId
                WHERE
                        a.timecardExpenseId IS NOT NULL
                        AND tce.Is_Deleted = 0;

                DROP TABLE IF EXISTS #multiple_expenses;
                CREATE TABLE #multiple_expenses
                    (
                        id                INT IDENTITY(1, 1),
                        timecardExpendeId BIGINT,
                        timecardHeaderId  BIGINT,
                        expenseTrackingId VARCHAR(300)
                    );
                INSERT INTO #multiple_expenses
                    (
                        timecardExpendeId,
                        timecardHeaderId,
                        expenseTrackingId
                    )
                            SELECT  DISTINCT
                                    tce.Timecard_Expense_Id AS timecardExpendeId,
                                    tce.Timecard_Header_Id,
                                    tce.Expense_Tracking_Id
                            FROM
                                    #earnings          e
                                JOIN
                                    CapsPay.Tc_Expense tce
                                        ON e.timecardHeaderId = tce.Timecard_Header_Id
                                           AND e.expenseTrackingId = tce.Expense_Tracking_Id
                            WHERE
                                    tce.Is_Deleted = 0;

                UPDATE
                        e
                SET
                        timecardExpenseId = me.timecardExpendeId
                FROM
                        #multiple_expenses me
                    JOIN
                        #earnings          e
                            ON e.timecardHeaderId = me.timecardHeaderId
                               AND e.expenseTrackingId = me.expenseTrackingId;


                COMMIT TRANSACTION expenses;
            END TRY
            BEGIN CATCH
                ROLLBACK TRANSACTION expenses;
                THROW;
            END CATCH;

            BEGIN TRY
                BEGIN TRANSACTION defaultmessages;

                INSERT INTO CapsPay.Tc_Timecard_Msgs
                    (
                        Batch_Id,
                        Timecard_Header_Id,
                        SSN,
                        Created_On,
                        Process_Type,
                        Severity,
                        Compute_Msg,
                        Is_Deleted,
                        Updated_By
                    )
                            SELECT DISTINCT
                                   tc.batchId,
                                   tc.timecardHeaderId                                                Timecard_Header_Id,
                                   tc.ssn                                                             SSN,
                                   GETDATE()                                                          AS Created_On,
                                   'AutoImportDefaults'                                               AS Process_Type,
                                   'E'                                                                AS Severity,
                                   CONCAT(tc.defaultMsgs, ' please fix and re-compute the timecard.') AS Compute_Msg,
                                   0                                                                  AS Is_Deleted,
                                   ISNULL(tc.updateUser, @P_User_Id)                                  AS Updated_By
                            FROM
                                   #timecard_details tc
                            WHERE
                                   isErrored = 1
                                   OR isexpense = 1;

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
                                   tc.timecardHeaderId,
                                   GETDATE(),
                                   'Timecard page number ' + tc.tcDocumentPageNumbers + ' in payroll file',
                                   0,
                                   0,
                                   0,
                                   ISNULL(tc.updateUser, @P_User_Id)
                            FROM
                                   #timecard_details tc
                            WHERE
                                   isErrored = 1
                                   AND ISNULL(tc.comment, '') != '';

                COMMIT TRANSACTION defaultmessages;
            END TRY
            BEGIN CATCH
                ROLLBACK TRANSACTION defaultmessages;
                THROW;
            END CATCH;

            IF EXISTS
                (
                    SELECT
                            1
                    FROM
                            CapsPay.Su_Text   txt
                        JOIN
                            #timecard_details tc
                                ON tc.timecardHeaderId = txt.Parent_Key
                                   AND txt.Is_Deleted = 0
                )
                BEGIN
                    UPDATE
                            txt
                    SET
                            txt.Comment = tc.comment
                    FROM
                            CapsPay.Su_Text   txt
                        JOIN
                            #timecard_details tc
                                ON tc.timecardHeaderId = txt.Parent_Key
                                   AND txt.Is_Deleted = 0;
                END;
            ELSE
                BEGIN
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
                                       tc.timecardHeaderId,
                                       GETDATE(),
                                       tc.comment,
                                       0,
                                       0,
                                       0,
                                       ISNULL(tc.updateUser, @P_User_Id)
                                FROM
                                       #timecard_details tc
                                WHERE
                                       ISNULL(tc.comment, '') != '';
                END;
            BEGIN TRY
                BEGIN TRANSACTION worklistcheckbox;
                UPDATE
                    CapsPay.Pa_Batch
                SET
                    Is_Checked_Keyed = 1,
                    Checked_Keyed_Updated_By = @P_User_Id,
                    Checked_Keyed_Updated_On = GETDATE()
                WHERE
                    Payroll_Input_Id = @P_Payroll_Input_Id;
                COMMIT TRANSACTION worklistcheckbox;
            END TRY
            BEGIN CATCH
                ROLLBACK TRANSACTION worklistcheckbox;
                THROW;
            END CATCH;
            DROP TABLE IF EXISTS #tmp_final_result;
            CREATE TABLE #tmp_final_result
                (
                    sourceTable                       VARCHAR(200),
                    eorId                             TINYINT,
                    clientId                          INT,
                    projectId                         INT,
                    timecardTrackingId                VARCHAR(100)   NULL,
                    batchId                           BIGINT,
                    timecardHeaderId                  BIGINT,
                    timecardDayId                     BIGINT,
                    timecardType                      VARCHAR(5),
                    startOfWeek                       DATE,
                    ssn                               VARCHAR(20),
                    eorEmployeeId                     INT,
                    employeeId                        INT,
                    firstName                         VARCHAR(50),
                    lastName                          VARCHAR(50),
                    middleName                        VARCHAR(50),
                    loanOutId                         INT,
                    loanOutName                       VARCHAR(200),
                    batchStatus                       VARCHAR(20),
                    batchType                         VARCHAR(20),
                    clientType                        VARCHAR(30),
                    projectLocationID                 INT,
                    locationId                        INT,
                    workStatus                        VARCHAR(20),
                    workZone                          VARCHAR(20),
                    geocode                           VARCHAR(50),
                    locationCode                      VARCHAR(20),
                    unionLocalId                      INT,
                    unionId                           VARCHAR(20),
                    contractType                      VARCHAR(40),
                    occupationCode                    VARCHAR(20),
                    updateUser                        INT,
                    negotiationRate                   DECIMAL(16, 6),
                    dmnegotiationRate                 DECIMAL(16, 6),
                    guaranteeHours                    DECIMAL(5, 2),
                    rateUnit                          VARCHAR(3),
                    estimatedGross                    DECIMAL(32, 2) NOT NULL
                        DEFAULT ((0)),
                    gridDate                          DATE,
                    gridIndex                         TINYINT,
                    timeIn                            DECIMAL(9, 2)  NULL,
                    timeOut                           DECIMAL(9, 2)  NULL,
                    tk1value                          VARCHAR(20),
                    travelHours                       VARCHAR(50),
                    meal1TimeOut                      DECIMAL(9, 2)  NULL,
                    meal1TimeIn                       DECIMAL(9, 2)  NULL,
                    meal2TimeOut                      DECIMAL(9, 2)  NULL,
                    meal2TimeIn                       DECIMAL(9, 2)  NULL,
                    totalGross                        DECIMAL(20, 2) NOT NULL
                        DEFAULT ((0)),
                    isdeleted                         BIT            NOT NULL
                        DEFAULT ((0)),
                    updatedOn                         DATETIME       NOT NULL
                        DEFAULT ((GETDATE())),
                    updatedBy                         INT,
                    zipCode                           VARCHAR(20)    NULL,
                    isErrored                         BIT            NOT NULL
                        DEFAULT ((0)),
                    projectEmployeeId                 INT            NULL,
                    occupationId                      INT            NULL,
                    contractUnionScheduleOccupationId INT            NULL,
                    jobTitle                          VARCHAR(255)   NULL,
                    employeeName                      VARCHAR(500)   NULL,
                    isexpense                         BIT            NOT NULL
                        DEFAULT ((0)),
                    mTimeIn                           DECIMAL(9, 2),
                    mTimeOut                          DECIMAL(9, 2),
                    mNDBTimeOut                       DECIMAL(9, 2),
                    mNDBTimeIn                        DECIMAL(9, 2),
                    mMeal1TimeOut                     DECIMAL(9, 2),
                    mMeal1TimeIn                      DECIMAL(9, 2),
                    mMeal2TimeOut                     DECIMAL(9, 2),
                    mMeal2TimeIn                      DECIMAL(9, 2),
                    source                            VARCHAR(200),
                    id                                INT            IDENTITY(1, 1),
                    expenseAcct                       VARCHAR(20)    NULL,
                    expenseDate                       DATE           NULL,
                    expenseId                         SMALLINT       NULL,
                    expenseName                       VARCHAR(50)    NULL,
                    expenseRate                       DECIMAL(16, 6) NULL,
                    defaultMsgs                       VARCHAR(8000)  NULL,
                    timecardExpenseId                 BIGINT,
                    timecardDayTrackingId             VARCHAR(300)   NULL,
                    expenseTrackingId                 VARCHAR(300)   NULL,
                    expenseQuantity                   DECIMAL(13, 4) NULL,
                    hireLocationId                    SMALLINT       NULL,
                    expenseProjectLocationId          INT,
                    rentalDays                        VARCHAR(MAX)   NULL
                );

            INSERT INTO #tmp_final_result
                (
                    sourceTable,
                    eorId,
                    clientId,
                    projectId,
                    timecardTrackingId,
                    batchId,
                    timecardHeaderId,
                    timecardDayId,
                    timecardType,
                    startOfWeek,
                    ssn,
                    eorEmployeeId,
                    employeeId,
                    firstName,
                    lastName,
                    middleName,
                    loanOutId,
                    loanOutName,
                    batchStatus,
                    batchType,
                    clientType,
                    projectLocationID,
                    locationId,
                    workStatus,
                    workZone,
                    geocode,
                    locationCode,
                    unionLocalId,
                    unionId,
                    contractType,
                    occupationCode,
                    updateUser,
                    negotiationRate,
                    dmnegotiationRate,
                    guaranteeHours,
                    rateUnit,
                    estimatedGross,
                    gridDate,
                    gridIndex,
                    timeIn,
                    timeOut,
                    tk1value,
                    travelHours,
                    meal1TimeOut,
                    meal1TimeIn,
                    meal2TimeOut,
                    meal2TimeIn,
                    totalGross,
                    isdeleted,
                    updatedOn,
                    updatedBy,
                    zipCode,
                    isErrored,
                    projectEmployeeId,
                    occupationId,
                    contractUnionScheduleOccupationId,
                    jobTitle,
                    employeeName,
                    isexpense,
                    mTimeIn,
                    mTimeOut,
                    mNDBTimeOut,
                    mNDBTimeIn,
                    mMeal1TimeOut,
                    mMeal1TimeIn,
                    mMeal2TimeOut,
                    mMeal2TimeIn,
                    source,
                    defaultMsgs,
                    timecardDayTrackingId,
                    hireLocationId
                )
                        SELECT DISTINCT
                               'Timecard Day' AS sourceTable,
                               eorId,
                               clientId,
                               projectId,
                               timecardTrackingId,
                               batchId,
                               tc.timecardHeaderId,
                               timecardDayId,
                               timecardType,
                               startOfWeek,
                               ssn,
                               eorEmployeeId,
                               employeeId,
                               firstName,
                               lastName,
                               middleName,
                               loanOutId,
                               loanOutName,
                               batchStatus,
                               batchType,
                               clientType,
                               projectLocationID,
                               locationId,
                               workStatus,
                               workZone,
                               geocode,
                               locationCode,
                               unionLocalId,
                               unionId,
                               contractType,
                               occupationCode,
                               updateUser,
                               negotiationRate,
                               dmnegotiationRate,
                               guaranteeHours,
                               rateUnit,
                               estimatedGross,
                               gridDate,
                               gridIndex,
                               timeIn,
                               timeOut,
                               tk1value,
                               travelHours,
                               meal1TimeOut,
                               meal1TimeIn,
                               meal2TimeOut,
                               meal2TimeIn,
                               totalGross,
                               isdeleted,
                               updatedOn,
                               updatedBy,
                               zipCode,
                               isErrored,
                               projectEmployeeId,
                               occupationId,
                               contractUnionScheduleOccupationId,
                               jobTitle,
                               employeeName,
                               isexpense,
                               mTimeIn,
                               mTimeOut,
                               mNDBTimeOut,
                               mNDBTimeIn,
                               mMeal1TimeOut,
                               mMeal1TimeIn,
                               mMeal2TimeOut,
                               mMeal2TimeIn,
                               source,
                               defaultMsgs,
                               timecardDayTrackingId,
                               hireLocationId
                        FROM
                               #timecard_details tc;

            INSERT INTO #tmp_final_result
                (
                    sourceTable,
                    eorId,
                    clientId,
                    projectId,
                    timecardTrackingId,
                    batchId,
                    timecardHeaderId,
                    timecardType,
                    startOfWeek,
                    ssn,
                    eorEmployeeId,
                    employeeId,
                    firstName,
                    lastName,
                    middleName,
                    loanOutId,
                    loanOutName,
                    batchStatus,
                    batchType,
                    clientType,
                    projectLocationID,
                    locationId,
                    workStatus,
                    workZone,
                    geocode,
                    locationCode,
                    unionLocalId,
                    unionId,
                    contractType,
                    occupationCode,
                    updateUser,
                    tk1value,
                    updatedOn,
                    updatedBy,
                    zipCode,
                    isErrored,
                    projectEmployeeId,
                    occupationId,
                    contractUnionScheduleOccupationId,
                    jobTitle,
                    employeeName,
                    isexpense,
                    source,
                    defaultMsgs,
                    expenseAcct,
                    expenseDate,
                    expenseId,
                    expenseName,
                    expenseRate,
                    timecardExpenseId,
                    expenseTrackingId,
                    expenseQuantity,
                    expenseProjectLocationId,
                    rentalDays
                )
                        SELECT  DISTINCT
                                'Timecard Expenses' AS sourceTable,
                                final.eorId,
                                final.clientId,
                                final.projectId,
                                NULL                AS timecardTrackingId,
                                final.batchId,
                                tce.timecardHeaderId,
                                final.timecardType,
                                final.startOfWeek,
                                final.ssn,
                                final.eorEmployeeId,
                                final.employeeId,
                                final.firstName,
                                final.lastName,
                                final.middleName,
                                final.loanOutId,
                                final.loanOutName,
                                final.batchStatus,
                                final.batchType,
                                final.clientType,
                                final.projectLocationID,
                                final.locationId,
                                NULL                AS workStatus,
                                NULL                AS workZone,
                                final.geocode,
                                final.locationCode,
                                final.unionLocalId,
                                final.unionId,
                                final.contractType,
                                final.occupationCode,
                                final.updateUser,
                                tce.expenseAcct     AS tk1value,
                                final.updatedOn,
                                final.updatedBy,
                                final.zipCode,
                                final.isErrored,
                                final.projectEmployeeId,
                                final.occupationId,
                                final.contractUnionScheduleOccupationId,
                                final.jobTitle,
                                final.employeeName,
                                final.isexpense,
                                final.source,
                                final.defaultMsgs,
                                tce.expenseAcct,
                                tce.expenseDate,
                                tce.expenseId,
                                tce.expenseName,
                                tce.expenseRate,
                                tce.timecardExpenseId,
                                tce.expenseTrackingId,
                                tce.expenseQuantity,
                                final.expenseProjectLocationId,
                                tce.rentalDays
                        FROM
                                #earnings         tce
                            JOIN
                                #tmp_final_result final
                                    ON final.timecardHeaderId = tce.timecardHeaderId
                                       AND final.eorEmployeeId = tce.eorEmployeeId;


            SELECT DISTINCT
                   id,
                   sourceTable,
                   eorId,
                   clientId,
                   projectId,
                   batchId,
                   eorEmployeeId,
                   ssn,
                   employeeId,
                   firstName,
                   lastName,
                   middleName,
                   timecardHeaderId,
                   timecardTrackingId,
                   timecardDayId,
                   timecardDayTrackingId,
                   timecardExpenseId,
                   expenseTrackingId,
                   timecardType,
                   startOfWeek,
                   loanOutId,
                   loanOutName,
                   batchStatus,
                   batchType,
                   clientType,
                   projectLocationID,
                   locationId,
                   workStatus,
                   workZone,
                   geocode,
                   locationCode,
                   unionLocalId,
                   unionId,
                   contractType,
                   occupationCode,
                   updateUser,
                   negotiationRate,
                   dmnegotiationRate,
                   guaranteeHours,
                   rateUnit,
                   estimatedGross,
                   gridDate,
                   gridIndex,
                   timeIn,
                   timeOut,
                   tk1value,
                   travelHours,
                   meal1TimeOut,
                   meal1TimeIn,
                   meal2TimeOut,
                   meal2TimeIn,
                   totalGross,
                   isdeleted,
                   updatedOn,
                   updatedBy,
                   zipCode,
                   isErrored,
                   projectEmployeeId,
                   occupationId,
                   contractUnionScheduleOccupationId,
                   jobTitle,
                   employeeName,
                   isexpense,
                   mTimeIn,
                   mTimeOut,
                   mNDBTimeOut,
                   mNDBTimeIn,
                   mMeal1TimeOut,
                   mMeal1TimeIn,
                   mMeal2TimeOut,
                   mMeal2TimeIn,
                   expenseAcct,
                   expenseDate,
                   expenseId,
                   expenseName,
                   expenseRate,
                   expenseProjectLocationId,
                   defaultMsgs,
                   expenseQuantity,
                   hireLocationId,
                   source,
                   rentalDays
            FROM
                   #tmp_final_result
            ORDER BY
                   sourceTable ASC;
        END TRY
        BEGIN CATCH
            DECLARE @ErrorMessage NVARCHAR(4000);
            DECLARE @ErrorSeverity INT;
            DECLARE @ErrorState INT;

            SET @ErrorMessage
                = CONCAT(
                            'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                            ISNULL(ERROR_LINE(), '0'), ' and error message is ', ERROR_MESSAGE()
                        );
            SET @ErrorSeverity = ERROR_SEVERITY();
            SET @ErrorState = ERROR_STATE();

            RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
        END CATCH;

    END;

GO