SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_get_payroll_details
(
    @P_Payroll_Input_Id BIGINT,
    @P_Batch_Id BIGINT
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
                      AND Is_Deleted = 0
            );

    DROP TABLE IF EXISTS #timecard_details;
    CREATE TABLE #timecard_details
    (
        id INT IDENTITY(1, 1),
        TableName VARCHAR(50),
        BatchId INT,
        GuaranteedDays BIGINT,
        GuaranteedHours DECIMAL(32, 6),
        HeaderItemId VARCHAR(250),
        HireLocationId BIGINT,
        InterfaceId VARCHAR(20),
        NegotiatedRate DECIMAL(32, 6),
        PayPremiumOverTime BIT,
        PayrollBatchId INT,
        PayrollProjectId INT,
        PayrollReferenceId BIGINT,
        TimecardId BIGINT,
        WorkEndDate DATE,
        WorkStartDate DATE,
        Zipcode INT,
        EmployeeTypeId TINYINT,
        EmployeeId INT,
        Last4SSN INT,
        employeePayrollReferenceId INT,
        JobTitleCode VARCHAR(20),
        JobTitleId INT,
        JobTitleMappedValue VARCHAR(20),
        JobTitleOriginalValue VARCHAR(20),
        JobTitlePayrollReferenceId INT,
        CreationTime DATETIME,
        CreatorUserId INT,
        Notes VARCHAR(20),
        RateUnitId INT,
        RateUnitMappedValue VARCHAR(20),
        RateUnitOriginalValue VARCHAR(20),
        RateUnitPayrollReferenceId INT,
        UnionLocalId VARCHAR(20),
        UnionLocalMappedValue VARCHAR(20),
        UnionLocalOriginalValue VARCHAR(20),
        UnionLocalPayrollReferenceId VARCHAR(20),
        UnionLocalUnionId VARCHAR(20),
        WorkLocationId INT,
        WorkLocationMappedValue VARCHAR(20),
        WorkLocationOriginalValue VARCHAR(20),
        WorkLocationPayrollReferenceId VARCHAR(20),
        WorkLocationPayrollClientLocationId INT
    );

    INSERT INTO #timecard_details
    (
        TableName,
        BatchId,
        GuaranteedDays,
        GuaranteedHours,
        HeaderItemId,
        HireLocationId,
        InterfaceId,
        NegotiatedRate,
        PayPremiumOverTime,
        PayrollBatchId,
        PayrollProjectId,
        PayrollReferenceId,
        TimecardId,
        WorkEndDate,
        WorkStartDate,
        Zipcode,
        EmployeeTypeId,
        EmployeeId,
        Last4SSN,
        employeePayrollReferenceId,
        JobTitleCode,
        JobTitleId,
        JobTitleMappedValue,
        JobTitleOriginalValue,
        JobTitlePayrollReferenceId,
        CreationTime,
        CreatorUserId,
        Notes,
        RateUnitId,
        RateUnitMappedValue,
        RateUnitOriginalValue,
        RateUnitPayrollReferenceId,
        UnionLocalId,
        UnionLocalMappedValue,
        UnionLocalOriginalValue,
        UnionLocalPayrollReferenceId,
        UnionLocalUnionId,
        WorkLocationId,
        WorkLocationMappedValue,
        WorkLocationOriginalValue,
        WorkLocationPayrollReferenceId,
        WorkLocationPayrollClientLocationId
    )
    SELECT 'TimecardHeaderDetails',
           BatchId,
           GuaranteedDays,
           GuaranteedHours,
           HeaderItemId,
           HireLocationId,
           InterfaceId,
           NegotiatedRate,
           PayPremiumOverTime,
           PayrollBatchId,
           PayrollProjectId,
           PayrollReferenceId,
           TimecardId,
           WorkEndDate,
           WorkStartDate,
           Zipcode,
           EmployeeTypeId,
           EmployeeId,
           Last4SSN,
           employeePayrollReferenceId,
           JobTitleCode,
           JobTitleId,
           JobTitleMappedValue,
           JobTitleOriginalValue,
           JobTitlePayrollReferenceId,
           CreationTime,
           CreatorUserId,
           Notes,
           RateUnitId,
           RateUnitMappedValue,
           RateUnitOriginalValue,
           RateUnitPayrollReferenceId,
           UnionLocalId,
           UnionLocalMappedValue,
           UnionLocalOriginalValue,
           UnionLocalPayrollReferenceId,
           UnionLocalUnionId,
           WorkLocationId,
           WorkLocationMappedValue,
           WorkLocationOriginalValue,
           WorkLocationPayrollReferenceId,
           WorkLocationPayrollClientLocationId
    FROM
        OPENJSON(@json, '$.TimecardHeader')
        WITH
        (
            BatchId INT '$.BatchId',
            GuaranteedDays INT '$.GuaranteedDays',
            GuaranteedHours DECIMAL(9, 2) '$.GuaranteedHours',
            HeaderItemId VARCHAR(100) '$.HeaderItemId',
            HireLocationId VARCHAR(30) '$.HireLocationId',
            InterfaceId VARCHAR(30) '$.InterfaceId',
            NegotiatedRate DECIMAL(32, 6) '$.NegotiatedRate',
            PayPremiumOverTime VARCHAR(30) '$.PayPremiumOverTime',
            PayrollBatchId VARCHAR(30) '$.PayrollBatchId',
            PayrollProjectId VARCHAR(30) '$.PayrollProjectId',
            PayrollReferenceId VARCHAR(30) '$.PayrollReferenceId',
            TimecardId VARCHAR(30) '$.TimecardId',
            WorkEndDate VARCHAR(30) '$.WorkEndDate',
            WorkStartDate VARCHAR(30) '$.WorkStartDate',
            Zipcode VARCHAR(30) '$.Zipcode',
            JobTitle NVARCHAR(MAX) '$.JobTitle' AS JSON,
            Employee NVARCHAR(MAX) '$.Employee' AS JSON,
            NoteItems NVARCHAR(MAX) '$.NoteItems' AS JSON,
            RateUnit NVARCHAR(MAX) '$.RateUnit' AS JSON,
            UnionLocal NVARCHAR(MAX) '$.UnionLocal' AS JSON,
            WorkLocation NVARCHAR(MAX) '$.WorkLocation' AS JSON
        )
        CROSS APPLY
        OPENJSON(Employee)
        WITH
        (
            EmployeeTypeId VARCHAR(20) '$.EmployeeTypeId',
            EmployeeId VARCHAR(200) '$.Id',
            Last4SSN VARCHAR(20) '$.Last4SSN',
            employeePayrollReferenceId VARCHAR(200) '$.PayrollReferenceId'
        )
        CROSS APPLY
        OPENJSON(JobTitle)
        WITH
        (
            JobTitleCode VARCHAR(20) '$.Code',
            JobTitleId VARCHAR(200) '$.Id',
            JobTitleMappedValue VARCHAR(20) '$.MappedValue',
            JobTitleOriginalValue VARCHAR(200) '$.OriginalValue',
            JobTitlePayrollReferenceId VARCHAR(200) '$.PayrollReferenceId'
        )
        CROSS APPLY
        OPENJSON(NoteItems)
        WITH
        (
            CreationTime VARCHAR(200) '$.CreationTime',
            CreatorUserId VARCHAR(5) '$.CreatorUserId',
            Notes VARCHAR(200) '$.Notes'
        )
        CROSS APPLY
        OPENJSON(RateUnit)
        WITH
        (
            RateUnitId VARCHAR(200) '$.Id',
            RateUnitMappedValue VARCHAR(20) '$.MappedValue',
            RateUnitOriginalValue VARCHAR(20) '$.OriginalValue',
            RateUnitPayrollReferenceId VARCHAR(200) '$.PayrollReferenceId'
        )
        CROSS APPLY
        OPENJSON(UnionLocal)
        WITH
        (
            UnionLocalId VARCHAR(200) '$.Id',
            UnionLocalMappedValue VARCHAR(20) '$.MappedValue',
            UnionLocalOriginalValue VARCHAR(20) '$.OriginalValue',
            UnionLocalPayrollReferenceId VARCHAR(200) '$.PayrollReferenceId',
            UnionLocalUnionId VARCHAR(200) '$.UnionId'
        )
        CROSS APPLY
        OPENJSON(WorkLocation)
        WITH
        (
            WorkLocationId VARCHAR(200) '$.Id',
            WorkLocationMappedValue VARCHAR(20) '$.MappedValue',
            WorkLocationOriginalValue VARCHAR(20) '$.OriginalValue',
            WorkLocationPayrollReferenceId VARCHAR(200) '$.PayrollReferenceId',
            WorkLocationPayrollClientLocationId VARCHAR(200) '$.PayrollClientLocationId'
        );

    SELECT DISTINCT
           *
    FROM #timecard_details;


	--------------------------------#timecard_day_details--------------------------------------------------

    DROP TABLE IF EXISTS #timecard_day_details;
    CREATE TABLE #timecard_day_details
    (
        id INT IDENTITY(1, 1),
        TableName VARCHAR(20),
        DriveTime INT,
        Gross VARCHAR(20),
        DayGuaranteedHours DECIMAL(32, 6),
        IsGraceMeal1 BIT,
        IsGraceMeal2 BIT,
        IsGraceWrap BIT,
        IsHalfDay BIT,
        IsNDB BIT,
        IsWalkingMeal BIT,
        LineItemId VARCHAR(250),
        Notes VARCHAR(250),
        PayrollReferenceId VARCHAR(20),
        Rate DECIMAL(32, 6),
        [Set] VARCHAR(20),
        SuggestedRate DECIMAL(32, 6),
        Tk10Value VARCHAR(20),
        Tk1Value VARCHAR(20),
        Tk2Value VARCHAR(20),
        Tk4Value VARCHAR(20),
        Tk5Value VARCHAR(20),
        Tk6Value VARCHAR(20),
        Tk7Value VARCHAR(20),
        Tk8Value VARCHAR(20),
        Tk9Value VARCHAR(20),
        UnPaidTravelHoursFrom DECIMAL(32, 6),
        UnPaidTravelHoursTo DECIMAL(32, 6),
        WorkCity VARCHAR(20),
        WorkDate DATE,
        WorkState VARCHAR(20),
        Zipcode VARCHAR(20),
        AccountCode VARCHAR(20),
        Episode VARCHAR(20),
        FreeField1 VARCHAR(100),
        FreeField2 VARCHAR(100),
        FreeField3 VARCHAR(100),
        FreeField4 VARCHAR(100),
        FreeField5 VARCHAR(100),
        Location VARCHAR(20),
        AccountingFieldsset VARCHAR(20),
        AdditionalLocationId VARCHAR(20),
        AdditionalLocationMappedValue VARCHAR(20),
        AdditionalLocationOriginalValue VARCHAR(20),
        AdditionalLocationPayrollClientLocationId VARCHAR(20),
        AdditionalLocationPayrollReferenceId VARCHAR(20),
        TimeIn DECIMAL(32, 6),
        TimeOut DECIMAL(32, 6),
        TimecardTimeType TINYINT,
        WorkStatusId INT,
        WorkStatusMappedValue VARCHAR(20),
        WorkStatusOriginalValue VARCHAR(20),
        WorkStatusPayrollReferenceId VARCHAR(20),
        WorkZoneId VARCHAR(20),
        WorkZoneMappedValue VARCHAR(20),
        WorkZoneOriginalValue VARCHAR(20),
        WorkZonePayrollReferenceId VARCHAR(20)
    );
    INSERT INTO #timecard_day_details
    (
        TableName,
        DriveTime,
        Gross,
        DayGuaranteedHours,
        IsGraceMeal1,
        IsGraceMeal2,
        IsGraceWrap,
        IsHalfDay,
        IsNDB,
        IsWalkingMeal,
        LineItemId,
        Notes,
        PayrollReferenceId,
        Rate,
        [Set],
        SuggestedRate,
        Tk10Value,
        Tk1Value,
        Tk2Value,
        Tk4Value,
        Tk5Value,
        Tk6Value,
        Tk7Value,
        Tk8Value,
        Tk9Value,
        UnPaidTravelHoursFrom,
        UnPaidTravelHoursTo,
        WorkCity,
        WorkDate,
        WorkState,
        Zipcode,
        AccountCode,
        Episode,
        FreeField1,
        FreeField2,
        FreeField3,
        FreeField4,
        FreeField5,
        Location,
        AccountingFieldsset,
        AdditionalLocationId,
        AdditionalLocationMappedValue,
        AdditionalLocationOriginalValue,
        AdditionalLocationPayrollClientLocationId,
        AdditionalLocationPayrollReferenceId,
        TimeIn,
        TimeOut,
        TimecardTimeType,
        WorkStatusId,
        WorkStatusMappedValue,
        WorkStatusOriginalValue,
        WorkStatusPayrollReferenceId,
        WorkZoneId,
        WorkZoneMappedValue,
        WorkZoneOriginalValue,
        WorkZonePayrollReferenceId
    )
    SELECT DISTINCT
           'TimecardDayDetails',
           DriveTime,
           Gross,
           DayGuaranteedHours,
           IsGraceMeal1,
           IsGraceMeal2,
           IsGraceWrap,
           IsHalfDay,
           IsNDB,
           IsWalkingMeal,
           LineItemId,
           Notes,
           PayrollReferenceId,
           Rate,
           [Set],
           SuggestedRate,
           Tk10Value,
           Tk1Value,
           Tk2Value,
           Tk4Value,
           Tk5Value,
           Tk6Value,
           Tk7Value,
           Tk8Value,
           Tk9Value,
           UnPaidTravelHoursFrom,
           UnPaidTravelHoursTo,
           WorkCity,
           WorkDate,
           WorkState,
           Zipcode,
           AccountCode,
           Episode,
           FreeField1,
           FreeField2,
           FreeField3,
           FreeField4,
           FreeField5,
           Location,
           AccountingFieldsset,
           AdditionalLocationId,
           AdditionalLocationMappedValue,
           AdditionalLocationOriginalValue,
           AdditionalLocationPayrollClientLocationId,
           AdditionalLocationPayrollReferenceId,
           TimeIn,
           TimeOut,
           TimecardTimeType,
           WorkStatusId,
           WorkStatusMappedValue,
           WorkStatusOriginalValue,
           WorkStatusPayrollReferenceId,
           WorkZoneId,
           WorkZoneMappedValue,
           WorkZoneOriginalValue,
           WorkZonePayrollReferenceId
    FROM
        OPENJSON(@json, '$.TimecardLineItems')
        WITH
        (
            DriveTime VARCHAR(30) '$.DriveTime',
            Gross VARCHAR(30) '$.Gross',
            DayGuaranteedHours VARCHAR(30) '$.GuaranteedHours',
            IsGraceMeal1 VARCHAR(30) '$.IsGraceMeal1',
            IsGraceMeal2 VARCHAR(30) '$.IsGraceMeal2',
            IsGraceWrap VARCHAR(30) '$.IsGraceWrap',
            IsHalfDay VARCHAR(30) '$.IsHalfDay',
            IsNDB VARCHAR(30) '$.IsNDB',
            IsWalkingMeal VARCHAR(30) '$.IsWalkingMeal',
            LineItemId VARCHAR(300) '$.LineItemId',
            Notes VARCHAR(300) '$.IsHalfDay',
            PayrollReferenceId VARCHAR(30) '$.PayrollReferenceId',
            Rate VARCHAR(300) '$.Rate',
            [Set] VARCHAR(30) '$.Set',
            SuggestedRate VARCHAR(30) '$.SuggestedRate',
            Tk10Value VARCHAR(30) '$.Tk10Value',
            Tk1Value VARCHAR(30) '$.Tk1Value',
            Tk2Value VARCHAR(30) '$.Tk2Value',
            Tk4Value VARCHAR(30) '$.Tk4Value',
            Tk5Value VARCHAR(30) '$.Tk5Value',
            Tk6Value VARCHAR(30) '$.Tk6Value',
            Tk7Value VARCHAR(30) '$.Tk7Value',
            Tk8Value VARCHAR(30) '$.Tk8Value',
            Tk9Value VARCHAR(30) '$.Tk9Value',
            UnPaidTravelHoursFrom VARCHAR(30) '$.UnPaidTravelHoursFrom',
            UnPaidTravelHoursTo VARCHAR(30) '$.UnPaidTravelHoursTo',
            WorkCity VARCHAR(30) '$.WorkCity',
            WorkDate VARCHAR(30) '$.WorkDate',
            WorkState VARCHAR(30) '$.WorkState',
            Zipcode VARCHAR(30) '$.Zipcode',
            AccountingFields NVARCHAR(MAX) '$.AccountingFields' AS JSON,
            AdditionalJobTitle VARCHAR(30) '$.AdditionalJobTitle',
            AdditionalLocation NVARCHAR(MAX) '$.AdditionalLocation' AS JSON,
            TimeInOuts NVARCHAR(MAX) '$.TimeInOuts' AS JSON,
            WorkStatus NVARCHAR(MAX) '$.WorkStatus' AS JSON,
            WorkZone NVARCHAR(MAX) '$.WorkZone' AS JSON
        )
        CROSS APPLY
        OPENJSON(AccountingFields)
        WITH
        (
            AccountCode VARCHAR(30) '$.AccountCode',
            Episode VARCHAR(100) '$.Episode',
            FreeField1 VARCHAR(100) '$.FreeField1',
            FreeField2 VARCHAR(100) '$.FreeField2',
            FreeField3 VARCHAR(100) '$.FreeField3',
            FreeField4 VARCHAR(100) '$.FreeField4',
            FreeField5 VARCHAR(100) '$.FreeField5',
            Location VARCHAR(100) '$.Location',
            AccountingFieldsset VARCHAR(100) '$.Set'
        )
        CROSS APPLY
        OPENJSON(AdditionalLocation)
        WITH
        (
            AdditionalLocationId VARCHAR(200) '$.Id',
            AdditionalLocationMappedValue VARCHAR(20) '$.MappedValue',
            AdditionalLocationOriginalValue VARCHAR(20) '$.OriginalValue',
            AdditionalLocationPayrollClientLocationId VARCHAR(200) '$.PayrollClientLocationId',
            AdditionalLocationPayrollReferenceId VARCHAR(200) '$.PayrollReferenceId'
        )
        CROSS APPLY
        OPENJSON(TimeInOuts)
        WITH
        (
            TimeIn VARCHAR(20) '$.TimeIn',
            TimeOut VARCHAR(20) '$.TimeOut',
            TimecardTimeType VARCHAR(20) '$.TimecardTimeType'
        )
        CROSS APPLY
        OPENJSON(WorkStatus)
        WITH
        (
            WorkStatusId VARCHAR(200) '$.Id',
            WorkStatusMappedValue VARCHAR(20) '$.MappedValue',
            WorkStatusOriginalValue VARCHAR(20) '$.OriginalValue',
            WorkStatusPayrollReferenceId VARCHAR(200) '$.PayrollReferenceId'
        )
        CROSS APPLY
        OPENJSON(WorkZone)
        WITH
        (
            WorkZoneId VARCHAR(200) '$.Id',
            WorkZoneMappedValue VARCHAR(20) '$.MappedValue',
            WorkZoneOriginalValue VARCHAR(20) '$.OriginalValue',
            WorkZonePayrollReferenceId VARCHAR(200) '$.PayrollReferenceId'
        );

    SELECT DISTINCT
           id,
           TableName,
           DriveTime,
           Gross,
           DayGuaranteedHours,
           IsGraceMeal1,
           IsGraceMeal2,
           IsGraceWrap,
           IsHalfDay,
           IsNDB,
           IsWalkingMeal,
           LineItemId,
           Notes,
           PayrollReferenceId,
           Rate,
           [Set],
           SuggestedRate,
           Tk10Value,
           Tk1Value,
           Tk2Value,
           Tk4Value,
           Tk5Value,
           Tk6Value,
           Tk7Value,
           Tk8Value,
           Tk9Value,
           UnPaidTravelHoursFrom,
           UnPaidTravelHoursTo,
           WorkCity,
           WorkDate,
           WorkState,
           Zipcode,
           AccountCode,
           Episode,
           FreeField1,
           FreeField2,
           FreeField3,
           FreeField4,
           FreeField5,
           Location,
           AccountingFieldsset,
           AdditionalLocationId,
           AdditionalLocationMappedValue,
           AdditionalLocationOriginalValue,
           AdditionalLocationPayrollClientLocationId,
           AdditionalLocationPayrollReferenceId,
           TimeIn,
           TimeOut,
           TimecardTimeType,
           WorkStatusId,
           WorkStatusMappedValue,
           WorkStatusOriginalValue,
           WorkStatusPayrollReferenceId,
           WorkZoneId,
           WorkZoneMappedValue,
           WorkZoneOriginalValue,
           WorkZonePayrollReferenceId
    FROM #timecard_day_details;
	--------------------------------#timecard_expense_details--------------------------------------------------

    DROP TABLE IF EXISTS #timecard_expense_details;
    CREATE TABLE #timecard_expense_details
    (
        id INT IDENTITY(1, 1),
        TableName VARCHAR(20),
        ExpenseDate DATE,
        ExpenseDefId VARCHAR(10),
        ExpenseName VARCHAR(100),
        ExpenseQuantity DECIMAL(32, 6),
        ExpenseRate DECIMAL(32, 6),
        ExpenseTK1 VARCHAR(20),
        PayrollReferenceId VARCHAR(20),
        ReimbursementItemId VARCHAR(250)
    );

    INSERT INTO #timecard_expense_details
    (
        TableName,
        ExpenseDate,
        ExpenseDefId,
        ExpenseName,
        ExpenseQuantity,
        ExpenseRate,
        ExpenseTK1,
        PayrollReferenceId,
        ReimbursementItemId
    )
    SELECT 'ExpenseDetails',
           ExpenseDate,
           ExpenseDefId,
           ExpenseName,
           ExpenseQuantity,
           ExpenseRate,
           ExpenseTK1,
           PayrollReferenceId,
           ReimbursementItemId
    FROM
        OPENJSON(@json, '$.TimecardReimbursementItems')
        WITH
        (
            ExpenseDate VARCHAR(100) '$.ExpenseDate',
            ExpenseDefId VARCHAR(100) '$.ExpenseDefId',
            ExpenseName VARCHAR(200) '$.ExpenseName',
            ExpenseQuantity DECIMAL(32, 6) '$.ExpenseQuantity',
            ExpenseRate DECIMAL(32, 6) '$.ExpenseRate',
            ExpenseTK1 VARCHAR(20) '$.ExpenseTK1',
            PayrollReferenceId VARCHAR(20) '$.PayrollReferenceId',
            ReimbursementItemId VARCHAR(200) '$.ReimbursementItemId'
        );

    SELECT DISTINCT
           *
    FROM #timecard_expense_details;


END;

GO