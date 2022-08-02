SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_timecards_review_details
 @P_Batch_Id BIGINT ,
@P_File_Input_Id UNIQUEIDENTIFIER
AS

BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	   DROP TABLE IF EXISTS #employee;
    SELECT DISTINCT
           cl_emp.Ssn AS EmployeeCode,
           CONCAT(cl_emp.Last_Name, '', cl_emp.First_Name) AS EmployeeName,
           corp.Fed_Id AS EmployeeTaxId,
           corp.Corp_Name AS EmployeeLoanOut,
           empm.Gender AS EmployeeGender,
           empm.Email AS EmployeeEmail,
           tch.Timecard_Header_Id
    INTO #employee
    FROM CapsPay.Tc_Timecard_Header tch
        INNER JOIN CapsPay.Em_Project_Employee proj_emp
            ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
               AND proj_emp.Is_Deleted = 0
        JOIN CapsPay.Em_Employee cl_emp
            ON proj_emp.Employee_Id = cl_emp.Employee_Id
               AND cl_emp.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = cl_emp.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Employee_Master empm
            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp
            ON corp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
               AND corp.Is_Deleted = 0
    WHERE tch.Batch_Id = @P_Batch_Id;

    DROP TABLE IF EXISTS #occupation;
    SELECT sched_occ.Occ_Code AS OccupationCode,
           sched_occ.Description AS OccupationName,
           tch.Timecard_Header_Id
    INTO #occupation
    FROM CapsPay.Tc_Timecard_Header tch
        INNER JOIN CapsPay.Em_Occupation occ
            ON tch.Occupation_Id = occ.Occupation_Id
               AND occ.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
            ON occ.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
               AND sched_occ.Is_Deleted = 0
    WHERE tch.Batch_Id = @P_Batch_Id;
	
    DROP TABLE IF EXISTS #Grosspay;
    SELECT CASE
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
           END AS Travel,
           CASE
               WHEN Pay_Type_Code IN ( 'LD', 'NP', 'SOH' ) THEN
                   SUM(tcg.G_Gross)
               ELSE
                   0
           END AS other,
           tcg.Timecard_Gross_Id
    INTO #Grosspay
    FROM CapsPay.Tc_Timecard_Header tch
	JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
    WHERE tcg.Is_Deleted = 0
          AND tch.Batch_Id=@P_Batch_Id
    GROUP BY tcg.G_Mult,
             tcg.Pay_Type_Code,
             tcg.Timecard_Gross_Id;
		
    DROP TABLE IF EXISTS #tmp;
    SELECT *
    INTO #tmp
    FROM
    (
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'PDN'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
        UNION ALL
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'PD'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
        UNION ALL
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'MILN'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
        UNION ALL
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'MIL'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
        UNION ALL
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'KIT'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
        UNION ALL
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'HAZ'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
        UNION ALL
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'CAR'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
        UNION ALL
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'MC'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
        UNION ALL
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'PerdiemAdv'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
        UNION ALL
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'MileageAdv'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
        UNION ALL
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'MEAL'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
        UNION ALL
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'SalAdv'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
        UNION ALL
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'LOD'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
        UNION ALL
        SELECT e.Timecard_Header_Id,
              e.Timecard_Expense_Id,
               e.Tk1_Val,
               e.Expense_Rate,
               e.Expense_Date,
               expdef.Expense_Code
        FROM CapsPay.Tc_Timecard_Header tch
		JOIN CapsPay.Tc_Expense E ON E.Timecard_Header_Id = tch.Timecard_Header_Id AND E.Is_Deleted=0
            JOIN CapsPay.As_Expense_Definition expdef ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                and expdef.Expense_Code = 'LODT'
        WHERE expdef.Is_Active = 1 AND tch.Is_Deleted=0 AND tch.Batch_Id=@P_Batch_Id
    ) a;
	
    DECLARE @package NVARCHAR(MAX) = N'';
    SELECT @package =
    (
        SELECT fi.File_Input_Id AS PackageTrackingId,
               '' AS NumberOfDocuments,
               '' AS NumberOfTimecards,
               '' AS DocumentPageNumbers,
               fi.Created_On AS CreatedDate,
               'Pacific Standard Time' AS UserTimeZone,
               '' AS SystemLocation,
               fi.Upload_File_Name AS PackageName,
               CONCAT('PAY00|', pro.Client_Id, '|', pro.Project_Id) AS packageProject,
               'CapsPay' AS Source
        FROM CapsPay.File_Input fi
            JOIN CapsPay.Pa_Batch bth
                ON bth.Batch_Id = fi.Batch_Id
                   AND bth.Is_Deleted = 0
            JOIN CapsPay.Cl_Project pro
                ON pro.Project_Id = bth.Project_Id
        WHERE fi.Batch_Id = @P_Batch_Id AND fi.File_Input_Id=@P_File_Input_Id
        FOR JSON AUTO, ROOT('Package Header')
    );
	
    DECLARE @timecard NVARCHAR(MAX) = N'';
    SELECT @timecard=(
        SELECT a.TimecardTrackingId,
               a.TimecardVendorTrackingId,
               a.TcDocumentPageNumbers,
               a.PayrollCompany,
               Employee.EmployeeCode,
               Employee.EmployeeName,
               Employee.EmployeeTaxId,
               Employee.EmployeeLoanOut,
               Employee.EmployeeGender,
               Employee.EmployeeEmail,
               a.WeekEndingDate,
               a.ProductionCompany,
               a.Project,
               a.TimecardUnion,
               Occupation.OccupationCode,
               Occupation.OccupationName,
               a.Schedule,
               a.PayRate,
               a.ContractType,
               a.ContractCode,
               a.ContractName,
               a.DealMemoRate,
               a.DealMemoGuaranteedHours,
               a.DealMemoGuranteedDays,
               a.DealMemoFrequency,
               a.Comment,
               a.ExpectedTotal,
			   a.Account,
			   a.FringeAccount,
			   a.Location,
			   a.OnProd,
			   a.OffProd
        FROM
        (SELECT tch.Timecard_Header_Id AS TimecardTrackingId,
                   '' AS TimecardVendorTrackingId,
                   '' AS TcDocumentPageNumbers,
                   cl_emp.Client_Id AS PayrollCompany,
                   IIF(TRY_CONVERT(DATE, tch.Start_Of_Week) IS NOT NULL, DATEADD(DAY, +6, tch.Start_Of_Week), NULL) AS WeekEndingDate,
                   cl.Client_Name AS ProductionCompany,
                   proj.Proj_Name AS Project,
                   un.Union_Id AS TimecardUnion,
                   sched.Schedule_Code AS Schedule,
                   tch.Pay_Rate AS PayRate,
                   cntyp.Contract_Type AS ContractType,
                   cont.Contract_Id AS ContractCode,
                   cont.Contract_Name AS ContractName,
                   ISNULL(tch.Pay_Rate, tch.Hourly_Pay_Rate) AS DealMemoRate,
                   tch.Guarantee_Hours AS DealMemoGuaranteedHours,
                   tch.Guarantee_Days AS DealMemoGuranteedDays,
                   tch.Rate_Units AS DealMemoFrequency,
                   '' AS Comment,
                   tch.Estimated_Gross AS ExpectedTotal,
				   tcht.Tk1_Val AS Account,
				   '' AS FringeAccount,
				   loc.Loc_Name AS Location,
				   '' AS OnProd,
				   '' AS OffProd,
                   fi.File_Input_Id,
                   tch.Batch_Id
            FROM CapsPay.File_Input fi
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
					   LEFT JOIN CapsPay.Su_Location loc ON loc.Location_Id = tch.Location_Id AND loc.Is_Deleted=0
					   LEFT JOIN CapsPay.Tc_Timecard_Header_Tk tcht ON tcht.Timecard_Header_Id = tch.Timecard_Header_Id AND tcht.Is_Deleted=0
        WHERE bth.Batch_Id = @P_Batch_Id AND fi.File_Input_Id=@P_File_Input_Id) AS a
            JOIN #employee Employee
                ON Employee.Timecard_Header_Id = a.TimecardTrackingId
				JOIN #occupation Occupation
                ON a.TimecardTrackingId = Occupation.Timecard_Header_Id
		FOR JSON AUTO,ROOT('Timecard'))
	

    DECLARE @timecarddetails NVARCHAR(MAX) = N'';
    SELECT @timecarddetails =
    (
        SELECT A.TimecardDayId,
               A.TimecardGrossId,
               A.EarnedDate,
               A.Weekday,
               A.LocationType,
               A.callTime,
               A.WrapTime,
               A.AccountCode,
               A.[Set],
               A.Location,
               A.Rate,
               A.WorkState,
               A.WorkCity,
               A.DayType,
               A.Meal1Out,
               A.Meal1In,
               A.Meal2Out,
               A.Meal2In,
               A.NDB,
			   a.Travel,
               GrossByPayType.ST,
               GrossByPayType.[1.5G],
               GrossByPayType.[1.5X],
               GrossByPayType.[2X],
               GrossByPayType.[2.5X],
               GrossByPayType.[3X],
               GrossByPayType.[4X],
               GrossByPayType.[5X],
               GrossByPayType.[6X],
               GrossByPayType.MPs,
               GrossByPayType.TurnArround,
               GrossByPayType.Travel,
               GrossByPayType.other
        FROM
        (
            SELECT DISTINCT
                   tcd.Timecard_Header_Id AS Timecardheader,
                   tcd.Timecard_Day_Id AS TimecardDayId,
                   tcg.Timecard_Gross_Id AS TimecardGrossId,
                   tcg.Work_Start_Date AS EarnedDate,
                   DATENAME(dw, tcg.Work_Start_Date) AS Weekday,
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
                   ISNULL(tcd.G_Is_Ndb, 0) AS NDB,
				   '' AS Travel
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
			
        ) AS A
            JOIN #Grosspay GrossByPayType
                ON GrossByPayType.Timecard_Gross_Id = A.TimecardGrossId
        FOR JSON AUTO, ROOT('Timecard Details')
    );

    DECLARE @Reimbursement NVARCHAR(MAX) = N'';
    SELECT @Reimbursement =
    (
        SELECT '' AS TimecardExpensePerNonTaxId,
               CASE
                   WHEN tmp.Expense_Code = 'PDN' THEN
                       tmp.Tk1_Val
               END AS AcctPerdiemNonTax,
               CASE
                   WHEN tmp.Expense_Code = 'PDN' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRatePerdiemNonTax,
               '' AS TimecardExpensePerTaxId,
               CASE
                   WHEN tmp.Expense_Code = 'PD' THEN
                       tmp.Tk1_Val
               END AS AcctPerdiemTax,
               CASE
                   WHEN tmp.Expense_Code = 'PD' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRatePerdiemTax,
               '' AS TimecardExpenseMileageNonTaxId,
               CASE
                   WHEN tmp.Expense_Code = 'MILN' THEN
                       tmp.Tk1_Val
               END AS AcctMileageNonTax,
               CASE
                   WHEN tmp.Expense_Code = 'MILN' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRateMileageNonTax,
               '' AS TimecardExpenseMileageTaxId,
               CASE
                   WHEN tmp.Expense_Code = 'MIL' THEN
                       tmp.Tk1_Val
               END AS AcctMileageTax,
               CASE
                   WHEN tmp.Expense_Code = 'MIL' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRateMileageTax,
               '' AS TimecardExpenseKitRentalId,
               CASE
                   WHEN tmp.Expense_Code = 'KIT' THEN
                       tmp.Tk1_Val
               END AS AcctKitRental,
               CASE
                   WHEN tmp.Expense_Code = 'KIT' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRateKitRental,
               '' AS TimecardExpenseHazardId,
               CASE
                   WHEN tmp.Expense_Code = 'HAZ' THEN
                       tmp.Tk1_Val
               END AS AcctHazard,
               CASE
                   WHEN tmp.Expense_Code = 'HAZ' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRateHazard,
               '' AS TimecardExpenseCarAllowanceId,
               CASE
                   WHEN tmp.Expense_Code = 'CAR' THEN
                       tmp.Tk1_Val
               END AS AcctCarAllowance,
               CASE
                   WHEN tmp.Expense_Code = 'CAR' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRateCarAllowance,
               '' AS TimecardExpenseMultiCamId,
               CASE
                   WHEN tmp.Expense_Code = 'MC' THEN
                       tmp.Tk1_Val
               END AS AcctMultiCam,
               CASE
                   WHEN tmp.Expense_Code = 'MC' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRateMultiCam,
               '' AS TimecardExpensePerdiemAdvId,
               CASE
                   WHEN tmp.Expense_Code = 'PerdiemAdv' THEN
                       tmp.Tk1_Val
               END AS AcctPerdiemAdv,
               CASE
                   WHEN tmp.Expense_Code = 'PerdiemAdv' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRatePerdiemAdv,
               '' AS TimecardExpenseMileageAdvId,
               CASE
                   WHEN tmp.Expense_Code = 'MileageAdv' THEN
                       tmp.Tk1_Val
               END AS AcctMileageAdv,
               CASE
                   WHEN tmp.Expense_Code = 'MileageAdv' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRateMileageAdv,
               '' AS TimecardExpenseMealAllowanceId,
               CASE
                   WHEN tmp.Expense_Code = 'MEAL' THEN
                       tmp.Tk1_Val
               END AS AcctMealAllowance,
               CASE
                   WHEN tmp.Expense_Code = 'MEAL' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRateMealAllowance,
               '' AS TimecardExpenseSalAdvId,
               CASE
                   WHEN tmp.Expense_Code = 'SalAdv' THEN
                       tmp.Tk1_Val
               END AS AcctSalAdv,
               CASE
                   WHEN tmp.Expense_Code = 'SalAdv' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRateSalAdv,
               '' AS TimecardExpenseLodNonTaxId,
               CASE
                   WHEN tmp.Expense_Code = 'LOD' THEN
                       tmp.Tk1_Val
               END AS AcctLodgingNonTax,
               CASE
                   WHEN tmp.Expense_Code = 'LOD' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRateLodgingNonTax,
               '' AS TimecardExpenseLodTaxId,
               CASE
                   WHEN tmp.Expense_Code = 'LODT' THEN
                       tmp.Tk1_Val
               END AS AcctLodgingTax,
               CASE
                   WHEN tmp.Expense_Code = 'LODT' THEN
                       SUM(ISNULL(Expense_Rate, 0))
               END AS PayRateLodgingTax,
               '' AS TimecardExpenseOtherId,
               '' AS AcctOther,
               '' AS PayRateOther,
               '' AS CovidStipendYear,
               '' AS CovidStipend,
               '' AS CovidTestDate,
               '' AS CovidStipendAICP,
               '' AS TimecardExpenseCovidStipendid,
               tch.Timecard_Header_Id
        FROM #tmp tmp
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tmp.Timecard_Header_Id
        WHERE tch.Batch_Id = @P_Batch_Id
        GROUP BY tmp.Expense_Code,
                 tmp.Tk1_Val,
                 tch.Timecard_Header_Id
        FOR JSON AUTO, ROOT('Reimbursement')
    );

    SELECT @package,@timecard,@timecarddetails,@Reimbursement,
	CONCAT(SUBSTRING(@package,1,LEN(@package)-1), ', ',SUBSTRING(@timecard,2,LEN(@timecard)-3) , ', ', SUBSTRING(@timecarddetails,3,LEN(@timecarddetails)-1)) AS json;

END;
