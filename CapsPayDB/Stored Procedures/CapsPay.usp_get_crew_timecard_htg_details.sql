SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[usp_get_crew_timecard_htg_details]
    @P_Batch_Id BIGINT,
    @P_Timecard_Header_Id BIGINT,
    @P_Output TINYINT
AS
BEGIN

    IF NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Tc_Timecard_Header
        WHERE Timecard_Header_Id = @P_Timecard_Header_Id
              AND Batch_Id = @P_Batch_Id
              AND Is_Deleted = 0
    )
        RETURN;

    IF @P_Output = 1
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        SELECT @P_Timecard_Header_Id AS timecardHeaderId,
               Day_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               CASE
                   WHEN Pay_Type_Code IN ( 'MP', 'MA', 'MBUY' ) THEN
                       'MPs'
                   WHEN Pay_Type_Code = 'RESTV' THEN
                       'TURN-AROUND'
                   WHEN Pay_Type_Code IN ( 'TRVD', 'TRVT' ) THEN
                       'TRAVEL'
                   WHEN Pay_Type_Code IN ( 'LD', 'NP', 'SOH' ) THEN
                       'OTHER'
                   WHEN
                   (
                       tcg.G_Mult = 100
                       AND Pay_Type_Code = 'OREG'
                       AND cont.Contract_Name IN ( '817 AICP COMMERCIAL', '817 PSA COMMERCIAL TEAMSTERS',
                                                   '817 LOW COMMERCIAL TEAMSTERS'
                                                 )
                   ) THEN
                       'Other'
                   WHEN tcg.G_Mult = 100
                        AND Pay_Type_Code != 'OREG' THEN
                       'ST'
                   WHEN
                   (
                       tcg.G_Mult = 150
                       AND Pay_Type_Code IN ( 'REG', 'REG+', 'HOL' )
                   ) THEN
                       '1.5G'
                   WHEN
                   (
                       tcg.G_Mult = 150
                       AND Pay_Type_Code = 'OREG'
                   ) THEN
                       '1.5X'
                   WHEN
                   (
                       tcg.G_Mult = 50
                       AND
                       (
                           Pay_Type_Code = 'OREG'
                           OR Pay_Type_Code = 'REG'
                       )
                   ) THEN
                       '0.5X'
                   WHEN
                   (
                       tcg.G_Mult = 65
                       AND
                       (
                           Pay_Type_Code = 'OREG'
                           OR Pay_Type_Code = 'REG'
                       )
                   ) THEN
                       '0.65X'
                   WHEN
                   (
                       tcg.G_Mult = 100
                       AND
                       (
                           Pay_Type_Code = 'OREG'
                           OR Pay_Type_Code = 'REG'
                       )
                   ) THEN
                       '1X'
                   WHEN Pay_Type_Code IN ( 'MP', 'MA', 'MBUY' ) THEN
                       'MPs '
                   WHEN Pay_Type_Code = 'RESTV' THEN
                       'TURN-AROUND '
                   WHEN Pay_Type_Code IN ( 'TRVD', 'TRVT' ) THEN
                       'TRAVEL '
                   WHEN Pay_Type_Code IN ( 'LD', 'NP', 'SOH' ) THEN
                       'OTHER '
                   WHEN
                   (
                       tcg.G_Mult = 100
                       AND Pay_Type_Code != 'OREG'
                       AND Pay_Type_Code IN ( 'REG', 'REG+', 'HOL' )
                   ) THEN
                       'ST'
                   WHEN
                   (
                       tcg.G_Mult = 150
                       AND Pay_Type_Code IN ( 'REG', 'REG+', 'HOL' )
                   ) THEN
                       '1.5G'
                   WHEN
                   (
                       tcg.G_Mult = 50
                       AND
                       (
                           Pay_Type_Code = 'OREG'
                           OR Pay_Type_Code = 'REG'
                       )
                   ) THEN
                       '0.5X'
                   WHEN
                   (
                       tcg.G_Mult = 65
                       AND
                       (
                           Pay_Type_Code = 'OREG'
                           OR Pay_Type_Code = 'REG'
                       )
                   ) THEN
                       '0.65X'
                   WHEN
                   (
                       tcg.G_Mult = 100
                       AND
                       (
                           Pay_Type_Code = 'OREG'
                           OR Pay_Type_Code = 'REG'
                       )
                   ) THEN
                       '1X'
                   WHEN tcg.G_Mult = 200 THEN
                       '2X'
                   WHEN tcg.G_Mult = 250 THEN
                       '2.5X'
                   WHEN tcg.G_Mult = 300 THEN
                       '3X'
                   WHEN tcg.G_Mult = 400 THEN
                       '4X'
                   WHEN tcg.G_Mult = 500 THEN
                       '5X'
                   WHEN tcg.G_Mult = 600 THEN
                       '6X'
                   ELSE
                       CONCAT(RTRIM(CAST(CAST(tcg.G_Mult / 100.0 AS DECIMAL(5, 2)) AS CHAR(6))), 'X')
               END AS htgPayCode,
               SUM(G_Hours) AS [hours],
               SUM(G_Gross) AS gross,
			   ISNULL(tch.Total_Gross,0.00) AS laborTotal,
			   ISNULL(tch.Total_Expenses,0.00) AS nonLaborTotal,
			   ISNULL(tch.Total_Gross, 0.00) + ISNULL(tch.Total_Expenses, 0.00) AS grandTotal
        FROM CapsPay.Tc_Timecard_Header tch
            LEFT JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location cpl
                ON cpl.Project_Location_Id = COALESCE(tcd.Project_Location_Id, tch.Project_Location_Id)
                   AND cpl.Is_Deleted = 0
            LEFT JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                   AND tcg.Is_Deleted = 0
                   AND tcg.G_Mult != 0
            LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
                ON sch.Schedule_Occupation_Id = ISNULL(tcg.Schedule_Occupation_Id, tcd.Schedule_Occupation_Id)
                   AND sch.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Contract cont
                ON cont.Contract_Id = ISNULL(tcg.Contract_Id, tch.Contract_Id)
                   AND cont.Is_Deleted = 0
            RIGHT JOIN
            (
                SELECT tch.Timecard_Header_Id,
                       DATEADD(Dd, (Grid_Row - 1), Start_Of_Week) AS Day_Date
                FROM CapsPay.Tc_Timecard_Header tch,
                     CapsPay.Tc_Timecard_Day_Row grid
                WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
                      AND tch.Is_Deleted = 0
            ) days
                ON days.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND Day_Date = G_Date
        WHERE days.Timecard_Header_Id = @P_Timecard_Header_Id
              AND COALESCE(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
              AND COALESCE(tcg.Pay_Type_Code, '') != 'PF'
              AND ISNULL(tch.Timecard_Type_Id, '') <> 5
              AND tcg.Timecard_Day_Id IS NOT NULL
              AND tch.Is_Deleted = 0
        GROUP BY tch.Timecard_Header_Id,
                 Day_Date,
                 CASE
                     WHEN Pay_Type_Code IN ( 'MP', 'MA', 'MBUY' ) THEN
                         'MPs'
                     WHEN Pay_Type_Code = 'RESTV' THEN
                         'TURN-AROUND'
                     WHEN Pay_Type_Code IN ( 'TRVD', 'TRVT' ) THEN
                         'TRAVEL'
                     WHEN Pay_Type_Code IN ( 'LD', 'NP', 'SOH' ) THEN
                         'OTHER'
                     WHEN
                     (
                         tcg.G_Mult = 100
                         AND Pay_Type_Code = 'OREG'
                         AND cont.Contract_Name IN ( '817 AICP COMMERCIAL', '817 PSA COMMERCIAL TEAMSTERS',
                                                     '817 LOW COMMERCIAL TEAMSTERS'
                                                   )
                     ) THEN
                         'Other'
                     WHEN tcg.G_Mult = 100
                          AND Pay_Type_Code != 'OREG' THEN
                         'ST'
                     WHEN
                     (
                         tcg.G_Mult = 150
                         AND Pay_Type_Code IN ( 'REG', 'REG+', 'HOL' )
                     ) THEN
                         '1.5G'
                     WHEN
                     (
                         tcg.G_Mult = 150
                         AND Pay_Type_Code = 'OREG'
                     ) THEN
                         '1.5X'
                     WHEN
                     (
                         tcg.G_Mult = 50
                         AND
                         (
                             Pay_Type_Code = 'OREG'
                             OR Pay_Type_Code = 'REG'
                         )
                     ) THEN
                         '0.5X'
                     WHEN
                     (
                         tcg.G_Mult = 65
                         AND
                         (
                             Pay_Type_Code = 'OREG'
                             OR Pay_Type_Code = 'REG'
                         )
                     ) THEN
                         '0.65X'
                     WHEN
                     (
                         tcg.G_Mult = 100
                         AND
                         (
                             Pay_Type_Code = 'OREG'
                             OR Pay_Type_Code = 'REG'
                         )
                     ) THEN
                         '1X'
                     WHEN Pay_Type_Code IN ( 'MP', 'MA', 'MBUY' ) THEN
                         'MPs '
                     WHEN Pay_Type_Code = 'RESTV' THEN
                         'TURN-AROUND '
                     WHEN Pay_Type_Code IN ( 'TRVD', 'TRVT' ) THEN
                         'TRAVEL '
                     WHEN Pay_Type_Code IN ( 'LD', 'NP', 'SOH' ) THEN
                         'OTHER '
                     WHEN
                     (
                         tcg.G_Mult = 100
                         AND Pay_Type_Code != 'OREG'
                         AND Pay_Type_Code IN ( 'REG', 'REG+', 'HOL' )
                     ) THEN
                         'ST'
                     WHEN
                     (
                         tcg.G_Mult = 150
                         AND Pay_Type_Code IN ( 'REG', 'REG+', 'HOL' )
                     ) THEN
                         '1.5G'
                     WHEN
                     (
                         tcg.G_Mult = 50
                         AND
                         (
                             Pay_Type_Code = 'OREG'
                             OR Pay_Type_Code = 'REG'
                         )
                     ) THEN
                         '0.5X'
                     WHEN
                     (
                         tcg.G_Mult = 65
                         AND
                         (
                             Pay_Type_Code = 'OREG'
                             OR Pay_Type_Code = 'REG'
                         )
                     ) THEN
                         '0.65X'
                     WHEN
                     (
                         tcg.G_Mult = 100
                         AND
                         (
                             Pay_Type_Code = 'OREG'
                             OR Pay_Type_Code = 'REG'
                         )
                     ) THEN
                         '1X'
                     WHEN tcg.G_Mult = 200 THEN
                         '2X'
                     WHEN tcg.G_Mult = 250 THEN
                         '2.5X'
                     WHEN tcg.G_Mult = 300 THEN
                         '3X'
                     WHEN tcg.G_Mult = 400 THEN
                         '4X'
                     WHEN tcg.G_Mult = 500 THEN
                         '5X'
                     WHEN tcg.G_Mult = 600 THEN
                         '6X'
                     ELSE
                         CONCAT(RTRIM(CAST(CAST(tcg.G_Mult / 100.0 AS DECIMAL(5, 2)) AS CHAR(6))), 'X')
                 END,
                 sch.Occ_Code,
                 ISNULL(tch.Total_Gross,0.00),
				 ISNULL(tch.Total_Expenses,0.00),
			     ISNULL(tch.Total_Gross, 0.00) + ISNULL(tch.Total_Expenses, 0.00)
        ORDER BY timecardHeaderId,
                 workStartDate;

    END;

    IF @P_Output = 2
    BEGIN
        SELECT tce.Expense_Date AS expenseDate,
               exp_def.Expense_Name AS expenseName,
               tce.Expense_Definition_Id AS expenseDefId,
               tce.Expense_Quantity AS expenseQuantity,
               tce.Expense_Rate AS expenseRate,
               tce.Expense_Amount AS total
        FROM CapsPay.Tc_Expense tce
            JOIN CapsPay.As_Expense_Definition exp_def
                ON exp_def.Expense_Definition_Id = tce.Expense_Definition_Id
                   AND exp_def.Is_Deleted = 0
        WHERE tce.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tce.Is_Deleted = 0;
    END;
END;