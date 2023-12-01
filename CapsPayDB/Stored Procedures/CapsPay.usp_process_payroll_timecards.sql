SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_process_payroll_timecards
(
    @P_Payroll_Input_Id BIGINT,
    @P_Batch_Id BIGINT,
    @P_User_Id INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN TRY
        DECLARE @json VARCHAR(MAX) =
                (
                    SELECT Payroll_Input
                    FROM CapsPay.Payroll_Input
                    WHERE Payroll_Input_Id = @P_Payroll_Input_Id
                );

        DECLARE @projectId INT;
        DECLARE @clientId INT;

        SELECT @clientId
            = (SUBSTRING(
                            SUBSTRING(Project, CHARINDEX('|', Project, 1) + 1, LEN(Project)),
                            1,
                            CHARINDEX('|', SUBSTRING(Project, CHARINDEX('|', Project, 1) + 1, LEN(Project)), 1) - 1
                        )
              ),
               @projectId
                   = (SUBSTRING(
                                   SUBSTRING(Project, CHARINDEX('|', Project, 1) + 1, LEN(Project)),
                                   CHARINDEX('|', SUBSTRING(Project, CHARINDEX('|', Project, 1) + 1, LEN(Project)), 1)
                                   + 1,
                                   LEN(Project)
                               )
                     )
        FROM
            OPENJSON(@json, '$.PackageHeader')
            WITH
            (
                PackageTrackingId VARCHAR(200) '$.PackageTrackingId',
                Project VARCHAR(200) '$.Project'
            );

        IF OBJECT_ID('tempdb..#timecard_details') IS NOT NULL
            DROP TABLE #timecard_details;

        CREATE TABLE #timecard_details
        (
            id INT IDENTITY(1, 1),
            eorId TINYINT,
            timecardHeaderId BIGINT,
            timecardDayId BIGINT,
            timecardTypeId TINYINT,
            timecardType VARCHAR(5),
            startOfWeek DATE,
            ssn VARCHAR(20),
            eorEmployeeId INT,
            employeeId INT,
            firstName VARCHAR(200),
            lastName VARCHAR(200),
            batchId BIGINT,
            batchStatus VARCHAR(20),
            batchType VARCHAR(20),
            clientId INT,
            clientType VARCHAR(30),
            projectId INT,
            projectLocationID INT,
            locationId INT,
            workState VARCHAR(30),
            geocode VARCHAR(50),
            locationCode VARCHAR(20),
            unionLocalId INT,
            unionId VARCHAR(30),
            contractType VARCHAR(40),
            occupationCode VARCHAR(250),
            updateUser INT,
            isClientUser BIT NOT NULL
                DEFAULT ((0)),
            hireLocationId INT NULL,
            negotiationRate DECIMAL(32, 6),
            rateUnit VARCHAR(1),
            guaranteeHours DECIMAL(18, 6),
            guaranteeDays INT,
            hourlyPayRate DECIMAL(1, 1),
            scaleOtRate DECIMAL(1, 1),
            hourlyOTRate DECIMAL(1, 1),
            IsForcePremOtBasedOn10 BIT NOT NULL
                DEFAULT ((0)),
            isPayPremiumOt BIT NOT NULL
                DEFAULT ((0)),
            isAllowPartialWorkWeek BIT NOT NULL
                DEFAULT ((0)),
            isAllowPayBelowScale BIT NOT NULL
                DEFAULT ((0)),
            dayOverride INT NULL,
            isOnProducerWeek BIT NOT NULL
                DEFAULT ((0)),
            prodFeeCap DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            distantProdFeeCap DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            isCfwtExempt BIT NOT NULL
                DEFAULT ((0)),
            isSickTimeAccrual BIT NOT NULL
                DEFAULT ((0)),
            isDeductionCalculated BIT NOT NULL
                DEFAULT ((0)),
            isForceNoFringeCalc BIT NOT NULL
                DEFAULT ((0)),
            estimatedGross DECIMAL(32, 2) NOT NULL
                DEFAULT ((0)),
            isStartOfWeekChanged BIT NOT NULL
                DEFAULT ((0)),
            contractId INT,
            gridDate DATE,
            gridIndex TINYINT,
            dayLocationCode VARCHAR(10) NULL,
            timeIn DECIMAL(4, 2) NULL,
            timeOut DECIMAL(4, 2) NULL,
            AICPCode VARCHAR(20),
            GlCCode VARCHAR(20),
            isHourcardDay BIT NOT NULL
                DEFAULT ((0)),
            isNdb BIT NOT NULL
                DEFAULT ((0)),
            isHalfDay BIT NOT NULL
                DEFAULT ((0)),
            NDBTimeOut DECIMAL(4, 2) NULL,
            NDBTimeIn DECIMAL(4, 2) NULL,
            meal1TimeOut DECIMAL(4, 2) NULL,
            meal1TimeIn DECIMAL(4, 2) NULL,
            meal2TimeOut DECIMAL(4, 2) NULL,
            meal2TimeIn DECIMAL(4, 2) NULL,
            isApplyGracePeriod1 BIT NOT NULL
                DEFAULT ((0)),
            isApplyGracePeriod2 BIT NOT NULL
                DEFAULT ((0)),
            isApplyWrapPeriod BIT NOT NULL
                DEFAULT ((0)),
            isAutoApplyWrapGrace BIT NOT NULL
                DEFAULT ((0)),
            isWalkingMeal1 BIT NOT NULL
                DEFAULT ((0)),
            isWalkingMeal2 BIT NOT NULL
                DEFAULT ((0)),
            isWork BIT NOT NULL
                DEFAULT ((0)),
            isProduction BIT NOT NULL
                DEFAULT ((0)),
            isIdle BIT NOT NULL
                DEFAULT ((0)),
            isHoliday BIT NOT NULL
                DEFAULT ((0)),
            isTravel BIT NOT NULL
                DEFAULT ((0)),
            isWaiveMp1 BIT NOT NULL
                DEFAULT ((0)),
            isWaiveMp2 BIT NOT NULL
                DEFAULT ((0)),
            isWet BIT NOT NULL
                DEFAULT ((0)),
            isSmoke BIT NOT NULL
                DEFAULT ((0)),
            isDust BIT NOT NULL
                DEFAULT ((0)),
            isSnow BIT NOT NULL
                DEFAULT ((0)),
            isWig BIT NOT NULL
                DEFAULT ((0)),
            isMakeup BIT NOT NULL
                DEFAULT ((0)),
            isAdditionalSpot BIT NOT NULL
                DEFAULT ((0)),
            isPhotoDouble BIT NOT NULL
                DEFAULT ((0)),
            isIntegration BIT NOT NULL
                DEFAULT ((0)),
            isForeignUse BIT NOT NULL
                DEFAULT ((0)),
            bump TINYINT NOT NULL
                DEFAULT ((0)),
            prodFee TINYINT NOT NULL
                DEFAULT ((0)),
            dayProdFeeCap TINYINT NOT NULL
                DEFAULT ((0)),
            distantProdFee TINYINT NOT NULL
                DEFAULT ((0)),
            dayDistantProdFeeCap TINYINT NOT NULL
                DEFAULT ((0)),
            stuntAdjustment TINYINT NOT NULL
                DEFAULT ((0)),
            isDayEndedInGold BIT NOT NULL
                DEFAULT ((0)),
            isCalcProdFee BIT NOT NULL
                DEFAULT ((0)),
            isWorkTotalIncludeTravel BIT NOT NULL
                DEFAULT ((0)),
            isTruckLoadingBump BIT NOT NULL
                DEFAULT ((0)),
            isVenueMealPaid BIT NOT NULL
                DEFAULT ((0)),
            otRuleId INT NOT NULL
                DEFAULT ((0)),
            mpRuleId INT NOT NULL
                DEFAULT ((0)),
            cdRuleId INT NOT NULL
                DEFAULT ((0)),
            codRuleId INT NOT NULL
                DEFAULT ((0)),
            rvRuleId INT NOT NULL
                DEFAULT ((0)),
            npRuleId INT NOT NULL
                DEFAULT ((0)),
            isCalcError BIT NOT NULL
                DEFAULT ((0)),
            mpAmount DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            meal1Units DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            meal2Units DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            npAmount DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            np1xAmount DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            longDayAmount DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            rvCalculatedGross DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            rvCalculatedHours DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            isContractUnionHoliday BIT NOT NULL
                DEFAULT ((0)),
            minimumCallHours DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            dayWorkState VARCHAR(50) NULL,
            isPayProdFee BIT NOT NULL
                DEFAULT ((0)),
            lastUsedMultiplier DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            lastUsedRate DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            elapsedHours DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            deficitHours DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            actaulHours DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            totalGross DECIMAL(1, 1) NOT NULL
                DEFAULT ((0)),
            isCodRuleChangeDay BIT NOT NULL
                DEFAULT ((0)),
            isCodRuleChangeStartDay BIT NOT NULL
                DEFAULT ((0)),
            priorityDay INT NULL,
            isDisallowInOutTimes BIT NOT NULL
                DEFAULT ((0)),
            isdeleted BIT NOT NULL
                DEFAULT ((0)),
            updateCount SMALLINT NOT NULL
                DEFAULT ((0)),
            updatedOn DATETIME NOT NULL
                DEFAULT ((GETDATE())),
            updatedBy INT,
            timecardTrackingId VARCHAR(300) NOT NULL,
            zipCode VARCHAR(20) NULL,
            tcDocumentPageNumbers VARCHAR(20),
            defaultMsgs VARCHAR(8000) NULL,
            isErrored BIT NOT NULL
                DEFAULT ((0)),
            projectEmployeeId INT NULL,
            occupationId INT NULL,
            contractUnionScheduleOccupationId INT NULL,
            jobTitle VARCHAR(500) NULL,
            employeeName VARCHAR(500) NULL,
            AcctBoxRentalAICP VARCHAR(20) NULL,
            PayRateBoxRental DECIMAL(32, 6),
            AcctPerdiemNonTaxAICP VARCHAR(20) NULL,
            PayRatePerdiemNonTax DECIMAL(32, 6),
            AcctPerdiemTaxAICP VARCHAR(20) NULL,
            PayRatePerdiemTax DECIMAL(32, 6),
            AcctMileageNonTaxAICP VARCHAR(20) NULL,
            PayRateMileageNonTax DECIMAL(32, 6),
            AcctMileageTaxAICP VARCHAR(20) NULL,
            PayRateMileageTax DECIMAL(32, 6),
            AcctKitRentalAICP VARCHAR(20) NULL,
            PayRateKitRental DECIMAL(32, 6),
            AcctHazardAICP VARCHAR(20) NULL,
            PayRateHazard DECIMAL(32, 6),
            AcctCarAllowanceAICP VARCHAR(20) NULL,
            PayRateCarAllowance DECIMAL(32, 6),
            AcctMultiCamAICP VARCHAR(20) NULL,
            PayRateMultiCam DECIMAL(32, 6),
            AcctPerdiemAdvAICP VARCHAR(20) NULL,
            PayRatePerdiemAdv DECIMAL(32, 6),
            AcctMileageAdvAICP VARCHAR(20) NULL,
            PayRateMileageAdv DECIMAL(32, 6),
            AcctMealAllowanceAICP VARCHAR(20) NULL,
            PayRateMealAllowance DECIMAL(32, 6),
            AcctSalAdvAICP VARCHAR(20) NULL,
            PayRateSalAdv DECIMAL(32, 6),
            AcctLodgingNonTaxAICP VARCHAR(20) NULL,
            PayRateLodgingNonTax DECIMAL(32, 6),
            AcctLodgingTaxAICP VARCHAR(20) NULL,
            PayRateLodgingTax DECIMAL(32, 6),
            AcctOtherAICP VARCHAR(20) NULL,
            PayRateOther DECIMAL(32, 6),
            isexpense BIT NOT NULL
                DEFAULT ((0)),
            Dayrate DECIMAL(32, 6),
            mTimeIn DECIMAL(4, 2),
            mTimeOut DECIMAL(4, 2),
            mNDBTimeOut DECIMAL(4, 2),
            mNDBTimeIn DECIMAL(4, 2),
            mMeal1TimeOut DECIMAL(4, 2),
            mMeal1TimeIn DECIMAL(4, 2),
            mMeal2TimeOut DECIMAL(4, 2),
            mMeal2TimeIn DECIMAL(4, 2),
            taxId VARCHAR(50),
            loanOutCorporation VARCHAR(200),
            isMaskSSN BIT NOT NULL
                DEFAULT ((0)),
            isfirstlastname BIT NOT NULL
                DEFAULT ((0)),
            isMilitaryTime INT NOT NULL
                DEFAULT ((0))
        );

        INSERT INTO #timecard_details
        (
            timecardTypeId,
            timecardType,
            startOfWeek,
            ssn,
            eorEmployeeId,
            employeeId,
            firstName,
            lastName,
            batchId,
            batchStatus,
            batchType,
            clientId,
            clientType,
            projectId,
            projectLocationID,
            locationId,
            workState,
            geocode,
            locationCode,
            unionLocalId,
            unionId,
            contractType,
            occupationCode,
            updateUser,
            isClientUser,
            hireLocationId,
            negotiationRate,
            rateUnit,
            guaranteeHours,
            guaranteeDays,
            hourlyPayRate,
            scaleOtRate,
            hourlyOTRate,
            IsForcePremOtBasedOn10,
            isPayPremiumOt,
            isAllowPartialWorkWeek,
            isAllowPayBelowScale,
            dayOverride,
            isOnProducerWeek,
            prodFeeCap,
            distantProdFeeCap,
            isCfwtExempt,
            isSickTimeAccrual,
            isDeductionCalculated,
            isForceNoFringeCalc,
            estimatedGross,
            isStartOfWeekChanged,
            contractId,
            gridDate,
            gridIndex,
            dayLocationCode,
            timeIn,
            timeOut,
            AICPCode,
            GlCCode,
            isHourcardDay,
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
            isAutoApplyWrapGrace,
            isWalkingMeal1,
            isWalkingMeal2,
            isWork,
            isProduction,
            isIdle,
            isHoliday,
            isTravel,
            isWaiveMp1,
            isWaiveMp2,
            isWet,
            isSmoke,
            isDust,
            isSnow,
            isWig,
            isMakeup,
            isAdditionalSpot,
            isPhotoDouble,
            isIntegration,
            isForeignUse,
            bump,
            prodFee,
            dayProdFeeCap,
            distantProdFee,
            dayDistantProdFeeCap,
            stuntAdjustment,
            isDayEndedInGold,
            isCalcProdFee,
            isWorkTotalIncludeTravel,
            isTruckLoadingBump,
            isVenueMealPaid,
            otRuleId,
            mpRuleId,
            cdRuleId,
            codRuleId,
            rvRuleId,
            npRuleId,
            isCalcError,
            mpAmount,
            meal1Units,
            meal2Units,
            npAmount,
            np1xAmount,
            longDayAmount,
            rvCalculatedGross,
            rvCalculatedHours,
            isContractUnionHoliday,
            minimumCallHours,
            dayWorkState,
            isPayProdFee,
            lastUsedMultiplier,
            lastUsedRate,
            elapsedHours,
            deficitHours,
            actaulHours,
            totalGross,
            isCodRuleChangeDay,
            isCodRuleChangeStartDay,
            priorityDay,
            isDisallowInOutTimes,
            isdeleted,
            updateCount,
            updatedOn,
            updatedBy,
            timecardTrackingId,
            zipCode,
            tcDocumentPageNumbers,
            employeeName,
            AcctBoxRentalAICP,
            PayRateBoxRental,
            AcctPerdiemNonTaxAICP,
            PayRatePerdiemNonTax,
            AcctPerdiemTaxAICP,
            PayRatePerdiemTax,
            AcctMileageNonTaxAICP,
            PayRateMileageNonTax,
            AcctMileageTaxAICP,
            PayRateMileageTax,
            AcctKitRentalAICP,
            PayRateKitRental,
            AcctHazardAICP,
            PayRateHazard,
            AcctCarAllowanceAICP,
            PayRateCarAllowance,
            AcctMultiCamAICP,
            PayRateMultiCam,
            AcctPerdiemAdvAICP,
            PayRatePerdiemAdv,
            AcctMileageAdvAICP,
            PayRateMileageAdv,
            AcctMealAllowanceAICP,
            PayRateMealAllowance,
            AcctSalAdvAICP,
            PayRateSalAdv,
            AcctLodgingNonTaxAICP,
            PayRateLodgingNonTax,
            AcctLodgingTaxAICP,
            PayRateLodgingTax,
            AcctOtherAICP,
            PayRateOther,
            Dayrate,
            taxId,
            loanOutCorporation,
            isMaskSSN,
            isfirstlastname,
            isMilitaryTime
        )
        SELECT DISTINCT
               3 AS timecardTypeId,
               --timecardheaderId=-1,  
               'CREW' AS timecardType,
               IIF(TRY_CONVERT(DATE, weekEndingDate) IS NOT NULL, DATEADD(DAY, -6, weekEndingDate), NULL) AS startOfWeek,
               REPLACE(REPLACE(ssn, '-', ''), ' ', '') AS ssn,
               NULL AS eorEmployeeId,
               NULL AS employeeId,
               NULL AS firstName,
               NULL AS lastName,
               @P_Batch_Id AS batchId,
               NULL AS batchStatus,
               NULL AS batchType,
               @clientId AS clientId,
               NULL AS clientType,
               @projectId AS projectId,
               NULL AS projectLocationID,
               NULL AS locationId,
               NULL AS workState,
               NULL AS geocode,
               NULL AS locationCode,
               NULL AS unionlocalId,
               unionId AS unionId,
               NULL AS contractType,
               occCode AS occupationCode,
               @P_User_Id updateUser,
               0 AS isClientUser,
               NULL AS hireLocationId,
               dmRate AS negotiationRate,
               IIF(dmFrequency IN ( 'HR', 'H' ),
                   'H',
                   IIF(dmFrequency IN ( 'DAY', 'D' ),
                       'D',
                       IIF(dmFrequency IN ( 'WEEK', 'W' ),
                           'W',
                           IIF(dmFrequency = 'BW',
                               'BW',
                               IIF(dmFrequency = 'SM',
                                   'SM',
                                   IIF(dmFrequency = 'M',
                                       'M',
                                       IIF(dmFrequency = 'Q',
                                        'Q',
                                        IIF(dmFrequency = 'SA', 'SA', IIF(dmFrequency = 'A', 'A', NULL))))))))) AS rateUnit,
               dmGuaranteedHours AS guaranteeHours,
               dmGuaranteedDays AS guaranteeDays,
               0 AS hourlyPayRate,
               0 AS scaleOtRate,
               0 AS hourlyOTRate,
               0 AS IsForcePremOtBasedOn10,
               0 AS isPayPremiumOt,
               0 AS isAllowPartialWorkWeek,
               0 AS isAllowPayBelowScale,
               0 AS dayOverride,
               0 AS isOnProducerWeek,
               0 AS prodFeeCap,
               0 AS distantProdFeeCap,
               0 AS isCfwtExempt,
               0 AS isSickTimeAccrual,
               0 AS isDeductionCalculated,
               0 AS isForceNoFringeCalc,
               0 AS estimatedGross,
               0 AS isStartOfWeekChanged,

               --null as timeCardDayId=0  
               NULL AS contractId,
               IIF(
                   TRY_CONVERT(DATE, REPLACE(
                                                REPLACE(
                                                           REPLACE(REPLACE(timecardDetailsEarnedDate, ' ', ''), '-O', '-'),
                                                           '-U',
                                                           '-'
                                                       ),
                                                'M20',
                                                ''
                                            )) IS NOT NULL,
                   REPLACE(REPLACE(REPLACE(REPLACE(timecardDetailsEarnedDate, ' ', ''), '-O', '-'), '-U', '-'), 'M20', ''),
                   NULL) AS gridDate,
               0 AS gridIndex,
               NULL AS daylocationCode,
               timecardDetailsCallTime AS timeIn,
               timecardDetailsWrapTime AS [timeOut],
               timecardDetailsAccountCode AS AICPCode,
               NULL AS GlCCode,
               0 AS isHourcardDay,
               0 AS isNdb,
               0 AS isHalfDay,
               NULL AS NDBOut,
               NULL AS NDBIn,
               timecardDetailsMeal1Out AS meal1Out,
               timecardDetailsMeal1In AS meal1In,
               timecardDetailsMeal2Out AS meal2Out,
               timecardDetailsMeal2In AS meal2In,
               0 AS isApplyGracePeriod1,
               0 AS isApplyGracePeriod2,
               0 AS isApplyWrapPeriod,
               0 AS isAutoApplyWrapGrace,
               0 AS isWalkingMeal1,
               0 AS isWalkingMeal2,
               0 AS isWork,
               0 AS isProduction,
               0 AS isIdle,
               0 AS isHoliday,
               0 AS isTravel,
               0 AS isWaiveMp1,
               0 AS isWaiveMp2,
               0 AS isWet,
               0 AS isSmoke,
               0 AS isDust,
               0 AS isSnow,
               0 AS isWig,
               0 AS isMakeup,
               0 AS isAdditionalSpot,
               0 AS isPhotoDouble,
               0 AS isIntegration,
               0 AS isForeignUse,
               0 AS bump,
               0 AS prodFee,
               0 AS prodFeeCap,
               0 AS distantProdFee,
               0 AS distantProdFeeCap,
               0 AS stuntAdjustment,
               0 AS isDayEndedInGold,
               0 AS isCalcProdFee,
               0 AS isWorkTotalIncludeTravel,
               0 AS isTruckLoadingBump,
               0 AS isVenueMealPaid,
               0 AS otRuleId,
               0 AS mpRuleId,
               0 AS cdRuleId,
               0 AS codRuleId,
               0 AS rvRuleId,
               0 AS npRuleId,
               0 AS isCalcError,
               0 AS mpAmount,
               0 AS meal1Units,
               0 AS meal2Units,
               0 AS npAmount,
               0 AS np1xAmount,
               0 AS longDayAmount,
               0 AS rvCalculatedGross,
               0 AS rvCalculatedHours,
               0 AS isContractUnionHoliday,
               0 AS minimumCallHours,
               NULL AS dayworkState,
               0 AS isPayProdFee,
               0 AS lastUsedMultiplier,
               0 AS lastUsedRate,
               0 AS elapsedHours,
               0 AS deficitHours,
               0 AS actaulHours,
               0 AS totalGross,
               0 AS isCodRuleChangeDay,
               0 AS isCodRuleChangeStartDay,
               0 AS priorityDay,
               0 AS isDisallowInOutTimes,
               0 AS isdeleted,
               0 AS updateCount,
               GETDATE() AS updatedOn,
               @P_User_Id AS updatedBy,
               timecardTrackingId,
               timecardDetailsLocation AS zipCode,
               tcDocumentPageNumbers,
               employeeName,
               AcctBoxRentalAICP,
               PayRateBoxRental,
               AcctPerdiemNonTaxAICP,
               PayRatePerdiemNonTax,
               AcctPerdiemTaxAICP,
               PayRatePerdiemTax,
               AcctMileageNonTaxAICP,
               PayRateMileageNonTax,
               AcctMileageTaxAICP,
               PayRateMileageTax,
               AcctKitRentalAICP,
               PayRateKitRental,
               AcctHazardAICP,
               PayRateHazard,
               AcctCarAllowanceAICP,
               PayRateCarAllowance,
               AcctMultiCamAICP,
               PayRateMultiCam,
               AcctPerdiemAdvAICP,
               PayRatePerdiemAdv,
               AcctMileageAdvAICP,
               PayRateMileageAdv,
               AcctMealAllowanceAICP,
               PayRateMealAllowance,
               AcctSalAdvAICP,
               PayRateSalAdv,
               AcctLodgingNonTaxAICP,
               PayRateLodgingNonTax,
               AcctLodgingTaxAICP,
               PayRateLodgingTax,
               AcctOtherAICP,
               PayRateOther,
               timecardDetailsRate AS Dayrate,
               taxId,
               loanOutCorporation,
               CASE
                   WHEN TRY_PARSE(LEFT(ssn, 3)AS INT) IS NULL THEN
                       1
                   ELSE
                       0
               END AS isMaskSSN,
               0 AS isfirstlastname,
               IIF(ISNULL(timecardDetailsStandardTime, 0) = 1, 0, 1) AS isMilitaryTime
        FROM
            OPENJSON(@json, '$.Timecards')
            WITH
            (
                timecardTrackingId VARCHAR(100) '$.TimecardTrackingId',
                timecardVendorTrackingId INT '$.TimecardVendorTrackingId',
                tcDocumentPageNumbers NVARCHAR(10) '$.TcDocumentPageNumbers',
                interventionRequired VARCHAR(10) '$.InterventionRequired',
                interventionDescription VARCHAR(500) '$.InterventionDescription',
                employee NVARCHAR(MAX) '$.Employee' AS JSON,
                weekEndingDate DATE '$.WeekEndingDate',
                unionId VARCHAR(100) '$.Union',
                occupation NVARCHAR(MAX) '$.Occupation' AS JSON,
                schedule VARCHAR(200) '$.Schedule',
                headerPayRate DECIMAL(32, 6) '$.PayRate',
                contract NVARCHAR(MAX) '$.Contract' AS JSON,
                dealmemo NVARCHAR(MAX) '$.DealMemo' AS JSON,
                comment VARCHAR(1000) '$.Comment',
                expectedTotal DECIMAL(32, 6) '$.ExpectedTotal',
                timecardDetails NVARCHAR(MAX) '$.TimecardDetails' AS JSON,
                expenses NVARCHAR(MAX) '$.Reimbursement' AS JSON
            )
            CROSS APPLY
            OPENJSON(employee)
            WITH
            (
                ssn VARCHAR(20) '$.Code',
                employeeName VARCHAR(200) '$.Name',
                taxId VARCHAR(50) '$.TaxId',
                loanOutCorporation VARCHAR(200) '$.LoanOut'
            )
            CROSS APPLY
            OPENJSON(occupation)
            WITH
            (
                occCode VARCHAR(200) '$.Code',
                jobtitle VARCHAR(500) '$.Name'
            )
            CROSS APPLY
            OPENJSON(contract)
            WITH
            (
                contractcode VARCHAR(1000) '$.Code',
                contractName VARCHAR(1000) '$.Name'
            )
            CROSS APPLY
            OPENJSON(dealmemo)
            WITH
            (
                dmGuaranteedGross DECIMAL(32, 6) '$.GuaranteedGross',
                dmFrequency VARCHAR(20) '$.Frequency',
                dmRate DECIMAL(18, 6) '$.Rate',
                dmGuaranteedHours DECIMAL(18, 6) '$.GuaranteedHours',
                dmGuaranteedDays INT '$.GuaranteedDays'
            )
            CROSS APPLY
            OPENJSON(timecardDetails)
            WITH
            (
                timecardDetailsEarnedDate VARCHAR(50) '$.EarnedDate',
                timecardDetailsWeekday VARCHAR(3) '$.Weekday',
                timecardDetailsOccupation NVARCHAR(MAX) '$.Occupation' AS JSON,
                timecardDetailsLocationType VARCHAR(3) '$.LocationType',
                timecardDetailsDayType VARCHAR(50) '$.DayType',
                timecardDetailsCallTime DECIMAL(18, 2) '$.CallTime',
                timecardDetailsMeal1Out DECIMAL(18, 2) '$.Meal1Out',
                timecardDetailsMeal1In DECIMAL(18, 2) '$.Meal1In',
                timecardDetailsMeal2Out DECIMAL(18, 2) '$.Meal2Out',
                timecardDetailsMeal2In DECIMAL(18, 2) '$.Meal2In',
                timecardDetailsWrapTime DECIMAL(18, 2) '$.WrapTime',
                timecardDetailsRate DECIMAL(18, 6) '$.Rate',
                timecardDetailsAccountCode VARCHAR(50) '$.AccountCode',
                timecardDetailsLocation VARCHAR(50) '$.Location',
                timecardDetailsSet VARCHAR(50) '$.Set',
                timecardDetailsWorkState VARCHAR(10) '$.WorkState',
                timecardDetailsWorkCity VARCHAR(100) '$.WorkCity',
                timecardDetailsStandardTime INT '$.StandardTime'
            )
            CROSS APPLY
            OPENJSON(timecardDetailsOccupation)
            WITH
            (
                dayOccCode VARCHAR(500),
                dayJobTitle VARCHAR(1000)
            )
            CROSS APPLY
            OPENJSON(expenses)
            WITH
            (
                AcctBoxRentalAICP VARCHAR(20) '$.AcctBoxRental',
                PayRateBoxRental DECIMAL(32, 6) '$.PayRateBoxRental',
                AcctPerdiemNonTaxAICP VARCHAR(20) '$.AcctPerdiemNonTax',
                PayRatePerdiemNonTax DECIMAL(32, 6) '$.PayRatePerdiemNonTax',
                AcctPerdiemTaxAICP VARCHAR(20) '$.AcctPerdiemTax',
                PayRatePerdiemTax DECIMAL(32, 6) '$.PayRatePerdiemTax',
                AcctMileageNonTaxAICP VARCHAR(20) '$.AcctMileageNonTax',
                PayRateMileageNonTax DECIMAL(20, 6) '$.PayRateMileageNonTax',
                AcctMileageTaxAICP VARCHAR(20) '$.AcctMileageTax',
                PayRateMileageTax DECIMAL(32, 6) '$.PayRateMileageTax',
                AcctKitRentalAICP VARCHAR(20) '$.AcctKitRental',
                PayRateKitRental DECIMAL(32, 6) '$.PayRateKitRental',
                AcctHazardAICP VARCHAR(20) '$.AcctHazard',
                PayRateHazard DECIMAL(32, 6) '$.PayRateHazard',
                AcctCarAllowanceAICP VARCHAR(20) '$.AcctCarAllowance',
                PayRateCarAllowance DECIMAL(32, 6) '$.PayRateCarAllowance',
                AcctMultiCamAICP VARCHAR(20) '$.AcctMultiCam',
                PayRateMultiCam DECIMAL(32, 6) '$.PayRateMultiCam',
                AcctPerdiemAdvAICP VARCHAR(20) '$.AcctPerdiemAdv',
                PayRatePerdiemAdv DECIMAL(32, 6) '$.PayRatePerdiemAdv',
                AcctMileageAdvAICP VARCHAR(20) '$.AcctMileageAdv',
                PayRateMileageAdv DECIMAL(32, 6) '$.PayRateMileageAdv',
                AcctMealAllowanceAICP VARCHAR(20) '$.AcctMealAllowance',
                PayRateMealAllowance DECIMAL(32, 6) '$.PayRateMealAllowance',
                AcctSalAdvAICP VARCHAR(20) '$.AcctSalAdv',
                PayRateSalAdv DECIMAL(32, 6) '$.PayRateSalAdv',
                AcctLodgingNonTaxAICP VARCHAR(20) '$.AcctLodgingNonTax',
                PayRateLodgingNonTax DECIMAL(32, 6) '$.PayRateLodgingNonTax',
                AcctLodgingTaxAICP VARCHAR(20) '$.AcctLodgingTax',
                PayRateLodgingTax DECIMAL(20, 6) '$.PayRateLodgingTax',
                AcctOtherAICP VARCHAR(20) '$.AcctOther',
                PayRateOther DECIMAL(32, 6) '$.PayRateOther'
            )
        ORDER BY startOfWeek;

        /*****eor id mapping******************************************************/
        UPDATE tc
        SET tc.eorId = cl.Eor_Id
        FROM #timecard_details tc
            JOIN CapsPay.Cl_Client cl
                ON tc.clientId = cl.Client_Id
                   AND cl.Is_Deleted = 0;

        UPDATE tc
        SET tc.ssn = cl_emp.Ssn,
            tc.isMaskSSN = 0,
            tc.employeeId = cl_emp.Employee_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON RIGHT(tc.ssn, 4) = RIGHT(cl_emp.Ssn, 4)
                   AND ISNULL(tc.ssn, '') != ''
                   AND cl_emp.Client_Id = tc.clientId
        WHERE tc.isMaskSSN = 1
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
            SELECT 1
            FROM CapsPay.Eo_Eor_Employee emp
            WHERE emp.Employee_Type_Id = 2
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
                                                                                                      '''',
                                                                                                      ''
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
                                                                                                         '''',
                                                                                                         ''
                                                                                                     )
              );

        UPDATE tc
        SET tc.ssn = cl_emp.Ssn,
            tc.isMaskSSN = 0,
            tc.employeeId = cl_emp.Employee_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON RIGHT(tc.ssn, 4) = RIGHT(cl_emp.Ssn, 4)
                   AND cl_emp.Client_Id = tc.clientId
                   AND ISNULL(tc.ssn, '') != ''
        WHERE tc.isMaskSSN = 1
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
            SELECT 1
            FROM CapsPay.Eo_Eor_Employee emp
            WHERE emp.Employee_Type_Id != 2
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
                                                                                                      '''',
                                                                                                      ''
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
                                                                                                         '''',
                                                                                                         ''
                                                                                                     )
              );

        UPDATE tc
        SET tc.ssn = cl_emp.SSN,
            tc.isMaskSSN = 0
        FROM #timecard_details tc
            JOIN CapsPay.Eo_Eor_Employee_Master cl_emp
                ON RIGHT(tc.ssn, 4) = RIGHT(cl_emp.SSN, 4)
        WHERE tc.isMaskSSN = 1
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
                                                                                                             ),
                                                                                                      '''',
                                                                                                      ''
                                                                                                  );

        UPDATE tc
        SET tc.ssn = cl_emp.SSN,
            tc.isMaskSSN = 0
        FROM #timecard_details tc
            JOIN CapsPay.Eo_Eor_Employee_Master cl_emp
                ON RIGHT(tc.ssn, 4) = RIGHT(cl_emp.SSN, 4)
                   AND ISNULL(tc.ssn, '') != ''
        WHERE tc.isMaskSSN = 1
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
                                                                                                             ),
                                                                                                      '''',
                                                                                                      ''
                                                                                                  );


        UPDATE tc
        SET tc.ssn = cl_emp.Ssn,
            tc.isMaskSSN = 0,
            tc.employeeId = cl_emp.Employee_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON ISNULL(tc.ssn, '') = ''
                   AND cl_emp.Client_Id = tc.clientId
        WHERE tc.isMaskSSN = 1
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
            SELECT 1
            FROM CapsPay.Eo_Eor_Employee emp
            WHERE emp.Employee_Type_Id = 2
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
                                                                                                      '''',
                                                                                                      ''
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
                                                                                                         '''',
                                                                                                         ''
                                                                                                     )
              );

        UPDATE tc
        SET tc.ssn = cl_emp.Ssn,
            tc.isMaskSSN = 0,
            tc.employeeId = cl_emp.Employee_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON cl_emp.Client_Id = tc.clientId
                   AND ISNULL(tc.ssn, '') = ''
        WHERE tc.isMaskSSN = 1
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
            SELECT 1
            FROM CapsPay.Eo_Eor_Employee emp
            WHERE emp.Employee_Type_Id != 2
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
                                                                                                      '''',
                                                                                                      ''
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
                                                                                                         '''',
                                                                                                         ''
                                                                                                     )
              );

        -------MILITARY TIME LOGIC START---------  
        UPDATE tc
        SET tc.mTimeIn = CONVERT(INT, tc.timeIn) + (CONVERT(DECIMAL(4, 2), tc.timeIn - CONVERT(INT, tc.timeIn)) / 0.6)
        FROM #timecard_details tc
        WHERE tc.timeIn IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mTimeIn = tc.timeIn
        FROM #timecard_details tc
        WHERE tc.timeIn IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        UPDATE tc
        SET tc.mNDBTimeOut = IIF(tc.NDBTimeOut < tc.timeIn, 24, 0)
                             + (CONVERT(INT, tc.NDBTimeOut)
                                + (CONVERT(DECIMAL(4, 2), tc.NDBTimeOut - CONVERT(INT, tc.NDBTimeOut)) / 0.6)
                               )
        FROM #timecard_details tc
        WHERE tc.NDBTimeOut IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mNDBTimeOut = tc.NDBTimeOut
        FROM #timecard_details tc
        WHERE tc.NDBTimeOut IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        UPDATE tc
        SET tc.mNDBTimeIn = IIF((tc.NDBTimeIn < COALESCE(tc.NDBTimeOut, tc.timeIn) OR tc.NDBTimeIn < tc.timeIn), 24, 0)
                            + (CONVERT(INT, tc.NDBTimeIn)
                               + (CONVERT(DECIMAL(4, 2), tc.NDBTimeIn - CONVERT(INT, tc.NDBTimeIn)) / 0.6)
                              )
        FROM #timecard_details tc
        WHERE tc.NDBTimeIn IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mNDBTimeIn = tc.NDBTimeIn
        FROM #timecard_details tc
        WHERE tc.NDBTimeIn IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        UPDATE tc
        SET tc.mMeal1TimeOut = IIF(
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
        FROM #timecard_details tc
        WHERE meal1TimeOut IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mMeal1TimeOut = tc.meal1TimeOut
        FROM #timecard_details tc
        WHERE meal1TimeOut IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );



        UPDATE tc
        SET tc.mMeal1TimeIn = IIF(
                                  (
                                      tc.meal1TimeIn < COALESCE(tc.meal1TimeOut, tc.NDBTimeIn, tc.NDBTimeOut, tc.timeIn)
                                      OR tc.meal1TimeIn < tc.NDBTimeIn
                                      OR tc.meal1TimeIn < tc.NDBTimeOut
                                      OR tc.meal1TimeIn < tc.timeIn
                                  ),
                                  24,
                                  0)
                              + (CONVERT(INT, tc.meal1TimeIn)
                                 + (CONVERT(DECIMAL(4, 2), tc.meal1TimeIn - CONVERT(INT, tc.meal1TimeIn)) / 0.6)
                                )
        FROM #timecard_details tc
        WHERE tc.meal1TimeIn IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mMeal1TimeIn = tc.meal1TimeIn
        FROM #timecard_details tc
        WHERE tc.meal1TimeIn IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );


        UPDATE tc
        SET tc.mMeal2TimeOut = IIF(
                                   (
                                       tc.meal2TimeOut < COALESCE(
                                                                     tc.meal1TimeIn,
                                                                     tc.meal1TimeOut,
                                                                     tc.NDBTimeIn,
                                                                     tc.NDBTimeOut,
                                                                     tc.timeIn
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
        FROM #timecard_details tc
        WHERE tc.meal2TimeOut IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mMeal2TimeOut = tc.meal2TimeOut
        FROM #timecard_details tc
        WHERE tc.meal2TimeOut IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );


        UPDATE tc
        SET tc.mMeal2TimeIn = IIF(
                                  (
                                      tc.meal2TimeIn < COALESCE(
                                                                   tc.meal2TimeOut,
                                                                   tc.meal1TimeIn,
                                                                   tc.meal1TimeOut,
                                                                   tc.NDBTimeIn,
                                                                   tc.NDBTimeOut,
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
        FROM #timecard_details tc
        WHERE tc.meal2TimeIn IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mMeal2TimeIn = tc.meal2TimeIn
        FROM #timecard_details tc
        WHERE tc.meal2TimeIn IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        UPDATE tc
        SET tc.mTimeOut = IIF(
                              (
                                  tc.timeOut < COALESCE(
                                                           tc.meal2TimeIn,
                                                           tc.meal2TimeOut,
                                                           tc.meal1TimeIn,
                                                           tc.meal1TimeOut,
                                                           tc.NDBTimeIn,
                                                           tc.NDBTimeOut,
                                                           tc.timeIn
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
        FROM #timecard_details tc
        WHERE tc.timeOut IS NOT NULL
              AND NOT EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        --already in miltry time
        UPDATE tc
        SET tc.mTimeOut = tc.timeOut
        FROM #timecard_details tc
        WHERE tc.timeOut IS NOT NULL
              AND EXISTS
        (
            SELECT 1
            FROM #timecard_details itc
            WHERE tc.timecardTrackingId = itc.timecardTrackingId
                  AND itc.isMilitaryTime = 1
        );

        -------MILITARY TIME LOGIC END---------  

        DROP TABLE IF EXISTS #startOfWeeks;

        CREATE TABLE #startOfWeeks
        (
            id INT IDENTITY(0, 1),
            startOfWeek DATE
        );

        INSERT INTO #startOfWeeks
        (
            startOfWeek
        )
        SELECT DISTINCT
               startOfWeek
        FROM #timecard_details
        WHERE startOfWeek IS NOT NULL;

        DROP TABLE IF EXISTS #griddates;

        CREATE TABLE #griddates
        (
            startOfWeek DATE,
            gridDate DATE,
            gridIndex TINYINT
        );

        DECLARE @startWeekCount INT =
                (
                    SELECT COUNT(DISTINCT startOfWeek)FROM #timecard_details
                );
        DECLARE @i TINYINT = 0;
        DECLARE @j INT = 0;
        WHILE (@j < @startWeekCount)
        BEGIN

            WHILE (@i < 7)
            BEGIN
                PRINT @i;
                INSERT INTO #griddates
                (
                    startOfWeek,
                    gridDate,
                    gridIndex
                )
                SELECT st.startOfWeek,
                       DATEADD(DAY, @i, st.startOfWeek),
                       @i
                FROM #startOfWeeks st
                WHERE st.id = @j;
                SET @i = @i + 1;
            END;
            SET @i = 0;
            SET @j = @j + 1;
        END;
        UPDATE tc
        SET defaultMsgs = CONCAT('xxx-xx-', RIGHT(tc.ssn, 4), ' ', tc.employeeName, ' : ')
        FROM #timecard_details tc;
        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = defaultMsgs + 'input earned date is null or not in date format; '
        FROM #timecard_details tc
        WHERE tc.gridDate IS NULL;

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = defaultMsgs + 'start of week is null or not in date format; '
        FROM #timecard_details tc
        WHERE tc.startOfWeek IS NULL;

        UPDATE tc
        SET tc.gridIndex = gi.gridIndex
        FROM #timecard_details tc
            JOIN #griddates gi
                ON gi.startOfWeek = tc.startOfWeek
                   AND gi.gridDate = tc.gridDate;




        UPDATE tc
        SET tc.contractType = conttype.Contract_Type
        FROM CapsPay.Cl_Project proj
            JOIN #timecard_details tc
                ON proj.Project_Id = tc.projectId
            JOIN CapsPay.Hg_Contract_Type conttype
                ON conttype.Contract_Type_Id = proj.Contract_Type_Id
        WHERE tc.contractType IS NULL;

        UPDATE tc
        SET tc.clientType = cltype.Client_Type
        FROM CapsPay.Cl_Client cl
            JOIN #timecard_details tc
                ON cl.Client_Id = tc.clientId
            JOIN CapsPay.Cl_Client_Type cltype
                ON cltype.Client_Type_Id = cl.Client_Type_Id;

        UPDATE tc
        SET tc.batchStatus = pb.Batch_Status,
            tc.batchType = pb.Batch_Type
        FROM #timecard_details tc
            JOIN CapsPay.Pa_Batch pb
                ON tc.batchId = pb.Batch_Id;

        UPDATE tc
        SET tc.projectLocationID = projloc.Project_Location_Id,
            tc.locationId = projloc.Location_Id,
            tc.workState = loc.Loc_Code,
            tc.geocode = projloc.Geocode,
            tc.locationCode = loc.Loc_Code
        FROM #timecard_details tc
            JOIN CapsPay.Cl_Project_Location projloc
                ON tc.projectId = projloc.Project_Id
                   AND projloc.Is_Deleted = 0
            JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = projloc.Location_Id
                   AND loc.Is_Deleted = 0
        WHERE (
                  projloc.Zip = tc.zipCode
                  OR LEFT(projloc.Zip, 5) = tc.zipCode
              );

        UPDATE tc
        SET tc.batchStatus = pb.Batch_Status,
            tc.batchType = pb.Batch_Type
        FROM #timecard_details tc
            JOIN CapsPay.Pa_Batch pb
                ON tc.batchId = pb.Batch_Id;
        WITH minProjectLocation
        AS (SELECT tc.timecardTrackingId,
                   MIN(projloc.Project_Location_Id) AS project_location_id
            FROM #timecard_details tc
                JOIN CapsPay.Cl_Project_Location projloc
                    ON tc.projectId = projloc.Project_Id
                       AND projloc.Is_Deleted = 0
            GROUP BY tc.timecardTrackingId),
             defaultLocationDetails
        AS (SELECT mprojloc.timecardTrackingId,
                   mprojloc.project_location_id,
                   projloc.Location_Id,
                   loc.Loc_State,
                   loc.Loc_Code,
                   projloc.Geocode
            FROM minProjectLocation mprojloc
                JOIN CapsPay.Cl_Project_Location projloc
                    ON mprojloc.project_location_id = projloc.Project_Location_Id
                       AND projloc.Is_Deleted = 0
                JOIN CapsPay.Su_Location loc
                    ON projloc.Location_Id = loc.Location_Id
                       AND loc.Is_Deleted = 0)
        UPDATE tc
        SET isErrored = 1,
            tc.projectLocationID = defloc.project_location_id,
            tc.locationId = defloc.Location_Id,
            tc.workState = defloc.Loc_State,
            tc.geocode = defloc.Geocode,
            tc.locationCode = defloc.Loc_Code,
            tc.defaultMsgs = defaultMsgs + 'Location details defaulted for the date '
                             + CONVERT(VARCHAR(50), tc.gridDate) + '; '
        FROM #timecard_details tc
            JOIN defaultLocationDetails defloc
                ON tc.timecardTrackingId = defloc.timecardTrackingId
        WHERE tc.projectLocationID IS NULL
              AND tc.gridDate IS NOT NULL;

        DROP TABLE IF EXISTS #defaultUnions;

        SELECT DISTINCT
               t2.Union_Id AS unionId,
               t2.Description AS description,
               t2.Union_Local_Id AS unionLocalId,
               t2.Is_Non_Union AS isNonUnion,
               t2.Is_Allow_Ot_Premium AS isAllowOtPremium,
               co.Is_Hide_Drive_Time AS isHideDriveTime,
               co.Is_Hide_Unpaid_Travel AS isHideUnpaidTravel,
               tc.projectLocationID,
               s.Schedule_Id,
               s.Union_Contract_Id,
               tc.timecardTrackingId
        INTO #defaultUnions
        FROM #timecard_details tc
            INNER JOIN CapsPay.Cl_Project_Location projloc
                ON (
                       projloc.Zip = tc.zipCode
                       OR LEFT(projloc.Zip, 5) = tc.zipCode
                   )
                   AND tc.projectId = projloc.Project_Id
                   AND projloc.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Contract_Work_Location contworkloc WITH (NOLOCK)
                ON projloc.Location_Id = contworkloc.Location_Id
                   AND contworkloc.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Union_Contract t1 WITH (NOLOCK)
                ON contworkloc.Contract_Id = t1.Contract_Id
                   AND t1.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local t2 WITH (NOLOCK)
                ON t1.Union_Local_Id = t2.Union_Local_Id
                   AND t2.Is_Deleted = 0
            --INNER JOIN CapsPay.Hg_Contract_Work_Location t4  WITH (NOLOCK) ON t4.Contract_Id = t1.Contract_Id AND t4.Is_Deleted = 0  
            INNER JOIN CapsPay.Hg_Contract co WITH (NOLOCK)
                ON co.Contract_Id = t1.Contract_Id
                   AND co.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule s WITH (NOLOCK)
                ON s.Union_Contract_Id = t1.Union_Contract_Id
                   AND s.Is_Deleted = 0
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
            INNER JOIN CapsPay.Tc_Timecard_Type tc_type WITH (NOLOCK)
                ON tc_type.Timecard_Type_Id = s.Timecard_Type_Id
        WHERE t1.Is_Deleted = 0
              AND cont_type.Contract_Type = tc.contractType
              AND
              (
                  cc.Contract_Id IS NOT NULL
                  OR prc.Contract_Id IS NOT NULL
              )
              AND (s.Timecard_Type_Id != 5)
        ORDER BY t2.Union_Id,
                 t2.Description;

        UPDATE tc
        SET tc.unionLocalId = def.unionLocalId
        FROM #timecard_details tc
            JOIN #defaultUnions def
                ON tc.unionId = def.unionId
                   AND def.projectLocationID = tc.projectLocationID
                   AND def.timecardTrackingId = tc.timecardTrackingId
        WHERE tc.unionId IS NOT NULL;

        UPDATE tc
        SET tc.firstName = cl_emp.First_Name,
            tc.lastName = cl_emp.Last_Name,
            tc.employeeId = cl_emp.Employee_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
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
                                   SELECT 1
                                   FROM CapsPay.Eo_Eor_Employee emp
                                   WHERE emp.Employee_Type_Id = 2
                                         AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                         AND tc.eorId = emp.Eor_Id
                               )
                       )
                   )
                   AND cl_emp.Is_Deleted = 0
        WHERE tc.clientId = cl_emp.Client_Id
              AND tc.employeeId IS NULL;


        UPDATE tc
        SET tc.firstName = cl_emp.First_Name,
            tc.lastName = cl_emp.Last_Name,
            tc.employeeId = cl_emp.Employee_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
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
                                   SELECT 1
                                   FROM CapsPay.Eo_Eor_Employee emp
                                   WHERE emp.Employee_Type_Id != 2
                                         AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                         AND tc.eorId = emp.Eor_Id
                               )
                       )
                   )
                   AND cl_emp.Is_Deleted = 0
        WHERE tc.clientId = cl_emp.Client_Id
              AND tc.employeeId IS NULL;

        UPDATE tc
        SET tc.projectEmployeeId = projemp.Project_Employee_Id,
            tc.eorEmployeeId = cl_emp.Eor_Employee_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.clientId = cl_emp.Client_Id
                   AND cl_emp.Is_Deleted = 0
                   AND tc.ssn = cl_emp.Ssn
                   AND tc.employeeId = cl_emp.Employee_Id
                   AND cl_emp.Is_Deleted = 0
                   AND ISNULL(tc.ssn, '') != ''
            JOIN CapsPay.Em_Project_Employee projemp
                ON cl_emp.Employee_Id = projemp.Employee_Id
                   AND projemp.Project_Id = tc.projectId
                   AND projemp.Is_Deleted = 0;


        UPDATE tc
        SET tc.firstName = empm.First_Name,
            tc.lastName = empm.Last_Name
        FROM #timecard_details tc
            JOIN CapsPay.Eo_Eor_Employee_Master empm
                ON tc.ssn = empm.SSN
                   AND empm.Is_Deleted = 0
                   AND ISNULL(tc.ssn, '') != '';

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(defaultMsgs, 'Employee SSN is masked;'),
            tc.eorEmployeeId = cl_emp.Eor_Employee_Id,
            tc.employeeId = cl_emp.Employee_Id,
            tc.firstName = cl_emp.First_Name,
            tc.lastName = cl_emp.Last_Name,
            tc.projectEmployeeId = projemp.Project_Employee_Id,
            tc.ssn = cl_emp.Ssn
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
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
                                                                         ),
                                                                   ' ',
                                                                   ''
                                                               ),
                                                        ',',
                                                        ''
                                                    )
                          )
                       OR (tc.employeeName = REPLACE(
                                                        REPLACE(
                                                                   CONCAT(
                                                                             TRIM(cl_emp.Last_Name),
                                                                             TRIM(cl_emp.First_Name)
                                                                         ),
                                                                   ' ',
                                                                   ''
                                                               ),
                                                        ',',
                                                        ''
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
                                   SELECT 1
                                   FROM CapsPay.Eo_Eor_Employee emp
                                   WHERE emp.Employee_Type_Id = 2
                                         AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                         AND tc.eorId = emp.Eor_Id
                               )
                       )
                   )
                   AND cl_emp.Is_Deleted = 0
            JOIN CapsPay.Em_Project_Employee projemp
                ON cl_emp.Employee_Id = projemp.Employee_Id
                   AND projemp.Project_Id = tc.projectId
                   AND projemp.Is_Deleted = 0
        WHERE (
                  tc.projectEmployeeId IS NULL
                  OR tc.employeeId IS NULL
              );


        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(defaultMsgs, 'Employee SSN is masked;'),
            tc.eorEmployeeId = cl_emp.Eor_Employee_Id,
            tc.employeeId = cl_emp.Employee_Id,
            tc.firstName = cl_emp.First_Name,
            tc.lastName = cl_emp.Last_Name,
            tc.projectEmployeeId = projemp.Project_Employee_Id,
            tc.ssn = cl_emp.Ssn
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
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
                                                                         ),
                                                                   ' ',
                                                                   ''
                                                               ),
                                                        ',',
                                                        ''
                                                    )
                          )
                       OR (tc.employeeName = REPLACE(
                                                        REPLACE(
                                                                   CONCAT(
                                                                             TRIM(cl_emp.Last_Name),
                                                                             TRIM(cl_emp.First_Name)
                                                                         ),
                                                                   ' ',
                                                                   ''
                                                               ),
                                                        ',',
                                                        ''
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
                                   SELECT 1
                                   FROM CapsPay.Eo_Eor_Employee emp
                                   WHERE emp.Employee_Type_Id != 2
                                         AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                         AND tc.eorId = emp.Eor_Id
                               )
                       )
                   )
                   AND cl_emp.Is_Deleted = 0
            JOIN CapsPay.Em_Project_Employee projemp
                ON cl_emp.Employee_Id = projemp.Employee_Id
                   AND projemp.Project_Id = tc.projectId
                   AND projemp.Is_Deleted = 0
        WHERE (
                  tc.projectEmployeeId IS NULL
                  OR tc.employeeId IS NULL
              );

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(defaultMsgs, 'Client Employee SSN is masked;'),
            tc.eorEmployeeId = cl_emp.Eor_Employee_Id,
            tc.employeeId = cl_emp.Employee_Id,
            tc.firstName = cl_emp.First_Name,
            tc.lastName = cl_emp.Last_Name,
            tc.ssn = cl_emp.Ssn
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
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
                                                                         ),
                                                                   ' ',
                                                                   ''
                                                               ),
                                                        ',',
                                                        ''
                                                    )
                          )
                       OR (tc.employeeName = REPLACE(
                                                        REPLACE(
                                                                   CONCAT(
                                                                             TRIM(cl_emp.Last_Name),
                                                                             TRIM(cl_emp.First_Name)
                                                                         ),
                                                                   ' ',
                                                                   ''
                                                               ),
                                                        ',',
                                                        ''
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
                                   SELECT 1
                                   FROM CapsPay.Eo_Eor_Employee emp
                                   WHERE emp.Employee_Type_Id = 2
                                         AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                         AND tc.eorId = emp.Eor_Id
                               )
                       )
                   )
                   AND cl_emp.Is_Deleted = 0
        WHERE tc.employeeId IS NULL;

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(defaultMsgs, 'Client Employee SSN is masked;'),
            tc.eorEmployeeId = cl_emp.Eor_Employee_Id,
            tc.employeeId = cl_emp.Employee_Id,
            tc.firstName = cl_emp.First_Name,
            tc.lastName = cl_emp.Last_Name,
            tc.ssn = cl_emp.Ssn
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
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
                                                                         ),
                                                                   ' ',
                                                                   ''
                                                               ),
                                                        ',',
                                                        ''
                                                    )
                          )
                       OR (tc.employeeName = REPLACE(
                                                        REPLACE(
                                                                   CONCAT(
                                                                             TRIM(cl_emp.Last_Name),
                                                                             TRIM(cl_emp.First_Name)
                                                                         ),
                                                                   ' ',
                                                                   ''
                                                               ),
                                                        ',',
                                                        ''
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
                                   SELECT 1
                                   FROM CapsPay.Eo_Eor_Employee emp
                                   WHERE emp.Employee_Type_Id != 2
                                         AND cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                                         AND tc.eorId = emp.Eor_Id
                               )
                       )
                   )
                   AND cl_emp.Is_Deleted = 0
        WHERE tc.employeeId IS NULL;

        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = em.Schedule_Occupation_Id,
            tc.jobTitle = schedocc.Description
        --SELECT schedocc.*  
        FROM #timecard_details tc
            JOIN #defaultUnions def
                ON tc.timecardTrackingId = def.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
            JOIN CapsPay.Em_Occupation em
                ON em.Project_Employee_Id = tc.projectEmployeeId
                   AND em.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
                   AND em.Is_Deleted = 0
        WHERE (
                  tc.occupationCode = schedocc.Occ_Code
                  OR tc.occupationCode = schedocc.Description
              )
              AND tc.unionLocalId = def.unionLocalId;

        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
            tc.jobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnions def
                ON tc.timecardTrackingId = def.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
        WHERE (
                  tc.occupationCode = schedocc.Occ_Code
                  OR tc.occupationCode = schedocc.Description
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.contractUnionScheduleOccupationId IS NULL;

        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = schedocc.Schedule_Occupation_Id,
            tc.jobTitle = schedocc.Description
        FROM #timecard_details tc
            JOIN #defaultUnions def
                ON tc.timecardTrackingId = def.timecardTrackingId
            JOIN CapsPay.Hg_Schedule_Occupation schedocc
                ON schedocc.Schedule_Id = def.Schedule_Id
                   AND schedocc.Is_Deleted = 0
        WHERE (
                  REPLACE(tc.occupationCode, ' ', '') = REPLACE(schedocc.Occ_Code, ' ', '')
                  OR REPLACE(tc.occupationCode, ' ', '') = REPLACE(schedocc.Description, ' ', '')
              )
              AND tc.unionLocalId = def.unionLocalId
              AND tc.contractUnionScheduleOccupationId IS NULL;

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(defaultMsgs, 'Union details defaulted; '),
            tc.unionLocalId = defunion.unionLocalId,
            tc.unionId = defunion.unionId
        FROM #timecard_details tc
            JOIN #defaultUnions defunion
                ON tc.timecardTrackingId = defunion.timecardTrackingId
                   AND tc.projectLocationID = defunion.projectLocationID
        WHERE tc.unionLocalId IS NULL;

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(defaultMsgs, 'Union details defaulted; '),
            tc.unionLocalId = defunion.unionLocalId,
            tc.unionId = defunion.unionId
        FROM #timecard_details tc
            JOIN #defaultUnions defunion
                ON tc.timecardTrackingId = defunion.timecardTrackingId
                   AND tc.projectLocationID = defunion.projectLocationID
        WHERE tc.unionId != defunion.unionId
              AND tc.unionId IS NULL;

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(defaultMsgs, 'Union is not mapped with the available setup; ')
        FROM #timecard_details tc
            JOIN CapsPay.Ax_Union_Local AS aul
                ON tc.unionId = aul.Union_Id
        WHERE tc.unionLocalId IS NULL;


        UPDATE tc
        SET tc.occupationId = occ.Occupation_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Occupation occ
                ON tc.projectEmployeeId = occ.Project_Employee_Id
                   AND tc.contractUnionScheduleOccupationId = occ.Schedule_Occupation_Id
                   AND occ.Is_Deleted = 0;


        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = Hso.Schedule_Occupation_Id,
            tc.occupationId = Eo.Occupation_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.clientId = cl_emp.Client_Id
                   AND tc.ssn = cl_emp.Ssn
                   AND cl_emp.Is_Deleted = 0
            JOIN CapsPay.Em_Project_Employee projemp
                ON cl_emp.Employee_Id = projemp.Employee_Id
                   AND projemp.Project_Id = tc.projectId
                   AND projemp.Is_Deleted = 0
            JOIN CapsPay.Em_Occupation Eo
                ON Eo.Project_Employee_Id = projemp.Project_Employee_Id
                   AND Eo.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule_Occupation Hso
                ON Hso.Schedule_Occupation_Id = Eo.Schedule_Occupation_Id
            JOIN CapsPay.Hg_Schedule AS hs
                ON hs.Schedule_Id = Hso.Schedule_Id
                   AND hs.Is_Deleted = 0
            JOIN CapsPay.Hg_Union_Contract AS huc
                ON huc.Union_Contract_Id = projemp.Union_Contract_Id
                   AND hs.Union_Contract_Id = huc.Union_Contract_Id
                   AND hs.Is_Deleted = 0
            JOIN CapsPay.Ax_Union_Local AS aul
                ON aul.Union_Local_Id = huc.Union_Local_Id
                   AND aul.Is_Deleted = 0
        WHERE tc.unionId = aul.Union_Id
              AND
              (
                  tc.occupationCode = Hso.Occ_Code
                  OR tc.occupationCode = Hso.Description
              )
              AND tc.contractUnionScheduleOccupationId IS NULL;

        UPDATE tc
        SET tc.contractUnionScheduleOccupationId = Hso.Schedule_Occupation_Id,
            tc.occupationId = Eo.Occupation_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON tc.clientId = cl_emp.Client_Id
                   AND tc.ssn = cl_emp.Ssn
                   AND cl_emp.Is_Deleted = 0
            JOIN CapsPay.Em_Project_Employee projemp
                ON cl_emp.Employee_Id = projemp.Employee_Id
                   AND projemp.Project_Id = tc.projectId
                   AND projemp.Is_Deleted = 0
            JOIN CapsPay.Em_Occupation Eo
                ON Eo.Project_Employee_Id = projemp.Project_Employee_Id
                   AND Eo.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule_Occupation Hso
                ON Hso.Schedule_Occupation_Id = Eo.Schedule_Occupation_Id
            JOIN CapsPay.Hg_Schedule AS hs
                ON hs.Schedule_Id = Hso.Schedule_Id
                   AND hs.Is_Deleted = 0
            JOIN CapsPay.Hg_Union_Contract AS huc
                ON huc.Union_Contract_Id = projemp.Union_Contract_Id
                   AND hs.Union_Contract_Id = huc.Union_Contract_Id
                   AND hs.Is_Deleted = 0
            JOIN CapsPay.Ax_Union_Local AS aul
                ON aul.Union_Local_Id = huc.Union_Local_Id
                   AND aul.Is_Deleted = 0
        WHERE tc.unionId = aul.Union_Id
              AND
              (
                  REPLACE(tc.occupationCode, ' ', '') = REPLACE(Hso.Occ_Code, ' ', '')
                  OR REPLACE(tc.occupationCode, ' ', '') = REPLACE(Hso.Description, ' ', '')
              )
              AND tc.contractUnionScheduleOccupationId IS NULL;
        WITH distinctOccupationCodes
        AS (SELECT DISTINCT
                   Occ_Code,
                   Description AS occDescription
            FROM CapsPay.Hg_Schedule_Occupation schedocc)
        UPDATE tc
        SET tc.isErrored = IIF(defschedocc.Occ_Code IS NULL, 1, isErrored),
            tc.defaultMsgs = CONCAT(defaultMsgs, 'Occupation details not matching; ')
        FROM #timecard_details tc
            LEFT JOIN distinctOccupationCodes defschedocc
                ON tc.occupationCode = defschedocc.Occ_Code
        WHERE contractUnionScheduleOccupationId IS NULL;

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(
                                       defaultMsgs,
                                       'There is no occupation mapping for given project employee and occupation code; '
                                   )
        FROM #timecard_details tc
        WHERE tc.occupationId IS NULL;

        UPDATE tc
        SET tc.isErrored = 1,
            tc.rateUnit = 'H',
            tc.defaultMsgs = CONCAT(defaultMsgs, 'There is no rate unit, defaulted to hourly; ')
        FROM #timecard_details tc
        WHERE tc.rateUnit IS NULL;

        UPDATE tc
        SET tc.isErrored = 1,
            tc.defaultMsgs = CONCAT(defaultMsgs, 'There is no negotiation rate; ')
        FROM #timecard_details tc
        WHERE tc.negotiationRate IS NULL;

        UPDATE tc
        SET tc.startOfWeek = pb.Work_Start_Date
        FROM #timecard_details tc
            JOIN CapsPay.Pa_Batch pb
                ON tc.batchId = pb.Batch_Id
        WHERE tc.startOfWeek IS NULL;



        UPDATE tc
        SET tc.isfirstlastname = 1
        FROM #timecard_details tc
        WHERE tc.employeeName LIKE '%,%'
              AND tc.lastName IS NULL
              AND tc.firstName IS NULL;

        UPDATE tc
        SET tc.firstName = (CONCAT(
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
                                                                                                          ',',
                                                                                                          ' '
                                                                                                      ),
                                                                                               ' ',
                                                                                               '<>'
                                                                                           ),
                                                                                    '><',
                                                                                    ''
                                                                                ),
                                                                         '<>',
                                                                         ' '
                                                                     ),
                                                              ' ',
                                                              '.'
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
                                                                                                          ),
                                                                                                   ' ',
                                                                                                   '<>'
                                                                                               ),
                                                                                        '><',
                                                                                        ''
                                                                                    ),
                                                                             '<>',
                                                                             ' '
                                                                         ),
                                                                  ' ',
                                                                  '.'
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
                                                                                                     '><',
                                                                                                     ''
                                                                                                 ),
                                                                                          '<>',
                                                                                          ' '
                                                                                      ),
                                                                               ' ',
                                                                               '.'
                                                                           ),
                                                                    '.',
                                                                    ''
                                                                )
                                                        )
                                               ),
                                      ' ',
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
                                                                                                          ',',
                                                                                                          ' '
                                                                                                      ),
                                                                                               ' ',
                                                                                               '<>'
                                                                                           ),
                                                                                    '><',
                                                                                    ''
                                                                                ),
                                                                         '<>',
                                                                         ' '
                                                                     ),
                                                              ' ',
                                                              '.'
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
                                                                                                          ),
                                                                                                   ' ',
                                                                                                   '<>'
                                                                                               ),
                                                                                        '><',
                                                                                        ''
                                                                                    ),
                                                                             '<>',
                                                                             ' '
                                                                         ),
                                                                  ' ',
                                                                  '.'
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
                                                                                                     '><',
                                                                                                     ''
                                                                                                 ),
                                                                                          '<>',
                                                                                          ' '
                                                                                      ),
                                                                               ' ',
                                                                               '.'
                                                                           ),
                                                                    '.',
                                                                    ''
                                                                )
                                                        ) - 1
                                               ),
                                      ' ',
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
                                                                                                          ',',
                                                                                                          ' '
                                                                                                      ),
                                                                                               ' ',
                                                                                               '<>'
                                                                                           ),
                                                                                    '><',
                                                                                    ''
                                                                                ),
                                                                         '<>',
                                                                         ' '
                                                                     ),
                                                              ' ',
                                                              '.'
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
                                                                                                          ),
                                                                                                   ' ',
                                                                                                   '<>'
                                                                                               ),
                                                                                        '><',
                                                                                        ''
                                                                                    ),
                                                                             '<>',
                                                                             ' '
                                                                         ),
                                                                  ' ',
                                                                  '.'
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
                                                                                                     '><',
                                                                                                     ''
                                                                                                 ),
                                                                                          '<>',
                                                                                          ' '
                                                                                      ),
                                                                               ' ',
                                                                               '.'
                                                                           ),
                                                                    '.',
                                                                    ''
                                                                )
                                                        ) - 2
                                               )
                                  )
                           )
        FROM #timecard_details tc
        WHERE tc.firstName IS NULL
              AND tc.isfirstlastname = 1;

        UPDATE tc
        SET tc.lastName = PARSENAME(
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
                                                                        '><',
                                                                        ''
                                                                    ),
                                                             '<>',
                                                             ' '
                                                         ),
                                                  ' ',
                                                  '.'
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
                                                                                              ),
                                                                                       ' ',
                                                                                       '<>'
                                                                                   ),
                                                                            '><',
                                                                            ''
                                                                        ),
                                                                 '<>',
                                                                 ' '
                                                             ),
                                                      ' ',
                                                      '.'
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
                                                                                         '><',
                                                                                         ''
                                                                                     ),
                                                                              '<>',
                                                                              ' '
                                                                          ),
                                                                   ' ',
                                                                   '.'
                                                               ),
                                                        '.',
                                                        ''
                                                    )
                                            ) + 1
                                   )
        FROM #timecard_details tc
        WHERE tc.lastName IS NULL
              AND tc.isfirstlastname = 1;

        UPDATE tc
        SET tc.lastName = (CONCAT(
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
                                                                                                         ',',
                                                                                                         ' '
                                                                                                     ),
                                                                                              ' ',
                                                                                              '<>'
                                                                                          ),
                                                                                   '><',
                                                                                   ''
                                                                               ),
                                                                        '<>',
                                                                        ' '
                                                                    ),
                                                             ' ',
                                                             '.'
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
                                                                                                         ),
                                                                                                  ' ',
                                                                                                  '<>'
                                                                                              ),
                                                                                       '><',
                                                                                       ''
                                                                                   ),
                                                                            '<>',
                                                                            ' '
                                                                        ),
                                                                 ' ',
                                                                 '.'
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
                                                                                                    '><',
                                                                                                    ''
                                                                                                ),
                                                                                         '<>',
                                                                                         ' '
                                                                                     ),
                                                                              ' ',
                                                                              '.'
                                                                          ),
                                                                   '.',
                                                                   ''
                                                               )
                                                       )
                                              ),
                                     ' ',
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
                                                                                                         ',',
                                                                                                         ' '
                                                                                                     ),
                                                                                              ' ',
                                                                                              '<>'
                                                                                          ),
                                                                                   '><',
                                                                                   ''
                                                                               ),
                                                                        '<>',
                                                                        ' '
                                                                    ),
                                                             ' ',
                                                             '.'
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
                                                                                                         ),
                                                                                                  ' ',
                                                                                                  '<>'
                                                                                              ),
                                                                                       '><',
                                                                                       ''
                                                                                   ),
                                                                            '<>',
                                                                            ' '
                                                                        ),
                                                                 ' ',
                                                                 '.'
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
                                                                                                    '><',
                                                                                                    ''
                                                                                                ),
                                                                                         '<>',
                                                                                         ' '
                                                                                     ),
                                                                              ' ',
                                                                              '.'
                                                                          ),
                                                                   '.',
                                                                   ''
                                                               )
                                                       ) - 1
                                              ),
                                     ' ',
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
                                                                                                         ',',
                                                                                                         ' '
                                                                                                     ),
                                                                                              ' ',
                                                                                              '<>'
                                                                                          ),
                                                                                   '><',
                                                                                   ''
                                                                               ),
                                                                        '<>',
                                                                        ' '
                                                                    ),
                                                             ' ',
                                                             '.'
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
                                                                                                         ),
                                                                                                  ' ',
                                                                                                  '<>'
                                                                                              ),
                                                                                       '><',
                                                                                       ''
                                                                                   ),
                                                                            '<>',
                                                                            ' '
                                                                        ),
                                                                 ' ',
                                                                 '.'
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
                                                                                                    '><',
                                                                                                    ''
                                                                                                ),
                                                                                         '<>',
                                                                                         ' '
                                                                                     ),
                                                                              ' ',
                                                                              '.'
                                                                          ),
                                                                   '.',
                                                                   ''
                                                               )
                                                       ) - 2
                                              )
                                 )
                          )
        FROM #timecard_details tc
        WHERE tc.lastName IS NULL
              AND tc.isfirstlastname = 0;

        UPDATE tc
        SET tc.firstName = PARSENAME(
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
                                                                         '><',
                                                                         ''
                                                                     ),
                                                              '<>',
                                                              ' '
                                                          ),
                                                   ' ',
                                                   '.'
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
                                                                                               ),
                                                                                        ' ',
                                                                                        '<>'
                                                                                    ),
                                                                             '><',
                                                                             ''
                                                                         ),
                                                                  '<>',
                                                                  ' '
                                                              ),
                                                       ' ',
                                                       '.'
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
                                                                                          '><',
                                                                                          ''
                                                                                      ),
                                                                               '<>',
                                                                               ' '
                                                                           ),
                                                                    ' ',
                                                                    '.'
                                                                ),
                                                         '.',
                                                         ''
                                                     )
                                             ) + 1
                                    )
        FROM #timecard_details tc
        WHERE tc.firstName IS NULL
              AND tc.isfirstlastname = 0;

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
            Is_Draft
        )
        SELECT DISTINCT
               @clientId AS Client_Id,
               tc.lastName AS Last_Name,
               tc.firstName AS First_Name,
               tc.ssn AS Ssn,
               'Crew' AS Wcomp_Type_Code,
               tc.ssn AS Am_Employee_Num,
               NULL AS Email,
               NULL AS Suta_State,
               IIF(tc.loanOutCorporation IS NOT NULL, 1, 0) AS Is_Corp_Ind,
               0 AS Is_Deleted,
               0 AS Update_Count,
               GETDATE() AS Updated_On,
               @P_User_Id AS Updated_By,
               NULL AS Eor_Employee_Id,
               'Automation_Ingestion' AS Source,
               1 AS Is_Draft
        FROM #timecard_details tc
        WHERE tc.employeeId IS NULL;

        UPDATE tc
        SET tc.employeeId = cl_emp.Employee_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON cl_emp.Ssn = tc.ssn
                   AND cl_emp.Is_Draft = 1
                   AND cl_emp.Is_Deleted = 0
                   AND ISNULL(tc.ssn, '') != '';

        UPDATE tc
        SET tc.employeeId = cl_emp.Employee_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Employee cl_emp
                ON cl_emp.Last_Name = tc.lastName
                   AND cl_emp.First_Name = tc.firstName
                   AND cl_emp.Client_Id = tc.clientId
                   AND cl_emp.Is_Draft = 1
                   AND cl_emp.Is_Deleted = 0
        WHERE ISNULL(tc.ssn, '') = ''
              AND tc.employeeId IS NULL;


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
               @projectId AS Project_Id,
               tc.employeeId AS Employee_Id,
               tc.contractId AS Contract_Id,
               NULL AS Union_Contract_Id,
               NULL AS Schedule_Id,
               tc.hireLocationId AS Hire_Location_Id,
               'Crew' AS Wcomp_Type_Code,
               0 AS Is_On_Producer_Week,
               0 AS Is_Overtime_Exempt,
               0 AS Is_Restrict_To_8_Per_Day,
               0 AS Is_Allow_Pay_Below_Scale,
               NULL AS Accrual_Paid_Unworked_Hol,
               NULL AS Card_Number,
               1 AS Is_Active,
               0 AS Is_Pay_Expense_Sep_Check,
               0 AS Is_Deleted,
               0 AS Update_Count,
               GETDATE() AS Updated_On,
               @P_User_Id AS Updated_By,
               NULL AS Department_Id,
               'Automation_Ingestion' AS Source,
               NULL AS Notes,
               NULL AS Agent_Id,
               0 AS Is_Pay_To_Agent,
               NULL AS Agent_Num,
               1 AS Is_Draft
        FROM #timecard_details tc
        WHERE tc.projectEmployeeId IS NULL;

        UPDATE tc
        SET tc.projectEmployeeId = proj_emp.Project_Employee_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Project_Employee proj_emp
                ON proj_emp.Employee_Id = tc.employeeId
                   AND proj_emp.Project_Id = tc.projectId
                   AND proj_emp.Is_Deleted = 0
        WHERE proj_emp.Is_Draft = 1
              AND tc.projectEmployeeId IS NULL;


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
        SELECT DISTINCT
               tc.projectEmployeeId AS Project_Employee_Id,
               tc.contractUnionScheduleOccupationId AS Schedule_Occupation_Id,
               GETDATE() AS Effective_Date,
               tc.negotiationRate AS Pay_Rate,
               0 AS Distant_Pay_Rate,
               tc.rateUnit AS Rate_Units,
               tc.hourlyPayRate AS Hourly_Pay_Rate,
               0 AS Distant_Hourly_Pay_Rate,
               NULL AS Is_Pay_Premium_Ot,
               0 AS Ot_Premium_Based_On,
               0 AS Distant_Ot_Premium_Based_On,
               tc.hourlyOTRate AS Hourly_Ot_Rate,
               0 AS Distant_Hourly_Ot_Rate,
               0 AS Min_Call_Hrs,
               0 AS Guarantee_Hours,
               0 AS Distant_Guarantee_Hours,
               0 AS Guarantee_Days,
               0 AS Distant_Guarantee_Days,
               0 AS Prod_Fee,
               0 AS Distant_Prod_Fee,
               0 AS Prod_Fee_Cap,
               0 AS Distant_Prod_Fee_Cap,
               0 AS Prod_Fee_Units,
               NULL AS Tk1_Default,
               NULL AS Tk2_Default,
               NULL AS Tk3_Default,
               NULL AS Tk4_Default,
               NULL AS Tk5_Default,
               NULL AS Tk6_Default,
               NULL AS Tk7_Default,
               NULL AS Tk8_Default,
               NULL AS Tk9_Default,
               NULL AS Tk10_Default,
               NULL AS Distant_Tk1_Default,
               NULL AS Distant_Tk2_Default,
               NULL AS Distant_Tk3_Default,
               NULL AS Distant_Tk4_Default,
               NULL AS Distant_Tk5_Default,
               NULL AS Distant_Tk6_Default,
               NULL AS Distant_Tk7_Default,
               NULL AS Distant_Tk8_Default,
               NULL AS Distant_Tk9_Default,
               NULL AS Distant_Tk10_Default,
               0 AS Is_Deleted,
               0 AS Update_Count,
               GETDATE() AS Updated_On,
               @P_User_Id AS Updated_By
        FROM #timecard_details tc
            JOIN CapsPay.Em_Project_Employee proj_emp
                ON proj_emp.Employee_Id = tc.employeeId
                   AND proj_emp.Project_Id = tc.projectId
                   AND proj_emp.Is_Deleted = 0
        WHERE proj_emp.Is_Draft = 1
              AND tc.projectEmployeeId IS NOT NULL
              AND tc.contractUnionScheduleOccupationId IS NOT NULL;


        UPDATE tc
        SET tc.occupationId = OCC.Occupation_Id
        FROM #timecard_details tc
            JOIN CapsPay.Em_Occupation OCC
                ON OCC.Project_Employee_Id = tc.projectEmployeeId
                   AND OCC.Schedule_Occupation_Id = tc.contractUnionScheduleOccupationId
                   AND OCC.Is_Deleted = 0;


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
                Temp_Id,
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
                SSN,
                First_Name,
                Last_Name
            )
            SELECT MAX(locationId) AS Location_Id,
                   MAX(projectLocationID) AS Project_Location_Id,
                   NULL AS Client_Prod_Job_Num_Id,
                   MAX(updatedBy) AS Created_By,
                   startOfWeek AS Start_Of_Week,
                   NULL AS Contract_Id,
                   0 AS Is_No_Pension,
                   MAX(occupationId) AS Occupation_Id,
                   MAX(negotiationRate) AS Pay_Rate,
                   MAX(tc.rateUnit) AS Rate_Units,
                   MAX(hourlyPayRate) AS Hourly_Pay_Rate,
                   MAX(CONVERT(INT, isPayPremiumOt)) AS Is_Pay_Premium_Ot,
                   0 AS Ot_Premium_Based_On,
                   0 AS Hourly_Ot_Rate,
                   NULL AS Prior_Period_Work_Days,
                   0 AS Is_Override_Consec_Days,
                   MAX(guaranteeHours) AS Guarantee_Hours,
                   MAX(guaranteeDays) AS Guarantee_Days,
                   MAX(minimumCallHours) AS Min_Call_Hrs,
                   0 AS Is_Payout_Holiday,
                   0 AS Is_Payout_Vacation,
                   0 AS Is_Payout_Ot_Only,
                   0 AS Is_Payout_St_Only,
                   MAX(totalGross) AS Total_Gross,
                   0 AS Total_Expenses,
                   0 AS Total_Otherpay,
                   MAX(estimatedGross) AS Estimated_Gross,
                   NULL AS Pay_Freq,
                   NULL AS Voucher_Number,
                   0 AS Is_New_Commercial,
                   MAX(hireLocationId) AS Hire_Location_Id,
                   MAX(CONVERT(INT, isAllowPartialWorkWeek)) AS Is_Allow_Partial_Work_Week,
                   NULL AS Pay_Sheet_Id,
                   MAX(CONVERT(INT, isDeductionCalculated)) AS Is_Deductions_Calced,
                   0 AS Is_Fringes_Calced,
                   NULL AS Temp_Id,
                   MAX(CONVERT(INT, isdeleted)) AS Is_Deleted,
                   MAX(updateCount) AS Update_Count,
                   MAX(updatedOn) AS Updated_On,
                   MAX(updatedBy) AS Updated_By,
                   batchId AS Batch_Id,
                   MAX(projectEmployeeId) AS Project_Employee_Id,
                   MAX(eorEmployeeId) AS Eor_Employee_Id,
                   NULL AS Timecard_Header_Adjusted_From_Id,
                   0 AS Is_Reduce_Fwt_To_Avoid_Recoup,
                   0 AS Is_Reduce_Swt_To_Avoid_Recoup,
                   NULL AS Resident_Geocode,
                   NULL AS Work_Period_D,
                   NULL AS Work_Period_W,
                   NULL AS Work_Period_Bw,
                   NULL AS Work_Period_Sm,
                   NULL AS Work_Period_M,
                   NULL AS Work_Period_Q,
                   NULL AS Work_Period_Sa,
                   NULL AS Work_Period_A,
                   NULL AS Check_Memo,
                   0 AS Is_Flagged,
                   0 AS Is_Cfwt_Exempt,
                   0 AS Is_Sick_Time_Accrual,
                   MAX(unionLocalId) AS Union_Local_Id,
                   timecardTypeId AS Timecard_Type_Id,
                   NULL AS Prev_Timecard_Type_Id,
                   MAX(CONVERT(INT, isErrored)) AS Is_Calc_Error,
                   NULL AS Timecard_Header_Overriden_From_Id,
                   0 AS Is_Sick_Time_Processed,
                   MAX(updatedOn) AS Created_On,
                   0 AS Is_Auto,
                   timecardTrackingId AS Tc_Automation_Tracking_Id,
                   MAX(tcDocumentPageNumbers) AS Tc_Doc_Page_Num,
                   tc.ssn AS ssn,
                   tc.firstName AS First_Name,
                   tc.lastName AS Last_Name
            FROM #timecard_details tc
                LEFT JOIN CapsPay.Em_Occupation OCC
                    ON OCC.Project_Employee_Id = tc.projectEmployeeId
                       AND OCC.Schedule_Occupation_Id = tc.contractUnionScheduleOccupationId
                       AND OCC.Is_Deleted = 0
            GROUP BY startOfWeek,
                     batchId,
                     timecardTypeId,
                     timecardTrackingId,
                     tc.ssn,
                     tc.firstName,
                     tc.lastName
            ORDER BY Eor_Employee_Id,
                     Project_Employee_Id,
                     Start_Of_Week,
                     Tc_Automation_Tracking_Id;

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
                Temp_Id,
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
            SELECT DISTINCT
                   tch.Timecard_Header_Id AS Timecard_Header_Id,
                   gridIndex AS G_Grid_Index,
                   UPPER(AICPCode) AS Tk1_Val,
                   NULL AS Tk2_Val,
                   NULL AS Tk3_Val,
                   NULL AS Tk4_Val,
                   NULL AS Tk5_Val,
                   NULL AS Tk6_Val,
                   NULL AS Tk7_Val,
                   NULL AS Tk8_Val,
                   NULL AS Tk9_Val,
                   NULL AS Tk10_Val,
                   tc.locationId AS Location_Id,
                   tc.projectLocationID AS Project_Location_Id,
                   NULL AS Client_Prod_Job_Num_Id,
                   Occupation_Id AS Occupation_Id,
                   NULL AS Schedule_Occupation_Id,
                   gridDate AS G_Date,
                   tc.gridIndex AS G_Day_Of_Week,
                   NULL AS G_Work_Day_Num,
                   'Work' AS Work_Status,
                   Dayrate AS Pay_Rate,
                   hourlyPayRate AS Hourly_Pay_Rate,
                   NULL AS Ot_Premium_Based_On,
                   hourlyOTRate AS Hourly_Ot_Rate,
                   guaranteeHours AS G_Guarantee_Hours,
                   0 AS G_Is_Waive_Mp1,
                   0 AS G_Is_Waive_Mp2,
                   0 AS G_Is_Apply_Grace_Period_1,
                   0 AS G_Is_Apply_Grace_Period_2,
                   0 AS G_Is_Apply_Wrap_Period,
                   1 AS G_Is_Work,
                   0 AS G_Is_On_Prod,
                   0 AS G_Is_Idle,
                   0 AS G_Is_Holiday,
                   0 AS G_Is_Travel,
                   NULL AS G_Work_Zone,
                   NULL AS Travel_To_Leave,
                   NULL AS Travel_To_Arrive,
                   NULL AS G_Unpaid_Travel_Hours_To,
                   NULL AS Sag_Makeup_Ward_To_In,
                   NULL AS Sag_Makeup_Ward_To_Out,
                   tc.mTimeIn AS G_Time_In,
                   isNdb AS G_Is_Ndb,
                   NULL AS G_Is_Half_Day,
                   tc.mNDBTimeIn AS G_Time_Ndb_In,
                   tc.mNDBTimeOut AS G_Time_Ndb_Out,
                   tc.mMeal1TimeOut AS G_Time_M1_Out,
                   tc.mMeal1TimeIn AS G_Time_M1_In,
                   NULL AS G_Is_Walking_M1,
                   tc.mMeal2TimeOut AS G_Time_M2_Out,
                   tc.mMeal2TimeIn AS G_Time_M2_In,
                   0 AS G_Is_Walking_M2,
                   NULL AS G_Time_Set_Dismissal,
                   tc.mTimeOut AS G_Time_Out,
                   NULL AS G_Travel_Hours,
                   NULL AS G_Unpaid_Travel_Hours_From,
                   NULL AS Sag_Makeup_Ward_From_In,
                   NULL AS Sag_Makeup_Ward_From_Out,
                   NULL AS Travel_From_Leave,
                   NULL AS Travel_From_Arrive,
                   NULL AS Sag_Wardrobe,
                   NULL AS Sag_Stunt_Adj,
                   NULL AS Sag_Smoke_Pay,
                   NULL AS Sag_Wet_Pay,
                   NULL AS Sag_Nude_Pay,
                   NULL AS OT_rule_name,
                   NULL AS MP_rule_name,
                   NULL AS CD_rule_name,
                   NULL AS RV_rule_name,
                   NULL AS COD_rule_name,
                   NULL AS Rv_Hours,
                   NULL AS Rv_Hours_Override,
                   NULL AS NP_rule_name,
                   0 AS G_Is_Wet,
                   0 AS G_Is_Smoke,
                   0 AS G_Is_Dust,
                   0 AS G_Is_Snow,
                   0 AS G_Is_Wig,
                   0 AS G_Is_Makeup,
                   0 AS G_Is_Additional_Spot,
                   0 AS G_Is_Photodouble,
                   0 AS G_Is_Integration,
                   0 AS G_Is_Foreign_Use,
                   0 AS G_Bump,
                   0 AS G_Allowance,
                   0 AS G_Other_Adjustment,
                   0 AS G_Stunt_Adjustment,
                   0 AS Is_Day_Ended_In_Gold,
                   0 AS G_Pension_Hours,
                   0 AS Actual_Unpaid_Travel_Hours,
                   0 AS G_Is_Calc_Prod_Fee,
                   0 AS Unworked_Paid_Hrs,
                   0 AS Is_Wk_Tot_Include_Travel,
                   0 AS Venue_High_Hours,
                   0 AS Venue_High_Maint,
                   0 AS Venue_Construct_Hours,
                   0 AS Venue_Construct_Maint,
                   0 AS Venue_Rigging_Hours,
                   0 AS Venue_Rigging_Maint,
                   0 AS Venue_Loading_100,
                   0 AS Venue_Loading_150,
                   0 AS Venue_Loading_200,
                   0 AS Is_Truck_Loading_Bump,
                   0 AS Job_100,
                   0 AS Job_150,
                   0 AS Job_200,
                   0 AS G_Punch_Time_In,
                   0 AS G_Punch_Time_M1_Out,
                   0 AS G_Punch_Time_M1_In,
                   0 AS G_Punch_Time_Out,
                   0 AS Is_Venue_Meal_Paid,
                   0 AS Venue_Base_Maint_100,
                   0 AS Venue_Base_Maint_150,
                   0 AS Venue_Base_Maint_200,
                   0 AS Worked_1X_Hours,
                   0 AS Worked_All_Hours,
                   0 AS Paid_1X_Hours,
                   0 AS Paid_All_Hours,
                   0 AS Is_Hourcard_Day,
                   0 AS Is_Deleted,
                   updateCount AS Update_Count,
                   updatedOn AS Updated_On,
                   updatedBy AS Updated_By,
                   NULL AS Temp_Id,
                   NULL AS Sick_Or_Vacation,
                   0 AS Sick_Or_Vacation_Hrs,
                   NULL AS Ot_Rule_Id,
                   NULL AS Meal_Penalty_Id,
                   NULL AS Hg_Consec_Day_Rule_Id,
                   NULL AS Hg_Change_Of_Day_Rule_Id,
                   NULL AS Hg_Rest_Violation_Rule_Id,
                   NULL AS Night_Premium_Id,
                   0 AS G_Pension_Gross,
                   0 AS G_Pension_Units,
                   0 AS Is_Disallow_InOut_Times,
                   NULL AS Spread_Of_Hours_Rule_Id,
                   NULL AS SOH_Rule_Name
            FROM #timecard_details tc
                JOIN CapsPay.Tc_Timecard_Header tch
                    ON tc.timecardTrackingId = tch.Tc_Automation_Tracking_Id
                       AND tch.Is_Deleted = 0
                       AND tch.Batch_Id = @P_Batch_Id
                       AND tc.gridDate IS NOT NULL;
            COMMIT TRANSACTION timecard;

        END TRY
        BEGIN CATCH
            ROLLBACK TRANSACTION timecard;
            THROW;
        END CATCH;

        UPDATE tc
        SET tc.timecardHeaderId = tch.Timecard_Header_Id
        FROM #timecard_details tc
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tc.timecardTrackingId = tch.Tc_Automation_Tracking_Id
                   AND tch.Is_Deleted = 0
        WHERE tch.Batch_Id = @P_Batch_Id;

        UPDATE tc
        SET tc.timecardDayId = tcd.Timecard_Day_Id
        FROM #timecard_details tc
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tc.timecardHeaderId = tcd.Timecard_Header_Id
                   AND tc.gridDate = tcd.G_Date
                   AND tcd.Is_Deleted = 0;

        DROP TABLE IF EXISTS #maxdatebytc;

        SELECT timecardHeaderId,
               MAX(gridDate) AS gridDate,
               MAX(projectLocationID) AS projectLocationID,
               MAX(locationId) AS locationId
        INTO #maxdatebytc
        FROM #timecard_details
        GROUP BY timecardHeaderId;
        DROP TABLE IF EXISTS #earnings;
        SELECT DISTINCT
               tc.timecardHeaderId,
               mtc.gridDate AS expenseDate,
               AcctBoxRentalAICP,
               PayRateBoxRental,
               AcctPerdiemNonTaxAICP,
               PayRatePerdiemNonTax,
               AcctPerdiemTaxAICP,
               PayRatePerdiemTax,
               AcctMileageNonTaxAICP,
               PayRateMileageNonTax,
               AcctMileageTaxAICP,
               PayRateMileageTax,
               AcctKitRentalAICP,
               PayRateKitRental,
               AcctHazardAICP,
               PayRateHazard,
               AcctCarAllowanceAICP,
               PayRateCarAllowance,
               AcctMultiCamAICP,
               PayRateMultiCam,
               AcctPerdiemAdvAICP,
               PayRatePerdiemAdv,
               AcctMileageAdvAICP,
               PayRateMileageAdv,
               AcctMealAllowanceAICP,
               PayRateMealAllowance,
               AcctSalAdvAICP,
               PayRateSalAdv,
               AcctLodgingNonTaxAICP,
               PayRateLodgingNonTax,
               AcctLodgingTaxAICP,
               PayRateLodgingTax,
               AcctOtherAICP,
               PayRateOther,
               mtc.projectLocationID,
               mtc.locationId
        INTO #earnings
        FROM #maxdatebytc mtc
            JOIN #timecard_details tc
                ON tc.timecardHeaderId = mtc.timecardHeaderId;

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
                Temp_Id,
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
                project_employee_expense_id
            )
            SELECT a.expenseDefinitionId Expense_Definition_Id,
                   a.timecardHeaderId AS Timecard_Header_Id,
                   NULL AS Client_Prod_Job_Num_Id,
                   UPPER(a.tk1Val) Tk1_Val,
                   NULL AS Tk2_Val,
                   NULL AS Tk3_Val,
                   NULL AS Tk4_Val,
                   NULL AS Tk5_Val,
                   NULL AS Tk6_Val,
                   NULL AS Tk7_Val,
                   NULL AS Tk8_Val,
                   NULL AS Tk9_Val,
                   NULL AS Tk10_Val,
                   a.expenseDate AS Expense_Date,
                   a.expenseRate Expense_Rate,
                   a.locationId AS Location_Id,
                   1 AS Expense_Quantity,
                   a.expenseRate Expense_Amount,
                   0 AS Is_Deleted,
                   1 AS Update_Count,
                   GETDATE() AS Updated_On,
                   @P_User_Id AS Updated_By,
                   NULL AS Temp_Id,
                   NULL AS Expense_Location,
                   a.projectLocationID AS Project_Location_Id,
                   NULL AS Is_Split,
                   NULL AS Schedule_Occupation_Id,
                   NULL AS Work_State,
                   NULL AS Sort_Order,
                   NULL AS Is_Multiple,
                   NULL AS Is_Usage,
                   NULL AS Is_Session,
                   NULL AS Scale,
                   NULL AS Is_Vacation,
                   NULL AS Is_Holiday,
                   NULL AS Is_Misc,
                   NULL AS Is_Expense,
                   NULL AS Is_Taxable,
                   NULL AS Is_Compable,
                   NULL AS Is_Fringeable,
                   NULL AS Is_Commissionable,
                   NULL AS Is_Feesable,
                   NULL AS Rev_Mask,
                   NULL AS Exp_Mask,
                   NULL AS Rev_Mask_Corp,
                   NULL AS Exp_Mask_Corp,
                   NULL AS Is_Supplemental_Pay,
                   NULL AS Pay_Type_Id,
                   0 AS is_worked_hours,
                   NULL AS project_employee_expense_id
            FROM
            (
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctPerdiemNonTaxAICP tk1Val,
                       e.PayRatePerdiemNonTax expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'PDN'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRatePerdiemNonTax, 0) != 0
                UNION ALL
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctPerdiemTaxAICP tk1Val,
                       e.PayRatePerdiemTax expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'PD'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRatePerdiemTax, 0) != 0
                UNION ALL
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctMileageNonTaxAICP tk1Val,
                       e.PayRateMileageNonTax expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'MILN'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRateMileageNonTax, 0) != 0
                UNION ALL
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctMileageTaxAICP tk1Val,
                       e.PayRateMileageTax expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'MIL'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRateMileageTax, 0) != 0
                UNION ALL
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctKitRentalAICP tk1Val,
                       e.PayRateKitRental expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'KIT'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRateKitRental, 0) != 0
                UNION ALL
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctHazardAICP tk1Val,
                       e.PayRateHazard expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'HAZ'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRateHazard, 0) != 0
                UNION ALL
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctCarAllowanceAICP tk1Val,
                       e.PayRateCarAllowance expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'CAR'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRateCarAllowance, 0) != 0
                UNION ALL
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctMultiCamAICP tk1Val,
                       e.PayRateMultiCam expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'MC'
                           AND expdef.Expense_Name = 'Multi-Camera Fee'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRateMultiCam, 0) != 0
                UNION ALL
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctPerdiemAdvAICP tk1Val,
                       e.PayRatePerdiemAdv expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'PerdiemAdv'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRatePerdiemAdv, 0) != 0
                UNION ALL
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctMileageAdvAICP tk1Val,
                       e.PayRateMileageAdv expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'MileageAdv'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRateMileageAdv, 0) != 0
                UNION ALL
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctMealAllowanceAICP tk1Val,
                       e.PayRateMealAllowance expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'MEAL'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRateMealAllowance, 0) != 0
                UNION ALL
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctSalAdvAICP tk1Val,
                       e.PayRateSalAdv expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'SalAdv'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRateSalAdv, 0) != 0
                UNION ALL
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctLodgingNonTaxAICP tk1Val,
                       e.PayRateLodgingNonTax expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'LOD'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRateLodgingNonTax, 0) != 0
                UNION ALL
                SELECT e.timecardHeaderId,
                       e.expenseDate,
                       e.AcctLodgingTaxAICP tk1Val,
                       e.PayRateLodgingTax expenseRate,
                       expdef.Expense_Definition_Id AS expenseDefinitionId,
                       e.projectLocationID,
                       e.locationId
                FROM #earnings e
                    JOIN CapsPay.As_Expense_Definition expdef
                        ON expdef.Expense_Code = 'LODT'
                WHERE expdef.Is_Active = 1
                      AND ISNULL(e.PayRateLodgingTax, 0) != 0
            ) AS a;



            COMMIT TRANSACTION expenses;
        END TRY
        BEGIN CATCH
            ROLLBACK TRANSACTION expenses;
            THROW;
        END CATCH;

        BEGIN TRY
            BEGIN TRANSACTION defaultmessages;

            UPDATE tc
            SET tc.isexpense = 1,
                tc.defaultMsgs = CONCAT(defaultMsgs, '  EXPENSES -- ' + 'Review expenses and recalculate the timecard;')
            FROM #earnings e
                JOIN #timecard_details tc
                    ON tc.timecardHeaderId = e.timecardHeaderId
            WHERE (
                      e.PayRatePerdiemNonTax != 0
                      OR e.PayRatePerdiemTax != 0
                      OR e.PayRateMileageNonTax != 0
                      OR e.PayRateKitRental != 0
                      OR e.PayRateMileageTax != 0
                      OR e.PayRateHazard != 0
                      OR e.PayRateCarAllowance != 0
                      OR e.PayRateMultiCam != 0
                      OR e.PayRateMealAllowance != 0
                      OR e.PayRateLodgingNonTax != 0
                      OR e.PayRateLodgingTax != 0
                  --OR e.PayRateOther != 0  
                  --OR e.PayRateBoxRental!=0  
                  --OR e.PayRateMileageAdv != 0  
                  --or e.PayRatePerdiemAdv != 0  
                  --or e.PayRateSalAdv != 0          
                  );

            UPDATE tc
            SET tc.isexpense = 1,
                tc.defaultMsgs = CONCAT(
                                           defaultMsgs,
                                           ' '
                                           + IIF(e.PayRateOther != 0,
                                                 'Timecard automation not added Other expenses;',
                                                 '')
                                           + IIF(e.PayRatePerdiemAdv != 0,
                                                 'Timecard automation not added perdiem advance expenses;',
                                                 '')
                                           + IIF(e.PayRateSalAdv != 0,
                                                 'Timecard automation not added salary advance;',
                                                 '')
                                           + IIF(e.PayRateMileageAdv != 0,
                                                 'Timecard automation not added mileage advance;',
                                                 '')
                                       )
            FROM #earnings e
                JOIN #timecard_details tc
                    ON tc.timecardHeaderId = e.timecardHeaderId
            WHERE (
                      e.PayRateOther != 0
                      OR e.PayRatePerdiemAdv != 0
                      OR e.PayRateSalAdv != 0
                      OR e.PayRateMileageAdv != 0
                  );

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
                   tc.timecardHeaderId Timecard_Header_Id,
                   tc.ssn SSN,
                   GETDATE() AS Created_On,
                   'AutoImportDefaults' AS Process_Type,
                   'E' AS Severity,
                   CONCAT(tc.defaultMsgs, ' please fix and re-compute the timecard.') AS Compute_Msg,
                   0 AS Is_Deleted,
                   @P_User_Id AS Updated_By
            FROM #timecard_details tc
            WHERE isErrored = 1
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
                   @P_User_Id
            FROM #timecard_details tc
            WHERE isErrored = 1;

            COMMIT TRANSACTION defaultmessages;
        END TRY
        BEGIN CATCH
            ROLLBACK TRANSACTION defaultmessages;
            THROW;
        END CATCH;

        BEGIN TRY
            BEGIN TRANSACTION worklistcheckbox;
            UPDATE CapsPay.Pa_Batch
            SET Is_Checked_Keyed = 1,
                Checked_Keyed_Updated_By = 40299,
                Checked_Keyed_Updated_On = GETDATE()
            WHERE Payroll_Input_Id = @P_Payroll_Input_Id;
            COMMIT TRANSACTION worklistcheckbox;
        END TRY
        BEGIN CATCH
            ROLLBACK TRANSACTION worklistcheckbox;
            THROW;
        END CATCH;


        SELECT *
        FROM #timecard_details tc
        WHERE isErrored = 0;

    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
GO