SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @clientid INT
DECLARE @eoremployeeid INT 


DROP TABLE IF EXISTS #tmp;
SELECT
        0                                                       AS Rule_Id,
        cl.Client_Id,
        ps.Eor_Employee_Id,
        tcg.Work_State,
        projloc.Zip,
        ps.Pay_Date,
        tcg.Timecard_Gross_Id,
        tcg.Timecard_Day_Id,
        LAG(tcg.Work_End_Date) OVER (ORDER BY
                                         ps.Pay_Date
                                    )                           AS previous_work_end_date,
        tcg.Work_Start_Date                                     AS Work_Start_Date,
        tcg.Work_End_Date                                       AS Work_End_Date,
        0                                                       AS days_gap,
        tcg.G_Hours,
        tcg.Sick_Time_Hours,
        IIF(pt.Is_Sicktime_Accrual = 1, tcg.Sick_Time_Hours, 0) AS accrualqualifiedhours,
        --CONVERT(DECIMAL(18, 6), IIF(pt.Is_Sicktime_Accrual = 1, tcg.Sick_Time_Hours, 0) / tmp2.Accrual_Min_Hours) AS accrued_hours,
        0                                                       AS accrued_hours,
        IIF(pt.Is_Sick_Pay = 1, tcg.Sick_Time_Hours, 0)         AS sicktakenhours,
        0                                                       AS isDeleted,
        pt.Is_Sicktime_Accrual,
        pt.Is_Sick_Pay,
        IIF(YEAR(tcg.Work_Start_Date) < YEAR(GETDATE()), 1, 0)  AS isPrevious,
        0                                                       AS maxAccrualPerYear,
        0                                                       AS balanceCarryOverCap
INTO    #tmp
FROM
        CapsPay.Ps_Pay_Sheet        ps
    JOIN
        CapsPay.Pr_Invoice_Group    ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
               AND ig.Is_Sent_To_Accounting = 1
    JOIN
        CapsPay.Tc_Timecard_Header  tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
    JOIN
        CapsPay.Tc_Timecard_Gross   tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
    JOIN
        CapsPay.Pr_Pay_Type         pt
            ON pt.Pay_Type_Id = tcg.Pay_Type_Id
               AND pt.Is_Deleted = 0
    JOIN
        CapsPay.Cl_Project_Location projloc
            ON projloc.Project_Location_Id = tcg.Project_Location_Id
               AND projloc.Is_Deleted = 0
    JOIN
        CapsPay.Cl_Client           cl
            ON cl.Client_Id = ig.Client_Id
               AND cl.Is_Deleted = 0
WHERE
        ps.Is_Deleted = 0
		AND (@clientid IS NULL OR cl.Client_Id=@clientid)
		AND (@eoremployeeid IS NULL OR ps.Eor_Employee_Id=@eoremployeeid)
        AND
            (
                pt.Is_Sicktime_Accrual = 1
                OR pt.Is_Sick_Pay = 1
            )
        AND cl.Am_Customer_Num LIKE 'AEGP%';

UPDATE
        t
SET
        t.Work_Start_Date = ISNULL(t.Work_Start_Date, tcd.G_Date),
        t.Work_End_Date = ISNULL(t.Work_End_Date, tcd.G_Date),
        t.previous_work_end_date = NULL
FROM
        #tmp                    t
    JOIN
        CapsPay.Tc_Timecard_Day tcd
            ON tcd.Timecard_Day_Id = t.Timecard_Day_Id
               AND tcd.Is_Deleted = 0
WHERE
        t.Work_Start_Date IS NULL
        OR t.Work_End_Date IS NULL;

UPDATE
        t
SET
        t.previous_work_end_date = a.previous_work_end_date
FROM
        #tmp t
    JOIN
        (
            SELECT
                Timecard_Gross_Id,
                LAG(Work_End_Date) OVER (ORDER BY
                                             Pay_Date
                                        ) AS previous_work_end_date
            FROM
                #tmp
            WHERE
                previous_work_end_date IS NULL
        )    a
            ON a.Timecard_Gross_Id = t.Timecard_Gross_Id;

UPDATE
    t
SET
    t.days_gap = DATEDIFF(DAY, ISNULL(previous_work_end_date, Work_Start_Date), Work_Start_Date) + 1
FROM
    #tmp t;


UPDATE
        t
SET
        t.Rule_Id = sr.Rule_Id
FROM
        #tmp                                    t
    JOIN
        CapsPay.Sick_Time_Accrual_Rule          sr
            ON sr.State = t.Work_State
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
               AND sr.Effective_Date <= t.Work_Start_Date
    JOIN
        CapsPay.Sick_Time_City_Zip_Code_Mapping zip
            ON t.Zip
               BETWEEN zip.zip_from AND zip.zip_to
               AND sr.Rule_Id = zip.sick_rule_id
               AND t.Work_State = zip.State
               AND zip.is_deleted = 0
WHERE
        t.Rule_Id = 0;

UPDATE
        t
SET
        t.Rule_Id = sr.Rule_Id
FROM
        #tmp                           t
    JOIN
        CapsPay.Sick_Time_Accrual_Rule sr
            ON sr.State = t.Work_State
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
               AND sr.Effective_Date <= t.Work_Start_Date
WHERE
        NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        WHERE
            t.Zip
            BETWEEN zip.zip_from AND zip.zip_to
            AND sr.Rule_Id = zip.sick_rule_id
            AND t.Work_State = zip.State
            AND zip.is_deleted = 0
    )
        AND t.Rule_Id = 0;


UPDATE
    t
SET
    t.isDeleted = 1
FROM
    #tmp t
WHERE
    Rule_Id = 0;

UPDATE
    t
SET
    t.isDeleted = 1
FROM
    #tmp t
	JOIN (
SELECT t.Client_Id,t.Eor_Employee_Id,sr.Rule_Id,MAX(t.previous_work_end_date) AS lastRehiredDate,MAX(t.Pay_Date) AS lastPaidDate
FROM
        #tmp                           t
    JOIN
        CapsPay.Sick_Time_Accrual_Rule sr
            ON sr.Rule_Id = t.Rule_Id
               AND sr.Is_Deleted = 0
WHERE
        sr.Is_Carry_On_Rehire = 1
        AND days_gap > sr.Rehired_Days
        AND sr.Is_Deleted = 0
        AND sr.Is_Active = 1
		GROUP BY t.Client_Id,t.Eor_Employee_Id,sr.Rule_Id) AS rehire ON rehire.Client_Id = t.Client_Id
		AND rehire.Eor_Employee_Id = t.Eor_Employee_Id AND rehire.Rule_Id = t.Rule_Id
		WHERE t.Work_Start_Date<=rehire.lastRehiredDate
		AND t.Pay_Date<=rehire.lastPaidDate

UPDATE
    t
SET
    t.isDeleted = 1
FROM
    #tmp t
WHERE
    t.Rule_Id IN (
                     45, 47
                 );

UPDATE
        t
SET
        t.accrued_hours = CONVERT(
                                     DECIMAL(18, 6),
                                     IIF(t.Is_Sicktime_Accrual = 1, t.accrualqualifiedhours, 0) / sr.Accrual_Min_Hours
                                 ),
        t.maxAccrualPerYear = sr.Max_Accrual_Per_Year,
        t.balanceCarryOverCap = IIF(sr.Is_Balance_Carry_Over = 1, sr.Balance_Carry_Over_Cap, 0)
FROM
        #tmp                           t
    JOIN
        CapsPay.Sick_Time_Accrual_Rule sr
            ON sr.Rule_Id = t.Rule_Id
               AND sr.Is_Deleted = 0
WHERE
        sr.Is_Deleted = 0
        AND sr.Is_Active = 1
        AND t.isDeleted = 0;

DROP TABLE IF EXISTS #tmp_summary;
SELECT
     t.Client_Id,
     t.Eor_Employee_Id,
     t.Rule_Id,
     MAX(t.Work_End_Date)          AS last_worked_date,
     MAX(t.Pay_Date)               AS last_paid_date,
     SUM(   CASE
                WHEN t.isPrevious = 0
                    THEN
                    t.accrualqualifiedhours
                ELSE
                    0
            END
        )                          AS accrualqualifiedhours,
     SUM(   CASE
                WHEN t.isPrevious = 0
                    THEN
                    t.sicktakenhours
                ELSE
                    0
            END
        )                          AS takenHours,
     SUM(   CASE
                WHEN t.isPrevious = 1
                    THEN
                    t.sicktakenhours
                ELSE
                    0
            END
        )                          AS prevTakenHours,
     SUM(   CASE
                WHEN t.isPrevious = 1
                    THEN
                    t.accrualqualifiedhours
                ELSE
                    0
            END
        )                          AS prevAccruedQualifiedHours,
     CONVERT(DECIMAL(18, 6), 0.00) AS accruedHours,
     CONVERT(DECIMAL(18, 6), 0.00) AS pyc
INTO #tmp_summary
FROM
     #tmp t
WHERE
     t.isDeleted = 0
GROUP BY
     t.Client_Id,
     t.Eor_Employee_Id,
     t.Rule_Id;

UPDATE
        t
SET
        pyc = (CONVERT(DECIMAL(18, 6), CONVERT(DECIMAL(18, 6), t.prevAccruedQualifiedHours) / CONVERT(DECIMAL(18,6),sr.Accrual_Min_Hours)))
              - t.prevTakenHours,
        t.accruedHours = (CONVERT(DECIMAL(18, 6), CONVERT(DECIMAL(18, 6), t.accrualqualifiedhours) / sr.Accrual_Min_Hours))
FROM
        #tmp_summary                   t
    JOIN
        CapsPay.Sick_Time_Accrual_Rule sr
            ON sr.Rule_Id = t.Rule_Id;

UPDATE
        t
SET
        t.pyc = sr.Balance_Carry_Over_Cap
FROM
        #tmp_summary                   t
    JOIN
        CapsPay.Sick_Time_Accrual_Rule sr
            ON sr.Rule_Id = t.Rule_Id
WHERE
        sr.Is_Balance_Carry_Over = 1
        AND sr.Balance_Carry_Over_Cap < t.pyc
        AND sr.Balance_Carry_Over_Cap > 0;

UPDATE
        t
SET
        t.accruedHours = (t.pyc - sr.Max_Accrual_Per_Year)
FROM
        #tmp_summary                   t
    JOIN
        CapsPay.Sick_Time_Accrual_Rule sr
            ON sr.Rule_Id = t.Rule_Id
WHERE
        sr.Max_Accrual_Per_Year > 0
        AND sr.Max_Accrual_Per_Year < (t.accruedHours + t.pyc);

SELECT
        t.Client_Id,
        t.Eor_Employee_Id,
        t.Rule_Id,
        t.last_worked_date,
        sp.Last_Worked_Date,
        t.last_paid_date,
        sp.Last_Paid_Date,
        sp.Last_Run_Date,
        t.accruedHours,
        sp.Total_Sick_Time_Availble,
        t.takenHours,
        sp.Total_Sick_Time_Taken,
        t.pyc,
        sp.prev_year_sick_time_available
FROM
        #tmp_summary                             t
    JOIN
        CapsPay.Sick_Time_Accrual_Processed_Data sp
            ON sp.Client_Id = t.Client_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.Rule_Id
WHERE
        t.pyc != sp.prev_year_sick_time_available
		AND (t.pyc-sp.prev_year_sick_time_available)>0.1;
		

SELECT
        t.Client_Id,
        t.Eor_Employee_Id,
        t.Rule_Id,
        t.last_worked_date,
        sp.Last_Worked_Date,
        t.last_paid_date,
        sp.Last_Paid_Date,
        sp.Last_Run_Date,
        t.accruedHours,
        sp.Total_Sick_Time_Availble,
        t.takenHours,
        sp.Total_Sick_Time_Taken,
        t.pyc,
        sp.prev_year_sick_time_available,
		(t.accruedHours+t.pyc)-t.takenHours AS calculatedBalance,
		(sp.Total_Sick_Time_Availble+sp.prev_year_sick_time_available)-sp.Total_Sick_Time_Taken AS existingbalance,
		((sp.Total_Sick_Time_Availble+sp.prev_year_sick_time_available)-sp.Total_Sick_Time_Taken)-((t.accruedHours+t.pyc)-t.takenHours) AS diff
FROM
        #tmp_summary                             t
    JOIN
        CapsPay.Sick_Time_Accrual_Processed_Data sp
            ON sp.Client_Id = t.Client_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.Rule_Id
WHERE
       /* t.accruedHours != sp.Total_Sick_Time_Availble
        AND (t.accruedHours - sp.Total_Sick_Time_Availble) > 0.1
		AND --sp.Client_Id=14001 AND sp.Eor_Employee_Id=1848147
		(t.accruedHours+t.pyc)-t.takenHours!=(sp.Total_Sick_Time_Availble+sp.prev_year_sick_time_available)-sp.Total_Sick_Time_Taken
		AND (t.accruedHours+t.pyc)-t.takenHours-(sp.Total_Sick_Time_Availble+sp.prev_year_sick_time_available)-sp.Total_Sick_Time_Taken>0.1
		AND*/ (t.accruedHours+t.pyc)-t.takenHours<(sp.Total_Sick_Time_Availble+sp.prev_year_sick_time_available)-sp.Total_Sick_Time_Taken
		AND ((sp.Total_Sick_Time_Availble+sp.prev_year_sick_time_available)-sp.Total_Sick_Time_Taken)-((t.accruedHours+t.pyc)-t.takenHours)>0.1
		AND t.Rule_Id!=1
		ORDER BY diff DESC