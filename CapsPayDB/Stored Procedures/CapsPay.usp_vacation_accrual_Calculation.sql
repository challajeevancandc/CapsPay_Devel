SET QUOTED_IDENTIFIER ON;
GO

SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_vacation_accrual_calculation
    @P_Invoice_Group_Id BIGINT, -- = 1047890
    @P_Updated_By       INT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        DROP TABLE IF EXISTS #tmp;
        SELECT
                tch.Timecard_Header_Id,
                tcg.Timecard_Gross_Id,
                tcg.G_Hours,
                tcg.Pay_Type,
                IIF(tcg.Sick_Time_Hours=0.00,tcg.G_Hours,tcg.Sick_Time_Hours) as Sick_Time_Hours,
                CASE
                    WHEN
                        (
                            (
                                sched_occ.Description LIKE '%exempt%'
                                AND sched_occ.Description NOT LIKE '%non-exempt%'
                            )
                            OR  cl.Eor_Id = 3
                        )
                        THEN
                        1
                    ELSE
                        0
                END                       IsExempt,
                tcg.Work_Start_Date,
                tcg.Work_End_Date,
                tch.Eor_Employee_Id,
                cl.Eor_Id,
                0                         AS IsCalculated,
                CONVERT(DECIMAL(9, 2), 0) AS SickTimeHours
        INTO    #tmp
        FROM
                CapsPay.Pr_Invoice_Group              ig
            JOIN
                CapsPay.Ps_Pay_Sheet                  ps
                    ON ps.Invoice_Group_Id              = ig.Invoice_Group_Id
                       AND  ps.Is_Deleted               = 0
            JOIN
                CapsPay.Tc_Timecard_Header            tch
                    ON tch.Pay_Sheet_Id                 = ps.Pay_Sheet_Id
                       AND  tch.Is_Deleted              = 0
            INNER JOIN
                CapsPay.Tc_Timecard_Day               tcd
                    ON tcd.Timecard_Header_Id           = tch.Timecard_Header_Id
                       AND  tcd.Is_Deleted              = 0
            INNER JOIN
                CapsPay.vw_Tc_Timecard_Gross          tcg
                    ON tcg.Timecard_Header_Id           = tch.Timecard_Header_Id
                       AND  tcg.Is_Deleted              = 0
                       AND  tcg.Timecard_Day_Id         = tcd.Timecard_Day_Id
            INNER JOIN
                CapsPay.Cl_Client                     cl
                    ON cl.Client_Id                     = ig.Client_Id
                       AND  cl.Is_Deleted               = 0
            INNER JOIN
                CapsPay.Hg_Schedule_Occupation        sched_occ
                    ON sched_occ.Schedule_Occupation_Id = ISNULL(tcg.Schedule_Occupation_Id, tcd.Schedule_Occupation_Id)
            LEFT JOIN
                CapsPay.Tc_Timecard_Header_Adjustment tcha
                    ON tcha.Timecard_Header_Id          = tch.Timecard_Header_Id
                       AND  tcha.Is_Deleted             = 0
        WHERE
                ig.Is_Deleted                      = 0
                AND ig.Invoice_Group_Id                =@P_Invoice_Group_Id

        SELECT
                Eor_Employee_Id,
                Work_Start_Date
        INTO    #tmp_emp_greater_1_pay
        FROM
                #tmp
        WHERE
                (
                    IsExempt = 1
                    OR  Eor_Id = 3
                )
        GROUP BY
                Eor_Employee_Id,
                Work_Start_Date
        HAVING
                SUM(G_Hours) > 1;

        UPDATE
            #tmp
        SET
            Sick_Time_Hours = G_Hours,
            IsCalculated = 1
        WHERE
            IsExempt   = 0
            AND Eor_Id != 3;

        UPDATE
                #tmp
        SET
                Sick_Time_Hours = G_Hours,
                IsCalculated = 1
        FROM
                #tmp
            JOIN
                #tmp_emp_greater_1_pay
                    ON #tmp_emp_greater_1_pay.Eor_Employee_Id      = #tmp.Eor_Employee_Id
                       AND  #tmp_emp_greater_1_pay.Work_Start_Date = #tmp.Work_Start_Date
        WHERE
                (
                    IsExempt     = 1
                    OR  Eor_Id   = 3
                )
                AND IsCalculated = 0;

        UPDATE
            #tmp
        SET
            Sick_Time_Hours = G_Hours * 8
                              * IIF(Work_Start_Date != Work_End_Date,
                                    DATEDIFF(DAY, Work_Start_Date, Work_End_Date) + 1,
                                    1),
            IsCalculated = 1
        FROM
            #tmp
        WHERE
            (
                IsExempt     = 1
                OR  Eor_Id   = 3
            )
            AND IsCalculated = 0
             AND G_Hours <= 1  and G_Hours >=-1;

			/*			DROP TABLE IF EXISTS #tmp_emp_greater_1_pay_range
			  SELECT *
				INTO #tmp_emp_greater_1_pay_range
				FROM #tmp t
				WHERE (t.IsExempt=1 OR t.Eor_Id=3)
				AND t.Work_Start_Date=t.Work_End_Date
				AND EXISTS(SELECT 1
				FROM #tmp i
				WHERE t.Eor_Employee_Id=i.Eor_Employee_Id
				AND t.Timecard_Gross_Id!=i.Timecard_Gross_Id
				AND ((t.Work_Start_Date BETWEEN i.Work_Start_Date AND i.Work_End_Date)
				OR (t.Work_End_Date BETWEEN i.Work_Start_Date AND i.Work_End_Date))
				AND i.G_Hours>0
				)
				AND t.G_Hours>0
				*/

        DROP TABLE IF EXISTS #workedHours;
        SELECT
                ps.Eor_Employee_Id,
                ig.Client_Id,
                ps.Pay_Sheet_Id,
                SUM(   CASE
                           WHEN tcg.Pay_Type = '383'
                               THEN
                               tcg.Sick_Time_Hours
                           ELSE
                               0
                       END
                   )                                              AS vacctaken,
               sum(tcg.Sick_Time_Hours)               AS vaccqulifedhoursforaccural,
                CONVERT(DECIMAL(18, 6), SUM(tcg.Sick_Time_Hours)) AS workedHours
        INTO    #workedHours
        FROM
                CapsPay.Pr_Invoice_Group   ig
            JOIN
                CapsPay.Ps_Pay_Sheet       ps
                    ON ps.Invoice_Group_Id    = ig.Invoice_Group_Id
                       AND  ps.Is_Deleted     = 0
            JOIN
                CapsPay.Tc_Timecard_Header tch
                    ON tch.Pay_Sheet_Id       = ps.Pay_Sheet_Id
                       AND  tch.Is_Deleted    = 0
            JOIN
                #tmp                       tcg
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
        WHERE
                ig.Invoice_Group_Id = @P_Invoice_Group_Id
        GROUP BY
                ps.Eor_Employee_Id,
                ps.Pay_Sheet_Id,
                ig.Client_Id;

        DROP TABLE IF EXISTS #band;
        SELECT
                vacacc.Client_Id,
                vacemp.Eor_Employee_Id,
                CASE
                    WHEN vacacc.Band4_Duration > 0
                         AND vacacc.Band4_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                         AND vacacc.Band3_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                        THEN
                        4
                    WHEN vacacc.Band3_Duration > 0
                         AND vacacc.Band3_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                         AND vacacc.Band2_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                        THEN
                        3
                    WHEN vacacc.Band2_Duration > 0
                         AND vacacc.Band2_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                         AND vacacc.Band1_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                        THEN
                        2
                    WHEN vacacc.Band1_Duration > 0
                         AND vacacc.Band1_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                        THEN
                        1
                    ELSE
                        4
                END   AS band,
                vacacc.Wait_Period,
                vacemp.Hire_Date
        INTO    #band
        FROM CapsPay.Vacation_Accrual_Employee vacemp

            JOIN
                CapsPay.Vacation_Accrual          vacacc
                    ON vacacc.Client_Id       = vacemp.Client_Id
                       AND  vacacc.Is_Active  = 1
                       AND  vacacc.Is_Deleted = 0
					   AND  vacemp.Is_Exclude_From_Calculation=0
        DROP TABLE IF EXISTS #vaccdetails;
        SELECT
                b.Client_Id,
                b.Eor_Employee_Id,
                b.band,
                CONVERT(   DECIMAL(18, 6), CASE
                                               WHEN b.band = 1
                                                   THEN
                                                   vaccacc.Band1_Accrual_Rate
                                               WHEN b.band = 2
                                                   THEN
                                                   vaccacc.Band2_Accrual_Rate
                                               WHEN b.band = 3
                                                   THEN
                                                   vaccacc.Band3_Accrual_Rate
                                               WHEN b.band = 4
                                                   THEN
                                                   vaccacc.Band4_Accrual_Rate
                                           END
                       ) AS AccrualRate,
                CONVERT(   DECIMAL(18, 6), CASE
                                               WHEN b.band = 1
                                                   THEN
                                                   vaccacc.Band1_Max_Accrual_Hours
                                               WHEN b.band = 2
                                                   THEN
                                                   vaccacc.Band2_Max_Accrual_Hours
                                               WHEN b.band = 3
                                                   THEN
                                                   vaccacc.Band3_Max_Accrual_Hours
                                               WHEN b.band = 4
                                                   THEN
                                                   vaccacc.Band4_Max_Accrual_Hours
                                           END
                       ) AS MaxAccrualHours,
                vaccacc.Wait_Period,
                b.Hire_Date
        INTO    #vaccdetails
        FROM
                #band                    b
            JOIN
                CapsPay.Vacation_Accrual vaccacc
                    ON vaccacc.Client_Id       = b.Client_Id
                       AND  vaccacc.Is_Deleted = 0
                       AND  vaccacc.Is_Active  = 1;
        DROP TABLE IF EXISTS #calcnumbers;
        SELECT
                wh.Eor_Employee_Id,
                wh.Client_Id,
                wh.Pay_Sheet_Id,
                wh.workedHours,
                vs.band,
                vs.AccrualRate,
                vs.MaxAccrualHours,
                CONVERT(DECIMAL(18, 6), vs.AccrualRate) * CONVERT(DECIMAL(18, 6), wh.vaccqulifedhoursforaccural) AS accruedbalance,
                CONVERT(DECIMAL(18, 6), wh.vacctaken)                                                            AS vacctaken,
                CASE
                    WHEN DATEDIFF(DAY, vs.Hire_Date, GETDATE()) < vs.Wait_Period
                        THEN
                        0
                    ELSE
                        1
                END                                                                                              AS Is_Eligible
        INTO    #calcnumbers
        FROM
                #workedHours wh
            JOIN
                #vaccdetails vs
                    ON vs.Client_Id            = wh.Client_Id
                       AND  vs.Eor_Employee_Id = wh.Eor_Employee_Id;

        UPDATE
                vacemp
        SET
                vacemp.Last_Paysheet_Id = cal.Pay_Sheet_Id,
                vacemp.Worked_Hours = vacemp.Worked_Hours + ISNULL(cal.workedHours, 0),
                vacemp.Vacation_Accrued =  CASE 
											  WHEN  ISNULL(vacemp.Is_Front_Loaded,1)=1 AND vacemp.Front_Load_Hours>0
											      THEN vacemp.Front_Load_Hours
                                              WHEN ((vacemp.Vacation_Accrued + ISNULL(cal.accruedbalance, 0))) > cal.MaxAccrualHours+cal.vacctaken+vacemp.Vacation_Taken
                                                  THEN
                                                  cal.MaxAccrualHours+cal.vacctaken+vacemp.Vacation_Taken
                                              WHEN (ISNULL(cal.accruedbalance, 0)) > cal.MaxAccrualHours+cal.vacctaken+vacemp.Vacation_Taken
                                                  THEN
                                                  cal.MaxAccrualHours+cal.vacctaken+vacemp.Vacation_Taken
                                              WHEN (ISNULL(vacemp.Vacation_Accrued, 0)) > cal.MaxAccrualHours+cal.vacctaken+vacemp.Vacation_Taken
                                                  THEN
                                                  cal.MaxAccrualHours+cal.vacctaken+vacemp.Vacation_Taken
                                              ELSE
                                                 (vacemp.Vacation_Accrued + ISNULL(cal.accruedbalance, 0))
                                          END,
                vacemp.Vacation_Taken = vacemp.Vacation_Taken + cal.vacctaken,
                vacemp.Paysheet_Hours = cal.workedHours,
                vacemp.Paysheet_Taken = cal.vacctaken,
                vacemp.Paysheet_Accrued = ISNULL(cal.accruedbalance, 0),
                vacemp.Updated_By = @P_Updated_By,
                vacemp.Updated_On = GETDATE(),
                vacemp.Is_Eligible = cal.Is_Eligible
        FROM
                CapsPay.Vacation_Accrual_Employee vacemp
            JOIN
                #calcnumbers                      cal
                    ON cal.Client_Id            = vacemp.Client_Id
                       AND  cal.Eor_Employee_Id = vacemp.Eor_Employee_Id
					   WHERE vacemp.Is_Exclude_From_Calculation=0;

    END;
