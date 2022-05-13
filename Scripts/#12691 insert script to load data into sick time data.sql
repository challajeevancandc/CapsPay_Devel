SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DROP TABLE IF EXISTS #tmp_sick_rules;
SELECT
    sr.*
INTO
    #tmp_sick_rules
FROM
    CapsPay.Sick_Time_Accrual_Rule sr
WHERE
    sr.Rule_Name      = 'GENERAL SICK TIME'
    AND sr.Is_Deleted = 0
    AND sr.Is_Active  = 1;

INSERT INTO CapsPay.Sick_Time_Data
    (
        Client_Id,
        Eor_Employee_Id,
        Timecard_Gross_Id,
        Work_Start_Date,
        Work_End_Date,
        Total_Worked_Hours,
        Sick_Time_Hours,
        Sick_Taken_Hours,
        Is_Negative_Adjustment,
        Days_Gap,
        Day_Work_Start,
        Is_Expired,
        Pay_Date,
        Pay_Year,
        Last_Run_Date,
        Is_Deleted
    )
            SELECT  DISTINCT
                    cl.Client_Id,
                    ps.Eor_Employee_Id,
                    tcg.Timecard_Gross_Id,
                    tcg.Work_Start_Date,
                    tcg.Work_End_Date,
                    tcg.G_Hours                            AS Total_Worked_Hours,
                    tcg.Sick_Time_Hours,
                    CASE
                        WHEN tcg.Pay_Type IN (
                                                 'SICK', '91', '432', '328'
                                             )
                            THEN
                            tcg.G_Hours
                        ELSE
                            0
                    END                                    AS Sick_Taken_Hours,
                    ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_Negative_Adjustment,
                    DATEDIFF(
                                DAY, tcg.Work_End_Date,
                                ISNULL(   LEAD(tcg.Work_Start_Date) OVER (PARTITION BY
                                                                              cl.Client_Id,
                                                                              ps.Eor_Employee_Id
                                                                          ORDER BY
                                                                              tcg.Timecard_Gross_Id
                                                                         ), tcg.Work_End_Date
                                      )
                            )                              AS Days_Gap,
                    CONVERT(DATE, NULL)                    AS Day_Work_Start,
                    0                                      AS Is_Expired,
                    ps.Pay_Date,
                    ps.Pay_Year,
                    GETDATE()                              AS Last_Run_Date,
                    0                                      AS Is_deleted
            FROM
                    CapsPay.Pr_Invoice_Group              ig
                JOIN
                    CapsPay.Ps_Pay_Sheet                  ps
                        ON ps.Invoice_Group_Id     = ig.Invoice_Group_Id
                           AND  ps.Is_Deleted      = 0
                JOIN
                    CapsPay.Tc_Timecard_Header            tch
                        ON tch.Pay_Sheet_Id        = ps.Pay_Sheet_Id
                           AND  tch.Is_Deleted     = 0
                JOIN
                    CapsPay.Pa_Batch                      pb
                        ON pb.Batch_Id             = tch.Batch_Id
                           AND  pb.Is_Deleted      = 0
                JOIN
                    CapsPay.Cl_Project                    proj
                        ON proj.Project_Id         = pb.Project_Id
                           AND  proj.Is_Deleted    = 0
                JOIN
                    CapsPay.Cl_Client                     cl
                        ON cl.Client_Id            = proj.Client_Id
                           AND  cl.Is_Deleted      = 0
                JOIN
                    CapsPay.Tc_Timecard_Gross             tcg
                        ON tcg.Timecard_Header_Id  = tch.Timecard_Header_Id
                           AND  tcg.Is_Deleted     = 0
                LEFT JOIN
                    CapsPay.Tc_Timecard_Header_Adjustment tcha
                        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND  tcha.Is_Deleted    = 0
            WHERE
                    ig.Is_Sent_To_Accounting    = 1
                    AND cl.Is_Sick_Time_Accrual = 1
                    AND ps.Pay_Date             >= '2022-01-01'
                    AND NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Sick_Time_Data std
                    WHERE
                        std.Client_Id             = cl.Client_Id
                        AND std.Eor_Employee_Id   = ps.Eor_Employee_Id
                        AND std.Timecard_Gross_Id = tcg.Timecard_Gross_Id
                );
>>>>>>> aa5007b1b9 (#12691 sick time changes)

DROP TABLE IF EXISTS #tmprehiredgrossline;
SELECT
        sp.Client_Id,
        sp.Eor_Employee_Id,
        MAX(sp.Timecard_Gross_Id) AS Timecard_Gross_Id
INTO
        #tmprehiredgrossline
FROM
        CapsPay.Sick_Time_Data sp
    JOIN
        #tmp_sick_rules        sr
            ON 1 = 1
WHERE
        sp.Days_Gap       > sr.Rehired_Days
        AND sp.Is_Expired = 0
GROUP BY
        sp.Client_Id,
        sp.Eor_Employee_Id;

<<<<<<< HEAD
UPDATE sp SET sp.is_expired=1
FROM CapsPay.Sick_Time_Data sp
JOIN #tmprehiredgrossline rcg ON rcg.Client_Id = sp.Client_Id
AND rcg.Eor_Employee_Id = sp.Eor_Employee_Id
AND rcg.Timecard_Gross_Id >= sp.Timecard_Gross_Id;
=======
UPDATE
        sp
SET
        sp.Is_Expired = 1
FROM
        CapsPay.Sick_Time_Data sp
    JOIN
        #tmprehiredgrossline   rcg
            ON rcg.Client_Id              = sp.Client_Id
               AND  rcg.Eor_Employee_Id   = sp.Eor_Employee_Id
               AND  rcg.Timecard_Gross_Id >= sp.Timecard_Gross_Id;

DROP TABLE IF EXISTS #Dayworkstart;
SELECT
        sp.Client_Id,
        sp.Eor_Employee_Id,
        MIN(sp.Work_Start_Date) AS Day_Work_start
INTO
        #Dayworkstart
FROM
        CapsPay.Pr_Invoice_Group              ig
    JOIN
        CapsPay.Ps_Pay_Sheet                  ps
            ON ps.Invoice_Group_Id     = ig.Invoice_Group_Id
               AND  ps.Is_Deleted      = 0
    JOIN
        CapsPay.Tc_Timecard_Header            tch
            ON tch.Pay_Sheet_Id        = ps.Pay_Sheet_Id
               AND  tch.Is_Deleted     = 0
    JOIN
        CapsPay.Pa_Batch                      pb
            ON pb.Batch_Id             = tch.Batch_Id
               AND  pb.Is_Deleted      = 0
    JOIN
        CapsPay.Cl_Project                    proj
            ON proj.Project_Id         = pb.Project_Id
               AND  proj.Is_Deleted    = 0
    JOIN
        CapsPay.Cl_Client                     cl
            ON cl.Client_Id            = proj.Client_Id
               AND  cl.Is_Deleted      = 0
    JOIN
        CapsPay.Tc_Timecard_Gross             tcg
            ON tcg.Timecard_Header_Id  = tch.Timecard_Header_Id
               AND  tcg.Is_Deleted     = 0
    LEFT JOIN
        CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND  tcha.Is_Deleted    = 0
    JOIN
        CapsPay.Sick_Time_Data                sp
            ON sp.Client_Id            = cl.Client_Id
               AND  sp.Eor_Employee_Id = ps.Eor_Employee_Id
WHERE
        sp.Is_Expired             = 0
        AND tcg.Timecard_Gross_Id >= sp.Timecard_Gross_Id
GROUP BY
        sp.Client_Id,
        sp.Eor_Employee_Id;


UPDATE
        sp
SET
        sp.Day_Work_Start = dws.Day_Work_start
FROM
        CapsPay.Sick_Time_Data sp
    JOIN
        #Dayworkstart          dws
            ON dws.Client_Id            = sp.Client_Id
               AND  dws.Eor_Employee_Id = sp.Eor_Employee_Id
WHERE
        sp.Day_Work_Start IS NULL;

