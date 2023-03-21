SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE CapsPay.rp_payroll_input_data
	(
		@Batch_Id BIGINT
	)
	AS
	BEGIN

		SET NOCOUNT ON;
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		BEGIN TRY

			DECLARE @json VARCHAR(MAX) =
					(
						SELECT inp.Payroll_Input FROM CapsPay.Pa_Batch pa WITH (NOLOCK)
					JOIN CapsPay.Payroll_Input inp WITH (NOLOCK)
						ON inp.Payroll_Input_Id = pa.Payroll_Input_Id
					WHERE pa.Batch_Id= @Batch_Id AND pa.Is_Deleted=0 AND inp.Payroll_Input_Id IS NOT NULL 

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

				DROP TABLE IF EXISTS #payroll_table;

			CREATE TABLE #payroll_table
			(
				id INT IDENTITY(1, 1),
				startOfWeek DATE,
				ssn VARCHAR(20),
				batchId BIGINT,
				clientId INT,
				projectId INT,
				unionId VARCHAR(30),
				occupationCode VARCHAR(250),
				negotiationRate DECIMAL(32, 6),
				rateUnit VARCHAR(1),
				guaranteeHours DECIMAL(18, 6),
				guaranteeDays INT,
				gridDate DATE,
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
				Dayrate DECIMAL(32, 6),
				taxId VARCHAR(50) ,
				loanOutCorporation VARCHAR(200),
				isMaskSSN BIT NOT NULL DEFAULT((0)),
			);
			INSERT INTO  #payroll_table
			(
				startOfWeek,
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
				gridDate,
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
				isMaskSSN
			)
			SELECT DISTINCT
			
				   IIF(TRY_CONVERT(DATE, weekEndingDate) IS NOT NULL, DATEADD(DAY, -6, weekEndingDate), NULL) AS startOfWeek,
				   REPLACE(REPLACE(ssn, '-', ''), ' ', '') AS ssn,
				
				   @Batch_Id AS batchId,
				   @clientId AS clientId,
				   @projectId AS projectId,
				  
				   unionId AS unionId,
				   occCode AS occupationCode,
				 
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
				   CASE WHEN 			   
				   TRY_PARSE(LEFT(ssn,3) AS int) IS NULL THEN
                   1 ELSE
                   0 END  AS isMaskSSN
				   --0 AS isfirstlastname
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
				)
			ORDER BY startOfWeek;
			
			SELECT *
			FROM #payroll_table

		END TRY
		BEGIN CATCH
			THROW;
		END CATCH;
	END;