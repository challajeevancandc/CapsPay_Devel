SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.rp_payroll_input_data_expenses
(@Batch_Id BIGINT)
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
                            ON inp.Payroll_Input_Id = pa.Payroll_Input_Id AND inp.Is_Deleted = 0
                    WHERE pa.Batch_Id = @Batch_Id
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

        DROP TABLE IF EXISTS #Expenses;

        CREATE TABLE #Expenses
        (
            ssn VARCHAR(20),
            employeeName VARCHAR(500) NULL,
            batchId BIGINT,
            clientId INT,
            projectId INT,
            timecardTrackingId VARCHAR(300) NOT NULL,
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
            projectName VARCHAR(100),
            clientName VARCHAR(100)
        );

        INSERT INTO #Expenses
        (
            ssn,
            employeeName,
            batchId,
            clientId,
            projectId,
            timecardTrackingId,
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
            projectName,
            clientName
        )
        SELECT DISTINCT
               ssn,
               employeeName,
               @Batch_Id AS batchId,
               @clientId AS clientId,
               @projectId AS projectId,
               timecardTrackingId,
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
               Project AS projectName,
               ProductionCompany AS clientName
        FROM
            OPENJSON(@json, '$.Timecards')
            WITH
            (
                timecardTrackingId VARCHAR(100) '$.TimecardTrackingId',
                employee NVARCHAR(MAX) '$.Employee' AS JSON,
                expenses NVARCHAR(MAX) '$.Reimbursement' AS JSON,
                Project VARCHAR(100) '$.Project',
                ProductionCompany VARCHAR(100) '$.ProductionCompany'
            )
            CROSS APPLY
            OPENJSON(employee)
            WITH
            (
                ssn VARCHAR(20) '$.Code',
                employeeName VARCHAR(200) '$.Name'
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
		       ex.projectName,
               ex.clientName,
               tch.Timecard_Header_Id,
               IIF(LEN(ex.ssn)>= 6,CONCAT('xxx-xx-' ,SUBSTRING(ex.ssn,6, 4)),CONCAT('xxx-xx-',ex.ssn)) AS ssn,
               ex.employeeName,
               ex.batchId,
               ex.clientId,
               ex.projectId,
               ex.AcctBoxRentalAICP,
               ex.PayRateBoxRental,
               ex.AcctPerdiemNonTaxAICP,
               ex.PayRatePerdiemNonTax,
               ex.AcctPerdiemTaxAICP,
               ex.PayRatePerdiemTax,
               ex.AcctMileageNonTaxAICP,
               ex.PayRateMileageNonTax,
               ex.AcctMileageTaxAICP,
               ex.PayRateMileageTax,
               ex.AcctKitRentalAICP,
               ex.PayRateKitRental,
               ex.AcctHazardAICP,
               ex.PayRateHazard,
               ex.AcctCarAllowanceAICP,
               ex.PayRateCarAllowance,
               ex.AcctMultiCamAICP,
               ex.PayRateMultiCam,
               ex.AcctPerdiemAdvAICP,
               ex.PayRatePerdiemAdv,
               ex.AcctMileageAdvAICP,
               ex.PayRateMileageAdv,
               ex.AcctMealAllowanceAICP,
               ex.PayRateMealAllowance,
               ex.AcctSalAdvAICP,
               ex.PayRateSalAdv,
               ex.AcctLodgingNonTaxAICP,
               ex.PayRateLodgingNonTax,
               ex.AcctLodgingTaxAICP,
               ex.PayRateLodgingTax,
               ex.AcctOtherAICP,
               ex.PayRateOther
        FROM #Expenses ex WITH (NOLOCK)
            INNER JOIN CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
                ON ex.timecardTrackingId = tch.Tc_Automation_Tracking_Id
				AND ex.batchId = tch.Batch_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb WITH (NOLOCK)
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
        ORDER BY tch.Timecard_Header_Id;
       
	   DROP TABLE IF EXISTS #Expenses;

    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;