SET
QUOTED_IDENTIFIER ON
GO

SET ANSI_NULLS ON
GO

ALTER PROCEDURE Capspay.rp_hotbudget_report
    (
    @P_Batch_Id BIGINT
    ,@P_Invoice_Group_Id BIGINT
    ,@P_Rpt_Fmt VARCHAR (20)
    ,@P_User_Id INT
    ,@P_Eor_Id TINYINT
    )
    AS
BEGIN

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DROP TABLE IF EXISTS #temp_batches;
CREATE TABLE #temp_batches
(
    batch_id BIGINT PRIMARY KEY
);

IF
(@P_Batch_Id IS NULL AND @P_Invoice_Group_Id IS NOT NULL)
BEGIN
INSERT INTO #temp_batches (batch_id)
SELECT DISTINCT pb.Batch_Id
FROM CapsPay.Pa_Batch pb
         INNER JOIN CapsPay.Pr_Invoice inv ON pb.Invoice_Id = inv.Invoice_Id AND inv.Is_Deleted = 0
         INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND ig.Is_Deleted = 0
WHERE pb.Is_Deleted = 0
  AND ig.Invoice_Group_Id = @P_Invoice_Group_Id;

SELECT @P_Eor_Id = eor_id
FROM CapsPay.Pr_Invoice_Group
WHERE Invoice_Group_Id = @P_Invoice_Group_Id
  AND Is_Deleted = 0;
END
ELSE
BEGIN
INSERT INTO #temp_batches (batch_id)
SELECT @P_Batch_Id;

SELECT @P_Eor_Id = cl.Eor_Id
FROM #temp_batches t
         INNER JOIN CapsPay.Pa_Batch pb ON t.batch_id = pb.batch_id
         INNER JOIN CapsPay.Cl_Project proj ON pb.Project_Id = proj.Project_Id AND proj.Is_Deleted = 0
         INNER JOIN CapsPay.Cl_Client cl ON proj.Client_Id = cl.Client_Id AND cl.Is_Deleted = 0
WHERE pb.Is_Deleted = 0;
END;

    IF
NOT EXISTS (SELECT 1 FROM #temp_batches)
        RETURN;

    DECLARE
@ot150_lo DECIMAL(10,4) = 150,  @ot150_hi DECIMAL(10,4) = 200;
    DECLARE
@ot200_lo DECIMAL(10,4) = 200,  @ot200_hi DECIMAL(10,4) = 250;
    DECLARE
@ot250_lo DECIMAL(10,4) = 250,  @ot250_hi DECIMAL(10,4) = 300;
    DECLARE
@ot300_lo DECIMAL(10,4) = 300,  @ot300_hi DECIMAL(10,4) = 400;

    DECLARE
@mult_tolerance DECIMAL(10,4) = 0.01;

DROP TABLE IF EXISTS #premium_ot_map;
CREATE TABLE #premium_ot_map
(
    guarantee_hours DECIMAL(10, 2),
    ot_tier         VARCHAR(10),
    multiplier      DECIMAL(10, 4)
);

INSERT INTO #premium_ot_map
VALUES (10, 'ot150', 165),
       (10, 'ot200', 220),
       (10, 'ot250', 275),
       (10, 'ot300', 330),
       (12, 'ot150', 175),
       (12, 'ot200', 233.3333),
       (12, 'ot250', 291.6667),
       (12, 'ot300', 350);

DROP TABLE IF EXISTS #premium_ot_pivot;
SELECT guarantee_hours,
       MAX(CASE WHEN ot_tier = 'ot150' THEN multiplier END) AS mult_150,
       MAX(CASE WHEN ot_tier = 'ot200' THEN multiplier END) AS mult_200,
       MAX(CASE WHEN ot_tier = 'ot250' THEN multiplier END) AS mult_250,
       MAX(CASE WHEN ot_tier = 'ot300' THEN multiplier END) AS mult_300
INTO #premium_ot_pivot
FROM #premium_ot_map
GROUP BY guarantee_hours;

CREATE
UNIQUE
NONCLUSTERED INDEX ix_prem_pivot
        ON #premium_ot_pivot (guarantee_hours)
        INCLUDE (mult_150, mult_200, mult_250, mult_300);

DROP TABLE IF EXISTS #tmp_gross_lines;

SELECT *
INTO #tmp_gross_lines
FROM (SELECT tch.Timecard_Header_Id,
             tcg.Work_Start_Date,
             tcg.Work_End_Date,
             tcg.Location_Id,
             tcg.Geocode,
             tcg.Actual_Work_Hours,
             tcg.G_Hours         AS pay_units,
             tcg.G_Gross         AS pay_amount,
             tcg.Is_Taxable,
             tcg.is_pensionable  AS is_fringeable,
             tcg.hourly_scale_rate,
             tcg.benefit_hourly_scale_rate,
             tcg.scale,
             tcg.is_vacationable AS is_vacation,
             tcg.is_holidayable  AS is_holiday,
             tcg.Is_Feesable     AS is_feesable,
             tcg.Is_Expense      AS is_expense,
             tcg.Schedule_Occupation_Id,
             tcg.Project_Location_Id,
             tcg.Project_Employee_Id,
             tcg.is_supplemental_pay,
             tcg.Contract_Id,
             tcg.Union_Local_Id,
             tcg.tk1_val         AS tk1_val,
             tcg.G_Mult          AS multiplier,
             tcg.pay_type_code   AS Pay_Type_Code,
             tcg.Timecard_Day_Id,
             tcg.Occupation_Id
      FROM Capspay.Tc_Timecard_Header tch
               INNER JOIN #temp_batches tb ON tb.batch_id = tch.batch_id
               INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
          AND tcg.is_deleted = 0
               INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
          AND pb.is_deleted = 0
      WHERE tch.is_deleted = 0
        AND tcg.pay_type_code NOT LIKE 'FR%'

      UNION ALL

      SELECT tch.Timecard_Header_Id,
             tce.expense_date     AS Work_Start_Date,
             tce.expense_date     AS Work_End_Date,
             tce.Location_Id,
             cpl.Geocode,
             0                    AS Actual_Work_Hours,
             tce.Expense_Quantity AS pay_units,
             tce.Expense_Amount   AS pay_amount,
             tce.Is_Taxable,
             tce.Is_Fringeable    AS is_fringeable,
             0                    AS hourly_scale_rate,
             0                    AS benefit_hourly_scale_rate,
             tce.scale,
             tce.is_vacation      AS is_vacation,
             tce.Is_Holiday       AS is_holiday,
             tce.Is_Feesable      AS is_feesable,
             tce.Is_Expense       AS is_expense,
             tce.Schedule_Occupation_Id,
             tce.Project_Location_Id,
             tch.Project_Employee_Id,
             tce.is_supplemental_pay,
             tch.Contract_Id,
             tch.Union_Local_Id,
             tce.tk1_val          AS tk1_val,
             100                  AS multiplier,
             exp_def.expense_code AS Pay_Type_Code,
             NULL                 AS Timecard_Day_Id,
             tch.Occupation_Id
      FROM Capspay.Tc_Timecard_Header tch
               INNER JOIN #temp_batches tb ON tb.batch_id = tch.batch_id
               INNER JOIN CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
          AND tce.is_deleted = 0
               INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
          AND pb.is_deleted = 0
               INNER JOIN CapsPay.Cl_Project_Location cpl
                          ON cpl.Project_Location_Id = ISNULL(tce.Project_Location_Id, tch.project_location_id)
                              AND cpl.Is_Deleted = 0
               INNER JOIN CapsPay.As_Expense_Definition exp_def (NOLOCK)
                          ON exp_def.expense_definition_id = tce.expense_definition_id
                              AND exp_def.is_deleted = 0
      WHERE tch.is_deleted = 0
        AND tch.timecard_type_id != 5
          AND exp_def.expense_code NOT LIKE 'FR%'

      UNION ALL

      SELECT tch.Timecard_Header_Id, tco.Other_Pay_Date AS Work_Start_Date, tco.Other_Pay_Date AS Work_End_Date, tch.Location_Id, cpl.Geocode, 0 AS Actual_Work_Hours, tco.other_pay_quantity AS pay_units, tco.other_pay_total_gross AS pay_amount, tco.Is_Taxable, tco.Is_Fringeable AS is_fringeable, tco.Is_Feesable AS is_feesable, tco.Is_Expense AS is_expense, 0 AS hourly_scale_rate, 0 AS benefit_hourly_scale_rate, tco.scale, tco.Is_Vacation AS is_vacation, tco.Is_Holiday AS is_holiday, tco.Schedule_Occupation_Id, tch.Project_Location_Id, tch.Project_Employee_Id, tco.is_supplemental_pay, tch.Contract_Id, tch.Union_Local_Id, tco.tk1_val, 100 AS multiplier, other_pay_def.other_pay_code AS Pay_Type_Code, NULL AS Timecard_Day_Id, tch.Occupation_Id
      FROM Capspay.Tc_Timecard_Header tch
          INNER JOIN #temp_batches tb
      ON tb.batch_id = tch.batch_id
          INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
          AND tco.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
          AND pb.is_deleted = 0
          INNER JOIN CapsPay.Cl_Project_Location cpl ON cpl.Project_Location_Id = tch.Project_Location_Id
          AND cpl.Is_Deleted = 0
          INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def (NOLOCK) ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
          AND other_pay_def.is_deleted = 0
      WHERE tch.is_deleted = 0
        AND tch.timecard_type_id != 5
        AND other_pay_def.other_pay_code NOT LIKE 'FR%') a;

CREATE
NONCLUSTERED INDEX ix_gross_header
        ON #tmp_gross_lines (Timecard_Header_Id)
        INCLUDE (work_start_date, is_expense, pay_type_code, multiplier, Timecard_Day_Id);

DROP TABLE IF EXISTS #min_mult_day;

SELECT tch1.timecard_header_id,
       Max(tcg1.work_start_date) AS work_start_date,
       Min(tcg1.multiplier)      AS min_mult_on_day,
       tcg1.is_expense
INTO #min_mult_day
FROM Capspay.Tc_Timecard_Header tch1
         INNER JOIN #temp_batches tb1 ON tb1.batch_id = tch1.batch_id
         INNER JOIN Capspay.Tc_Timecard_Day td1
                    ON tch1.timecard_header_id = td1.timecard_header_id
                        AND td1.is_deleted = 0
         INNER JOIN #tmp_gross_lines tcg1
                    ON tch1.timecard_header_id = tcg1.timecard_header_id
                        AND td1.timecard_day_id = tcg1.timecard_day_id
                        AND tcg1.pay_type_code IN ('REG', 'OREG')
WHERE tch1.is_deleted = 0
GROUP BY tch1.timecard_header_id,
         td1.timecard_day_id,
         tcg1.is_expense;

CREATE
NONCLUSTERED INDEX ix_minmult
        ON #min_mult_day (timecard_header_id, work_start_date, is_expense)
        INCLUDE (min_mult_on_day);

SELECT aicpCode,
       employeeName,
       ''                                                    AS po,
       ''                                                    AS pAndW,
       CASE
           WHEN union_id = 'DGA'
               AND daily_rate > 0
               AND tch_daily_rate > 0 THEN Round(ot_based_on_hrs * daily_rate / tch_daily_rate, 0)
           ELSE Round(ot_based_on_hrs, 2)
           END                                               AS otBasedOnHrs,
       Sum(CASE
               WHEN union_id = 'DGA'
                   AND daily_rate > 0
                   AND tch_daily_rate > 0
                   AND Round(ot_based_on_hrs * daily_rate / tch_daily_rate, 0) > 12 THEN 0
               ELSE num_days
           END)                                              AS numDays,
       CONVERT(DECIMAL (20, 2), Round(daily_rate, 2))        AS dailyRate,
       CONVERT(DECIMAL (20, 4), Round(Sum(ot150_hrs), 4))    AS ot150Hrs,
       CONVERT(DECIMAL (20, 4), Round(Sum(ot200_hrs), 4))    AS ot200Hrs,
       CONVERT(DECIMAL (20, 4), Round(Sum(ot250_hrs), 4))    AS ot250Hrs,
       CONVERT(DECIMAL (20, 4), Round(Sum(ot300_hrs), 4))    AS ot300Hrs,
       CONVERT(DECIMAL (20, 2), Round(Sum(misc_tax), 2))     AS miscTax,
       CONVERT(DECIMAL (20, 2), Round(Sum(misc_non_tax), 2)) AS miscNonTax
FROM (SELECT tch.timecard_header_id,
             tch.start_of_week,
             tcg.tk1_val                                                               AS aicpCode,
             Concat(ISNULL(Concat(ee.last_name, ', '), ''), ISNULL(ee.first_name, '')) AS employeeName,

             CASE
                 WHEN unionLocal.union_id = 'DGA' THEN 12
                 WHEN cl.ignore_premium_ot = 2
                     AND tch.is_pay_premium_ot = 1 THEN
                     Sum(CASE
                             WHEN (ISNULL(tch.guarantee_hours, 0) > 0)
                                 AND (tcg.pay_type_code = 'REG')
                                 THEN tcg.pay_units
                             WHEN (tcg.multiplier = ISNULL(md.min_mult_on_day, -1))
                                 AND (tcg.pay_type_code IN ('REG', 'OREG'))
                                 THEN tcg.pay_units
                             ELSE 0.00
                         END)
                         * CASE
                               WHEN ISNULL(md.min_mult_on_day, 100) < @ot150_lo THEN 100
                               WHEN md.min_mult_on_day >= @ot150_lo AND md.min_mult_on_day < @ot200_lo THEN 150
                               WHEN md.min_mult_on_day >= @ot200_lo AND md.min_mult_on_day < @ot250_lo THEN 200
                               WHEN md.min_mult_on_day >= @ot250_lo AND md.min_mult_on_day < @ot300_lo THEN 250
                               ELSE 300
                         END / 100.0
                 WHEN tch.is_pay_premium_ot = 1 THEN
                     COALESCE(Max(td.ot_premium_based_on), tch.ot_premium_based_on)
                         * ISNULL(md.min_mult_on_day, 100) / 100
                 ELSE
                     Sum(CASE
                             WHEN (ISNULL(tch.guarantee_hours, 0) > 0)
                                 AND (tcg.pay_type_code = 'REG')
                                 THEN tcg.pay_units * tcg.multiplier / 100
                             WHEN (tcg.multiplier = ISNULL(md.min_mult_on_day, -1))
                                 AND (tcg.pay_type_code IN ('REG', 'OREG'))
                                 THEN tcg.pay_units * tcg.multiplier / 100
                             ELSE 0.00
                         END)
                 END                                                                   AS ot_based_on_hrs,

             CASE
                 WHEN tcg.is_taxable = 1 THEN Count(DISTINCT tcg.work_start_date)
                 ELSE 0
                 END                                                                   AS num_days,

             CASE
                 WHEN tch.rate_units = 'D' THEN tch.pay_rate
                 ELSE 0
                 END                                                                   AS tch_daily_rate,

             Sum(CASE
                     WHEN (ISNULL(tch.guarantee_hours, 0) > 0)
                         AND (tcg.pay_type_code = 'REG')
                         THEN tcg.pay_amount
                     WHEN (tcg.multiplier = ISNULL(md.min_mult_on_day, -1))
                         AND (tcg.pay_type_code IN ('REG', 'OREG'))
                         THEN tcg.pay_amount
                     ELSE 0.00
                 END)                                                                  AS daily_rate,

          /*
          =================================================================
          OT BUCKETS — Uniform 3-branch pattern per bucket
          =================================================================
          Business Rules:
            Non-Premium:  1.5X→ot150, 2X→ot200, 2.5X→ot250, 3X→ot300
            10hr Premium: 1.65X→ot150, 2.2X→ot200, 2.75X→ot250, 3.3X→ot300
            12hr Premium: 1.75X→ot150, 2.3333X→ot200, 2.91667X→ot250, 3.5X→ot300
            DGA:          1.75X→ot150, 2.3333X→ot200, NO 2.5X, 3.5X→ot300

          Branch 1 (DGA):
            Exclusive range (lo, hi). Tier boundaries (150, 200, 300)
            are NOT captured — they go to Misc Tax per DGA rules.

          Branch 2 (Non-DGA, non-premium):
            Exact match = lo. Clean integer multipliers only.

          Branch 3 (Non-DGA, premium):
            Guarantee-aware exact match via #premium_ot_pivot with
            ABS tolerance for decimal precision.
            NULL pm (unmapped guarantee) → 0 → falls to Misc Tax.

          Guard (Branches 2 & 3):
            != min_mult AND (OREG OR (guarantee=0 AND REG))
            Prevents double-counting with daily_rate.
          =================================================================
          */

             -- ot150: DGA 175 | Non-prem 150 | 10hr 165 | 12hr 175
             Sum(CASE
                     WHEN unionLocal.union_id = 'DGA'
                         AND tcg.multiplier > @ot150_lo
                         AND tcg.multiplier < @ot150_hi
                         THEN tcg.pay_units
                     WHEN unionLocal.union_id != 'DGA'
                 AND cl.ignore_premium_ot != 2
                        AND tcg.multiplier = @ot150_lo
                        AND tcg.multiplier != ISNULL(md.min_mult_on_day, -1)
                        AND (tcg.pay_type_code = 'OREG'
                             OR (ISNULL(tch.guarantee_hours, 0) = 0 AND tcg.pay_type_code = 'REG'))
                        THEN tcg.pay_units
                   WHEN unionLocal.union_id != 'DGA'
                        AND cl.ignore_premium_ot = 2
                        AND pm.mult_150 IS NOT NULL
                        AND ABS(tcg.multiplier - pm.mult_150) < @mult_tolerance
                        AND tcg.multiplier != ISNULL(md.min_mult_on_day, -1)
                        AND (tcg.pay_type_code = 'OREG'
                             OR (ISNULL(tch.guarantee_hours, 0) = 0 AND tcg.pay_type_code = 'REG'))
                        THEN tcg.pay_units
                   ELSE 0.00
               END)                          AS ot150_hrs,

             -- ot200: DGA 233.33 | Non-prem 200 | 10hr 220 | 12hr 233.33
             Sum(CASE
                     WHEN unionLocal.union_id = 'DGA'
                         AND tcg.multiplier > @ot200_lo
                         AND tcg.multiplier < @ot200_hi
                         THEN tcg.pay_units
                     WHEN unionLocal.union_id != 'DGA'
                 AND cl.ignore_premium_ot != 2
                        AND tcg.multiplier = @ot200_lo
                        AND tcg.multiplier != ISNULL(md.min_mult_on_day, -1)
                        AND (tcg.pay_type_code = 'OREG'
                             OR (ISNULL(tch.guarantee_hours, 0) = 0 AND tcg.pay_type_code = 'REG'))
                        THEN tcg.pay_units
                   WHEN unionLocal.union_id != 'DGA'
                        AND cl.ignore_premium_ot = 2
                        AND pm.mult_200 IS NOT NULL
                        AND ABS(tcg.multiplier - pm.mult_200) < @mult_tolerance
                        AND tcg.multiplier != ISNULL(md.min_mult_on_day, -1)
                        AND (tcg.pay_type_code = 'OREG'
                             OR (ISNULL(tch.guarantee_hours, 0) = 0 AND tcg.pay_type_code = 'REG'))
                        THEN tcg.pay_units
                   ELSE 0.00
               END)                          AS ot200_hrs,

             -- ot250: DGA=none | Non-prem 250 | 10hr 275 | 12hr 291.667
             Sum(CASE
                     -- DGA has no 2.5X tier; mults like 262 go to Misc Tax
                     WHEN unionLocal.union_id = 'DGA'
                         THEN 0.00
                     WHEN unionLocal.union_id != 'DGA'
                 AND cl.ignore_premium_ot != 2
                        AND tcg.multiplier = @ot250_lo
                        AND tcg.multiplier != ISNULL(md.min_mult_on_day, -1)
                        AND (tcg.pay_type_code = 'OREG'
                             OR (ISNULL(tch.guarantee_hours, 0) = 0 AND tcg.pay_type_code = 'REG'))
                        THEN tcg.pay_units
                   WHEN unionLocal.union_id != 'DGA'
                        AND cl.ignore_premium_ot = 2
                        AND pm.mult_250 IS NOT NULL
                        AND ABS(tcg.multiplier - pm.mult_250) < @mult_tolerance
                        AND tcg.multiplier != ISNULL(md.min_mult_on_day, -1)
                        AND (tcg.pay_type_code = 'OREG'
                             OR (ISNULL(tch.guarantee_hours, 0) = 0 AND tcg.pay_type_code = 'REG'))
                        THEN tcg.pay_units
                   ELSE 0.00
               END)                          AS ot250_hrs,

             -- ot300: DGA 350 | Non-prem 300 | 10hr 330 | 12hr 350
             Sum(CASE
                     WHEN unionLocal.union_id = 'DGA'
                         AND tcg.multiplier > @ot300_lo
                         AND tcg.multiplier < @ot300_hi
                         THEN tcg.pay_units
                     WHEN unionLocal.union_id != 'DGA'
                 AND cl.ignore_premium_ot != 2
                        AND tcg.multiplier = @ot300_lo
                        AND tcg.multiplier != ISNULL(md.min_mult_on_day, -1)
                        AND (tcg.pay_type_code = 'OREG'
                             OR (ISNULL(tch.guarantee_hours, 0) = 0 AND tcg.pay_type_code = 'REG'))
                        THEN tcg.pay_units
                   WHEN unionLocal.union_id != 'DGA'
                        AND cl.ignore_premium_ot = 2
                        AND pm.mult_300 IS NOT NULL
                        AND ABS(tcg.multiplier - pm.mult_300) < @mult_tolerance
                        AND tcg.multiplier != ISNULL(md.min_mult_on_day, -1)
                        AND (tcg.pay_type_code = 'OREG'
                             OR (ISNULL(tch.guarantee_hours, 0) = 0 AND tcg.pay_type_code = 'REG'))
                        THEN tcg.pay_units
                   ELSE 0.00
               END)                          AS ot300_hrs,

          /*
          =================================================================
          MISC TAX — Inverse approach: "everything else"
          =================================================================
          Business Rules (all scenarios):
            "All other OT multipliers go into Misc Taxable.
             Do not include day rate minimum (already being paid)."

          Gate 1: non-taxable → 0 (goes to misc_non_tax)
          Gate 2: non-REG/OREG → always Misc Tax

          Branch 3 (DGA):
            NOT in (150,200), (200,250), (300,400) AND != min_mult.
            Note: (250,300) NOT excluded — DGA has no 2.5X tier,
            so mults like 262 must flow here.

          Branch 4 (Non-DGA, premium):
            ABS >= tolerance for ALL pm values (inverse of OT match).
            NULL pm (unmapped guarantee) → IS NULL passes → Misc Tax.

          Branch 5 (Non-DGA, non-premium):
            != all tier boundaries (150, 200, 250, 300).

          Guard (all branches):
            != min_mult AND (OREG OR (guarantee=0 AND REG))
            Prevents double-counting with daily_rate.
          =================================================================
          */

             Sum(CASE
                     WHEN tcg.is_taxable = 0 THEN 0.00

                     WHEN tcg.pay_type_code NOT IN ('REG', 'OREG')
                         THEN tcg.pay_amount

                     WHEN unionLocal.union_id = 'DGA'
                         AND tcg.multiplier != ISNULL(md.min_mult_on_day, -1)
                     AND NOT (tcg.multiplier > @ot150_lo AND tcg.multiplier < @ot150_hi)
                     AND NOT (tcg.multiplier > @ot200_lo AND tcg.multiplier < @ot200_hi)
                     AND NOT (tcg.multiplier > @ot300_lo AND tcg.multiplier < @ot300_hi)
                     AND (tcg.pay_type_code = 'OREG'
                     OR (ISNULL(tch.guarantee_hours, 0) = 0 AND tcg.pay_type_code = 'REG'))
                 THEN tcg.pay_amount
                 WHEN unionLocal.union_id != 'DGA'
                        AND cl.ignore_premium_ot = 2
                        AND tcg.multiplier != ISNULL(md.min_mult_on_day, -1)
                        AND (pm.mult_150 IS NULL OR ABS(tcg.multiplier - pm.mult_150) >= @mult_tolerance)
                        AND (pm.mult_200 IS NULL OR ABS(tcg.multiplier - pm.mult_200) >= @mult_tolerance)
                        AND (pm.mult_250 IS NULL OR ABS(tcg.multiplier - pm.mult_250) >= @mult_tolerance)
                        AND (pm.mult_300 IS NULL OR ABS(tcg.multiplier - pm.mult_300) >= @mult_tolerance)
                        AND (tcg.pay_type_code = 'OREG'
                             OR (ISNULL(tch.guarantee_hours, 0) = 0 AND tcg.pay_type_code = 'REG'))
                        THEN tcg.pay_amount

                   WHEN unionLocal.union_id != 'DGA'
                        AND cl.ignore_premium_ot != 2
                        AND tcg.multiplier != ISNULL(md.min_mult_on_day, -1)
                        AND tcg.multiplier != @ot150_lo
                        AND tcg.multiplier != @ot200_lo
                        AND tcg.multiplier != @ot250_lo
                        AND tcg.multiplier != @ot300_lo
                        AND (tcg.pay_type_code = 'OREG'
                             OR (ISNULL(tch.guarantee_hours, 0) = 0 AND tcg.pay_type_code = 'REG'))
                        THEN tcg.pay_amount

                   ELSE 0.00
               END)                          AS misc_tax,

             Sum(CASE
                     WHEN tcg.is_taxable = 0 THEN tcg.pay_amount
                     ELSE 0.00
                 END)                                                                  AS misc_non_tax,

             unionLocal.union_id                                                       AS union_id

      FROM Capspay.Tc_Timecard_Header tch
               INNER JOIN #temp_batches tb
                          ON tb.batch_id = tch.batch_id
               INNER JOIN Capspay.Ax_Union_Local unionLocal
                          ON unionLocal.union_local_id = tch.union_local_id
                              AND unionLocal.is_deleted = 0
               INNER JOIN #tmp_gross_lines tcg
                          ON tch.timecard_header_id = tcg.timecard_header_id
               LEFT OUTER JOIN Capspay.Tc_Timecard_Day td
                               ON tch.timecard_header_id = td.timecard_header_id
                                   AND td.timecard_day_id = tcg.timecard_day_id
                                   AND td.is_deleted = 0
               INNER JOIN Capspay.Em_Project_Employee pe
                          ON tch.project_employee_id = pe.project_employee_id
                              AND pe.is_deleted = 0
               INNER JOIN Capspay.Cl_Project pr
                          ON pe.project_id = pr.project_id
                              AND pr.is_deleted = 0
               INNER JOIN Capspay.Cl_Client cl
                          ON cl.client_id = pr.client_id
                              AND cl.is_deleted = 0
               INNER JOIN Capspay.Em_Employee ee
                          ON pe.employee_id = ee.employee_id
                              AND ee.is_deleted = 0
               INNER JOIN Capspay.Em_Occupation eo
                          ON tcg.occupation_id = eo.occupation_id
                              AND eo.is_deleted = 0
               LEFT OUTER JOIN #min_mult_day md
                               ON md.timecard_header_id = tch.timecard_header_id
                                   AND md.work_start_date = tcg.work_start_date
                                   AND md.is_expense = tcg.is_expense
               LEFT OUTER JOIN #premium_ot_pivot pm
                               ON pm.guarantee_hours = tch.guarantee_hours
      WHERE tch.is_deleted = 0
      GROUP BY Concat(ISNULL(Concat(ee.last_name, ', '), ''), ISNULL(ee.first_name, '')),
               cl.ignore_premium_ot,
               tch.start_of_week,
               tch.timecard_header_id,
               tch.is_pay_premium_ot,
               tch.guarantee_hours,
               tch.ot_premium_based_on,
               tch.rate_units,
               tch.pay_rate,
               unionLocal.union_id,
               tcg.tk1_val,
               md.min_mult_on_day,
               tcg.work_start_date,
               tcg.is_taxable,
               pm.mult_150,
               pm.mult_200,
               pm.mult_250,
               pm.mult_300) pz
GROUP BY employeeName,
         start_of_week,
         timecard_header_id,
         aicpCode,
         CASE
             WHEN union_id = 'DGA'
                 AND daily_rate > 0
                 AND tch_daily_rate > 0 THEN Round(ot_based_on_hrs * daily_rate / tch_daily_rate, 0)
             ELSE Round(ot_based_on_hrs, 2)
             END,
         daily_rate
HAVING Sum(num_days) + daily_rate
           + Round(Sum(ot150_hrs), 4)
           + Round(Sum(ot200_hrs), 4)
           + Round(Sum(ot250_hrs), 4)
           + Round(Sum(ot300_hrs), 4)
           + Round(Sum(misc_tax), 2)
           + Round(Sum(misc_non_tax), 2) > 0
ORDER BY employeeName,
         timecard_header_id,
         start_of_week,
         aicpCode,
         Sum(num_days) DESC;

END
GO