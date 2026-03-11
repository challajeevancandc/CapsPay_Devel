SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[rp_caps_tc_breakdown]
(
    @P_Timecard_Header_Id INT,
    @P_Report_Id TINYINT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;



    DROP TABLE IF EXISTS #tresult;
    CREATE TABLE [#tresult]
    (
        [idtimecard_header] BIGINT,
        [g_date] DATETIME,
        [g_work_zone] VARCHAR(100),
        [occ_desc] VARCHAR(500),
        [g_grid_index] INT,
        [g_gross] DECIMAL(18, 2),
        [col_hdr100] VARCHAR(50),
        [col100_units] DECIMAL(18, 0),
        [col100_gross] DECIMAL(18, 2),
        [col_hdr150] VARCHAR(50),
        [col150_units] DECIMAL(18, 0),
        [col150_gross] DECIMAL(18, 2),
        [col_hdr151] VARCHAR(50),
        [col151_units] DECIMAL(18, 0),
        [col151_gross] DECIMAL(18, 2),
        [col_hdr1] VARCHAR(50),
        [col1_units] DECIMAL(18, 0),
        [col1_gross] DECIMAL(18, 2),
        [col_hdr2] VARCHAR(50),
        [col2_units] DECIMAL(18, 0),
        [col2_gross] DECIMAL(18, 2),
        [col_hdr3] VARCHAR(50),
        [col3_units] DECIMAL(18, 0),
        [col3_gross] DECIMAL(18, 2),
        [col_hdr4] VARCHAR(50),
        [col4_units] DECIMAL(18, 0),
        [col4_gross] DECIMAL(18, 2),
        [g_fixed_hdr] VARCHAR(50),
        [col_hdrMP] VARCHAR(50),
        [colMP_units] VARCHAR(50),
        [colMP_gross] DECIMAL(18, 2),
        [MP1Units] DECIMAL(18, 2),
        [MP2Units] DECIMAL(18, 2),
        [col_hdrRV] VARCHAR(50),
        [colRV_units] DECIMAL(18, 0),
        [colRV_gross] DECIMAL(18, 2),
        [col_hdrSA] VARCHAR(50),
        [col_hdrTR] VARCHAR(50),
        [colTR_units] DECIMAL(18, 0),
        [colTR_unpaid_label] VARCHAR(50),
        [colTR_gross] DECIMAL(18, 2),
        [col_hdrNP] VARCHAR(50),
        [colNP_units] DECIMAL(18, 0),
        [colNP_gross] DECIMAL(18, 2),
        [colSag_stunt_adj] DECIMAL(18, 2),
        [KIT_Code] VARCHAR(20),
        [KIT_Amount] DECIMAL(18, 2),
        [PD_Code] VARCHAR(20),
        [PD_Amount] DECIMAL(18, 2),
        [MIL_Code] VARCHAR(20),
        [MIL_Amount] DECIMAL(18, 2),
        [CAR_Code] VARCHAR(20),
        [CAR_Amount] DECIMAL(18, 2),
		[Other_Code] VARCHAR(20),
        [Other_Amount] DECIMAL(18, 2)
    );
    INSERT INTO #tresult
    (
        idtimecard_header,
        g_date,
        g_work_zone,
        occ_desc,
        g_grid_index,
        g_gross,
        col_hdr100,
        col100_units,
        col100_gross,
        col_hdr150,
        col150_units,
        col150_gross,
        col_hdr151,
        col151_units,
        col151_gross,
        col_hdr1,
        col1_units,
        col1_gross,
        col_hdr2,
        col2_units,
        col2_gross,
        col_hdr3,
        col3_units,
        col3_gross,
        col_hdr4,
        col4_units,
        col4_gross,
        g_fixed_hdr,
        col_hdrMP,
        colMP_units,
        colMP_gross,
        MP1Units,
        MP2Units,
        col_hdrRV,
        colRV_units,
        colRV_gross,
        col_hdrSA,
        col_hdrTR,
        colTR_units,
        colTR_unpaid_label,
        colTR_gross,
        col_hdrNP,
        colNP_units,
        colNP_gross,
        colSag_stunt_adj,
        KIT_Code,
        KIT_Amount,
        PD_Code,
        PD_Amount,
        MIL_Code,
        MIL_Amount,
        CAR_Code,
        CAR_Amount,
		Other_Code,
		Other_Amount
    )
    SELECT idtimecard_header,
           g_date,
           g_work_zone,
           MAX(occ_desc) AS occ_desc,
           g_grid_index,
           SUM(ISNULL(g_gross, 0)) AS g_gross,
           MAX(ISNULL(col100_hdr, 'ST')) AS col_hdr100,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col100_units, 0))) AS col100_units,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col100_gross, 0))) AS col100_gross,
           MAX(ISNULL(col150G_hdr, '1.5G')) AS col_hdr150,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col150_units, 0))) AS col150_units,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col150_gross, 0))) AS col150_gross,
           MAX(ISNULL(col150X_hdr, '1.5X')) AS col_hdr151,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col151_units, 0))) AS col151_units,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col151_gross, 0))) AS col151_gross,
           MAX(col1_hdr) AS col_hdr1,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col1_units, 0))) AS col1_units,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col1_gross, 0))) AS col1_gross,
           MAX(col2_hdr) AS col_hdr2,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col2_units, 0))) AS col2_units,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col2_gross, 0))) AS col2_gross,
           MAX(col3_hdr) AS col_hdr3,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col3_units, 0))) AS col3_units,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col3_gross, 0))) AS col3_gross,
           MAX(col4_hdr) AS col_hdr4,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col4_units, 0))) AS col4_units,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(col4_gross, 0))) AS col4_gross,
           MAX(g_fixed_hdr) AS g_fixed_hdr,
           MAX(ISNULL(colMP_hdr, 'MPs')) AS col_hdrMP,
           MAX(ISNULL(colMP_units, '')) AS colMP_units,
           SUM(IIF(idtimecard_day IS NULL, NULL, ISNULL(colMP_gross, 0.00))) AS colMP_gross,
           CAST(SUM(ISNULL(MP1Units, 0.00)) AS DECIMAL) AS MP1Units,
           CAST(SUM(ISNULL(MP2Units, 0.00)) AS DECIMAL) AS MP2Units,
           MAX(ISNULL(colRV_hdr, 'TURN-AROUND')) AS col_hdrRV,
           SUM(ISNULL(colRV_units, 0)) AS colRV_units,
           SUM(ISNULL(colRV_gross, 0)) AS colRV_gross,
           MAX(ISNULL(colTR_hdr, 'Stunt Adjust.')) AS col_hdrSA,
           MAX(ISNULL(colTR_hdr, 'TRAVEL')) AS col_hdrTR,
           CASE
               WHEN MAX(ISNULL(actual_unpaid_travel_hours, 0)) > 0 THEN
                   MAX(   CASE
                              WHEN ISNULL(actual_unpaid_travel_hours, 0) > 0 THEN
                                  ISNULL(actual_unpaid_travel_hours, 0)
                              ELSE
                                  ISNULL(colTR_units, 0)
                          END
                      )
               ELSE
                   SUM(   CASE
                              WHEN ISNULL(actual_unpaid_travel_hours, 0) > 0 THEN
                                  ISNULL(actual_unpaid_travel_hours, 0)
                              ELSE
                                  ISNULL(colTR_units, 0)
                          END
                      )
           END AS colTR_units,
           MAX(   CASE
                      WHEN ISNULL(actual_unpaid_travel_hours, 0) > 0 THEN
                          'unpaid'
                      ELSE
                          ''
                  END
              ) AS colTR_unpaid_label,
           SUM(ISNULL(colTR_gross, 0)) AS colTR_gross,
           MAX(ISNULL(colNP_hdr, 'OTHER')) AS col_hdrNP,
           SUM(ISNULL(colNP_units, 0)) AS colNP_units,
           SUM(ISNULL(colNP_gross, 0)) AS colNP_gross,
           MAX(ISNULL(sag_stunt_adj, 0)) AS colSag_stunt_adj,
           'KIT' AS KIT_Code,
           CONVERT(DECIMAL(18, 2), 0.00) AS KIT_Amount,
           'PD' AS PD_Code,
           CONVERT(DECIMAL(18, 2), 0.00) AS PD_Amount,
           'MIL' AS MIL_Code,
           CONVERT(DECIMAL(18, 2), 0.00) AS MIL_Amount,
           'CAR' AS CAR_Code,
           CONVERT(DECIMAL(18, 2), 0.00) AS CAR_Amount,
		   'OT' AS Other_Code,
           CONVERT(DECIMAL(18, 2), 0.00) AS Other_Amount
    --INTO #tresult*/
    FROM
    (
        SELECT idtimecard_header,
               idtimecard_day,
               g_date,
               G_Mult,
               g_work_zone,
               occ_desc,
               g_grid_index,
               --  iter,
               g_fixed_hdr,
               MP1Units,
               MP2Units,
               g_mp_units_str,
               CASE
                   WHEN colNumber = 100 THEN
               (g_fixed_hdr)
               END AS col100_hdr,
               CASE
                   WHEN colNumber = 150 THEN
               (g_fixed_hdr)
               END AS col150G_hdr,
               CASE
                   WHEN colNumber = 151 THEN
               (g_fixed_hdr)
               END AS col150X_hdr,
               CASE
                   WHEN colNumber = 1 THEN
               (g_mult_hdr)
               END AS col1_hdr,
               CASE
                   WHEN colNumber = 2 THEN
               (g_mult_hdr)
               END AS col2_hdr,
               CASE
                   WHEN colNumber = 3 THEN
               (g_mult_hdr)
               END AS col3_hdr,
               CASE
                   WHEN colNumber = 4 THEN
               (g_mult_hdr)
               END AS col4_hdr,
               CASE
                   WHEN colNumber = 900 THEN
               (g_fixed_hdr)
               END AS colMP_hdr,
               CASE
                   WHEN colNumber = 901 THEN
               (g_fixed_hdr)
               END AS colRV_hdr,
               CASE
                   WHEN colNumber = 902 THEN
               (g_fixed_hdr)
               END AS colTR_hdr,
               CASE
                   WHEN colNumber = 903 THEN
               (g_fixed_hdr)
               END AS colNP_hdr,
               CASE
                   WHEN colNumber = 100 THEN
               (g_mult_units)
               END AS col100_units,
               CASE
                   WHEN colNumber = 150 THEN
               (g_mult_units)
               END AS col150_units,
               CASE
                   WHEN colNumber = 151 THEN
               (g_mult_units)
               END AS col151_units,
               CASE
                   WHEN colNumber = 1 THEN
               (g_mult_units)
               END AS col1_units,
               CASE
                   WHEN colNumber = 2 THEN
               (g_mult_units)
               END AS col2_units,
               CASE
                   WHEN colNumber = 3 THEN
               (g_mult_units)
               END AS col3_units,
               CASE
                   WHEN colNumber = 4 THEN
               (g_mult_units)
               END AS col4_units,
               CASE
                   WHEN colNumber = 900 THEN
               (g_mp_units_str)
               END AS colMP_units,
               CASE
                   WHEN colNumber = 901 THEN
               (g_mult_units)
               END AS colRV_units,
               CASE
                   WHEN colNumber = 902 THEN
               (g_mult_units)
               END AS colTR_units,
               CASE
                   WHEN colNumber = 903 THEN
               (g_mult_units)
               END AS colNP_units,
               CASE
                   WHEN colNumber = 100 THEN
               (g_gross)
               END AS col100_gross,
               CASE
                   WHEN colNumber = 150 THEN
               (g_gross)
               END AS col150_gross,
               CASE
                   WHEN colNumber = 151 THEN
               (g_gross)
               END AS col151_gross,
               CASE
                   WHEN colNumber = 1 THEN
               (g_gross)
               END AS col1_gross,
               CASE
                   WHEN colNumber = 2 THEN
               (g_gross)
               END AS col2_gross,
               CASE
                   WHEN colNumber = 3 THEN
               (g_gross)
               END AS col3_gross,
               CASE
                   WHEN colNumber = 4 THEN
               (g_gross)
               END AS col4_gross,
               CASE
                   WHEN colNumber = 900 THEN
               (g_gross)
               END AS colMP_gross,
               CASE
                   WHEN colNumber = 901 THEN
               (g_gross)
               END AS colRV_gross,
               CASE
                   WHEN colNumber = 902 THEN
               (g_gross)
               END AS colTR_gross,
               CASE
                   WHEN colNumber = 903 THEN
               (g_gross)
               END AS colNP_gross,
               actual_unpaid_travel_hours,
               sag_stunt_adj,
               g_gross
        FROM
        (
            SELECT tcg.idtimecard_header,
                   idtimecard_day,
                   tcg.g_date,
                   tcg.g_work_zone,
                   tcg.occ_desc,
                   tcg.g_grid_index,
                   tcg.g_fixed_hdr,
                   tcg.G_Mult,
                   CASE
                       WHEN colNumber = 900 THEN
                           CONCAT(CAST(tcg.MP1Units AS CHAR(2)), ' / ', CAST(tcg.MP2Units AS CHAR(2)))
                       ELSE
                           ''
                   END AS g_mp_units_str,
                   tcg.MP1Units,
                   tcg.MP2Units,
                   CASE
                       WHEN colNumber = 900 THEN
                           tcg.MPUnits
                       ELSE
                           tcg.g_hours
                   END AS g_mult_units,
                   tcg.g_gross AS g_gross,
                   tcg.actual_unpaid_travel_hours,
                   tcg.g_mult_hdr,
                   --    tcg.iter,
                   colNumber AS ocol,
                   tcg.sag_stunt_adj,
                   CASE
                       WHEN colNumber > 4
                            AND colNumber < 100 THEN
                           903
                       ELSE
                           colNumber
                   END AS colNumber
            FROM
            (
                SELECT MAX(days.Timecard_Header_Id) AS idtimecard_header,
                       tcg.Timecard_Day_Id AS idtimecard_day,
                       Day_Date AS g_date,
                       CONCAT(G_Work_Zone, IIF(cpl.Zip <> '' AND G_Work_Zone <> '', '-', NULL), cpl.Zip) AS g_work_zone,
                       G_Mult,
                       --     days.iter,
                       MAX(ISNULL(Actual_Unpaid_Travel_Hours, 0)) actual_unpaid_travel_hours,
                       CASE
                           WHEN tcd.Occupation_Id = tch.Occupation_Id THEN
                               ''
                           ELSE
                               ISNULL(sch.Description, '')
                       END AS occ_desc,
                       ISNULL(G_Grid_Index, 0) AS g_grid_index,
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
                           ELSE
                               ''
                       END AS g_fixed_hdr,
                       CAST((CASE
                                 WHEN Pay_Type_Code IN ( 'MP', 'MA', 'MBUY', 'RESTV', 'TRVT', 'NP', 'LD' ) THEN
                                     ''
                                 WHEN (tcg.G_Mult <= 150) THEN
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
                                     CONCAT(RTRIM(CAST(CAST(tcg.G_Mult / 100.0 AS DECIMAL(5, 2)) AS CHAR(6))), 'X')
                             END
                            ) AS CHAR(6)) AS g_mult_hdr,
                       SUM(G_Hours) AS g_hours,
                       SUM(G_Gross) AS g_gross,
                       SUM(ISNULL(G_Mp1units, 0)) AS MP1Units,
                       SUM(ISNULL(G_Mp2units, 0)) AS MP2Units,
                       SUM((ISNULL(G_Mp1units, 0) + ISNULL(G_Mp2units, 0))) AS MPUnits,
                       CASE
                           WHEN Pay_Type_Code IN ( 'MP', 'MA', 'MBUY' ) THEN
                               900
                           WHEN Pay_Type_Code = 'RESTV' THEN
                               901
                           WHEN Pay_Type_Code IN ( 'TRVD', 'TRVT' ) THEN
                               902
                           WHEN Pay_Type_Code IN ( 'LD', 'NP', 'SOH' ) THEN
                               903
                           WHEN
                           (
                               tcg.G_Mult = 100
                               AND Pay_Type_Code = 'OREG'
                               AND cont.Contract_Name IN ( '817 AICP COMMERCIAL', '817 PSA COMMERCIAL TEAMSTERS',
                                                           '817 LOW COMMERCIAL TEAMSTERS'
                                                         )
                           ) THEN
                               903
                           WHEN tcg.G_Mult = 100 THEN
                               100
                           WHEN
                           (
                               tcg.G_Mult = 150
                               AND Pay_Type_Code IN ( 'REG', 'REG+', 'HOL' )
                           ) THEN
                               150
                           WHEN
                           (
                               tcg.G_Mult = 150
                               AND Pay_Type_Code = 'OREG'
                           ) THEN
                               151
                           WHEN tcg.G_Mult > 150 THEN
                           /* 2015-03-24 not sure how to handle this, sending constant of 2*/
                           (
                               SELECT COUNT(DISTINCT tcg2.G_Mult)
                               FROM CapsPay.Tc_Timecard_Gross tcg2
                               WHERE tcg2.Timecard_Header_Id = tch.Timecard_Header_Id
                                     AND tcg2.Is_Deleted = 0
                                     AND tcg2.G_Mult <= tcg.G_Mult
                                     AND tcg2.G_Mult > 150
                           )
                           ELSE
                               903
                       END AS colNumber,
                       MAX(tcd.G_Stunt_Adjustment) AS sag_stunt_adj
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
                        ON sch.Schedule_Occupation_Id = tcd.Schedule_Occupation_Id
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
                GROUP BY tch.Timecard_Header_Id,
                         tcg.Timecard_Day_Id,
                         Day_Date,
                         CONCAT(g_work_zone, IIF(cpl.Zip <> '' AND g_work_zone <> '', '-', NULL), cpl.Zip),
                         ISNULL(g_grid_index, 0),
                         CAST((CASE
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
                                       tcg.G_Mult = 150
                                       AND Pay_Type_Code = 'OREG'
                                   ) THEN
                                       '1.5X'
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
                               END
                              ) AS CHAR(6)),
                         tcd.Occupation_Id,
                         tch.Occupation_Id,
                         sch.Description,
                         Pay_Type_Code,
                         tcg.G_Mult,
                         cont.Contract_Name
            ) tcg
        ) tcgSum
    ) tcgRollup
    GROUP BY idtimecard_header,
             g_date,
             g_work_zone,
             g_grid_index;


    ------------------------------------------------
    -- 2. Expenses (KIT / PER DIEM / MILEAGE)
    ------------------------------------------------
    DROP TABLE IF EXISTS #texpense;
    SELECT tx.Expense_Date AS G_Date,
           tch.Timecard_Header_Id,
           CASE
               WHEN
               (
                   Expense_Code = 'KIT'
                   OR Expense_Code = 'KITN'
               ) THEN
                   SUM(ISNULL(Expense_Amount, 0))
           END AS KIT_Amount,
           CASE
               WHEN
               (
                   Expense_Code = 'PD'
                   OR Expense_Code = 'PDN'
               ) THEN
                   SUM(ISNULL(Expense_Amount, 0))
           END AS PD_Amount,
           CASE
               WHEN
               (
                   Expense_Code = 'MIL'
                   OR Expense_Code = 'MILN'
               ) THEN
                   SUM(ISNULL(Expense_Amount, 0))
           END AS MIL_Amount,
           CASE
               WHEN (Expense_Code = 'CAR') THEN
                   SUM(ISNULL(Expense_Amount, 0))
           END AS CAR_Amount,		  
           CASE
             WHEN NOT (expense_code IN ('CAR', 'KIT', 'KITN', 'PD',
                                        'PDN', 'MIL', 'MILN')) THEN
               SUM(isnull(expense_amount, 0))
           END AS Other_Amount
    INTO #texpense
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Tc_Expense tx
            ON tch.Timecard_Header_Id = tx.Timecard_Header_Id
        JOIN CapsPay.As_Expense_Definition exp_def
            ON tx.Expense_Definition_Id = exp_def.Expense_Definition_Id
               AND exp_def.Is_Deleted = 0
    WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tx.Is_Deleted = 0
          AND tch.Is_Deleted = 0
    GROUP BY tx.Expense_Date,
             tch.Timecard_Header_Id,
             exp_def.Expense_Code;

DROP TABLE IF EXISTS #sumexpense
SELECT G_Date,
       Timecard_Header_Id,
       SUM(KIT_Amount) AS  KIT_Amount,
       sum(PD_Amount) AS PD_Amount,
       sum(MIL_Amount) AS MIL_Amount,
       sum(CAR_Amount) AS CAR_Amount,
       sum(Other_Amount) AS Other_Amount
	   INTO #sumexpense
FROM #texpense
GROUP BY 
G_Date,
Timecard_Header_Id


    UPDATE t
    SET t.KIT_Amount = ex.KIT_Amount,
        t.PD_Amount = ex.PD_Amount,
        t.MIL_Amount = ex.MIL_Amount,
        t.CAR_Amount = ex.CAR_Amount,
		t.Other_Amount=ex.Other_Amount
    FROM #tresult t
        LEFT JOIN #sumexpense ex
            ON ex.G_Date = t.g_date
               AND ex.Timecard_Header_Id = t.idtimecard_header;



    SELECT idtimecard_header,
           g_date,
           g_work_zone,
           occ_desc,
           g_grid_index,
           g_gross,
           col_hdr100,
           col100_units,
           col100_gross,
           col_hdr150,
           col150_units,
           col150_gross,
           col_hdr151,
           col151_units,
           col151_gross,
           col_hdr1,
           col1_units,
           col1_gross,
           col_hdr2,
           col2_units,
           col2_gross,
           col_hdr3,
           col3_units,
           col3_gross,
           col_hdr4,
           col4_units,
           col4_gross,
           g_fixed_hdr,
           col_hdrMP,
           colMP_units,
           colMP_gross,
           MP1Units,
           MP2Units,
           col_hdrRV,
           colRV_units,
           colRV_gross,
           col_hdrSA,
           col_hdrTR,
           colTR_units,
           colTR_unpaid_label,
           colTR_gross,
           col_hdrNP,
           colNP_units,
           colNP_gross,
           colSag_stunt_adj,
           KIT_Code,
           KIT_Amount,
           PD_Code,
           PD_Amount,
           MIL_Code,
           MIL_Amount,
           CAR_Code,
           CAR_Amount,
		   Other_Code,
		   Other_Amount
    FROM #tresult
    WHERE g_gross > 0;


END;

GO