SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_crew_timecard_htg_details_2]
(@P_Timecard_Header_Id BIGINT)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    SELECT tcg.Timecard_Header_Id AS timecardHheader,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           CASE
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
               WHEN tcg.G_Mult = 100 THEN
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
               WHEN tcg.G_Mult = 200 THEN
                   '2X'
               WHEN Pay_Type_Code IN ( 'MP', 'MA', 'MBUY', 'RESTV', 'TRVT', 'NP', 'LD' ) THEN
                   ''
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
                   ''
           END AS htgPayCode,
           SUM(G_Hours) AS hours,
           SUM(G_Gross) AS gross
    FROM CapsPay.Tc_Timecard_Header tch
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
            ON tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
               AND tcg.Is_Deleted = 0
               AND tcg.G_Mult != 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Contract cont
            ON cont.Contract_Id = ISNULL(tcg.Contract_Id, tch.Contract_Id)
               AND cont.Is_Deleted = 0
    WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
          AND COALESCE(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND COALESCE(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             CASE
                 --WHEN pay_type_code IN('MP', 'MA', 'MBUY') THEN
                 --    'MPs'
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
                 WHEN tcg.G_Mult = 100 THEN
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
                 WHEN tcg.G_Mult = 200 THEN
                     '2X'
                 WHEN Pay_Type_Code IN ( 'MP', 'MA', 'MBUY', 'RESTV', 'TRVT', 'NP', 'LD' ) THEN
                     ''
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
                     ''
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    ORDER BY htgPayCode,
             tcg.Work_Start_Date;
END;
GO
