SET QUOTED_IDENTIFIER ON;
GO

SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_vacation_accrual_calculation
    @P_Invoice_Group_Id BIGINT, 
    @P_Updated_By       INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DROP TABLE IF EXISTS #tmp;
    SELECT  tch.Timecard_Header_Id,
           tcg.Pay_Type,
           IIF(ISNULL(tcg.Exempt_Hours, 0.00) = 0.00, tcg.G_Hours, tcg.Exempt_Hours) AS Units
           ,  COALESCE(
                                    IIF(ISNULL(tch.Pay_Freq, '') = '' OR tch.Pay_Freq = '0.00', NULL, tch.Pay_Freq),
                                    IIF(tch.Timecard_Type_Id = 5, COALESCE(pb.Tax_Frequency, proj.Pay_Frequency, ee.Pay_Frequency), proj.Pay_Frequency),
                                    ee.Pay_Frequency
                                )
                      AS Resolved_Pay_Freq          
           , tch.Pay_Sheet_Id
           , tch.Eor_Employee_Id
    INTO #tmp
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Pa_Batch pb 
        ON tch.Batch_Id=pb.Batch_Id
        AND   pb.Is_Deleted = 0    
        INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Pay_Type pt
            ON pt.Pay_Type_Id = tcg.Pay_Type_Id
               AND pt.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee ee
            ON ee.Eor_Employee_Id = tch.Eor_Employee_Id
               AND ee.Is_Deleted = 0
    WHERE ps.Is_Deleted = 0
          AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND ISNULL(tcg.Is_Expense, 0) = 0
          AND ISNULL(pt.Is_Exclude_From_Vacation_Accruals, 0) = 0;


    DROP TABLE IF EXISTS #workedHours;
    SELECT ps.Eor_Employee_Id,
           ig.Client_Id,
           ps.Pay_Sheet_Id,
           SUM(   CASE
                      WHEN t.Pay_Type = '383' THEN
                          t.Units
                      ELSE
                          0
                  END
              ) AS vacctaken,
           CONVERT(DECIMAL(18, 6), SUM(t.Units)) AS workedHours
           , COALESCE(t.Resolved_Pay_Freq,'') AS Resolved_Pay_Freq
            , CASE
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'W' THEN ps.Pay_Period_W
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'BW' THEN ps.Pay_Period_Bw
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'SM' THEN ps.Pay_Period_Sm
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'M' THEN ps.Pay_Period_M
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'Q' THEN ps.Pay_Period_Q
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'SA' THEN ps.Pay_Period_Sa
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'A' THEN ps.Pay_Year
                 ELSE ps.Pay_Period_W
             END AS Period_Key
    INTO #workedHours
    FROM CapsPay.Pr_Invoice_Group ig
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
               AND ps.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN #tmp t
            ON t.Timecard_Header_Id = tch.Timecard_Header_Id
    WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
    GROUP BY ps.Eor_Employee_Id,
             ps.Pay_Sheet_Id,
             ig.Client_Id,
             COALESCE(t.Resolved_Pay_Freq,''),
              CASE
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'W' THEN ps.Pay_Period_W
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'BW' THEN ps.Pay_Period_Bw
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'SM' THEN ps.Pay_Period_Sm
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'M' THEN ps.Pay_Period_M
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'Q' THEN ps.Pay_Period_Q
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'SA' THEN ps.Pay_Period_Sa
                 WHEN COALESCE(t.Resolved_Pay_Freq,'') = 'A' THEN ps.Pay_Year
                 ELSE ps.Pay_Period_W
             END;

    DROP TABLE IF EXISTS #distinctemployees;

    CREATE TABLE #distinctemployees
    (
        Eor_Employee_Id INT,
        Client_Id INT
    );

    INSERT INTO #distinctemployees
    (
        Eor_Employee_Id,
        Client_Id
    )
    SELECT DISTINCT
           Eor_Employee_Id,
           Client_Id
    FROM #workedHours;

    DROP TABLE IF EXISTS #band;
    SELECT vacacc.Client_Id,
           vacemp.Eor_Employee_Id,
           CASE
               WHEN (
                        vacacc.Band5_Duration = 0
                        OR (vacacc.Band5_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                    )
                    AND vacacc.Band4_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                    AND ISNULL(vacacc.Band5_Accrual_Rate, 0) > 0 THEN
                   5
               WHEN (
                        vacacc.Band4_Duration = 0
                        OR (vacacc.Band4_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                    )
                    AND vacacc.Band3_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                    AND ISNULL(vacacc.Band4_Accrual_Rate, 0) > 0 THEN
                   4
               WHEN (
                        vacacc.Band3_Duration = 0
                        OR (vacacc.Band3_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                    )
                    AND vacacc.Band2_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                    AND ISNULL(vacacc.Band3_Accrual_Rate, 0) > 0 THEN
                   3
               WHEN (
                        vacacc.Band2_Duration = 0
                        OR (vacacc.Band2_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                    )
                    AND vacacc.Band1_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                    AND ISNULL(vacacc.Band2_Accrual_Rate, 0) > 0 THEN
                   2
               WHEN (
                        vacacc.Band1_Duration = 0
                        OR (vacacc.Band1_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                    )
                    AND ISNULL(vacacc.Band1_Accrual_Rate, 0) > 0 THEN
                   1
               ELSE
                   5
           END AS band,
           vacacc.Wait_Period,
           vacemp.Hire_Date,
           vacemp.Worked_Hours,
           vacemp.Vacation_Accrued,
           vacemp.Vacation_Taken
           , vacemp.Is_Per_Pay_Period
           , vacemp.Flat_Units
    INTO #band
    FROM #distinctemployees de
        JOIN CapsPay.Vacation_Accrual_Employee vacemp
            ON vacemp.Eor_Employee_Id = de.Eor_Employee_Id
               AND vacemp.Client_Id = de.Client_Id
        JOIN CapsPay.Vacation_Accrual vacacc
            ON vacacc.Client_Id = vacemp.Client_Id
               AND vacacc.Is_Active = 1
               AND vacacc.Is_Deleted = 0
               AND vacemp.Is_Exclude_From_Calculation = 0;

               DROP TABLE IF EXISTS #tmp_emp_pay_periods;
               CREATE TABLE #tmp_emp_pay_periods
               (Client_Id INT,Eor_Employee_Id INT,Pay_Period INT,Paysheet_Accrued DECIMAL(18,6))


               INSERT INTO #tmp_emp_pay_periods
               (
                   Client_Id,
                   Eor_Employee_Id,
                   Pay_Period,Paysheet_Accrued
               )

               SELECT DISTINCT a.Client_Id,
                               a.Eor_Employee_Id,a.Pay_Period,a.Paysheet_Accrued
               FROM (
               SELECT vacemp.Client_Id,vacemp.Eor_Employee_Id,vacemp.Pay_Period,vacemp.Paysheet_Accrued
               FROM #distinctemployees de
               JOIN CapsPay.Vacation_Accrual_Employee vacemp ON vacemp.Client_Id = de.Client_Id
               AND vacemp.Eor_Employee_Id = de.Eor_Employee_Id
               WHERE vacemp.Is_Deleted=0 AND vacemp.Pay_Period IS NOT NULL
               UNION ALL
               SELECT vacemp.Client_Id,vacemp.Eor_Employee_Id,vacemp.Pay_Period,vacemp.Paysheet_Accrued
               FROM #distinctemployees de
               JOIN hist.Vacation_Accrual_Employee vacemp ON vacemp.Client_Id = de.Client_Id
               AND vacemp.Eor_Employee_Id = de.Eor_Employee_Id
               WHERE vacemp.Is_Deleted=0 AND vacemp.Pay_Period IS NOT NULL) AS a

               DROP TABLE IF EXISTS #tmp_emp_pay_period_amount;
               CREATE TABLE #tmp_emp_pay_period_amount
               (Client_Id INT,Eor_Employee_Id INT,Pay_Period INT)


               INSERT INTO #tmp_emp_pay_period_amount
               (
                   Client_Id,
                   Eor_Employee_Id,
                   Pay_Period
               )
               SELECT Client_Id,
                      Eor_Employee_Id,
                      Pay_Period
               FROM #tmp_emp_pay_periods
               GROUP BY Client_Id,
                      Eor_Employee_Id,
                      Pay_Period,
                      Paysheet_Accrued
                      HAVING SUM(Paysheet_Accrued)>0

    DROP TABLE IF EXISTS #vaccdetails;
    SELECT b.Client_Id,
           b.Eor_Employee_Id,
           b.band,
           CONVERT(DECIMAL(18, 6),
                   ISNULL(   CASE
                                 WHEN b.band = 1
                                      AND vaccacc.Is_Override = 0 THEN
                                     vaccacc.Band1_Accrual_Rate
                                 WHEN b.band = 2
                                      AND vaccacc.Is_Override = 0 THEN
                                     vaccacc.Band2_Accrual_Rate
                                 WHEN b.band = 3
                                      AND vaccacc.Is_Override = 0 THEN
                                     vaccacc.Band3_Accrual_Rate
                                 WHEN b.band = 4
                                      AND vaccacc.Is_Override = 0 THEN
                                     vaccacc.Band4_Accrual_Rate
                                 WHEN b.band = 5
                                      AND vaccacc.Is_Override = 0 THEN
                                     vaccacc.Band5_Accrual_Rate
                                 WHEN b.band = 1
                                      AND vaccacc.Is_Override = 1 THEN
                                     vaccacc.Band1_Override_Accrual_Rate
                                 WHEN b.band = 2
                                      AND vaccacc.Is_Override = 1 THEN
                                     vaccacc.Band2_Override_Accrual_Rate
                                 WHEN b.band = 3
                                      AND vaccacc.Is_Override = 1 THEN
                                     vaccacc.Band3_Override_Accrual_Rate
                                 WHEN b.band = 4
                                      AND vaccacc.Is_Override = 1 THEN
                                     vaccacc.Band4_Override_Accrual_Rate
                                 WHEN b.band = 5
                                      AND vaccacc.Is_Override = 1 THEN
                                     vaccacc.Band5_Override_Accrual_Rate
                             END,
                             0.0
                         )
                  ) AS AccrualRate,
           CONVERT(   DECIMAL(18, 6),
                      CASE
                          WHEN b.band = 1 THEN
                              vaccacc.Band1_Max_Accrual_Hours
                          WHEN b.band = 2 THEN
                              vaccacc.Band2_Max_Accrual_Hours
                          WHEN b.band = 3 THEN
                              vaccacc.Band3_Max_Accrual_Hours
                          WHEN b.band = 4 THEN
                              vaccacc.Band4_Max_Accrual_Hours
                          WHEN b.band = 5 THEN
                              vaccacc.Band5_Max_Accrual_Hours
                      END
                  ) AS MaxAccrualHours,
           vaccacc.Wait_Period,
           b.Hire_Date,
           b.Worked_Hours AS totalWorkedHours,
           b.Vacation_Accrued AS totalVacationAccrued,
           b.Vacation_Taken AS totalVacationTaken
           , b.Is_Per_Pay_Period
           , b.Flat_Units
    INTO #vaccdetails
    FROM #band b
        JOIN CapsPay.Vacation_Accrual vaccacc
            ON vaccacc.Client_Id = b.Client_Id
               AND vaccacc.Is_Deleted = 0
               AND vaccacc.Is_Active = 1;

  DROP TABLE IF EXISTS #calcnumbers;
SELECT
        wh.Eor_Employee_Id,
        wh.Client_Id,
        wh.Pay_Sheet_Id,
        wh.workedHours,
        vs.band,
        vs.AccrualRate,
        vs.MaxAccrualHours,
        CONVERT(DECIMAL(18, 6), wh.vacctaken) AS vacctaken,
        CASE
            WHEN DATEDIFF(DAY, vs.Hire_Date, GETDATE()) < vs.Wait_Period
                THEN
                0
            ELSE
                1
        END                                   AS Is_Eligible,
        vs.totalWorkedHours + wh.workedHours  AS newTotalWorkedHours,
        CASE
            WHEN vs.Is_Per_Pay_Period = 1
                 AND NOT EXISTS
                             (
                                 SELECT
                                     1
                                 FROM
                                     #tmp_emp_pay_period_amount ta
                                 WHERE
                                     ta.Client_Id = wh.Client_Id
                                     AND ta.Eor_Employee_Id = wh.Eor_Employee_Id
                                     AND ta.Pay_Period = wh.Period_Key
                             )
                THEN
                CONVERT(DECIMAL(18, 6), ISNULL(vs.Flat_Units, 0.00))
            WHEN EXISTS
                     (
                         SELECT
                             1
                         FROM
                             #tmp_emp_pay_period_amount ta
                         WHERE
                             ta.Client_Id = wh.Client_Id
                             AND ta.Eor_Employee_Id = wh.Eor_Employee_Id
                             AND ta.Pay_Period = wh.Period_Key
                     )
                 AND vs.Is_Per_Pay_Period = 1
                THEN
                0
            ELSE
                CONVERT(DECIMAL(18, 6), (wh.workedHours * vs.AccrualRate))
        END                                   AS AccruedThisPeriod,
        vs.totalVacationAccrued + CASE
                                      WHEN vs.Is_Per_Pay_Period = 1
                                           AND NOT EXISTS
                                                       (
                                                           SELECT
                                                               1
                                                           FROM
                                                               #tmp_emp_pay_period_amount ta
                                                           WHERE
                                                               ta.Client_Id = wh.Client_Id
                                                               AND ta.Eor_Employee_Id = wh.Eor_Employee_Id
                                                               AND ta.Pay_Period = wh.Period_Key
                                                       )
                                          THEN
                                          CONVERT(DECIMAL(18, 6), ISNULL(vs.Flat_Units, 0.00))
                                      WHEN EXISTS
                                               (
                                                   SELECT
                                                       1
                                                   FROM
                                                       #tmp_emp_pay_period_amount ta
                                                   WHERE
                                                       ta.Client_Id = wh.Client_Id
                                                       AND ta.Eor_Employee_Id = wh.Eor_Employee_Id
                                                       AND ta.Pay_Period = wh.Period_Key
                                               )
                                           AND vs.Is_Per_Pay_Period = 1
                                          THEN
                                          0
                                      ELSE
        (wh.workedHours * vs.AccrualRate)
                                  END         AS newTotalVacationAccrued,
        vs.totalVacationTaken + wh.vacctaken  AS newTotalVacationTaken,
        (vs.totalVacationAccrued + CASE
                                       WHEN vs.Is_Per_Pay_Period = 1
                                            AND NOT EXISTS
                                                        (
                                                            SELECT
                                                                1
                                                            FROM
                                                                #tmp_emp_pay_period_amount ta
                                                            WHERE
                                                                ta.Client_Id = wh.Client_Id
                                                                AND ta.Eor_Employee_Id = wh.Eor_Employee_Id
                                                                AND ta.Pay_Period = wh.Period_Key
                                                        )
                                           THEN
                                           CONVERT(DECIMAL(18, 6), ISNULL(vs.Flat_Units, 0.00))
                                       WHEN EXISTS
                                                (
                                                    SELECT
                                                        1
                                                    FROM
                                                        #tmp_emp_pay_period_amount ta
                                                    WHERE
                                                        ta.Client_Id = wh.Client_Id
                                                        AND ta.Eor_Employee_Id = wh.Eor_Employee_Id
                                                        AND ta.Pay_Period = wh.Period_Key
                                                )
                                            AND vs.Is_Per_Pay_Period = 1
                                           THEN
                                           0
                                       ELSE
        (wh.workedHours * vs.AccrualRate)
                                   END - (vs.totalVacationTaken + wh.vacctaken)
        )                                     AS newVacationAccrualBalance,
        wh.Period_Key,
        wh.Resolved_Pay_Freq
INTO    #calcnumbers
FROM
        #workedHours wh
    JOIN
        #vaccdetails vs
            ON vs.Client_Id = wh.Client_Id
               AND vs.Eor_Employee_Id = wh.Eor_Employee_Id;


    UPDATE vacemp
    SET vacemp.Last_Paysheet_Id = cal.Pay_Sheet_Id,
        vacemp.Worked_Hours = vacemp.Worked_Hours + ISNULL(cal.workedHours, 0),
        vacemp.Vacation_Accrued = CASE
                                      WHEN ISNULL(vacemp.Is_Front_Loaded, 1) = 1
                                           AND vacemp.Front_Load_Hours > 0 THEN
                                          vacemp.Front_Load_Hours
                                      WHEN cal.newVacationAccrualBalance > cal.MaxAccrualHours THEN
                                          cal.MaxAccrualHours + cal.newTotalVacationTaken
                                      WHEN cal.newVacationAccrualBalance = cal.MaxAccrualHours THEN
                                          cal.newVacationAccrualBalance
                                      WHEN cal.newTotalVacationAccrued != cal.newTotalWorkedHours * cal.AccrualRate
                                           AND cal.newTotalWorkedHours * cal.AccrualRate > cal.MaxAccrualHours
                                           AND cal.MaxAccrualHours < cal.newTotalVacationTaken THEN
                                          cal.MaxAccrualHours + cal.newTotalVacationTaken
                                      WHEN cal.newTotalVacationAccrued > (cal.MaxAccrualHours  + cal.newTotalVacationTaken) THEN
                                          cal.MaxAccrualHours
                                      ELSE
                                          cal.newTotalVacationAccrued
                                  END,
        vacemp.Vacation_Taken = cal.newTotalVacationTaken,
        vacemp.Paysheet_Hours = cal.workedHours,
        vacemp.Paysheet_Taken = cal.vacctaken,
        vacemp.Paysheet_Accrued = ISNULL(cal.AccruedThisPeriod, 0),
        vacemp.Updated_By = @P_Updated_By,
        vacemp.Updated_On = GETDATE(),
        vacemp.Is_Eligible = cal.Is_Eligible,
		vacemp.Pay_Period=cal.Period_Key
    FROM CapsPay.Vacation_Accrual_Employee vacemp
        JOIN #calcnumbers cal
            ON cal.Client_Id = vacemp.Client_Id
               AND cal.Eor_Employee_Id = vacemp.Eor_Employee_Id
    WHERE vacemp.Is_Exclude_From_Calculation = 0;

UPDATE
        ps
SET
        ps.Accrued_Hours = cal.newTotalVacationAccrued,
        ps.Paysheet_Accrued_Hours = ISNULL(cal.AccruedThisPeriod, 0),
        ps.Paysheet_Accrued_Taken = cal.vacctaken
FROM
        CapsPay.Ps_Pay_Sheet ps
    JOIN
        #calcnumbers         cal
            ON cal.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND ps.Is_Deleted = 0;
END;
GO