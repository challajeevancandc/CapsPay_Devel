SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_timecards_review_details
@P_Batch_Id BIGINT
AS
    BEGIN
        DECLARE @Project_Id INT =
                    (
                        SELECT
                            Project_Id
                        FROM
                            CapsPay.Pa_Batch
                        WHERE
                            Batch_Id       = @P_Batch_Id
                            AND Is_Deleted = 0
                    );
        DECLARE @Client_Id INT =
                    (
                        SELECT
                            Client_Id
                        FROM
                            CapsPay.Cl_Project
                        WHERE
                            Project_Id     = @Project_Id
                            AND Is_Deleted = 0
                    );
        DECLARE @count INT;
        DECLARE @i INT = 1;
        DECLARE @timecardHeader NVARCHAR(MAX) = N'';
        DECLARE @timecardDetails NVARCHAR(MAX) = N'';
        DECLARE @timecards NVARCHAR(MAX) = N'';
        DECLARE @fileRefenceIds NVARCHAR(MAX) = N'';

        SET @fileRefenceIds = CONCAT(   '"fileKeys": [',
                                  (
                                      SELECT    DISTINCT
                                                STUFF(
                                                    (
                                                        SELECT  DISTINCT
                                                                ',' + CONCAT('"', File_Reference_Id, '"')
                                                        FROM
                                                                CapsPay.File_Input f2
                                                        WHERE
                                                                f2.Batch_Id = f1.Batch_Id
                                                                AND f2.File_Reference_Id IS NOT NULL
                                                        FOR XML PATH('')
                                                    ), 1, 1, ''
                                                     ) AS fileRefernceId
                                      FROM
                                                CapsPay.File_Input f1
                                      WHERE
                                                Batch_Id = @P_Batch_Id
                                                AND f1.File_Reference_Id IS NOT NULL
                                  ),    ']'
                                    );

        DROP TABLE IF EXISTS #timecards;
        CREATE TABLE #timecards
            (
                id               INT IDENTITY(1, 1),
                timecardHeaderId BIGINT
            );
        INSERT INTO #timecards
            (
                timecardHeaderId
            )
                    SELECT
                        tch.Timecard_Header_Id
                    FROM
                        CapsPay.Tc_Timecard_Header tch
                    WHERE
                        tch.Is_Deleted   = 0
                        AND tch.Batch_Id = @P_Batch_Id
                    ORDER BY
                        1;

        DROP TABLE IF EXISTS #expenses;
        SELECT
            *
        INTO
            #expenses
        FROM
            (
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'PDN'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
                UNION ALL
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'PD'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
                UNION ALL
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'MILN'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
                UNION ALL
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'MIL'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
                UNION ALL
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'KIT'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
                UNION ALL
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'HAZ'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
                UNION ALL
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'CAR'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
                UNION ALL
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'MC'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
                UNION ALL
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'PerdiemAdv'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
                UNION ALL
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'MileageAdv'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
                UNION ALL
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'MEAL'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
                UNION ALL
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'SalAdv'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
                UNION ALL
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'LOD'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
                UNION ALL
                SELECT
                        E.Timecard_Header_Id,
                        expdef.Expense_Code,
                        E.Tk1_Val,
                        E.Expense_Amount,
                        E.Timecard_Expense_Id
                FROM
                        CapsPay.Tc_Timecard_Header    tch
                    JOIN
                        CapsPay.Tc_Expense            E
                            ON E.Timecard_Header_Id         = tch.Timecard_Header_Id
                               AND  E.Is_Deleted            = 0
                    JOIN
                        CapsPay.As_Expense_Definition expdef
                            ON expdef.Expense_Definition_Id = E.Expense_Definition_Id
                               AND  expdef.Expense_Code     = 'LODT'
                WHERE
                        expdef.Is_Active   = 1
                        AND tch.Is_Deleted = 0
                        AND tch.Batch_Id   = @P_Batch_Id
            ) expenses;
        DROP TABLE IF EXISTS #expensesFinal;
        SELECT
            Timecard_Header_Id AS timecardHeaderId,
            CASE
                WHEN expenses.Expense_Code = 'PDN'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpensePerNonTaxId,
            CASE
                WHEN expenses.Expense_Code = 'PDN'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctPerdiemNonTax,
            CASE
                WHEN expenses.Expense_Code = 'PDN'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRatePerdiemNonTax,
            CASE
                WHEN expenses.Expense_Code = 'PD'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpensePerTaxId,
            CASE
                WHEN expenses.Expense_Code = 'PD'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctPerdiemTax,
            CASE
                WHEN expenses.Expense_Code = 'PD'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRatePerdiemTax,
            CASE
                WHEN expenses.Expense_Code = 'MILN'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpenseMileageNonTaxId,
            CASE
                WHEN expenses.Expense_Code = 'MILN'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctMileageNonTax,
            CASE
                WHEN expenses.Expense_Code = 'MILN'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRateMileageNonTax,
            CASE
                WHEN expenses.Expense_Code = 'MIL'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpenseMileageTaxId,
            CASE
                WHEN expenses.Expense_Code = 'MIL'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctMileageTax,
            CASE
                WHEN expenses.Expense_Code = 'MIL'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRateMileageTax,
            CASE
                WHEN expenses.Expense_Code = 'KIT'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpenseKitRentalId,
            CASE
                WHEN expenses.Expense_Code = 'KIT'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctKitRental,
            CASE
                WHEN expenses.Expense_Code = 'KIT'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRateKitRental,
            CASE
                WHEN expenses.Expense_Code = 'HAZ'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpenseHazardId,
            CASE
                WHEN expenses.Expense_Code = 'HAZ'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctHazard,
            CASE
                WHEN expenses.Expense_Code = 'HAZ'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRateHazard,
            CASE
                WHEN expenses.Expense_Code = 'CAR'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpenseCarAllowanceId,
            CASE
                WHEN expenses.Expense_Code = 'CAR'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctCarAllowance,
            CASE
                WHEN expenses.Expense_Code = 'CAR'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRateCarAllowance,
            CASE
                WHEN expenses.Expense_Code = 'MC'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpenseMultiCamId,
            CASE
                WHEN expenses.Expense_Code = 'MC'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctMultiCam,
            CASE
                WHEN expenses.Expense_Code = 'MC'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRateMultiCam,
            CASE
                WHEN expenses.Expense_Code = 'PerdiemAdv'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpensePerdiemAdvId,
            CASE
                WHEN expenses.Expense_Code = 'PerdiemAdv'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctPerdiemAdv,
            CASE
                WHEN expenses.Expense_Code = 'PerdiemAdv'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRatePerdiemAdv,
            CASE
                WHEN expenses.Expense_Code = 'MileageAdv'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpenseMileageAdvId,
            CASE
                WHEN expenses.Expense_Code = 'MileageAdv'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctMileageAdv,
            CASE
                WHEN expenses.Expense_Code = 'MileageAdv'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRateMileageAdv,
            CASE
                WHEN expenses.Expense_Code = 'MEAL'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpenseMealAllowanceId,
            CASE
                WHEN expenses.Expense_Code = 'MEAL'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctMealAllowance,
            CASE
                WHEN expenses.Expense_Code = 'MEAL'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRateMealAllowance,
            CASE
                WHEN expenses.Expense_Code = 'SalAdv'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpenseSalAdvId,
            CASE
                WHEN expenses.Expense_Code = 'SalAdv'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctSalAdv,
            CASE
                WHEN expenses.Expense_Code = 'SalAdv'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRateSalAdv,
            CASE
                WHEN expenses.Expense_Code = 'LOD'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpenseLodNonTaxId,
            CASE
                WHEN expenses.Expense_Code = 'LOD'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctLodgingNonTax,
            CASE
                WHEN expenses.Expense_Code = 'LOD'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRateLodgingNonTax,
            CASE
                WHEN expenses.Expense_Code = 'LODT'
                    THEN
                    expenses.Timecard_Expense_Id
                ELSE
                    0
            END                AS TimecardExpenseLodTaxId,
            CASE
                WHEN expenses.Expense_Code = 'LODT'
                    THEN
                    ISNULL(expenses.Tk1_Val, 0)
                ELSE
                    0
            END                AS AcctLodgingTax,
            CASE
                WHEN expenses.Expense_Code = 'LODT'
                    THEN
                    SUM(ISNULL(expenses.Expense_Amount, 0))
                ELSE
                    0
            END                AS PayRateLodgingTax,
            ''                 AS TimecardExpenseOtherId,
            ''                 AS AcctOther,
            ''                 AS PayRateOther
        INTO
            #expensesFinal
        FROM
            #expenses expenses
        GROUP BY
            Timecard_Header_Id,
            Expense_Code,
            expenses.Timecard_Expense_Id,
            expenses.Tk1_Val;



        SELECT
            @count = COUNT(*)
        FROM
            #timecards;

        DROP TABLE IF EXISTS #capspayTimecardHeader;
        SELECT
                tch.Timecard_Header_Id                          AS timecardHeaderId,
                ''                                              AS tcDocumentPageNumbers,
                cl.Client_Id                                    AS payrollCompany,
                ISNULL(empm.SSN, clemp.Ssn)                     AS empCode,
                CONCAT(clemp.Last_Name, ', ', clemp.First_Name) AS empName,
                ISNULL(loc.Fed_Id, '')                          AS empTaxId,
                ISNULL(loc.Corp_Name, '')                       AS empLoanOut,
                ISNULL(empm.Gender, '')                         AS empGender,
                COALESCE(clemp.Email, empm.Email, '')           AS empEmail,
                tch.Start_Of_Week                              AS weekStartDate,
                DATEADD(DAY, 7, tch.Start_Of_Week)             AS weekEndingDate,
                cl.Client_Name                                  AS productionCompany,
                proj.Proj_Name                                  AS project,
                unloc.Union_Id                                  AS "union",
                schedocc.Occ_Code                               AS schedOccCode,
                schedocc.Description                            AS schedOccDescription,
                sched.Schedule_Code                             AS schedule,
                tch.Pay_Rate                                    AS payRate,
                contType.Contract_Type							AS contractType,
                cont.Contract_Name                              AS contCode,
                cont.Description                                AS contName,
                occ.Pay_Rate                                    AS dealMemoRate,
                occ.Guarantee_Hours                             AS dealMemoGuaranteeHours,
                occ.Guarantee_Days                              AS dealMemoGuaranteeDays,
                0.00                                            AS dealMemoGuaranteeGross,
                tch.Rate_Units                                  AS dealMemoFrequency,
                ''                                              AS comment,
                tch.Estimated_Gross                             AS expectedTotal,
                tchtk.Tk1_Val                                   AS account,
                0.00                                            AS fringeAccount,
                ''                                              AS location,
                ''                                              AS onProd,
                ''                                              AS offProd,
                ''                                              AS workZoneStudio,
                ''                                              AS workZoneDriveTo,
                ''                                              AS workZoneBusTo,
                ''                                              AS workZoneDistant
        INTO
                #capspayTimecardHeader
        FROM
                CapsPay.Tc_Timecard_Header     tch
            LEFT JOIN
                CapsPay.Tc_Timecard_Header_Tk  tchtk
                    ON tchtk.Timecard_Header_Id        = tch.Timecard_Header_Id
                       AND  tchtk.Is_Deleted           = 0
            JOIN
                CapsPay.Pa_Batch               pb
                    ON pb.Batch_Id                     = tch.Batch_Id
                       AND  pb.Is_Deleted              = 0
            JOIN
                CapsPay.Cl_Project             proj
                    ON proj.Project_Id                 = pb.Project_Id
                       AND  proj.Is_Deleted            = 0
            JOIN
                CapsPay.Cl_Client              cl
                    ON cl.Client_Id                    = proj.Client_Id
                       AND  cl.Is_Deleted              = 0
            JOIN
                CapsPay.Em_Project_Employee    projemp
                    ON projemp.Project_Employee_Id     = tch.Project_Employee_Id
                       AND  projemp.Is_Deleted         = 0
            JOIN
                CapsPay.Em_Employee            clemp
                    ON clemp.Employee_Id               = projemp.Employee_Id
                       AND  clemp.Is_Deleted           = 0
            LEFT JOIN
                CapsPay.Eo_Eor_Employee        emp
                    ON emp.Eor_Employee_Id             = ISNULL(clemp.Eor_Employee_Id, tch.Eor_Employee_Id)
                       AND  emp.Is_Deleted             = 0
            LEFT JOIN
                CapsPay.Eo_Eor_Employee_Master empm
                    ON empm.Eor_Employee_Master_Id     = emp.Eor_Employee_Master_Id
                       AND  empm.Is_Deleted            = 0
            LEFT JOIN
                CapsPay.Eo_Eor_Loan_Out_Corp   loc
                    ON loc.Eor_Loan_Out_Corp_Id        = emp.Eor_Loan_Out_Corp_Id
                       AND  loc.Is_Deleted             = 0
            JOIN
                CapsPay.Ax_Union_Local         unloc
                    ON unloc.Union_Local_Id            = tch.Union_Local_Id
                       AND  unloc.Is_Deleted           = 0
            JOIN
                CapsPay.Em_Occupation          occ
                    ON occ.Occupation_Id               = tch.Occupation_Id
                       AND  occ.Project_Employee_Id    = projemp.Project_Employee_Id
                       AND  occ.Is_Deleted             = 0
            JOIN
                CapsPay.Hg_Schedule_Occupation schedocc
                    ON schedocc.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                       AND  schedocc.Is_Deleted        = 0
            JOIN
                CapsPay.Hg_Schedule            sched
                    ON sched.Schedule_Id               = schedocc.Schedule_Id
                       AND  sched.Is_Deleted           = 0
            JOIN
                CapsPay.Hg_Contract_Type       contType
                    ON contType.Contract_Type_Id       = proj.Contract_Type_Id
                       AND  contType.Is_Deleted        = 0
            JOIN
                CapsPay.Hg_Contract            cont
                    ON cont.Contract_Id                = tch.Contract_Id
                       AND  cont.Is_Deleted            = 0
        WHERE
                tch.Batch_Id       = @P_Batch_Id
                AND tch.Is_Deleted = 0;

        DROP TABLE IF EXISTS #timecardday;
        SELECT  DISTINCT
                tcd.Timecard_Header_Id   AS timecardHeaderId,
                tcd.Timecard_Day_Id      AS timecardDayId,
                0                        AS timecardGrossId,
                tcd.G_Date               AS earnedDate,
                DATENAME(dw, tcd.G_Date) AS [weekDay],
                schedocc.Occ_Code        AS occCode,
                schedocc.Description     AS occName,
                tcd.G_Is_Travel          AS travel,
                tcd.G_Work_Zone          AS locationType,
                tcd.Work_Status          AS dayType,
                tcd.G_Time_In            AS callTime,
                tcd.G_Time_M1_Out        AS meal1Out,
                tcd.G_Time_M1_In         AS meal1In,
                tcd.G_Time_M2_Out        AS meal2Out,
                tcd.G_Time_M2_In         AS meal2In,
                tcd.G_Time_Out           AS wrapTime,
                tcd.Hourly_Pay_Rate      AS rate,
                tcd.Tk1_Val              AS accountCode,
                tcd.Tk2_Val              AS [location],
                tcd.Tk3_Val              AS [set],
                tcg.Work_State           AS workState,
                ''                       AS workCity,
                tcd.G_Is_Ndb             AS ndb
        INTO
                #timecardday
        FROM
                #timecards                     t
            JOIN
                CapsPay.Tc_Timecard_Day        tcd
                    ON t.timecardHeaderId              = tcd.Timecard_Header_Id
                       AND  tcd.Is_Deleted             = 0
            JOIN
                CapsPay.Tc_Timecard_Gross      tcg
                    ON tcg.Timecard_Day_Id             = tcd.Timecard_Day_Id
                       AND  tcg.Is_Deleted             = 0
            JOIN
                CapsPay.Hg_Schedule_Occupation schedocc
                    ON schedocc.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
                       AND  schedocc.Is_Deleted        = 0;
        DROP TABLE IF EXISTS #daySubSection;
        SELECT  DISTINCT
                timecardDayId,
                0    AS gp_st,
                0    AS gp_1_5G,
                0    AS gp_1_5X,
                0    AS gp_2X,
                0    AS gp_2_5X,
                0    AS gp_3X,
                0    AS gp_4X,
                0    AS gp_5X,
                0    AS gp_6X,
                0    AS gp_mps,
                0    AS gp_turnAround,
                0    AS gp_travel,
                0    AS gp_other,
                ''   AS account,
                0.00 AS rate,
                ''   AS [type],
                0    AS [hours],
                0.00 AS total
        INTO
                #daySubSection
        FROM
                #timecardday;


        WHILE (@i <= @count)
            BEGIN
                SET @timecardHeader =
                    (
                        SELECT
                                t.timecardHeaderId,
                                capspayTimecardHeader.payrollCompany,
                                (
                                    SELECT  DISTINCT
                                            empCode    AS code,
                                            empName    AS name,
                                            empTaxId   AS taxId,
                                            empLoanOut AS loanOut,
                                            empGender  AS gender,
                                            empEmail   AS email
                                    FROM
                                            #capspayTimecardHeader itch
                                    WHERE
                                            itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
                                )                    AS employee,
                                capspayTimecardHeader.weekStartDate,
                                capspayTimecardHeader.weekEndingDate,
                                capspayTimecardHeader.productionCompany,
                                capspayTimecardHeader.project,
                                capspayTimecardHeader.[union],
                                (
                                    SELECT
                                        itch.schedOccCode        AS code,
                                        itch.schedOccDescription AS name
                                    FROM
                                        #capspayTimecardHeader itch
                                    WHERE
                                        itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
                                )                    AS occupation,
                                capspayTimecardHeader.schedule,
                                capspayTimecardHeader.payRate,
                                capspayTimecardHeader.contractType,
                                (
                                    SELECT
                                        itch.contCode AS code,
                                        itch.contName AS name
                                    FROM
                                        #capspayTimecardHeader itch
                                    WHERE
                                        itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
                                )                    AS contract,
                                (
                                    SELECT
                                        itch.dealMemoRate           AS rate,
                                        itch.dealMemoGuaranteeHours AS guaranteedHours,
                                        itch.dealMemoGuaranteeDays  AS guaranteedDays,
                                        itch.dealMemoGuaranteeGross AS guaranteedGross,
                                        itch.dealMemoFrequency      AS frequency
                                    FROM
                                        #capspayTimecardHeader itch
                                    WHERE
                                        itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
                                )                    AS dealMemo,
                                JSON_QUERY('['+CONCAT('"',capspayTimecardHeader.comment,'"')+']') AS comment,
                                capspayTimecardHeader.expectedTotal,
                                capspayTimecardHeader.account,
                                capspayTimecardHeader.fringeAccount,
                                capspayTimecardHeader.location,
                                capspayTimecardHeader.onProd,
                                capspayTimecardHeader.offProd,
                                (
                                    SELECT
                                        '' AS studio,
                                        '' AS driveTo,
                                        '' AS busTo,
                                        '' AS distant
                                    FROM
                                        #capspayTimecardHeader itch
                                    WHERE
                                        itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
                                )                    AS workZone,
                                (
                                    SELECT
                                        TimecardExpensePerNonTaxId,
                                        AcctPerdiemNonTax,
                                        PayRatePerdiemNonTax,
                                        TimecardExpensePerTaxId,
                                        AcctPerdiemTax,
                                        PayRatePerdiemTax,
                                        TimecardExpenseMileageNonTaxId,
                                        AcctMileageNonTax,
                                        PayRateMileageNonTax,
                                        TimecardExpenseMileageTaxId,
                                        AcctMileageTax,
                                        PayRateMileageTax,
                                        TimecardExpenseKitRentalId,
                                        AcctKitRental,
                                        PayRateKitRental,
                                        TimecardExpenseHazardId,
                                        AcctHazard,
                                        PayRateHazard,
                                        TimecardExpenseCarAllowanceId,
                                        AcctCarAllowance,
                                        PayRateCarAllowance,
                                        TimecardExpenseMultiCamId,
                                        AcctMultiCam,
                                        PayRateMultiCam,
                                        TimecardExpensePerdiemAdvId,
                                        AcctPerdiemAdv,
                                        PayRatePerdiemAdv,
                                        TimecardExpenseMileageAdvId,
                                        AcctMileageAdv,
                                        PayRateMileageAdv,
                                        TimecardExpenseMealAllowanceId,
                                        AcctMealAllowance,
                                        PayRateMealAllowance,
                                        TimecardExpenseSalAdvId,
                                        AcctSalAdv,
                                        PayRateSalAdv,
                                        TimecardExpenseLodNonTaxId,
                                        AcctLodgingNonTax,
                                        PayRateLodgingNonTax,
                                        TimecardExpenseLodTaxId,
                                        AcctLodgingTax,
                                        PayRateLodgingTax,
                                        TimecardExpenseOtherId,
                                        AcctOther,
                                        PayRateOther,
                                        (
                                            SELECT
                                                '' AS year,
                                                '' AS covidStipend,
                                                '' AS covidTestDate,
                                                '' AS aicp,
                                                0  AS timecardExpenseCovidStipendId
                                            FROM
                                                #capspayTimecardHeader itch
                                            WHERE
                                                itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId
                                            FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
                                        ) AS covidStipend
                                    FROM
                                        #expensesFinal itch
                                    WHERE
                                        itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
                                )                    AS reimbursement,
                                (
                                    SELECT
                                        0.00 AS paidVacation,
                                        0.00 AS paidHoliday,
                                        0.00 AS otherFringeDetails,
                                        0.00 AS productionFee,
                                        0.00 AS accruedFringes
                                    FROM
                                        #capspayTimecardHeader itch
                                    WHERE
                                        itch.timecardHeaderId = capspayTimecardHeader.timecardHeaderId
                                    FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
                                )                    AS vacationDetails
                        FROM
                                #timecards             t
                            JOIN
                                #capspayTimecardHeader capspayTimecardHeader
                                    ON capspayTimecardHeader.timecardHeaderId = t.timecardHeaderId
                            LEFT JOIN
                                #expensesFinal         expf
                                    ON t.timecardHeaderId                     = expf.timecardHeaderId
                        WHERE
                                t.id = @i
                        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
                    );

                SELECT
                    @timecardHeader
                    = CONCAT(
                                '"capspayTimecardHeader" : ',
                                REPLACE(
                                           REPLACE(
                                                      REPLACE(
                                                                 REPLACE(REPLACE(@timecardHeader, '\', ''), '"{"', '{"'),
                                                                 '"}"', '"}'
                                                             ), '}"},"', '}},"'
                                                  ), '}"}', '}}'
                                       )
                            );

                SET @timecardDetails =
                    (
                        SELECT
                            *
                        FROM
                            (
                                SELECT
                                        tcd.timecardDayId,
                                        tcd.timecardGrossId,
                                        tcd.earnedDate,
                                        tcd.[weekDay],
                                        (
                                            SELECT
                                                itcd.occCode AS code,
                                                itcd.occName AS [name]
                                            FROM
                                                #timecardday itcd
                                            WHERE
                                                itcd.timecardDayId = tcd.timecardDayId
                                            FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
                                        )  AS occupation,
                                        tcd.travel,
                                        tcd.locationType,
                                        tcd.dayType,
                                        tcd.callTime,
                                        tcd.meal1Out,
                                        tcd.meal1In,
                                        tcd.meal2Out,
                                        tcd.meal2In,
                                        tcd.wrapTime,
                                        tcd.rate,
                                        tcd.accountCode,
                                        tcd.[location],
                                        tcd.[set],
                                        tcd.workState,
                                        tcd.workCity,
                                        tcd.ndb,
                                        (
                                            SELECT  DISTINCT
                                                    itcd.gp_st,
                                                    itcd.gp_1_5G,
                                                    itcd.gp_1_5X,
                                                    itcd.gp_2X,
                                                    itcd.gp_2_5X,
                                                    itcd.gp_3X,
                                                    itcd.gp_4X,
                                                    itcd.gp_5X,
                                                    itcd.gp_6X,
                                                    itcd.gp_mps,
                                                    itcd.gp_turnAround,
                                                    itcd.gp_travel,
                                                    itcd.gp_other
                                            FROM
                                                    #daySubSection itcd
                                            WHERE
                                                    itcd.timecardDayId = tcd.timecardDayId
                                            FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
                                        )  AS grossByPayType,
                                        (
                                            SELECT  DISTINCT
                                                    ds.account,
                                                    ds.rate,
                                                    ds.[type],
                                                    ds.[hours],
                                                    ds.total
                                            FROM
                                                    #daySubSection ds
                                            WHERE
                                                    ds.timecardDayId = tcd.timecardDayId
                                            FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
                                        )  AS summerizedTotal
                                FROM
                                        #timecards   t
                                    JOIN
                                        #timecardday tcd
                                            ON tcd.timecardHeaderId = t.timecardHeaderId
                                WHERE
                                        t.id = @i
                            ) AS capspayTimecardDetails
                        FOR JSON AUTO, ROOT('capspayTimecardDetails')
                    );

                SELECT
                    @timecardDetails
                    = REPLACE(
                                 REPLACE(
                                            REPLACE(
                                                       REPLACE(
                                                                  REPLACE(
                                                                             REPLACE(@timecardDetails, '\', ''), '"{"',
                                                                             '{"'
                                                                         ), '"}"', '"}'
                                                              ), '}"},"', '}},"'
                                                   ), '}"}', '}}'
                                        ), '}",', '},'
                             );
                SET @timecardDetails = SUBSTRING(@timecardDetails, 2, LEN(@timecardDetails) - 2);

                --SET @timecardHeader = CONCAT('{', @timecardHeader, '}');
                SET @timecardDetails
                    = CONCAT(
                                --'{',
								@timecardDetails, ',"isReworkRequired":0,"batchId":',
                                CONVERT(VARCHAR(20), @P_Batch_Id), ',"projectId":', CONVERT(VARCHAR(20), @Project_Id),
                                ',"clientId":', CONVERT(VARCHAR(20), @Client_Id), IIF(@count>1 and @i!=@count,'},{','')
                            );

                SELECT
                    @timecards
					--IIF(LEN(@timecards) > 1, ',', '')
                    = CONCAT(@timecards, @timecardHeader, ',', REPLACE(@timecardDetails,'{,','{'));
                SET @timecardHeader = N'';
                SET @timecardDetails = N'';
                SET @i = @i + 1;
            END;

        SELECT
            CONCAT(
                      '{"capspayTimecards": [{', @timecards, '}],"capspayTrackingId":',
                      CONVERT(VARCHAR(30), @P_Batch_Id), ',', @fileRefenceIds, '}'
                  );
    END;
GO

