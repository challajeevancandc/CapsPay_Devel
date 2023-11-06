SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[usp_get_crew_timecard_htg_details]
(@P_Timecard_Header_Id BIGINT)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           'ST' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.G_Mult = 100
          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           '1.5G' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.G_Mult = 150
          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND Pay_Type_Code IN ( 'REG', 'REG+', 'HOL' )
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           '1.5G' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.G_Mult = 150
          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND Pay_Type_Code = 'OREG'
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           '2X' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.G_Mult = 200
          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           '2X' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.G_Mult = 200
          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           '2.5X' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.G_Mult = 250
          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           '3X' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.G_Mult = 300
          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           '4X' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.G_Mult = 400
          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           '5X' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.G_Mult = 500
          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           '6X' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.G_Mult = 600
          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           'TURN-AROUND' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND Pay_Type_Code = 'RESTV'
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           'TURN-AROUND' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND Pay_Type_Code = 'RESTV'
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           'TRAVEL' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND Pay_Type_Code IN ( 'TRVD', 'TRVT' )
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           'OTHER' AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Contract cont
            ON cont.Contract_Id = ISNULL(tcg.Contract_Id, tch.Contract_Id)
               AND cont.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.G_Mult = 100
          AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) != 0
          AND Pay_Type_Code IN ( 'LD', 'NP', 'SOH', 'OREG' )
          AND cont.Contract_Name IN ( '817 AICP COMMERCIAL', '817 PSA COMMERCIAL TEAMSTERS',
                                      '817 LOW COMMERCIAL TEAMSTERS'
                                    )
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date
    UNION ALL
    SELECT tcg.Timecard_Header_Id AS timecardHeaderID,
           tcg.Work_Start_Date AS workStartDate,
           CASE
               WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                   ''
               ELSE
                   ISNULL(sch.Description, '')
           END AS occCode,
           CONCAT(RTRIM(CAST(CAST(tcg.G_Mult / 100.0 AS DECIMAL(5, 2)) AS CHAR(6))), 'X') AS htgPayCode,
           SUM(ISNULL(tcg.G_Hours, 0)) AS hours,
           SUM(ISNULL(tcg.G_Gross, 0)) AS gross
    FROM CapsPay.vw_Tc_Timecard_Gross tcg
        INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        INNER JOIN CapsPay.Tc_Timecard_Day tcd
            ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
            ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
               AND sch.Is_Deleted = 0
    WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tcg.Is_Deleted = 0
          AND ISNULL(tcg.G_Mult, 0) NOT IN ( 0, 200, 250, 300, 400, 500, 600 )
          AND Pay_Type_Code NOT IN ( 'MP', 'MA', 'MBUY', 'RESTV', 'TRVT', 'NP', 'LD' )
          AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
          AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
          AND ISNULL(tch.Timecard_Type_Id, '') <> 5
    GROUP BY CASE
                 WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                     ''
                 ELSE
                     ISNULL(sch.Description, '')
             END,
             CONCAT(RTRIM(CAST(CAST(tcg.G_Mult / 100.0 AS DECIMAL(5, 2)) AS CHAR(6))), 'X'),
             tcg.Timecard_Header_Id,
             tcg.Work_Start_Date;
END;
