SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_timecards_review_details 
 @P_Batch_Id BIGINT
 AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	DROP TABLE IF EXISTS #fileRefenceIds
	SELECT Batch_Id,
	STRING_AGG(CONCAT('"',ISNULL(File_Reference_Id,''),'"'),',') AS fileRefernceId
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
        SELECT timecard.TimecardTrackingId AS "capspayTimecardHeader.timecardTrackingId",
               timecard.TimecardVendorTrackingId AS "capspayTimecardHeader.timecardVendorTrackingId",
               timecard.TcDocumentPageNumbers AS "capspayTimecardHeader.tcDocumentPageNumbers",
               timecard.PayrollCompany AS "capspayTimecardHeader.payrollCompany",
               timecard.empCode AS "capspayTimecardHeader.employee.code",
               timecard.empName AS "capspayTimecardHeader.employee.name",
               timecard.empTaxId AS "capspayTimecardHeader.employee.taxId",
               timecard.empLoanOut AS "capspayTimecardHeader.employee.loanOut",
               timecard.empGender AS "capspayTimecardHeader.employee.gender",
               timecard.empEmail AS "capspayTimecardHeader.employee.email",
               timecard.WeekEndingDate AS "capspayTimecardHeader.weekEndingDate",
               timecard.ProductionCompany AS "capspayTimecardHeader.productionCompany",
               timecard.Project AS "capspayTimecardHeader.project",
               timecard.tcUnion AS "capspayTimecardHeader.union",
               timecard.occCode AS "capspayTimecardHeader.occupation.code",
               timecard.occName AS "capspayTimecardHeader.occupation.name",
               timecard.Schedule AS "capspayTimecardHeader.schedule",
               timecard.PayRate AS "capspayTimecardHeader.payRate",
               timecard.ContractType AS "capspayTimecardHeader.contractType",
               timecard.contrCode AS "capspayTimecardHeader.contract.code",
               timecard.contrName AS "capspayTimecardHeader.contract.name",
               timecard.Rate AS "capspayTimecardHeader.dealMemo.rate",
               timecard.GuaranteedHours AS "capspayTimecardHeader.dealMemo.guaranteedHours",
               timecard.GuranteedDays AS "capspayTimecardHeader.dealMemo.guranteedDays",
               timecard.GuranteedGross AS "capspayTimecardHeader.dealMemo.guranteedGross",
               timecard.Frequency AS "capspayTimecardHeader.dealMemo.frequency",
               JSON_QUERY('['+timecard.Comment+']') AS "capspayTimecardHeader.comment",
               timecard.ExpectedTotal AS "capspayTimecardHeader.expectedTotal",
               timecard.Account AS "capspayTimecardHeader.account",
               timecard.FringeAccount AS "capspayTimecardHeader.fringeAccount",
               timecard.Location AS "capspayTimecardHeader.location",
               timecard.OnProd AS "capspayTimecardHeader.onProd",
               timecard.OffProd AS "capspayTimecardHeader.offProd",
               timecard.Studio AS "capspayTimecardHeader.workZone.studio",
               timecard.DriveTo AS "capspayTimecardHeader.workZone.driveTo",
               timecard.BusTo AS "capspayTimecardHeader.workZone.busTo",
               timecard.Distant AS "capspayTimecardHeader.workZone.distant",
               ISNULL(Reimbursement.TimecardExpensePerNonTaxId,0 ) AS "capspayTimecardHeader.reimbursement.timecardExpensePerNonTaxId",
               ISNULL(Reimbursement.AcctPerdiemNonTax,'') AS "capspayTimecardHeader.reimbursement.acctPerdiemNonTax",
               ISNULL(Reimbursement.PayRatePerdiemNonTax,0) AS "capspayTimecardHeader.reimbursement.payRatePerdiemNonTax",
               ISNULL(Reimbursement.TimecardExpensePerTaxId,0) AS "capspayTimecardHeader.reimbursement.timecardExpensePerTaxId",
               ISNULL(Reimbursement.AcctPerdiemTax,'') AS "capspayTimecardHeader.reimbursement.acctPerdiemTax",
               ISNULL(Reimbursement.PayRatePerdiemTax,0) AS "capspayTimecardHeader.reimbursement.payRatePerdiemTax",
               ISNULL(Reimbursement.TimecardExpenseMileageNonTaxId,0) AS "capspayTimecardHeader.reimbursement.timecardExpenseMileageNonTaxId",
               ISNULL(Reimbursement.AcctMileageNonTax,'') AS "capspayTimecardHeader.reimbursement.acctMileageNonTax",
               ISNULL(Reimbursement.PayRateMileageNonTax,0) AS "capspayTimecardHeader.reimbursement.payRateMileageNonTax",
               ISNULL(Reimbursement.TimecardExpenseMileageTaxId,0) AS "capspayTimecardHeader.reimbursement.timecardExpenseMileageTaxId",
               ISNULL(Reimbursement.AcctMileageTax,'') AS "capspayTimecardHeader.reimbursement.acctMileageTax",
               ISNULL(Reimbursement.PayRateMileageTax,0) AS "capspayTimecardHeader.reimbursement.payRateMileageTax",
               ISNULL(Reimbursement.TimecardExpenseKitRentalId,0) AS "capspayTimecardHeader.reimbursement.timecardExpenseKitRentalId",
               ISNULL(Reimbursement.AcctKitRental,'') AS "capspayTimecardHeader.reimbursement.acctKitRental",
               ISNULL(Reimbursement.PayRateKitRental,0) AS "capspayTimecardHeader.reimbursement.payRateKitRental",
               ISNULL(Reimbursement.TimecardExpenseHazardId,0) AS "capspayTimecardHeader.reimbursement.timecardExpenseHazardId",
               ISNULL(Reimbursement.AcctHazard,'') AS "capspayTimecardHeader.reimbursement.acctHazard",
               ISNULL(Reimbursement.PayRateHazard,0) AS "capspayTimecardHeader.reimbursement.payRateHazard",
               ISNULL(Reimbursement.TimecardExpenseCarAllowanceId,0) AS "capspayTimecardHeader.reimbursement.timecardExpenseCarAllowanceId",
               ISNULL(Reimbursement.AcctCarAllowance,'') AS "capspayTimecardHeader.reimbursement.acctCarAllowance",
               ISNULL(Reimbursement.PayRateCarAllowance,0) AS "capspayTimecardHeader.reimbursement.payRateCarAllowance",
               ISNULL(Reimbursement.TimecardExpenseMultiCamId,0) AS "capspayTimecardHeader.reimbursement.timecardExpenseMultiCamId",
               ISNULL(Reimbursement.AcctMultiCam,'') AS "capspayTimecardHeader.reimbursement.acctMultiCam",
               ISNULL(Reimbursement.PayRateMultiCam,0) AS "capspayTimecardHeader.reimbursement.payRateMultiCam",
               ISNULL(Reimbursement.TimecardExpensePerdiemAdvId,0) AS "capspayTimecardHeader.reimbursement.timecardExpensePerdiemAdvId",
               ISNULL(Reimbursement.AcctPerdiemAdv,'') AS "capspayTimecardHeader.reimbursement.acctPerdiemAdv",
               ISNULL(Reimbursement.PayRatePerdiemAdv,0) AS "capspayTimecardHeader.reimbursement.payRatePerdiemAdv",
               ISNULL(Reimbursement.TimecardExpenseMileageAdvId,0) AS "capspayTimecardHeader.reimbursement.timecardExpenseMileageAdvId",
               ISNULL(Reimbursement.AcctMileageAdv,'') AS "capspayTimecardHeader.reimbursement.acctMileageAdv",
               ISNULL(Reimbursement.PayRateMileageAdv,0) AS "capspayTimecardHeader.reimbursement.payRateMileageAdv",
               ISNULL(Reimbursement.TimecardExpenseMealAllowanceId,0) AS "capspayTimecardHeader.reimbursement.timecardExpenseMealAllowanceId",
               ISNULL(Reimbursement.AcctMealAllowance,'') AS "capspayTimecardHeader.reimbursement.acctMealAllowance",
               ISNULL(Reimbursement.PayRateMealAllowance,0) AS "capspayTimecardHeader.reimbursement.aayRateMealAllowance",
               ISNULL(Reimbursement.TimecardExpenseSalAdvId,0) AS "capspayTimecardHeader.reimbursement.timecardExpenseSalAdvId",
               ISNULL(Reimbursement.AcctSalAdv,'') AS "capspayTimecardHeader.reimbursement.acctSalAdv",
               ISNULL(Reimbursement.PayRateSalAdv,0) AS "capspayTimecardHeader.reimbursement.payRateSalAdv",
               ISNULL(Reimbursement.TimecardExpenseLodNonTaxId,0) AS "capspayTimecardHeader.reimbursement.timecardExpenseLodNonTaxId",
               ISNULL(Reimbursement.AcctLodgingNonTax,'') AS "capspayTimecardHeader.reimbursement.acctLodgingNonTax",
               ISNULL(Reimbursement.PayRateLodgingNonTax,0) AS "capspayTimecardHeader.reimbursement.payRateLodgingNonTax",
               ISNULL(Reimbursement.TimecardExpenseLodTaxId,0) AS "capspayTimecardHeader.reimbursement.timecardExpenseLodTaxId",
               ISNULL(Reimbursement.AcctLodgingTax,'') AS "capspayTimecardHeader.reimbursement.acctLodgingTax",
               ISNULL(Reimbursement.PayRateLodgingTax,0) AS "capspayTimecardHeader.reimbursement.payRateLodgingTax",
               ISNULL(Reimbursement.TimecardExpenseOtherId,0) AS "capspayTimecardHeader.reimbursement.timecardExpenseOtherId",
               ISNULL(Reimbursement.AcctOther,'') AS "capspayTimecardHeader.reimbursement.acctOther",
               ISNULL(Reimbursement.PayRateOther,0) AS "capspayTimecardHeader.reimbursement.payRateOther",
               ISNULL(Reimbursement.CovYear,'') AS "capspayTimecardHeader.reimbursement.covidStipend.year",
               ISNULL(Reimbursement.CovidStipend,0) AS "capspayTimecardHeader.reimbursement.covidStipend.covidStipend",
               ISNULL(Reimbursement.CovidTestDate,'') AS "capspayTimecardHeader.reimbursement.covidStipend.covidTestDate",
               ISNULL(Reimbursement.AICP,'') AS "capspayTimecardHeader.reimbursement.covidStipend.aicp",
               ISNULL(Reimbursement.TimecardExpenseCovidStipendid,'') AS "capspayTimecardHeader.reimbursement.covidStipend.timecardExpenseCovidStipendid",
               '' AS "capspayTimecardHeader.vacationDetails.paidVacation",
               '' AS "capspayTimecardHeader.vacationDetails.paidHoliday",
               '' AS "capspayTimecardHeader.vacationDetails.otherFringeDetails",
               '' AS "capspayTimecardHeader.vacationDetails.productionFee",
               '' AS "capspayTimecardHeader.vacationDetails.accruedFrienges"
               --packageHeader.batch_ID AS "batch_ID",
               --packageHeader.Client_Id AS "client_Id",
               --packageHeader.Project_id AS "project_id",
               --packageHeader.PackageTrackingId AS "trackingId",
               --packageHeader.NumberOfDocuments AS "numberOfDocuments",
               --packageHeader.NumberOfTimecards AS "numberOfTimecards",
               --packageHeader.DocumentPageNumbers AS "documentPageNumbers",
               --packageHeader.CreatedDate AS "createdDate",
               --packageHeader.UserTimeZone AS "userTimeZone",
               --packageHeader.SystemLocation AS "systemLocation",
               --packageHeader.PackageName AS "packageName",
               --packageHeader.Project AS "project",
               --packageHeader.[Source] AS "source"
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
                SELECT  bth.Batch_Id AS capspayTrackingId
				,tch.Timecard_Header_Id AS TimecardTrackingId,
                       '' AS TimecardVendorTrackingId,
                       '' AS TcDocumentPageNumbers,
                       '' AS Rework,
                       ISNULL(cl_emp.Client_Id,0) AS PayrollCompany,
                       ISNULL(cl_emp.Ssn,'') AS empCode,
                       CONCAT(cl_emp.Last_Name, '', cl_emp.First_Name) AS empName,
                       ISNULL(corp.Fed_Id, '') AS empTaxId,
                       ISNULL(corp.Corp_Name, '') AS empLoanOut,
                       iif(empm.Gender='M',1,0) AS empGender,
                       ISNULL(empm.Email, '') AS empEmail,
                       IIF(TRY_CONVERT(DATE, tch.Start_Of_Week) IS NOT NULL, DATEADD(DAY, +6, tch.Start_Of_Week), NULL) AS WeekEndingDate,
                       ISNULL(cl.Client_Name,'') AS ProductionCompany,
                       ISNULL(proj.Proj_Name,'') AS Project,
                       ISNULL(un.Union_Id,'') AS tcUnion,
                       ISNULL(sched_occ.Occ_Code,'') AS occCode,
                       ISNULL(sched_occ.Description,'') AS occName,
                       ISNULL(sched.Schedule_Code,'') AS Schedule,
                       ISNULL(tch.Pay_Rate,0) AS PayRate,
                       ISNULL(cntyp.Contract_Type,'') AS ContractType,
                       ISNULL(cont.Contract_Id,'') AS contrCode,
                       ISNULL(cont.Contract_Name,'') AS contrName,
                       ISNULL(tch.Pay_Rate, tch.Hourly_Pay_Rate) AS Rate,
                       ISNULL(tch.Guarantee_Hours,0) AS GuaranteedHours,
                       ISNULL(tch.Guarantee_Days,0) AS GuranteedDays,
                       '' AS GuranteedGross,
                       ISNULL(tch.Rate_Units,'') AS Frequency,
                       '' AS Comment,
                       ISNULL(tch.Estimated_Gross,0) AS ExpectedTotal,
                       ISNULL(tcht.Tk1_Val, '') AS Account,
                       '' AS FringeAccount,
                       ISNULL(loc.Loc_Name,'') AS Location,
                       '' AS OnProd,
                       '' AS OffProd,
                       '' AS Studio,
                       '' AS DriveTo,
                       '' AS BusTo,
                       '' AS Distant,
					   fi.Batch_Id,
					   proj.Project_Id
                FROM #fileRefenceIds fi
                    JOIN CapsPay.Pa_Batch bth
                        ON bth.Batch_Id = fi.Batch_Id
                           AND bth.Is_Deleted = 0
                  LEFT  JOIN CapsPay.Tc_Timecard_Header tch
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
                  LEFT JOIN CapsPay.Tc_Timecard_Header tch
                        ON tch.Timecard_Header_Id = tmp.Timecard_Header_Id
                WHERE tch.Batch_Id = @P_Batch_Id
                GROUP BY tmp.Expense_Code,
                         tmp.Timecard_Expense_Id,
                         tmp.Tk1_Val,
                         tch.Timecard_Header_Id
            ) AS Reimbursement
                ON Reimbursement.Timecard_Header_Id = timecard.TimecardTrackingId
        FOR JSON PATH,ROOT('capspayTimecards')
    );

		DECLARE @Batch_tmp NVARCHAR(MAX) = N'';
    SELECT @Batch_tmp=
	(SELECT CONVERT(VARCHAR(10),fi.Batch_Id)  AS capspayTrackingId,
			  JSON_QUERY('['+ISNULL(fi.fileRefernceId ,'')+']') AS fileKeys
			   FROM  #fileRefenceIds fi FOR JSON PATH)
			  
			   	
   DECLARE @capspayTimecardDetails NVARCHAR(MAX) = N'';
    SELECT @capspayTimecardDetails=
	(SELECT a.TimecardDayId AS timecardDayId,
             a.TimecardGrossId AS  timecardGrossId,
              	a.EarnedDate AS  earnedDate,
               	a.Weekday AS [weekday],
               a.Occcode AS [occupation.code],
               a.OccName as [occupation.name],
               a.Travel AS travel,
               a.LocationType AS locationType,
               a.DayType AS dayType,
               a.callTime AS callTime,
               a.meal1Out AS meal1Out,
               a.Meal1In meal1In,
               a.Meal2Out AS meal2Out,
               a.Meal2In AS meal2In,
               a.WrapTime AS wrapTime,
               a.Rate AS rate,
               a.AccountCode AS accountCode,
               a.Location AS location,
               a.[Set] AS [set],
               a.WorkState AS workState,
               a.WorkCity AS workCity,
               a.NDB AS ndb,
               a.ST AS [grossByPayType.ST],
               a.[1.5G] AS [grossByPayType.1_5G],
               a.[1.5X] AS [grossByPayType.1_5X],
               a.[2X] AS [grossByPayType.2X],
               a.[2.5X] AS [grossByPayType.2_5X],
               a.[3X] AS [grossByPayType.3X],
               a.[4X] AS [grossByPayType.4X],
               a.[5X] AS [grossByPayType.5X],
               a.[6X] AS [grossByPayType.6X],
               a.MPs AS [grossByPayType.mps],
               a.TurnArround AS [grossByPayType.turnAround],
               a.GrossTravel AS [grossByPayType.travel],
               a.other AS [grossByPayType.other],
               a.Account AS [summerizedTotal.account],
               a.sumRate AS [summerizedTotal.rate],
               a.Type AS [summerizedTotal.type],
               a.Hours AS [summerizedTotal.hours],
               a.Total AS [summerizedTotal.total]

	FROM (SELECT   DISTINCT
                       tcd.Timecard_Header_Id,
                       ISNULL(tcd.Timecard_Day_Id,0) AS TimecardDayId,
                       ISNULL(tcg.Timecard_Gross_Id,0) AS TimecardGrossId,
                       ISNULL(tcg.Work_Start_Date,'') AS EarnedDate,
                       DATENAME(dw, tcg.Work_Start_Date) AS Weekday,
                       ISNULL(sched_occ.Occ_Code,'') AS Occcode,
                       ISNULL(sched_occ.[Description],'') AS OccName,
                       '' AS Travel,
                       '' AS LocationType,
                       ISNULL(tcd.G_Time_In,0) AS callTime,
                       ISNULL(tcd.G_Time_Out,0) AS WrapTime,
                       COALESCE(tcg.Tk1_Val, tcd.Tk1_Val) AS AccountCode,
                       '' AS [Set],
                       ISNULL(tcg.Work_Zone,'') AS Location,
                       ISNULL(tcd.Pay_Rate,0) AS Rate,
                       ISNULL(tcg.Work_State,'') AS WorkState,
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
							   ELSE
                               0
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
                    LEFT JOIN CapsPay.Tc_Timecard_Day tcd
                        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcd.Is_Deleted = 0
                    left JOIN CapsPay.Tc_Timecard_Gross tcg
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
                         tcg.Pay_Type_Code) AS a
						   FOR JSON PATH,ROOT('capspayTimecardDetails'))
			   	
				DECLARE @Basic_tmp NVARCHAR(MAX) = N'';
				 SELECT @Basic_tmp=
	(SELECT iif(tch.Is_Rework_Required='true',1,0) AS isReworkRequired,@P_Batch_Id AS batch_Id,
	proj.Project_Id AS Project_Id,
	proj.Client_Id AS client_Id
 FROM CapsPay.Pa_Batch bth
 JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = bth.Batch_Id AND tch.Is_Deleted=0
						    INNER JOIN CapsPay.Cl_Project proj
                        ON bth.Project_Id = proj.Project_Id
                           AND proj.Is_Deleted = 0 
						   WHERE bth.Batch_Id=@P_Batch_Id AND bth.Is_Deleted=0
						   FOR JSON PATH)
	
	SELECT CONCAT(SUBSTRING(@final_tmp,1,LEN(@final_tmp)-3),',',SUBSTRING(@capspayTimecardDetails,2,LEN(@capspayTimecardDetails)-2)
	,',',SUBSTRING(@Basic_tmp,3,LEN(@Basic_tmp)-1),',',SUBSTRING(@Batch_tmp,3,LEN(@Batch_tmp)-3))
END; 
GO

