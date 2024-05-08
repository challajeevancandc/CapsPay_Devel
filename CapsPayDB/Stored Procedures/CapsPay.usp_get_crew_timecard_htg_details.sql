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

        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               'ST' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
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
              AND ISNULL(tcg.Pay_Type_Code, '') != 'OREG'
              AND Pay_Type_Code IN ( 'REG', 'REG+', 'HOL' )
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               '1.5G' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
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
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               '1.5X' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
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
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               '2X' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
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
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               '2.5X' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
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
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               '3X' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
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
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               '4X' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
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
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               '5X' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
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
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               '6X' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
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
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               'TURN-AROUND' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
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
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               'TRAVEL' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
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
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               'OTHER' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Contract cont
                ON cont.Contract_Id = ISNULL(tcg.Contract_Id, tch.Contract_Id)
                   AND cont.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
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
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               'MP1' AS htgPayCode,
               ISNULL(SUM(tcg.G_Mp1units), 0) AS Hours,
               --ISNULL(SUM(tcg.G_Mp2units), 0) AS Hours,
               IIF(ISNULL(SUM(tcg.G_Mp1units), 0) = 0, 0, SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0))) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                   AND tcd.Is_Deleted = 0
            LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
                ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
                   AND sch.Is_Deleted = 0
        WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tcg.Is_Deleted = 0
              AND ISNULL(tcg.G_Mult, 0) != 0
              AND Pay_Type_Code IN ( 'MP', 'MA', 'MBUY' )
              AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
              AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
              AND ISNULL(tch.Timecard_Type_Id, '') <> 5
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               'MP2' AS htgPayCode,
               ISNULL(SUM(tcg.G_Mp2units), 0) AS Hours,
               --ISNULL(SUM(tcg.G_Mp2units), 0) AS Hours,
               IIF(ISNULL(SUM(tcg.G_Mp2units), 0) = 0, 0, SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0))) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                   AND tcd.Is_Deleted = 0
            LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
                ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
                   AND sch.Is_Deleted = 0
        WHERE tcg.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tcg.Is_Deleted = 0
              AND ISNULL(tcg.G_Mult, 0) != 0
              AND Pay_Type_Code IN ( 'MP', 'MA', 'MBUY' )
              AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
              AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
              AND ISNULL(tch.Timecard_Type_Id, '') <> 5
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               '1.65X' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                   AND tcd.Is_Deleted = 0
            LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
                ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
                   AND sch.Is_Deleted = 0
        WHERE tcg.G_Mult >=
        (
            SELECT COUNT(DISTINCT tcg2.G_Mult)
            FROM CapsPay.Tc_Timecard_Gross tcg2
            WHERE tcg2.Timecard_Header_Id = tch.Timecard_Header_Id
                  AND tcg2.Is_Deleted = 0
                  AND tcg2.G_Mult <= tcg.G_Mult
                  AND tcg2.G_Mult > 150
        )
              AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tcg.Is_Deleted = 0
              AND ISNULL(tcg.G_Mult, 0) != 0
              AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
              AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
              AND ISNULL(tch.Timecard_Type_Id, '') <> 5
              AND CONCAT(RTRIM(CAST(CAST(tcg.G_Mult / 100.0 AS DECIMAL(5, 2)) AS CHAR(6))), 'X') = '1.65X'
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date,
                 tcg.G_Mult
        UNION ALL
        SELECT tcg.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               ISNULL(sch.Occ_Code, '') AS occCode,
               '2.20X' AS htgPayCode,
               SUM(ISNULL(CONVERT(DECIMAL(9, 2), tcg.G_Hours), 0)) AS [hours],
               SUM(ISNULL(CONVERT(DECIMAL(20, 2), tcg.G_Gross), 0)) AS gross
        FROM CapsPay.vw_Tc_Timecard_Gross tcg
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                   AND tcd.Is_Deleted = 0
            LEFT JOIN CapsPay.Hg_Schedule_Occupation sch
                ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
                   AND sch.Is_Deleted = 0
        WHERE tcg.G_Mult >=
        (
            SELECT COUNT(DISTINCT tcg2.G_Mult)
            FROM CapsPay.Tc_Timecard_Gross tcg2
            WHERE tcg2.Timecard_Header_Id = tch.Timecard_Header_Id
                  AND tcg2.Is_Deleted = 0
                  AND tcg2.G_Mult <= tcg.G_Mult
                  AND tcg2.G_Mult > 150
        )
              AND tcg.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tcg.Is_Deleted = 0
              AND ISNULL(tcg.G_Mult, 0) != 0
              AND ISNULL(tcg.Pay_Type_Code, '')NOT LIKE 'FR-%'
              AND ISNULL(tcg.Pay_Type_Code, '') != 'PF'
              AND ISNULL(tch.Timecard_Type_Id, '') <> 5
              AND CONCAT(RTRIM(CAST(CAST(tcg.G_Mult / 100.0 AS DECIMAL(5, 2)) AS CHAR(6))), 'X') = '2.20X'
        GROUP BY ISNULL(sch.Occ_Code, ''),
                 tcg.Timecard_Header_Id,
                 tcg.Work_Start_Date,
                 tcg.G_Mult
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
