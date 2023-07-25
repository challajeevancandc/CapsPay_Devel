SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE CapsPay.rp_payroll_input_data
(
    @P_Batch_Id BIGINT,
    @P_Rptformat VARCHAR(10),
    @P_UserId INT,
    @P_Eor INT
)
AS
BEGIN

    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN TRY

        DECLARE @json VARCHAR(MAX) =
                (
                    SELECT inp.Payroll_Input
                    FROM CapsPay.Pa_Batch pa WITH (NOLOCK)
                        JOIN CapsPay.Payroll_Input inp WITH (NOLOCK)
                            ON inp.Payroll_Input_Id = pa.Payroll_Input_Id
                               AND inp.Is_Deleted = 0
                    WHERE pa.Batch_Id = @P_Batch_Id
                          AND pa.Is_Deleted = 0
                          AND inp.Payroll_Input_Id IS NOT NULL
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
                Project VARCHAR(200) '$.Project'
            );

        DROP TABLE IF EXISTS #payroll_timecardDetail;

        CREATE TABLE #payroll_timecardDetail
        (
            weekEndingDate DATE,
            ssn VARCHAR(20),
            batchId BIGINT,
            clientId INT,
            projectId INT,
            unionId VARCHAR(30),
            occupationCode VARCHAR(250),
            negotiationRate DECIMAL(32, 6),
            rateUnit VARCHAR(5),
            guaranteeHours DECIMAL(18, 6),
            guaranteeDays INT,
            earnedDate VARCHAR(50),
            timeIn DECIMAL(4, 2) NULL,
            timeOut DECIMAL(4, 2) NULL,
            AICPCode VARCHAR(20),
            meal1TimeOut DECIMAL(4, 2) NULL,
            meal1TimeIn DECIMAL(4, 2) NULL,
            meal2TimeOut DECIMAL(4, 2) NULL,
            meal2TimeIn DECIMAL(4, 2) NULL,
            timecardTrackingId VARCHAR(300) NOT NULL,
            zipCode VARCHAR(20) NULL,
            tcDocumentPageNumbers VARCHAR(20),
            jobTitle VARCHAR(500) NULL,
            employeeName VARCHAR(500) NULL,
            Dayrate DECIMAL(32, 6),
            taxId VARCHAR(50),
            loanOutCorporation VARCHAR(200),
            projectName VARCHAR(100),
            clientName VARCHAR(100),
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
        );

        INSERT INTO #payroll_timecardDetail
        (
            weekEndingDate,
            ssn,
            batchId,
            clientId,
            projectId,
            unionId,
            occupationCode,
            negotiationRate,
            rateUnit,
            guaranteeHours,
            guaranteeDays,
            earnedDate,
            timeIn,
            timeOut,
            AICPCode,
            meal1TimeOut,
            meal1TimeIn,
            meal2TimeOut,
            meal2TimeIn,
            timecardTrackingId,
            zipCode,
            tcDocumentPageNumbers,
            jobTitle,
            employeeName,
            Dayrate,
            taxId,
            loanOutCorporation,
            projectName,
            clientName,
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
            PayRateOther
        )
        SELECT DISTINCT
               weekEndingDate,
               ssn,
               @P_Batch_Id AS batchId,
               @clientId AS clientId,
               @projectId AS projectId,
               unionId,
               occCode AS occupationCode,
               dmRate AS negotiationRate,
               dmFrequency AS rateUnit,
               dmGuaranteedHours AS guaranteeHours,
               dmGuaranteedDays AS guaranteeDays,
               timecardDetailsEarnedDate AS earnedDate,
               timecardDetailsCallTime AS timeIn,
               timecardDetailsWrapTime AS [timeOut],
               timecardDetailsAccountCode AS AICPCode,
               timecardDetailsMeal1Out AS meal1Out,
               timecardDetailsMeal1In AS meal1In,
               timecardDetailsMeal2Out AS meal2Out,
               timecardDetailsMeal2In AS meal2In,
               timecardTrackingId,
               timecardDetailsLocation AS zipCode,
               tcDocumentPageNumbers,
               jobtitle,
               employeeName,
               timecardDetailsRate AS Dayrate,
               taxId,
               loanOutCorporation,
               Project AS projectName,
               ProductionCompany AS clientName,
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
               PayRateOther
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
                Project VARCHAR(100) '$.Project',
                ProductionCompany VARCHAR(100) '$.ProductionCompany',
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
                timecardDetailsWorkCity VARCHAR(100) '$.WorkCity'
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
            );

        SELECT DISTINCT
               ptd.projectName,
               ptd.clientName,
               tch.Timecard_Header_Id AS timecardHeaderId,
               'xxx-xx-' + SUBSTRING(ptd.ssn, 6, 4) AS ssn,
               ptd.employeeName,
               ptd.batchId,
               ptd.clientId,
               ptd.projectId,
               ptd.zipCode,
               ptd.unionId,
               ptd.occupationCode,
               ptd.jobTitle,
               ptd.negotiationRate,
               ptd.rateUnit,
               ptd.guaranteeHours,
               ptd.guaranteeDays,
               ptd.weekEndingDate,
               ptd.earnedDate,
               ptd.AICPCode,
               ptd.timeIn,
               ptd.meal1TimeOut,
               ptd.meal1TimeIn,
               ptd.meal2TimeOut,
               ptd.meal2TimeIn,
               ptd.timeOut,
               ptd.Dayrate AS dayRate,
               ptd.tcDocumentPageNumbers,
               ptd.taxId,
               ptd.loanOutCorporation,
               ptd.timecardTrackingId,
               ptd.AcctBoxRentalAICP AS acctBoxRentalAICP,
               ptd.PayRateBoxRental AS payRateBoxRental,
               ptd.AcctPerdiemNonTaxAICP AS acctPerdiemNonTaxAICP,
               ptd.PayRatePerdiemNonTax AS payRatePerdiemNonTax,
               ptd.AcctPerdiemTaxAICP AS acctPerdiemTaxAICP,
               ptd.PayRatePerdiemTax AS payRatePerdiemTax,
               ptd.AcctMileageNonTaxAICP AS acctMileageNonTaxAICP,
               ptd.PayRateMileageNonTax AS payRateMileageNonTax,
               ptd.AcctMileageTaxAICP AS acctMileageTaxAICP,
               ptd.PayRateMileageTax AS payRateMileageTax,
               ptd.AcctKitRentalAICP AS acctKitRentalAICP,
               ptd.PayRateKitRental AS payRateKitRental,
               ptd.AcctHazardAICP AS acctHazardAICP,
               ptd.PayRateHazard AS payRateHazard,
               ptd.AcctCarAllowanceAICP AS acctCarAllowanceAICP,
               ptd.PayRateCarAllowance AS payRateCarAllowance,
               ptd.AcctMultiCamAICP AS acctMultiCamAICP,
               ptd.PayRateMultiCam AS payRateMultiCam,
               ptd.AcctPerdiemAdvAICP AS acctPerdiemAdvAICP,
               ptd.PayRatePerdiemAdv AS payRatePerdiemAdv,
               ptd.AcctMileageAdvAICP AS acctMileageAdvAICP,
               ptd.PayRateMileageAdv AS payRateMileageAdv,
               ptd.AcctMealAllowanceAICP AS acctMealAllowanceAICP,
               ptd.PayRateMealAllowance AS payRateMealAllowance,
               ptd.AcctSalAdvAICP AS acctSalAdvAICP,
               ptd.PayRateSalAdv AS payRateSalAdv,
               ptd.AcctLodgingNonTaxAICP AS acctLodgingNonTaxAICP,
               ptd.PayRateLodgingNonTax AS payRateLodgingNonTax,
               ptd.AcctLodgingTaxAICP AS acctLodgingTaxAICP,
               ptd.PayRateLodgingTax AS payRateLodgingTax,
               ptd.AcctOtherAICP AS acctOtherAICP,
               ptd.PayRateOther AS payRateOther
        FROM #payroll_timecardDetail ptd WITH (NOLOCK)
            INNER JOIN CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
                ON ptd.timecardTrackingId = tch.Tc_Automation_Tracking_Id
                   AND ptd.batchId = tch.Batch_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb WITH (NOLOCK)
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
        ORDER BY tch.Timecard_Header_Id,
                 ptd.earnedDate;

        DROP TABLE IF EXISTS #payroll_timecardDetail;

    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;