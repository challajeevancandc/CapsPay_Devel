

DECLARE @P_Start_Date DATE = '07-01-2015',
        @P_End_Date DATE = '03-17-2024',
        @P_Eor_Employee_Id INT,
        @P_Client_Id INT = 7867;


UPDATE CapsPay.Sick_Time_Data
SET Is_Expired = 0
WHERE Client_Id = @P_Client_Id;

DROP TABLE IF EXISTS #Sick_Time_Data_details;
SELECT DISTINCT
       cl.Client_Id,
       ps.Eor_Employee_Id,
       tcg.Timecard_Gross_Id,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       CASE
           WHEN pt.Is_Sicktime_Accrual = 1 THEN
               tcg.Sick_Time_Hours
           ELSE
               0
       END AS Total_Worked_Hours,
       CASE
           WHEN tcg.Pay_Type NOT IN ( '680', '681', '682', '675' )
                AND tcg.IS_sick_pay = 1 THEN
               tcg.Sick_Time_Hours
           ELSE
               0
       END AS Sick_Taken_Hours,
       ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_Negative_Adjustment,
       DATEDIFF(
                   DAY,
                   COALESCE(   LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Id,
                                                                         ps.Eor_Employee_Id
                                                            ORDER BY tcg.Timecard_Gross_Id
                                                           ),
                               tcg.Work_Start_Date
                           ),
                   tcg.Work_Start_Date
               ) AS Days_Gap,
       CONVERT(DATE, NULL) AS Day_Work_Start,
       0 AS Is_Expired,
       ps.Pay_Date,
       ps.Pay_Year,
       GETDATE() AS Last_Run_Date,
       0 AS Is_deleted,
       0 AS Is_Processed,
       cl.Client_Sick_Time_Pool_Id AS Client_Sick_Time_Pool_Id,
       GETDATE() AS Created_On,
       47 AS rule_id
INTO #Sick_Time_Data_details
FROM CapsPay.Pr_Invoice_Group ig
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = ig.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.vw_Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pr_Pay_Type pt
        ON tcg.Pay_Type_Id = pt.Pay_Type_Id
           AND pt.Is_Deleted = 0
           AND
           (
               pt.Is_Sicktime_Accrual = 1
               OR
               (
                   pt.Pay_Type NOT IN ( '680', '681', '682', '675' )
                   AND pt.Is_Sick_Pay = 1
               )
           )
    LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcha.Is_Deleted = 0
WHERE ig.Is_Sent_To_Accounting = 1
      AND cl.Is_Sick_Time_Accrual = 1
      AND
      (
          @P_Client_Id IS NULL
          OR ig.Client_Id = @P_Client_Id
      )
      AND ps.Pay_Date >= @P_Start_Date
      AND ps.Pay_Date < =@P_End_Date
      AND cl.Client_Sick_Time_Pool_Id IS NULL
      AND NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Sick_Time_Data std
    WHERE std.Timecard_Gross_Id = tcg.Timecard_Gross_Id
          AND std.Is_Deleted = 0
);

INSERT INTO CapsPay.Sick_Time_Data
(
    Client_Id,
    Eor_Employee_Id,
    Timecard_Gross_Id,
    Work_Start_Date,
    Work_End_Date,
    Total_Worked_Hours,
    Sick_Taken_Hours,
    Is_Negative_Adjustment,
    Days_Gap,
    Day_Work_Start,
    Is_Expired,
    Pay_Date,
    Pay_Year,
    Last_Run_Date,
    Is_Deleted,
    Is_Processed,
    Client_Sick_Time_Pool_Id,
    Created_On
)
SELECT Client_Id,
       Eor_Employee_Id,
       Timecard_Gross_Id,
       Work_Start_Date,
       Work_End_Date,
       Total_Worked_Hours,
       Sick_Taken_Hours,
       Is_Negative_Adjustment,
       Days_Gap,
       Day_Work_Start,
       0 AS Is_Expired,
       Pay_Date,
       Pay_Year,
       GETDATE() Last_Run_Date,
       0 AS Is_deleted,
       1 AS Is_Processed,
       NULL AS Client_Sick_Time_Pool_Id,
       GETDATE() Created_On
FROM #Sick_Time_Data_details;

DROP TABLE IF EXISTS #recalac_days_gap;
SELECT st.Client_Id,
       st.Eor_Employee_Id,
       ABS(DATEDIFF(
                       DAY,
                       st.Work_Start_Date,
                       COALESCE(   LAG(st.Work_End_Date) OVER (PARTITION BY st.Client_Id,
                                                                            st.Eor_Employee_Id
                                                               ORDER BY st.Timecard_Gross_Id
                                                              ),
                                   st.Work_Start_Date
                               )
                   )
          ) AS Days_Gap,
       st.Timecard_Gross_Id
INTO #recalac_days_gap
FROM CapsPay.Sick_Time_Data st
WHERE st.Client_Id = @P_Client_Id
ORDER BY st.Timecard_Gross_Id DESC;

UPDATE sp
SET sp.Days_Gap = rdg.Days_Gap,
    sp.Last_Run_Date = GETDATE()
FROM CapsPay.Sick_Time_Data sp
    JOIN #recalac_days_gap rdg
        ON rdg.Timecard_Gross_Id = sp.Timecard_Gross_Id;


DROP TABLE IF EXISTS #tmprehiredgrossline;
SELECT sp.Client_Id,
       sp.Eor_Employee_Id,
       MAX(sp.Timecard_Gross_Id) AS Timecard_Gross_Id
INTO #tmprehiredgrossline
FROM CapsPay.Sick_Time_Data sp
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON 1 = 1
           AND sr.Is_Deleted = 0
WHERE sp.Days_Gap > COALESCE(IIF(sr.Is_Carry_On_Rehire = 1, sr.Rehired_Days, 9999), NULL)
      AND sp.Is_Expired = 0
      AND sr.Rule_Id = 47
	  AND sp.Client_Id=@P_Client_Id
GROUP BY sp.Client_Id,
         sp.Eor_Employee_Id;


UPDATE sp
SET sp.Is_Expired = 1,
    sp.Last_Run_Date = GETDATE()
FROM CapsPay.Sick_Time_Data sp
    JOIN #tmprehiredgrossline rcg
        ON rcg.Client_Id = sp.Client_Id
           AND rcg.Eor_Employee_Id = sp.Eor_Employee_Id
           AND rcg.Timecard_Gross_Id > sp.Timecard_Gross_Id;

DROP TABLE IF EXISTS #tmp_Day_Work_Start;
SELECT sp.Client_Id,
       sp.Eor_Employee_Id,
       MIN(sp.Work_Start_Date) AS Day_Work_Start
INTO #tmp_Day_Work_Start
FROM CapsPay.Sick_Time_Data sp
WHERE sp.Is_Expired = 0
      AND sp.Client_Id = @P_Client_Id
GROUP BY sp.Client_Id,
         sp.Eor_Employee_Id;


UPDATE sp
SET sp.Day_Work_Start = dayst.Day_Work_Start
FROM CapsPay.Sick_Time_Data sp
    JOIN #tmp_Day_Work_Start dayst
        ON dayst.Client_Id = sp.Client_Id
           AND dayst.Eor_Employee_Id = sp.Eor_Employee_Id;

UPDATE CapsPay.Sick_Time_Data
SET Is_Processed = 1,
    Last_Run_Date = GETDATE()
WHERE Client_Id = @P_Client_Id
      AND Is_Processed = 0;


UPDATE sp
SET sp.Last_Run_Date = CONVERT(DATE, sp.Created_On)
FROM CapsPay.Sick_Time_Data sp
WHERE Last_Run_Date IS NULL;








