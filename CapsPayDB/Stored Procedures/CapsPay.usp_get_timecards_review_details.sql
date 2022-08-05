SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_timecards_review_details @P_Batch_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	DROP TABLE IF EXISTS #fileRefenceIds
	SELECT Batch_Id,STRING_AGG(File_Reference_Id,',') AS fileRefernceId
	INTO #fileRefenceIds
	FROM CapsPay.File_Input 
	WHERE Batch_Id=@P_Batch_Id
	GROUP BY Batch_Id;
	
    DROP TABLE IF EXISTS #tmp;
    SELECT *
    INTO #tmp
    FROM
    (
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'PDN'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
        UNION ALL
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'PD'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
        UNION ALL
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'MILN'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
        UNION ALL
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'MIL'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
        UNION ALL
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'KIT'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
        UNION ALL
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'HAZ'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
        UNION ALL
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'CAR'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
        UNION ALL
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'MC'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
        UNION ALL
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'PerdiemAdv'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
        UNION ALL
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'MileageAdv'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
        UNION ALL
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'MEAL'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
        UNION ALL
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'SalAdv'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
        UNION ALL
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'LOD'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
        UNION ALL
        SELECT E.Timecard_Header_Id,
               expdef.Expense_Code,
               E.Tk1_Val,
               E.Expense_Amount,
               E.Timecard_Expense_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense E
                ON E.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND E.Is_Deleted = 0
            JOIN CapsPay.As_Expense_Definition expdef
                ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                   AND expdef.Expense_Code = 'LODT'
        WHERE expdef.Is_Active = 1
              AND tch.Is_Deleted = 0
              AND tch.Batch_Id = @P_Batch_Id
    ) a;


    DECLARE @final_tmp NVARCHAR(MAX) = N'';
    SELECT @final_tmp
        =
    (
        SELECT timecard.TimecardTrackingId AS "capspayTimecards.capspayTimecardHeader.timecardTrackingId",
               timecard.TimecardVendorTrackingId AS "capspayTimecards.capspayTimecardHeader.timecardVendorTrackingId",
               timecard.TcDocumentPageNumbers AS "capspayTimecards.capspayTimecardHeader.tcDocumentPageNumbers",
               timecard.PayrollCompany AS "capspayTimecards.capspayTimecardHeader.payrollCompany",
               timecard.empCode AS "capspayTimecards.capspayTimecardHeader.employee.code",
               timecard.empName AS "capspayTimecards.capspayTimecardHeader.employee.name",
               timecard.empTaxId AS "capspayTimecards.capspayTimecardHeader.employee.taxId",
               timecard.empLoanOut AS "capspayTimecards.capspayTimecardHeader.employee.loanOut",
               timecard.empGender AS "capspayTimecards.capspayTimecardHeader.employee.gender",
               timecard.empEmail AS "capspayTimecards.capspayTimecardHeader.employee.email",
               timecard.WeekEndingDate AS "capspayTimecards.capspayTimecardHeader.weekEndingDate",
               timecard.ProductionCompany AS "capspayTimecards.capspayTimecardHeader.productionCompany",
               timecard.Project AS "capspayTimecards.capspayTimecardHeader.project",
               timecard.tcUnion AS "capspayTimecards.capspayTimecardHeader.union",
               timecard.occCode AS "capspayTimecards.capspayTimecardHeader.occupation.code",
               timecard.occName AS "capspayTimecards.capspayTimecardHeader.occupation.name",
               timecard.Schedule AS "capspayTimecards.capspayTimecardHeader.schedule",
               timecard.PayRate AS "capspayTimecards.capspayTimecardHeader.payRate",
               timecard.ContractType AS "capspayTimecards.capspayTimecardHeader.contractType",
               timecard.contrCode AS "capspayTimecards.capspayTimecardHeader.contract.code",
               timecard.contrName AS "capspayTimecards.capspayTimecardHeader.contract.name",
               timecard.Rate AS "capspayTimecards.capspayTimecardHeader.dealMemo.rate",
               timecard.GuaranteedHours AS "capspayTimecards.capspayTimecardHeader.dealMemo.guaranteedHours",
               timecard.GuranteedDays AS "capspayTimecards.capspayTimecardHeader.dealMemo.guranteedDays",
               timecard.GuranteedGross AS "capspayTimecards.capspayTimecardHeader.dealMemo.guranteedGross",
               timecard.Frequency AS "capspayTimecards.capspayTimecardHeader.dealMemo.frequency",
               timecard.Comment AS "capspayTimecards.capspayTimecardHeader.comment",
               timecard.ExpectedTotal AS "capspayTimecards.capspayTimecardHeader.expectedTotal",
               timecard.Account AS "capspayTimecards.capspayTimecardHeader.account",
               timecard.FringeAccount AS "capspayTimecards.capspayTimecardHeader.fringeAccount",
               timecard.Location AS "capspayTimecards.capspayTimecardHeader.location",
               timecard.OnProd AS "capspayTimecards.capspayTimecardHeader.onProd",
               timecard.OffProd AS "capspayTimecards.capspayTimecardHeader.offProd",
               timecard.Studio AS "capspayTimecards.capspayTimecardHeader.workZone.studio",
               timecard.DriveTo AS "capspayTimecards.capspayTimecardHeader.workZone.driveTo",
               timecard.BusTo AS "capspayTimecards.capspayTimecardHeader.workZone.busTo",
               timecard.Distant AS "capspayTimecards.capspayTimecardHeader.workZone.distant",
               timecard.Rework AS "capspayTimecards.capspayTimecardHeader.isReworkRequired",
               Reimbursement.TimecardExpensePerNonTaxId AS "capspayTimecards.reimbursement.timecardExpensePerNonTaxId",
               Reimbursement.AcctPerdiemNonTax AS "capspayTimecards.reimbursement.acctPerdiemNonTax",
               Reimbursement.PayRatePerdiemNonTax AS "capspayTimecards.reimbursement.payRatePerdiemNonTax",
               Reimbursement.TimecardExpensePerTaxId AS "capspayTimecards.reimbursement.timecardExpensePerTaxId",
               Reimbursement.AcctPerdiemTax AS "capspayTimecards.reimbursement.acctPerdiemTax",
               Reimbursement.PayRatePerdiemTax AS "capspayTimecards.reimbursement.payRatePerdiemTax",
               Reimbursement.TimecardExpenseMileageNonTaxId AS "capspayTimecards.reimbursement.timecardExpenseMileageNonTaxId",
               Reimbursement.AcctMileageNonTax AS "capspayTimecards.reimbursement.acctMileageNonTax",
               Reimbursement.PayRateMileageNonTax AS "capspayTimecards.reimbursement.payRateMileageNonTax",
               Reimbursement.TimecardExpenseMileageTaxId AS "capspayTimecards.reimbursement.timecardExpenseMileageTaxId",
               Reimbursement.AcctMileageTax AS "capspayTimecards.reimbursement.acctMileageTax",
               Reimbursement.PayRateMileageTax AS "capspayTimecards.reimbursement.payRateMileageTax",
               Reimbursement.TimecardExpenseKitRentalId AS "capspayTimecards.reimbursement.timecardExpenseKitRentalId",
               Reimbursement.AcctKitRental AS "capspayTimecards.reimbursement.acctKitRental",
               Reimbursement.PayRateKitRental AS "capspayTimecards.reimbursement.payRateKitRental",
               Reimbursement.TimecardExpenseHazardId AS "capspayTimecards.reimbursement.timecardExpenseHazardId",
               Reimbursement.AcctHazard AS "capspayTimecards.reimbursement.acctHazard",
               Reimbursement.PayRateHazard AS "capspayTimecards.reimbursement.payRateHazard",
               Reimbursement.TimecardExpenseCarAllowanceId AS "capspayTimecards.reimbursement.timecardExpenseCarAllowanceId",
               Reimbursement.AcctCarAllowance AS "capspayTimecards.reimbursement.acctCarAllowance",
               Reimbursement.PayRateCarAllowance AS "capspayTimecards.reimbursement.payRateCarAllowance",
               Reimbursement.TimecardExpenseMultiCamId AS "capspayTimecards.reimbursement.timecardExpenseMultiCamId",
               Reimbursement.AcctMultiCam AS "capspayTimecards.reimbursement.acctMultiCam",
               Reimbursement.PayRateMultiCam AS "capspayTimecards.reimbursement.payRateMultiCam",
               Reimbursement.TimecardExpensePerdiemAdvId AS "capspayTimecards.reimbursement.timecardExpensePerdiemAdvId",
               Reimbursement.AcctPerdiemAdv AS "capspayTimecards.reimbursement.acctPerdiemAdv",
               Reimbursement.PayRatePerdiemAdv AS "capspayTimecards.reimbursement.payRatePerdiemAdv",
               Reimbursement.TimecardExpenseMileageAdvId AS "capspayTimecards.reimbursement.timecardExpenseMileageAdvId",
               Reimbursement.AcctMileageAdv AS "capspayTimecards.reimbursement.acctMileageAdv",
               Reimbursement.PayRateMileageAdv AS "capspayTimecards.reimbursement.payRateMileageAdv",
               Reimbursement.TimecardExpenseMealAllowanceId AS "capspayTimecards.reimbursement.timecardExpenseMealAllowanceId",
               Reimbursement.AcctMealAllowance AS "capspayTimecards.reimbursement.acctMealAllowance",
               Reimbursement.PayRateMealAllowance AS "capspayTimecards.reimbursement.aayRateMealAllowance",
               Reimbursement.TimecardExpenseSalAdvId AS "capspayTimecards.reimbursement.timecardExpenseSalAdvId",
               Reimbursement.AcctSalAdv AS "capspayTimecards.reimbursement.acctSalAdv",
               Reimbursement.PayRateSalAdv AS "capspayTimecards.reimbursement.payRateSalAdv",
               Reimbursement.TimecardExpenseLodNonTaxId AS "capspayTimecards.reimbursement.timecardExpenseLodNonTaxId",
               Reimbursement.AcctLodgingNonTax AS "capspayTimecards.reimbursement.acctLodgingNonTax",
               Reimbursement.PayRateLodgingNonTax AS "capspayTimecards.reimbursement.payRateLodgingNonTax",
               Reimbursement.TimecardExpenseLodTaxId AS "capspayTimecards.reimbursement.timecardExpenseLodTaxId",
               Reimbursement.AcctLodgingTax AS "capspayTimecards.reimbursement.acctLodgingTax",
               Reimbursement.PayRateLodgingTax AS "capspayTimecards.reimbursement.payRateLodgingTax",
               Reimbursement.TimecardExpenseOtherId AS "capspayTimecards.reimbursement.timecardExpenseOtherId",
               Reimbursement.AcctOther AS "capspayTimecards.reimbursement.acctOther",
               Reimbursement.PayRateOther AS "capspayTimecards.reimbursement.payRateOther",
               Reimbursement.CovYear AS "capspayTimecards.reimbursement.covidStipend.year",
               Reimbursement.CovidStipend AS "capspayTimecards.reimbursement.covidStipend.covidStipend",
               Reimbursement.CovidTestDate AS "capspayTimecards.reimbursement.covidStipend.covidTestDate",
               Reimbursement.AICP AS "capspayTimecards.reimbursement.covidStipend.AICP",
               Reimbursement.TimecardExpenseCovidStipendid AS "capspayTimecards.reimbursement.timecardExpenseCovidStipendid",
               '' AS "capspayTimecards.vacationDetails.paidVacation",
               '' AS "capspayTimecards.vacationDetails.paidHoliday",
               '' AS "capspayTimecards.vacationDetails.otherFringeDetails",
               '' AS "capspayTimecards.vacationDetails.productionFee",
               '' AS "capspayTimecards.vacationDetails.accruedFrienges",
               Timecard_Details.TimecardDayId AS "capspayTimecards.capspayTimecardDetails.timecardDayId",
               Timecard_Details.TimecardGrossId AS "capspayTimecards.capspayTimecardDetails.timecardGrossId",
               Timecard_Details.EarnedDate AS "capspayTimecards.capspayTimecardDetails.earnedDate",
               Timecard_Details.Weekday AS "capspayTimecards.capspayTimecardDetails.weekday",
               Timecard_Details.Occcode AS "capspayTimecards.capspayTimecardDetails.occupation.code",
               Timecard_Details.OccName AS "capspayTimecards.capspayTimecardDetails.occupation.name",
               Timecard_Details.Travel AS "capspayTimecards.capspayTimecardDetails.travel",
               Timecard_Details.LocationType AS "capspayTimecards.capspayTimecardDetails.locationType",
               Timecard_Details.DayType AS "capspayTimecards.capspayTimecardDetails.dayType",
               Timecard_Details.callTime AS "capspayTimecards.capspayTimecardDetails.callTime",
               Timecard_Details.Meal1Out AS "capspayTimecards.capspayTimecardDetails.meal1Out",
               Timecard_Details.Meal1In AS "capspayTimecards.capspayTimecardDetails.meal1In",
               Timecard_Details.Meal2Out AS "capspayTimecards.capspayTimecardDetails.meal2Out",
               Timecard_Details.Meal2In AS "capspayTimecards.capspayTimecardDetails.meal2In",
               Timecard_Details.WrapTime AS "capspayTimecards.capspayTimecardDetails.wrapTime",
               Timecard_Details.Rate AS "capspayTimecards.capspayTimecardDetails.rate",
               Timecard_Details.AccountCode AS "capspayTimecards.capspayTimecardDetails.accountCode",
               Timecard_Details.Location AS "capspayTimecards.capspayTimecardDetails.location",
               Timecard_Details.[Set] AS "capspayTimecards.capspayTimecardDetails.set",
               Timecard_Details.WorkState AS "capspayTimecards.capspayTimecardDetails.workState",
               Timecard_Details.WorkCity AS "capspayTimecards.capspayTimecardDetails.workCity",
               Timecard_Details.NDB AS "capspayTimecards.capspayTimecardDetails.ndb",
               Timecard_Details.ST AS "capspayTimecards.capspayTimecardDetails.grossByPayType.ST",
               Timecard_Details.[1.5G] AS "capspayTimecards.capspayTimecardDetails.grossByPayType.1_5G",
               Timecard_Details.[1.5X] AS "capspayTimecards.capspayTimecardDetails.grossByPayType.1_5X",
               Timecard_Details.[2X] AS "capspayTimecards.capspayTimecardDetails.grossByPayType.2X",
               Timecard_Details.[2.5X] AS "capspayTimecards.capspayTimecardDetails.grossByPayType.2_5X",
               Timecard_Details.[3X] AS "capspayTimecards.capspayTimecardDetails.grossByPayType.3X",
               Timecard_Details.[4X] AS "capspayTimecards.capspayTimecardDetails.grossByPayType.4X",
               Timecard_Details.[5X] AS "capspayTimecards.capspayTimecardDetails.grossByPayType.5X",
               Timecard_Details.[6X] AS "capspayTimecards.capspayTimecardDetails.grossByPayType.6X",
               Timecard_Details.MPs AS "capspayTimecards.capspayTimecardDetails.grossByPayType.mps",
               Timecard_Details.TurnArround AS "capspayTimecards.capspayTimecardDetails.grossByPayType.turnAround",
               Timecard_Details.GrossTravel AS "capspayTimecards.capspayTimecardDetails.grossByPayType.travel",
               Timecard_Details.other AS "capspayTimecards.capspayTimecardDetails.grossByPayType.other",
               Timecard_Details.Account AS "capspayTimecards.capspayTimecardDetails.summerizedTotal.account",
               Timecard_Details.sumRate AS "capspayTimecards.capspayTimecardDetails.summerizedTotal.rate",
               Timecard_Details.Type AS "capspayTimecards.capspayTimecardDetails.summerizedTotal.type",
               Timecard_Details.Hours AS "capspayTimecards.capspayTimecardDetails.summerizedTotal.hours",
               Timecard_Details.Total AS "capspayTimecards.capspayTimecardDetails.summerizedTotal.total",
			   timecard.capspayTrackingId AS capspayTrackingId,
			   timecard.fileKeys AS fileKeys
               --packageHeader.batch_ID AS "capspayTimecards.batch_ID",
               --packageHeader.Client_Id AS "capspayTimecards.client_Id",
               --packageHeader.Project_id AS "capspayTimecards.project_id",
               --packageHeader.PackageTrackingId AS "capspayTimecards.trackingId",
               --packageHeader.NumberOfDocuments AS "capspayTimecards.numberOfDocuments",
               --packageHeader.NumberOfTimecards AS "capspayTimecards.numberOfTimecards",
               --packageHeader.DocumentPageNumbers AS "capspayTimecards.documentPageNumbers",
               --packageHeader.CreatedDate AS "capspayTimecards.createdDate",
               --packageHeader.UserTimeZone AS "capspayTimecards.userTimeZone",
               --packageHeader.SystemLocation AS "capspayTimecards.systemLocation",
               --packageHeader.PackageName AS "capspayTimecards.packageName",
               --packageHeader.Project AS "capspayTimecards.project",
               --packageHeader.[Source] AS "capspayTimecards.source"
        FROM
        --(
        --    SELECT bth.Batch_Id AS PackageTrackingId,
        --           '' AS NumberOfDocuments,
        --           '' AS NumberOfTimecards,
        --           '' AS DocumentPageNumbers,
        --           bth.Created_On AS CreatedDate,
        --           'Pacific Standard Time' AS UserTimeZone,
        --           '' AS SystemLocation,
        --           fi.Upload_File_Name AS PackageName,
        --           CONCAT('PAY00|', pro.Client_Id, '|', pro.Project_Id) AS Project,
        --           'CapsPay' AS Source,
        --           bth.Batch_Id AS batch_ID,
        --           pro.Client_Id AS Client_Id,
        --           pro.Project_Id AS Project_id
        --    FROM CapsPay.File_Input fi
        --        JOIN CapsPay.Pa_Batch bth
        --            ON bth.Batch_Id = fi.Batch_Id
        --               AND bth.Is_Deleted = 0
        --        JOIN CapsPay.Cl_Project pro
        --            ON pro.Project_Id = bth.Project_Id
        --    WHERE bth.Batch_Id = @P_Batch_Id
        --) packageHeader
            --LEFT JOIN
            (
                SELECT  fi.Batch_Id AS capspayTrackingId
				,tch.Timecard_Header_Id AS TimecardTrackingId,
                       '' AS TimecardVendorTrackingId,
                       '' AS TcDocumentPageNumbers,
                       '' AS Rework,
                       cl_emp.Client_Id AS PayrollCompany,
                       cl_emp.Ssn AS empCode,
                       CONCAT(cl_emp.Last_Name, '', cl_emp.First_Name) AS empName,
                       ISNULL(corp.Fed_Id, '') AS empTaxId,
                       ISNULL(corp.Corp_Name, '') AS empLoanOut,
                       ISNULL(empm.Gender, '') AS empGender,
                       ISNULL(empm.Email, '') AS empEmail,
                       IIF(TRY_CONVERT(DATE, tch.Start_Of_Week) IS NOT NULL, DATEADD(DAY, +6, tch.Start_Of_Week), NULL) AS WeekEndingDate,
                       cl.Client_Name AS ProductionCompany,
                       proj.Proj_Name AS Project,
                       un.Union_Id AS tcUnion,
                       sched_occ.Occ_Code AS occCode,
                       sched_occ.Description AS occName,
                       sched.Schedule_Code AS Schedule,
                       tch.Pay_Rate AS PayRate,
                       cntyp.Contract_Type AS ContractType,
                       cont.Contract_Id AS contrCode,
                       cont.Contract_Name AS contrName,
                       ISNULL(tch.Pay_Rate, tch.Hourly_Pay_Rate) AS Rate,
                       tch.Guarantee_Hours AS GuaranteedHours,
                       tch.Guarantee_Days AS GuranteedDays,
                       '' AS GuranteedGross,
                       tch.Rate_Units AS Frequency,
                       '' AS Comment,
                       tch.Estimated_Gross AS ExpectedTotal,
                       ISNULL(tcht.Tk1_Val, '') AS Account,
                       '' AS FringeAccount,
                       loc.Loc_Name AS Location,
                       '' AS OnProd,
                       '' AS OffProd,
                       fi.fileRefernceId AS fileKeys,
                       '' AS Studio,
                       '' AS DriveTo,
                       '' AS BusTo,
                       '' AS Distant
                FROM #fileRefenceIds fi
                    JOIN CapsPay.Pa_Batch bth
                        ON bth.Batch_Id = fi.Batch_Id
                           AND bth.Is_Deleted = 0
                    JOIN CapsPay.Tc_Timecard_Header tch
                        ON tch.Batch_Id = bth.Batch_Id
                    INNER JOIN CapsPay.Cl_Project proj
                        ON bth.Project_Id = proj.Project_Id
                           AND proj.Is_Deleted = 0
                    INNER JOIN CapsPay.Cl_Client cl
                        ON proj.Client_Id = cl.Client_Id
                           AND cl.Is_Deleted = 0
                    INNER JOIN CapsPay.Em_Project_Employee proj_emp
                        ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
                           AND proj_emp.Is_Deleted = 0
                    INNER JOIN CapsPay.Em_Employee cl_emp
                        ON proj_emp.Employee_Id = cl_emp.Employee_Id
                           AND cl_emp.Is_Deleted = 0
                    INNER JOIN CapsPay.Em_Occupation occ
                        ON tch.Occupation_Id = occ.Occupation_Id
                           AND occ.Is_Deleted = 0
                    INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                        ON occ.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                           AND sched_occ.Is_Deleted = 0
                    INNER JOIN CapsPay.Hg_Schedule sched
                        ON proj_emp.Schedule_Id = sched.Schedule_Id
                           AND sched.Is_Deleted = 0
                    INNER JOIN CapsPay.Hg_Contract cont
                        ON cont.Contract_Id = tch.Contract_Id
                           AND cont.Is_Deleted = 0
                    INNER JOIN CapsPay.Hg_Contract_Type cntyp
                        ON cntyp.Contract_Type_Id = cont.Contract_Type_Id
                           AND cntyp.Is_Deleted = 0
                    INNER JOIN CapsPay.Ax_Union_Local un
                        ON tch.Union_Local_Id = un.Union_Local_Id
                           AND un.Is_Deleted = 0
                    LEFT JOIN CapsPay.Eo_Eor_Employee emp
                        ON emp.Eor_Employee_Id = cl_emp.Eor_Employee_Id
                           AND emp.Is_Deleted = 0
                    LEFT JOIN CapsPay.Eo_Eor_Employee_Master empm
                        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                           AND empm.Is_Deleted = 0
                    LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp
                        ON corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
                           AND corp.Is_Deleted = 0
                    LEFT JOIN CapsPay.Su_Location loc
                        ON loc.Location_Id = tch.Location_Id
                           AND loc.Is_Deleted = 0
                    LEFT JOIN CapsPay.Tc_Timecard_Header_Tk tcht
                        ON tcht.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcht.Is_Deleted = 0
                WHERE bth.Batch_Id = @P_Batch_Id
            ) timecard
                --ON packageHeader.PackageTrackingId = timecard.File_Input_Id
            JOIN
            (
                SELECT DISTINCT
                       tcd.Timecard_Header_Id,
                       tcd.Timecard_Day_Id AS TimecardDayId,
                       tcg.Timecard_Gross_Id AS TimecardGrossId,
                       tcg.Work_Start_Date AS EarnedDate,
                       DATENAME(dw, tcg.Work_Start_Date) AS Weekday,
                       sched_occ.Occ_Code AS Occcode,
                       sched_occ.[Description] AS OccName,
                       '' AS Travel,
                       '' AS LocationType,
                       tcd.G_Time_In AS callTime,
                       tcd.G_Time_Out AS WrapTime,
                       COALESCE(tcg.Tk1_Val, tcd.Tk1_Val) AS AccountCode,
                       '' AS [Set],
                       tcg.Work_Zone AS Location,
                       tcd.Pay_Rate AS Rate,
                       tcg.Work_State AS WorkState,
                       '' AS WorkCity,
                       '' AS DayType,
                       tcd.G_Time_M1_Out AS Meal1Out,
                       tcd.G_Time_M1_In AS Meal1In,
                       tcd.G_Time_M2_Out AS Meal2Out,
                       tcd.G_Time_M2_In AS Meal2In,
                       ISNULL(CONVERT(INT, tcd.G_Is_Ndb), 0) AS NDB,
                       CASE
                           WHEN tcg.G_Mult = 100 THEN
                               SUM(tcg.G_Gross)
                           ELSE
                               0
                       END AS ST,
                       CASE
                           WHEN tcg.G_Mult = 150
                                AND Pay_Type_Code IN ( 'REG', 'REG+', 'HOL' ) THEN
                               SUM(tcg.G_Gross)
                           ELSE
                               0
                       END AS '1.5G',
                       CASE
                           WHEN tcg.G_Mult = 151
                                AND Pay_Type_Code = 'OREG' THEN
                               SUM(tcg.G_Gross)
                           ELSE
                               0
                       END AS '1.5X',
                       CASE
                           WHEN tcg.G_Mult = 200 THEN
                               SUM(tcg.G_Gross)
                           ELSE
                               0
                       END AS '2X',
                       CASE
                           WHEN tcg.G_Mult = 250 THEN
                               SUM(tcg.G_Gross)
                           ELSE
                               0
                       END AS '2.5X',
                       CASE
                           WHEN tcg.G_Mult = 300 THEN
                               SUM(tcg.G_Gross)
                           ELSE
                               0
                       END AS '3X',
                       CASE
                           WHEN tcg.G_Mult = 400 THEN
                               SUM(tcg.G_Gross)
                       END AS '4X',
                       CASE
                           WHEN tcg.G_Mult = 500 THEN
                               SUM(tcg.G_Gross)
                           ELSE
                               0
                       END AS '5X',
                       CASE
                           WHEN tcg.G_Mult = 600 THEN
                               SUM(tcg.G_Gross)
                           ELSE
                               0
                       END AS '6X',
                       CASE
                           WHEN tcg.Pay_Type_Code IN ( 'MP', 'MA', 'MBUY' ) THEN
                               SUM(tcg.G_Gross)
                           ELSE
                               0
                       END AS MPs,
                       CASE
                           WHEN Pay_Type_Code = 'RESTV' THEN
                               SUM(tcg.G_Gross)
                           ELSE
                               0
                       END AS TurnArround,
                       CASE
                           WHEN Pay_Type_Code IN ( 'TRVD', 'TRVT' ) THEN
                               SUM(tcg.G_Gross)
                           ELSE
                               0
                       END AS GrossTravel,
                       CASE
                           WHEN Pay_Type_Code IN ( 'LD', 'NP', 'SOH' ) THEN
                               SUM(tcg.G_Gross)
                           ELSE
                               0
                       END AS other,
                       '' AS Account,
                       '' AS sumRate,
                       '' AS Type,
                       '' AS Hours,
                       '' AS Total
                FROM CapsPay.Tc_Timecard_Header tch
                    JOIN CapsPay.Tc_Timecard_Day tcd
                        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcd.Is_Deleted = 0
                    JOIN CapsPay.Tc_Timecard_Gross tcg
                        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                           AND tcg.Is_Deleted = 0
                    INNER JOIN CapsPay.Em_Occupation occ
                        ON tch.Occupation_Id = occ.Occupation_Id
                           AND 0 = occ.Is_Deleted
                    INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                        ON occ.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                           AND sched_occ.Is_Deleted = 0
                WHERE tch.Batch_Id = @P_Batch_Id
                GROUP BY tcd.Timecard_Day_Id,
                         tcg.Timecard_Gross_Id,
                         tcg.Work_Start_Date,
                         sched_occ.Occ_Code,
                         sched_occ.[Description],
                         tcd.G_Time_In,
                         tcd.G_Time_Out,
                         tcg.Work_Zone,
                         tcd.Pay_Rate,
                         tcg.Work_State,
                         tcd.G_Time_M1_Out,
                         tcg.Tk1_Val,
                         tcd.Tk1_Val,
                         tcd.G_Time_M1_In,
                         tcd.G_Time_M2_Out,
                         tcd.G_Time_M2_In,
                         tcd.G_Is_Ndb,
                         tcg.G_Mult,
                         tcd.Timecard_Header_Id,
                         tcg.Pay_Type_Code
            ) Timecard_Details
                ON timecard.TimecardTrackingId = Timecard_Details.Timecard_Header_Id
            LEFT JOIN
            (
                SELECT CASE
                           WHEN tmp.Expense_Code = 'PDN' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpensePerNonTaxId,
                       CASE
                           WHEN tmp.Expense_Code = 'PDN' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctPerdiemNonTax,
                       CASE
                           WHEN tmp.Expense_Code = 'PDN' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRatePerdiemNonTax,
                       CASE
                           WHEN tmp.Expense_Code = 'PD' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpensePerTaxId,
                       CASE
                           WHEN tmp.Expense_Code = 'PD' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctPerdiemTax,
                       CASE
                           WHEN tmp.Expense_Code = 'PD' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRatePerdiemTax,
                       CASE
                           WHEN tmp.Expense_Code = 'MILN' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpenseMileageNonTaxId,
                       CASE
                           WHEN tmp.Expense_Code = 'MILN' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctMileageNonTax,
                       CASE
                           WHEN tmp.Expense_Code = 'MILN' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRateMileageNonTax,
                       CASE
                           WHEN tmp.Expense_Code = 'MIL' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpenseMileageTaxId,
                       CASE
                           WHEN tmp.Expense_Code = 'MIL' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctMileageTax,
                       CASE
                           WHEN tmp.Expense_Code = 'MIL' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRateMileageTax,
                       CASE
                           WHEN tmp.Expense_Code = 'KIT' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpenseKitRentalId,
                       CASE
                           WHEN tmp.Expense_Code = 'KIT' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctKitRental,
                       CASE
                           WHEN tmp.Expense_Code = 'KIT' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRateKitRental,
                       CASE
                           WHEN tmp.Expense_Code = 'HAZ' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpenseHazardId,
                       CASE
                           WHEN tmp.Expense_Code = 'HAZ' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctHazard,
                       CASE
                           WHEN tmp.Expense_Code = 'HAZ' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRateHazard,
                       CASE
                           WHEN tmp.Expense_Code = 'CAR' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpenseCarAllowanceId,
                       CASE
                           WHEN tmp.Expense_Code = 'CAR' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctCarAllowance,
                       CASE
                           WHEN tmp.Expense_Code = 'CAR' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRateCarAllowance,
                       CASE
                           WHEN tmp.Expense_Code = 'MC' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpenseMultiCamId,
                       CASE
                           WHEN tmp.Expense_Code = 'MC' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctMultiCam,
                       CASE
                           WHEN tmp.Expense_Code = 'MC' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRateMultiCam,
                       CASE
                           WHEN tmp.Expense_Code = 'PerdiemAdv' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpensePerdiemAdvId,
                       CASE
                           WHEN tmp.Expense_Code = 'PerdiemAdv' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctPerdiemAdv,
                       CASE
                           WHEN tmp.Expense_Code = 'PerdiemAdv' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRatePerdiemAdv,
                       CASE
                           WHEN tmp.Expense_Code = 'MileageAdv' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpenseMileageAdvId,
                       CASE
                           WHEN tmp.Expense_Code = 'MileageAdv' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctMileageAdv,
                       CASE
                           WHEN tmp.Expense_Code = 'MileageAdv' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRateMileageAdv,
                       CASE
                           WHEN tmp.Expense_Code = 'MEAL' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpenseMealAllowanceId,
                       CASE
                           WHEN tmp.Expense_Code = 'MEAL' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctMealAllowance,
                       CASE
                           WHEN tmp.Expense_Code = 'MEAL' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRateMealAllowance,
                       CASE
                           WHEN tmp.Expense_Code = 'SalAdv' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpenseSalAdvId,
                       CASE
                           WHEN tmp.Expense_Code = 'SalAdv' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctSalAdv,
                       CASE
                           WHEN tmp.Expense_Code = 'SalAdv' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRateSalAdv,
                       CASE
                           WHEN tmp.Expense_Code = 'LOD' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpenseLodNonTaxId,
                       CASE
                           WHEN tmp.Expense_Code = 'LOD' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctLodgingNonTax,
                       CASE
                           WHEN tmp.Expense_Code = 'LOD' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRateLodgingNonTax,
                       CASE
                           WHEN tmp.Expense_Code = 'LODT' THEN
                               tmp.Timecard_Expense_Id
                           ELSE
                               0
                       END AS TimecardExpenseLodTaxId,
                       CASE
                           WHEN tmp.Expense_Code = 'LODT' THEN
                               ISNULL(tmp.Tk1_Val, 0)
                           ELSE
                               0
                       END AS AcctLodgingTax,
                       CASE
                           WHEN tmp.Expense_Code = 'LODT' THEN
                               SUM(ISNULL(tmp.Expense_Amount, 0))
                           ELSE
                               0
                       END AS PayRateLodgingTax,
                       '' AS TimecardExpenseOtherId,
                       '' AS AcctOther,
                       '' AS PayRateOther,
                       '' AS CovYear,
                       '' AS CovidStipend,
                       '' AS CovidTestDate,
                       '' AS AICP,
                       '' AS TimecardExpenseCovidStipendid,
                       tch.Timecard_Header_Id
                FROM #tmp tmp
                    JOIN CapsPay.Tc_Timecard_Header tch
                        ON tch.Timecard_Header_Id = tmp.Timecard_Header_Id
                WHERE tch.Batch_Id = @P_Batch_Id
                GROUP BY tmp.Expense_Code,
                         tmp.Timecard_Expense_Id,
                         tmp.Tk1_Val,
                         tch.Timecard_Header_Id
            ) AS Reimbursement
                ON Reimbursement.Timecard_Header_Id = Timecard_Details.Timecard_Header_Id
        FOR JSON PATH
    );

    SELECT @final_tmp;
END;
GO
