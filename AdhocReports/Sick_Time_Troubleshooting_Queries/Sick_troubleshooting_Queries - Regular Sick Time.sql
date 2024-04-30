USE Caps_Pay_Payroll_Prod;
GO
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @holdReleaseOn DATE = '01/01/2024';
DECLARE @enddate DATE = '04/29/2024';
DECLARE @ruleid INT ;
DECLARE @eoremployeeid INT;

DROP TABLE IF EXISTS #Sick_Time_Accrual_Rule_H;

CREATE TABLE dbo.#Sick_Time_Accrual_Rule_H
(
    [Rule_Id] [INT] NOT NULL,
    [Rule_Name] [VARCHAR](100),
    [State] [VARCHAR](20),
    [City] [VARCHAR](50),
    [Effective_Date] [DATE] NULL,
    [Employee_Min_Work_Hours] [INT] NULL,
    [Employee_Min_Work_Days] [INT] NULL,
    [Employee_Min_Weekly_Work_Hours] [INT] NULL,
    [Min_Employees_Count] [INT] NULL,
    [Max_Employee_Count] [INT] NULL,
    [Accrual_Min_Hours] [INT] NULL,
    [Accrual_Rate] [DECIMAL](6, 4) NULL,
    [Max_Accrual_Per_Year] [INT] NULL,
    [Is_Balance_Carry_Over] [BIT] NULL,
    [Is_Payout] [BIT] NULL,
    [Is_Carry_On_Rehire] [BIT] NULL,
    [Wait_Period_Days] [INT] NULL,
    [Rule_Order] [INT] NULL,
    [Is_Active] [BIT] NULL,
    [Is_Deleted] [BIT] NULL,
    [is_show_on_check_stub] [BIT] NOT NULL,
    [Balance_Carry_Over_Cap] [INT] NOT NULL,
    [Available_Balance_Cap] [INT] NOT NULL,
    [Updated_On] [DATETIME] NOT NULL,
    [Updated_By] [INT] NULL,
    [Update_Count] [INT] NOT NULL,
    [Rehired_Days] [INT] NULL,
    [Is_Show_Last_Pay_Period_Balance] [BIT] NULL,
    [Is_Display_YTD_Sick_Time_Used] [BIT] NULL
);

DROP TABLE IF EXISTS #Sick_Time_Accrual_Rule_C;

CREATE TABLE dbo.#Sick_Time_Accrual_Rule_C
(
    [Rule_Id] [INT] NOT NULL,
    [Rule_Name] [VARCHAR](100),
    [State] [VARCHAR](20),
    [City] [VARCHAR](50),
    [Effective_Date] [DATE] NULL,
    [Employee_Min_Work_Hours] [INT] NULL,
    [Employee_Min_Work_Days] [INT] NULL,
    [Employee_Min_Weekly_Work_Hours] [INT] NULL,
    [Min_Employees_Count] [INT] NULL,
    [Max_Employee_Count] [INT] NULL,
    [Accrual_Min_Hours] [INT] NULL,
    [Accrual_Rate] [DECIMAL](6, 4) NULL,
    [Max_Accrual_Per_Year] [INT] NULL,
    [Is_Balance_Carry_Over] [BIT] NULL,
    [Is_Payout] [BIT] NULL,
    [Is_Carry_On_Rehire] [BIT] NULL,
    [Wait_Period_Days] [INT] NULL,
    [Rule_Order] [INT] NULL,
    [Is_Active] [BIT] NULL,
    [Is_Deleted] [BIT] NULL,
    [is_show_on_check_stub] [BIT] NOT NULL,
    [Balance_Carry_Over_Cap] [INT] NOT NULL,
    [Available_Balance_Cap] [INT] NOT NULL,
    [Updated_On] [DATETIME] NOT NULL,
    [Updated_By] [INT] NULL,
    [Update_Count] [INT] NOT NULL,
    [Rehired_Days] [INT] NULL,
    [Is_Show_Last_Pay_Period_Balance] [BIT] NULL,
    [Is_Display_YTD_Sick_Time_Used] [BIT] NULL
);

INSERT INTO #Sick_Time_Accrual_Rule_H
(
    Rule_Id,
    Rule_Name,
    State,
    City,
    Effective_Date,
    Employee_Min_Work_Hours,
    Employee_Min_Work_Days,
    Employee_Min_Weekly_Work_Hours,
    Min_Employees_Count,
    Max_Employee_Count,
    Accrual_Min_Hours,
    Accrual_Rate,
    Max_Accrual_Per_Year,
    Is_Balance_Carry_Over,
    Is_Payout,
    Is_Carry_On_Rehire,
    Wait_Period_Days,
    Rule_Order,
    Is_Active,
    Is_Deleted,
    is_show_on_check_stub,
    Balance_Carry_Over_Cap,
    Available_Balance_Cap,
    Updated_On,
    Updated_By,
    Update_Count,
    Rehired_Days,
    Is_Show_Last_Pay_Period_Balance,
    Is_Display_YTD_Sick_Time_Used
)
SELECT Rule_Id,
       Rule_Name,
       State,
       City,
       Effective_Date,
       Employee_Min_Work_Hours,
       Employee_Min_Work_Days,
       Employee_Min_Weekly_Work_Hours,
       Min_Employees_Count,
       Max_Employee_Count,
       Accrual_Min_Hours,
       Accrual_Rate,
       Max_Accrual_Per_Year,
       Is_Balance_Carry_Over,
       Is_Payout,
       Is_Carry_On_Rehire,
       Wait_Period_Days,
       Rule_Order,
       Is_Active,
       Is_Deleted,
       is_show_on_check_stub,
       Balance_Carry_Over_Cap,
       Available_Balance_Cap,
       Updated_On,
       Updated_By,
       Update_Count,
       Rehired_Days,
       Is_Show_Last_Pay_Period_Balance,
       Is_Display_YTD_Sick_Time_Used
FROM HIST.Sick_Time_Accrual_Rule
WHERE (
          @ruleid IS NULL
          OR Rule_Id = @ruleid
      )
      AND CASE
              WHEN Rule_Id = 1 THEN
                  '2024-01-01 16:14:13.2233771'
              WHEN Rule_Id = 2 THEN
                  '2024-01-01 16:13:21.3602989'
              WHEN Rule_Id = 3 THEN
                  '2024-01-01 16:13:40.7509191'
              WHEN Rule_Id = 5 THEN
                  '2023-09-26 22:14:14.3259755'
              WHEN Rule_Id = 8 THEN
                  '2024-01-01 16:13:04.7661919'
              WHEN Rule_Id = 9 THEN
                  '2023-09-27 16:24:01.0960173'
              WHEN Rule_Id = 14 THEN
                  '2024-01-01 16:14:27.6043899'
              WHEN Rule_Id = 15 THEN
                  '2024-01-01 16:12:36.4668509'
              WHEN Rule_Id = 16 THEN
                  '2024-01-01 16:12:50.8185376'
              ELSE
                  NULL
          END = Valid_To;

INSERT INTO #Sick_Time_Accrual_Rule_H
(
    Rule_Id,
    Rule_Name,
    State,
    City,
    Effective_Date,
    Employee_Min_Work_Hours,
    Employee_Min_Work_Days,
    Employee_Min_Weekly_Work_Hours,
    Min_Employees_Count,
    Max_Employee_Count,
    Accrual_Min_Hours,
    Accrual_Rate,
    Max_Accrual_Per_Year,
    Is_Balance_Carry_Over,
    Is_Payout,
    Is_Carry_On_Rehire,
    Wait_Period_Days,
    Rule_Order,
    Is_Active,
    Is_Deleted,
    is_show_on_check_stub,
    Balance_Carry_Over_Cap,
    Available_Balance_Cap,
    Updated_On,
    Updated_By,
    Update_Count,
    Rehired_Days,
    Is_Show_Last_Pay_Period_Balance,
    Is_Display_YTD_Sick_Time_Used
)
SELECT Rule_Id,
       Rule_Name,
       State,
       City,
       Effective_Date,
       Employee_Min_Work_Hours,
       Employee_Min_Work_Days,
       Employee_Min_Weekly_Work_Hours,
       Min_Employees_Count,
       Max_Employee_Count,
       Accrual_Min_Hours,
       Accrual_Rate,
       Max_Accrual_Per_Year,
       Is_Balance_Carry_Over,
       Is_Payout,
       Is_Carry_On_Rehire,
       Wait_Period_Days,
       Rule_Order,
       Is_Active,
       Is_Deleted,
       is_show_on_check_stub,
       Balance_Carry_Over_Cap,
       Available_Balance_Cap,
       Updated_On,
       Updated_By,
       Update_Count,
       Rehired_Days,
       Is_Show_Last_Pay_Period_Balance,
       Is_Display_YTD_Sick_Time_Used
FROM CapsPay.Sick_Time_Accrual_Rule sr 
WHERE (
          @ruleid IS NULL
          OR sr.Rule_Id = @ruleid
      )
      AND sr.Is_Deleted = 0
      AND NOT EXISTS
(
    SELECT 1 FROM #Sick_Time_Accrual_Rule_H srh
	WHERE sr.Rule_Id=srh.Rule_Id
);

INSERT INTO #Sick_Time_Accrual_Rule_C
(
    Rule_Id,
    Rule_Name,
    State,
    City,
    Effective_Date,
    Employee_Min_Work_Hours,
    Employee_Min_Work_Days,
    Employee_Min_Weekly_Work_Hours,
    Min_Employees_Count,
    Max_Employee_Count,
    Accrual_Min_Hours,
    Accrual_Rate,
    Max_Accrual_Per_Year,
    Is_Balance_Carry_Over,
    Is_Payout,
    Is_Carry_On_Rehire,
    Wait_Period_Days,
    Rule_Order,
    Is_Active,
    Is_Deleted,
    is_show_on_check_stub,
    Balance_Carry_Over_Cap,
    Available_Balance_Cap,
    Updated_On,
    Updated_By,
    Update_Count,
    Rehired_Days,
    Is_Show_Last_Pay_Period_Balance,
    Is_Display_YTD_Sick_Time_Used
)
SELECT Rule_Id,
       Rule_Name,
       State,
       City,
       Effective_Date,
       Employee_Min_Work_Hours,
       Employee_Min_Work_Days,
       Employee_Min_Weekly_Work_Hours,
       Min_Employees_Count,
       Max_Employee_Count,
       Accrual_Min_Hours,
       Accrual_Rate,
       Max_Accrual_Per_Year,
       Is_Balance_Carry_Over,
       Is_Payout,
       Is_Carry_On_Rehire,
       Wait_Period_Days,
       Rule_Order,
       Is_Active,
       Is_Deleted,
       is_show_on_check_stub,
       Balance_Carry_Over_Cap,
       Available_Balance_Cap,
       Updated_On,
       Updated_By,
       Update_Count,
       Rehired_Days,
       Is_Show_Last_Pay_Period_Balance,
       Is_Display_YTD_Sick_Time_Used
FROM CapsPay.Sick_Time_Accrual_Rule
WHERE (
          @ruleid IS NULL
          OR Rule_Id = @ruleid
      )
      AND Is_Deleted = 0;

DROP TABLE IF EXISTS #test_sick_data;
SELECT DISTINCT
       sp.rule_id,
       sp.Eor_Employee_Id,
       sp.Client_Id,
       sp.Work_State,
       sp.City,
       sp.Employee_Accrual_Id
INTO #test_sick_data
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = sp.Client_Id
WHERE sp.rule_id NOT IN(32,33,34, 47)
      AND cl.Client_Sick_Time_Pool_Id IS NULL
      AND cl.Am_Customer_Num NOT LIKE '%AEGP%'
      AND
      (
          @ruleid IS NULL
          OR sp.rule_id = @ruleid
      )
      AND
      (
          @eoremployeeid IS NULL
          OR sp.Eor_Employee_Id = @eoremployeeid
      )
	  AND NOT EXISTS(SELECT 1
	  FROM CapsPay.Client_Sick_Time_Accrual_Rule csr
	  WHERE csr.Sick_Time_Rule_Id=sr.Rule_Id
	  AND csr.Client_Id=sp.Client_Id
	  AND csr.Is_Deleted=0 AND csr.Is_Active=1)
	  AND NOT EXISTS(SELECT 1
	  FROM CapsPay.Client_Employee_Sick_Time_Accrual cser
	  WHERE cser.Sick_Time_Rule_Id=sr.Rule_Id
	  AND cser.Eor_Employee_Id=sp.Eor_Employee_Id
	  AND cser.Client_Id=sp.Client_Id
	  AND cser.Is_Deleted=0
	  AND cser.Is_Apply_Sick_Time=1);

DROP TABLE IF EXISTS #test_sick_data_ps;
SELECT DISTINCT
       ps.Invoice_Group_Id,
       ps.Pay_Sheet_Id,
       ps.Pay_Date,
       sp.*
INTO #test_sick_data_ps
FROM #test_sick_data sp
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = sp.Eor_Employee_Id
           AND ps.Is_Deleted = 0;

DROP TABLE IF EXISTS #test_sick_data_ig;
SELECT DISTINCT
       t.*,
       ISNULL(ig.Hold_Release_On,ig.Pay_Date) AS Hold_Release_On
INTO #test_sick_data_ig
FROM #test_sick_data_ps t
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = t.Invoice_Group_Id
           AND ig.Is_Deleted = 0
           AND ig.Is_Sent_To_Accounting = 1
           AND ig.Client_Id = t.Client_Id;

DROP TABLE IF EXISTS #tempsickhourdetails_H;
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       sr.Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY t.Client_Id,
                                                           t.Eor_Employee_Id,
                                                           sr.Rule_Id
                                              ORDER BY tcg.Work_End_Date
                                             ),
                 tcg.Work_Start_Date
             ) AS Previous_Work_End_Date,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       DATEDIFF(
                   DAY,
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY t.Client_Id,
                                                                       t.Eor_Employee_Id,
                                                                       sr.Rule_Id
                                                          ORDER BY tcg.Work_End_Date
                                                         ),
                             tcg.Work_Start_Date
                         ),
                   tcg.Work_Start_Date
               ) AS Days_Gap,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                              0,
                              IIF(sr.Accrual_Min_Hours = 0,
                                  0,
                                  (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                      ELSE
                          0
                  END
              ) AS totalAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND ISNULL(pt.Is_Sick_Pay, 0) = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalSickTakenHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalPrevWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                              0,
                              IIF(sr.Accrual_Min_Hours = 0,
                                  0,
                                  (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                      ELSE
                          0
                  END
              ) AS totalPrevAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND ISNULL(pt.Is_Sick_Pay, 0) = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       tcg.G_Hours AS workedhours,
       0 AS rehire,
       CONVERT(DATE, NULL) AS rehireDate,
       CONVERT(BIT, 0) AS isDeleted,
       IIF(YEAR(tcg.Work_Start_Date) < YEAR(GETDATE()), 0, 1) AS isCurrentYear
INTO #tempsickhourdetails_H
FROM #test_sick_data_ig t
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = t.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
           AND t.Work_State = tcg.Work_State
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
    JOIN #Sick_Time_Accrual_Rule_H sr
        ON sr.State = tcg.Work_State
           AND sr.Effective_Date <= tcg.Work_Start_Date
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
           AND sr.Rule_Id = t.rule_id
    JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.State = tcg.Work_State
           AND projloc.Zip
           BETWEEN zip.zip_from AND zip.zip_to
           AND zip.is_deleted = 0
           AND tcg.Work_Start_Date >= zip.effective_date
           AND sr.Rule_Id = zip.sick_rule_id
WHERE (
          pt.Is_Sicktime_Accrual = 1
          OR pt.Is_Sick_Pay = 1
      )
      AND
      (
          zip.Sick_Time_City_Zip_Code_Mapping_Id IS NULL
          OR ISNULL(sr.City, '') = zip.City
      )
      AND
      (
          @holdReleaseOn IS NULL
          OR t.Hold_Release_On < @holdReleaseOn
      );

INSERT INTO #tempsickhourdetails_H
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       sr.Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY t.Client_Id,
                                                           t.Eor_Employee_Id,
                                                           sr.Rule_Id
                                              ORDER BY t.Pay_Date,
                                                       tcg.Work_End_Date
                                             ),
                 tcg.Work_Start_Date
             ) AS Previous_Work_End_Date,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       DATEDIFF(
                   DAY,
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY t.Client_Id,
                                                                       t.Eor_Employee_Id,
                                                                       sr.Rule_Id
                                                          ORDER BY tcg.Work_End_Date
                                                         ),
                             tcg.Work_Start_Date
                         ),
                   tcg.Work_Start_Date
               ) AS Days_Gap,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                              0,
                              IIF(sr.Accrual_Min_Hours = 0,
                                  0,
                                  (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                      ELSE
                          0
                  END
              ) AS totalAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND ISNULL(pt.Is_Sick_Pay, 0) = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalSickTakenHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalPrevWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                              0,
                              IIF(sr.Accrual_Min_Hours = 0,
                                  0,
                                  (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                      ELSE
                          0
                  END
              ) AS totalPrevAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND ISNULL(pt.Is_Sick_Pay, 0) = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       tcg.G_Hours AS workedhours,
       0 AS rehire,
       CONVERT(DATE, NULL) AS rehireDate,
       CONVERT(BIT, 0) AS isDeleted,
       IIF(YEAR(tcg.Work_Start_Date) < YEAR(GETDATE()), 0, 1) AS isCurrentYear
FROM #test_sick_data_ig t
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = t.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
           AND t.Work_State = tcg.Work_State
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
    JOIN #Sick_Time_Accrual_Rule_H sr
        ON sr.State = tcg.Work_State
           AND sr.Effective_Date <= tcg.Work_Start_Date
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
           AND sr.Rule_Id = t.rule_id
WHERE (
          pt.Is_Sicktime_Accrual = 1
          OR pt.Is_Sick_Pay = 1
      )
      AND ISNULL(sr.City, '') = ''
      AND
      (
          @holdReleaseOn IS NULL
          OR t.Hold_Release_On < @holdReleaseOn
      );

UPDATE t
SET t.rehireDate = Work_Start_Date,
    t.rehire = 1
FROM #tempsickhourdetails_H t
    JOIN #Sick_Time_Accrual_Rule_H sr
        ON sr.Rule_Id = t.Rule_Id
           AND sr.Is_Carry_On_Rehire = 1
           AND sr.Rehired_Days > 0
           AND Days_Gap > sr.Rehired_Days;



DROP TABLE IF EXISTS #rehiredate_H;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate_H
FROM #tempsickhourdetails_H t
WHERE t.rehire = 1
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_H t
    JOIN #rehiredate_H r
        ON r.Client_Id = t.Client_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Rule_Id = t.Rule_Id
           AND t.Work_End_Date < r.rehireDate;
/*
DROP TABLE IF EXISTS #rehiredList2_H;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.Work_End_Date) AS lastWorkedDate
INTO #rehiredList2_H
FROM #tempsickhourdetails_H t
    JOIN #Sick_Time_Accrual_Rule_H sr
        ON sr.Rule_Id = t.Rule_Id
WHERE t.isDeleted = 0
       AND sr.Is_Carry_On_Rehire = 1
           AND sr.Rehired_Days > 0
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id
HAVING DATEDIFF(DAY, MAX(t.Work_End_Date), CONVERT(DATE, CONCAT('01/01/', YEAR(GETDATE())))) > MAX(sr.Rehired_Days);



UPDATE t
SET t.rehireDate = lastWorkedDate,
    t.rehire = 1
FROM #tempsickhourdetails_H t
    JOIN #rehiredList2_H r
        ON r.Rule_Id = t.Rule_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Client_Id = t.Client_Id
	WHERE t.isDeleted=0

DROP TABLE IF EXISTS #rehiredate_H2;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate_H2
FROM #tempsickhourdetails_H t
WHERE t.rehire = 1
      AND t.isDeleted = 0
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_H t
    JOIN #rehiredate_H2 r
        ON r.Client_Id = t.Client_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Rule_Id = t.Rule_Id
           AND t.Work_End_Date <= r.rehireDate
           AND t.isDeleted = 0
	WHERE t.isDeleted=0
*/
DROP TABLE IF EXISTS #tempsickhours_H;
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       t.Rule_Id,
       CONVERT(DECIMAL(18, 6), SUM(t.totalWorkedHours)) AS totalWorkedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalAccruedHours)) AS totalAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalSickTakenHours)) AS totalSickTakenHours,
       SUM(t.totalPrevWorkedHours) AS totalPrevWorkedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevAccruedHours)) AS totalPrevAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevSickTakenHours)) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       SUM(t.workedhours) AS workedhours,
       YEAR(t.Work_Start_Date) AS paidYear,
       ISNULL(t.isCurrentYear, 0) AS isCurrentYear,
       MAX(t.Work_End_Date) AS lastWorkedDate
INTO #tempsickhours_H
FROM #tempsickhourdetails_H t
WHERE t.isDeleted = 0
GROUP BY t.Eor_Employee_Id,
         t.Client_Id,
         t.Rule_Id,
         ISNULL(t.isCurrentYear, 0),
         YEAR(t.Work_Start_Date);

DROP TABLE IF EXISTS #paidYears_H;
CREATE TABLE #paidYears_H
(
    Id INT IDENTITY(1, 1),
    paidyear INT
);

INSERT INTO #paidYears_H
(
    paidyear
)
SELECT DISTINCT
       paidYear
FROM #tempsickhours_H
ORDER BY paidYear;

DECLARE @i INT = 1;
WHILE (@i <= (SELECT COUNT(*)FROM #paidYears_H))
BEGIN

    UPDATE t
    SET t.PYC = tp.PYC
    FROM #tempsickhours_H t
        JOIN #paidYears_H p
            ON p.paidyear = t.paidYear
        JOIN #tempsickhours_H tp
            ON tp.Client_Id = t.Client_Id
               AND tp.Eor_Employee_Id = t.Eor_Employee_Id
               AND tp.Rule_Id = t.Rule_Id
               AND tp.paidYear < t.paidYear
    WHERE p.Id = @i
          AND tp.paidYear = p.paidyear - 1;

    UPDATE t
    SET t.PYC = 0
    FROM #tempsickhours_H t
    WHERE t.PYC IS NULL;

    UPDATE t
    SET t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                      IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalPrevAccruedHours),
                                          IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                              0,
                                              IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalPrevAccruedHours) < 0,
                                                  IIF(t.PYC > t.totalPrevAccruedHours,
                                                      sr.Max_Accrual_Per_Year - t.PYC,
                                                      IIF(t.totalPrevAccruedHours > t.PYC,
                                                          (sr.Max_Accrual_Per_Year - t.PYC),
                                                          t.totalPrevAccruedHours)),
                                                  t.totalPrevAccruedHours)),
                                          t.totalPrevAccruedHours),
                                      t.totalPrevAccruedHours)
    FROM #tempsickhours_H t
        JOIN #paidYears_H p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_H sr
            ON sr.Rule_Id = t.Rule_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    UPDATE t
    SET t.PYC = IIF(sr.Balance_Carry_Over_Cap > 0,
                    IIF(
                        sr.Balance_Carry_Over_Cap > (t.PYC
                                                     + IIF(
                                                           sr.Max_Accrual_Per_Year <= t.PYC
                                                           AND sr.Max_Accrual_Per_Year > 0,
                                                           0,
                                                           IIF(
                                                               sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                                               AND sr.Max_Accrual_Per_Year > 0,
                                                               sr.Max_Accrual_Per_Year,
                                                               IIF(
                                                                   sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours
                                                                                               + t.PYC
                                                                                              )
                                                                   AND sr.Max_Accrual_Per_Year > 0,
                                                                   sr.Max_Accrual_Per_Year - t.PYC,
                                                                   t.totalPrevAccruedHours)))
                                                     - t.totalPrevSickTakenHours
                                                    ),
                        (t.PYC
                         + CONVERT(
                                      DECIMAL(18, 6),
                                      IIF(
                                          sr.Max_Accrual_Per_Year <= t.PYC
                                          AND sr.Max_Accrual_Per_Year > 0,
                                          0,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              sr.Max_Accrual_Per_Year,
                                              IIF(
                                                  sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                                  AND sr.Max_Accrual_Per_Year > 0,
                                                  sr.Max_Accrual_Per_Year - t.PYC,
                                                  t.totalPrevAccruedHours))) - t.totalPrevSickTakenHours
                                  )
                        ),
                        sr.Balance_Carry_Over_Cap),
                    (t.PYC
                     + CONVERT(
                                  DECIMAL(18, 6),
                                  IIF(
                                      sr.Max_Accrual_Per_Year <= t.PYC
                                      AND sr.Max_Accrual_Per_Year > 0,
                                      0,
                                      IIF(
                                          sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                          AND sr.Max_Accrual_Per_Year > 0,
                                          sr.Max_Accrual_Per_Year,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              sr.Max_Accrual_Per_Year - t.PYC,
                                              t.totalPrevAccruedHours))) - t.totalPrevSickTakenHours
                              )
                    )),
        t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                      IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalPrevAccruedHours),
                                          IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                              0,
                                              IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalPrevAccruedHours) < 0,
                                                  IIF(t.PYC > t.totalPrevAccruedHours,
                                                      sr.Max_Accrual_Per_Year - t.PYC,
                                                      IIF(t.totalPrevAccruedHours > t.PYC,
                                                          (sr.Max_Accrual_Per_Year - t.PYC),
                                                          t.totalPrevAccruedHours)),
                                                  t.totalPrevAccruedHours)),
                                          t.totalPrevAccruedHours),
                                      t.totalPrevAccruedHours)
    FROM #tempsickhours_H t
        JOIN #paidYears_H p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_H sr
            ON sr.Rule_Id = t.Rule_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    UPDATE t
    SET t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                      IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalPrevAccruedHours),
                                          IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                              0,
                                              IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalPrevAccruedHours) < 0,
                                                  IIF(t.PYC > t.totalPrevAccruedHours,
                                                      sr.Max_Accrual_Per_Year - t.PYC,
                                                      IIF(t.totalPrevAccruedHours > t.PYC,
                                                          (sr.Max_Accrual_Per_Year - t.PYC),
                                                          t.totalPrevAccruedHours)),
                                                  t.totalPrevAccruedHours)),
                                          t.totalPrevAccruedHours),
                                      t.totalPrevAccruedHours)
    FROM #tempsickhours_H t
        JOIN #paidYears_H p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_H sr
            ON sr.Rule_Id = t.Rule_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    SET @i = @i + 1;
END;

UPDATE t
SET t.totalAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                              IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalAccruedHours),
                                  IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                      0,
                                      IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalAccruedHours) < 0,
                                          IIF(t.PYC > t.totalAccruedHours,
                                              sr.Max_Accrual_Per_Year - t.PYC,
                                              IIF(t.totalAccruedHours > t.PYC,
                                                  (sr.Max_Accrual_Per_Year - t.PYC),
                                                  t.totalAccruedHours)),
                                          t.totalAccruedHours)),
                                  t.totalAccruedHours),
                              t.totalAccruedHours)
FROM #tempsickhours_H t
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
        ON sp.Client_Id = t.Client_Id
           AND sp.Eor_Employee_Id = t.Eor_Employee_Id
           AND sp.rule_id = t.Rule_Id
           AND sp.is_deleted = 0
    JOIN #test_sick_data ts
        ON ts.Employee_Accrual_Id = sp.Employee_Accrual_Id
    JOIN #Sick_Time_Accrual_Rule_H sr
        ON sr.Rule_Id = sp.rule_id
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
    JOIN #paidYears_H p
        ON p.paidyear = t.paidYear
WHERE sr.Max_Accrual_Per_Year > 0
      AND sr.Max_Accrual_Per_Year < (t.totalAccruedHours + t.PYC)
      AND p.paidyear = YEAR(GETDATE());

DROP TABLE IF EXISTS #tempsickhourdetails_C;
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       sr.Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY t.Client_Id,
                                                           t.Eor_Employee_Id,
                                                           sr.Rule_Id --,
                                                                      -- YEAR(t.Pay_Date)
                                              ORDER BY tcg.Work_End_Date
                                             ),
                 tcg.Work_Start_Date
             ) AS Previous_Work_End_Date,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       DATEDIFF(
                   DAY,
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY t.Client_Id,
                                                                       t.Eor_Employee_Id,
                                                                       sr.Rule_Id
                                                          ORDER BY tcg.Work_End_Date
                                                         ),
                             tcg.Work_Start_Date
                         ),
                   tcg.Work_Start_Date
               ) AS Days_Gap,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                              0,
                              IIF(sr.Accrual_Min_Hours = 0,
                                  0,
                                  (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                      ELSE
                          0
                  END
              ) AS totalAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND ISNULL(pt.Is_Sick_Pay, 0) = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalSickTakenHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalPrevWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                              0,
                              IIF(sr.Accrual_Min_Hours = 0,
                                  0,
                                  (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                      ELSE
                          0
                  END
              ) AS totalPrevAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND ISNULL(pt.Is_Sick_Pay, 0) = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       tcg.G_Hours AS workedhours,
       0 AS rehire,
       CONVERT(DATE, NULL) AS rehireDate,
       CONVERT(BIT, 0) AS isDeleted,
       IIF(YEAR(tcg.Work_Start_Date) < YEAR(GETDATE()), 0, 1) AS isCurrentYear
INTO #tempsickhourdetails_C
FROM #test_sick_data_ig t
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = t.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
           AND t.Work_State = tcg.Work_State
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.State = tcg.Work_State
           AND sr.Effective_Date <= tcg.Work_Start_Date
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
           AND sr.Rule_Id = t.rule_id
    JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.State = tcg.Work_State
           AND projloc.Zip
           BETWEEN zip.zip_from AND zip.zip_to
           AND zip.is_deleted = 0
           AND tcg.Work_Start_Date >= zip.effective_date
           AND sr.Rule_Id = zip.sick_rule_id
WHERE (
          pt.Is_Sicktime_Accrual = 1
          OR pt.Is_Sick_Pay = 1
      )
      AND
      (
          zip.Sick_Time_City_Zip_Code_Mapping_Id IS NULL
          OR ISNULL(sr.City, '') = zip.City
      )
      AND
      (
          @holdReleaseOn IS NULL
          OR t.Hold_Release_On >= @holdReleaseOn
      )
      AND t.Hold_Release_On <= @enddate;

INSERT INTO #tempsickhourdetails_C
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       sr.Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY t.Client_Id,
                                                           t.Eor_Employee_Id,
                                                           sr.Rule_Id
                                              ORDER BY t.Pay_Date,
                                                       tcg.Work_End_Date
                                             ),
                 tcg.Work_Start_Date
             ) AS Previous_Work_End_Date,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       DATEDIFF(
                   DAY,
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY t.Client_Id,
                                                                       t.Eor_Employee_Id,
                                                                       sr.Rule_Id
                                                          ORDER BY tcg.Work_End_Date
                                                         ),
                             tcg.Work_Start_Date
                         ),
                   tcg.Work_Start_Date
               ) AS Days_Gap,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                              0,
                              IIF(sr.Accrual_Min_Hours = 0,
                                  0,
                                  (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                      ELSE
                          0
                  END
              ) AS totalAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND ISNULL(pt.Is_Sick_Pay, 0) = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalSickTakenHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalPrevWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                              0,
                              IIF(sr.Accrual_Min_Hours = 0,
                                  0,
                                  (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                      ELSE
                          0
                  END
              ) AS totalPrevAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND ISNULL(pt.Is_Sick_Pay, 0) = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       tcg.G_Hours AS workedhours,
       0 AS rehire,
       CONVERT(DATE, NULL) AS rehireDate,
       CONVERT(BIT, 0) AS isDeleted,
       IIF(YEAR(tcg.Work_Start_Date) < YEAR(GETDATE()), 0, 1) AS isCurrentYear
FROM #test_sick_data_ig t
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = t.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
           AND t.Work_State = tcg.Work_State
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.State = tcg.Work_State
           AND sr.Effective_Date <= tcg.Work_Start_Date
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
           AND sr.Rule_Id = t.rule_id
WHERE (
          pt.Is_Sicktime_Accrual = 1
          OR pt.Is_Sick_Pay = 1
      )
      AND ISNULL(sr.City, '') = ''
      AND
      (
          @holdReleaseOn IS NULL
          OR t.Hold_Release_On >= @holdReleaseOn
      )
      AND t.Hold_Release_On <= @enddate;

UPDATE t
SET t.rehireDate = Work_Start_Date,
    t.rehire = 1
FROM #tempsickhourdetails_C t
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Rule_Id = t.Rule_Id
           AND sr.Is_Carry_On_Rehire = 1
           AND sr.Rehired_Days > 0
           AND Days_Gap > sr.Rehired_Days;



DROP TABLE IF EXISTS #rehiredate_C;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate_C
FROM #tempsickhourdetails_C t
WHERE t.rehire = 1
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_C t
    JOIN #rehiredate_C r
        ON r.Client_Id = t.Client_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Rule_Id = t.Rule_Id
           AND t.Work_End_Date < r.rehireDate;
/*
DROP TABLE IF EXISTS #rehiredList2_C;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.Work_End_Date) AS lastWorkedDate
INTO #rehiredList2_C
FROM #tempsickhourdetails_C t
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Rule_Id = t.Rule_Id
WHERE t.isDeleted = 0
       AND sr.Is_Carry_On_Rehire = 1
           AND sr.Rehired_Days > 0
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id
HAVING DATEDIFF(DAY, MAX(t.Work_End_Date), CONVERT(DATE, CONCAT('01/01/', YEAR(GETDATE())))) > MAX(sr.Rehired_Days);

UPDATE t
SET t.rehireDate = lastWorkedDate,
    t.rehire = 1
FROM #tempsickhourdetails_C t
    JOIN #rehiredList2_C r
        ON r.Rule_Id = t.Rule_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Client_Id = t.Client_Id
	WHERE t.isDeleted=0

DROP TABLE IF EXISTS #rehiredate_C2;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate_C2
FROM #tempsickhourdetails_C t
WHERE t.rehire = 1
      AND t.isDeleted = 0
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_C t
    JOIN #rehiredate_C2 r
        ON r.Client_Id = t.Client_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Rule_Id = t.Rule_Id
           AND t.Work_End_Date <= r.rehireDate
           AND t.isDeleted = 0
	WHERE t.isDeleted=0
*/
DROP TABLE IF EXISTS #tempsickhours_C;
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       t.Rule_Id,
       CONVERT(DECIMAL(18, 6), SUM(t.totalWorkedHours)) AS totalWorkedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalAccruedHours)) AS totalAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalSickTakenHours)) AS totalSickTakenHours,
       SUM(t.totalPrevWorkedHours) AS totalPrevWorkedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevAccruedHours)) AS totalPrevAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevSickTakenHours)) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       SUM(t.workedhours) AS workedhours,
       YEAR(t.Work_Start_Date) AS paidYear,
       ISNULL(t.isCurrentYear, 0) AS isCurrentYear,
       MAX(t.Work_End_Date) AS lastWorkedDate
INTO #tempsickhours_C
FROM #tempsickhourdetails_C t
WHERE t.isDeleted = 0
GROUP BY t.Eor_Employee_Id,
         t.Client_Id,
         t.Rule_Id,
         ISNULL(t.isCurrentYear, 0),
         YEAR(t.Work_Start_Date);

DROP TABLE IF EXISTS #tempsickhours_Rehire;
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       t.Rule_Id,
       YEAR(t.Work_Start_Date) AS paidYear,
       0 AS totalWorkedHours,
       0 AS totalAccruedHours,
       0 AS totalSickTakenHours,
       0 AS totalPrevAccruedHours,
       0 AS totalPrevSickTakenHours,
       0 AS PYC,
       0 AS workedhours,
       ISNULL(t.isCurrentYear, 0) AS isCurrentYear
INTO #tempsickhours_Rehire
FROM #tempsickhourdetails_H t
WHERE NOT EXISTS
(
    SELECT 1
    FROM #tempsickhours_H th
    WHERE t.Eor_Employee_Id = th.Eor_Employee_Id
          AND t.Client_Id = th.Client_Id
          AND t.Rule_Id = th.Rule_Id
)
GROUP BY t.Eor_Employee_Id,
         t.Client_Id,
         t.Rule_Id,
         ISNULL(t.isCurrentYear, 0),
         YEAR(t.Work_Start_Date);

DROP TABLE IF EXISTS #paidYears_C;
CREATE TABLE #paidYears_C
(
    Id INT IDENTITY(1, 1),
    paidyear INT
);

INSERT INTO #paidYears_C
(
    paidyear
)
SELECT DISTINCT
       paidYear
FROM #tempsickhours_C
ORDER BY paidYear;

DECLARE @j INT = 1;
WHILE (@j <= (SELECT COUNT(*)FROM #paidYears_C))
BEGIN

    UPDATE t
    SET t.PYC = tp.PYC
    FROM #tempsickhours_C t
        JOIN #paidYears_C p
            ON p.paidyear = t.paidYear
        JOIN #tempsickhours_C tp
            ON tp.Client_Id = t.Client_Id
               AND tp.Eor_Employee_Id = t.Eor_Employee_Id
               AND tp.Rule_Id = t.Rule_Id
               AND tp.paidYear < t.paidYear
    WHERE p.Id = @j
          AND tp.paidYear = p.paidyear - 1;

    UPDATE t
    SET t.PYC = 0
    FROM #tempsickhours_C t
    WHERE t.PYC IS NULL;

    UPDATE t
    SET t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                      IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalPrevAccruedHours),
                                          IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                              0,
                                              IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalPrevAccruedHours) < 0,
                                                  IIF(t.PYC > t.totalPrevAccruedHours,
                                                      sr.Max_Accrual_Per_Year - t.PYC,
                                                      IIF(t.totalPrevAccruedHours > t.PYC,
                                                          (sr.Max_Accrual_Per_Year - t.PYC),
                                                          t.totalPrevAccruedHours)),
                                                  t.totalPrevAccruedHours)),
                                          t.totalPrevAccruedHours),
                                      t.totalPrevAccruedHours)
    FROM #tempsickhours_C t
        JOIN #paidYears_C p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_C sr
            ON sr.Rule_Id = t.Rule_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @j;

    UPDATE t
    SET t.PYC = IIF(sr.Balance_Carry_Over_Cap > 0,
                    IIF(
                        sr.Balance_Carry_Over_Cap > (t.PYC
                                                     + IIF(
                                                           sr.Max_Accrual_Per_Year <= t.PYC
                                                           AND sr.Max_Accrual_Per_Year > 0,
                                                           0,
                                                           IIF(
                                                               sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                                               AND sr.Max_Accrual_Per_Year > 0,
                                                               sr.Max_Accrual_Per_Year,
                                                               IIF(
                                                                   sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours
                                                                                               + t.PYC
                                                                                              )
                                                                   AND sr.Max_Accrual_Per_Year > 0,
                                                                   sr.Max_Accrual_Per_Year - t.PYC,
                                                                   t.totalPrevAccruedHours)))
                                                     - t.totalPrevSickTakenHours
                                                    ),
                        (t.PYC
                         + CONVERT(
                                      DECIMAL(18, 6),
                                      IIF(
                                          sr.Max_Accrual_Per_Year <= t.PYC
                                          AND sr.Max_Accrual_Per_Year > 0,
                                          0,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              sr.Max_Accrual_Per_Year,
                                              IIF(
                                                  sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                                  AND sr.Max_Accrual_Per_Year > 0,
                                                  sr.Max_Accrual_Per_Year - t.PYC,
                                                  t.totalPrevAccruedHours))) - t.totalPrevSickTakenHours
                                  )
                        ),
                        sr.Balance_Carry_Over_Cap),
                    (t.PYC
                     + CONVERT(
                                  DECIMAL(18, 6),
                                  IIF(
                                      sr.Max_Accrual_Per_Year <= t.PYC
                                      AND sr.Max_Accrual_Per_Year > 0,
                                      0,
                                      IIF(
                                          sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                          AND sr.Max_Accrual_Per_Year > 0,
                                          sr.Max_Accrual_Per_Year,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              sr.Max_Accrual_Per_Year - t.PYC,
                                              t.totalPrevAccruedHours))) - t.totalPrevSickTakenHours
                              )
                    )),
        t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                      IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalPrevAccruedHours),
                                          IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                              0,
                                              IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalPrevAccruedHours) < 0,
                                                  IIF(t.PYC > t.totalPrevAccruedHours,
                                                      sr.Max_Accrual_Per_Year - t.PYC,
                                                      IIF(t.totalPrevAccruedHours > t.PYC,
                                                          (sr.Max_Accrual_Per_Year - t.PYC),
                                                          t.totalPrevAccruedHours)),
                                                  t.totalPrevAccruedHours)),
                                          t.totalPrevAccruedHours),
                                      t.totalPrevAccruedHours)
    FROM #tempsickhours_C t
        JOIN #paidYears_C p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_C sr
            ON sr.Rule_Id = t.Rule_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @j;

    UPDATE t
    SET t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                      IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalPrevAccruedHours),
                                          IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                              0,
                                              IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalPrevAccruedHours) < 0,
                                                  IIF(t.PYC > t.totalPrevAccruedHours,
                                                      sr.Max_Accrual_Per_Year - t.PYC,
                                                      IIF(t.totalPrevAccruedHours > t.PYC,
                                                          (sr.Max_Accrual_Per_Year - t.PYC),
                                                          t.totalPrevAccruedHours)),
                                                  t.totalPrevAccruedHours)),
                                          t.totalPrevAccruedHours),
                                      t.totalPrevAccruedHours)
    FROM #tempsickhours_C t
        JOIN #paidYears_C p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_C sr
            ON sr.Rule_Id = t.Rule_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @j;

    SET @j = @j + 1;
END;

UPDATE t
SET t.totalAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                              IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalAccruedHours),
                                  IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                      0,
                                      IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalAccruedHours) < 0,
                                          IIF(t.PYC > t.totalAccruedHours,
                                              sr.Max_Accrual_Per_Year - t.PYC,
                                              IIF(t.totalAccruedHours > t.PYC,
                                                  (sr.Max_Accrual_Per_Year - t.PYC),
                                                  t.totalAccruedHours)),
                                          t.totalAccruedHours)),
                                  t.totalAccruedHours),
                              t.totalAccruedHours)
FROM #tempsickhours_C t
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
        ON sp.Client_Id = t.Client_Id
           AND sp.Eor_Employee_Id = t.Eor_Employee_Id
           AND sp.rule_id = t.Rule_Id
           AND sp.is_deleted = 0
    JOIN #test_sick_data ts
        ON ts.Employee_Accrual_Id = sp.Employee_Accrual_Id
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Rule_Id = sp.rule_id
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
    JOIN #paidYears_C p
        ON p.paidyear = t.paidYear
WHERE sr.Max_Accrual_Per_Year > 0
      AND sr.Max_Accrual_Per_Year < (t.totalAccruedHours + t.PYC)
      AND p.paidyear = YEAR(GETDATE());



--SELECT c.*,h.*
UPDATE c
SET c.PYC = IIF(sr.Balance_Carry_Over_Cap > 0,
                IIF(sr.Balance_Carry_Over_Cap < (c.PYC + h.PYC), sr.Balance_Carry_Over_Cap, (c.PYC + h.PYC)),
                c.PYC + h.PYC)
FROM #tempsickhours_C c
    JOIN #tempsickhours_H h
        ON h.Rule_Id = c.Rule_Id
           AND h.Eor_Employee_Id = c.Eor_Employee_Id
           AND h.Client_Id = c.Client_Id
    JOIN
    (
        SELECT Eor_Employee_Id,
               MAX(paidYear) AS paidYear,
               Rule_Id,
               Client_Id
        FROM #tempsickhours_H
        GROUP BY Eor_Employee_Id,
                 Rule_Id,
                 Client_Id
    ) maxhistory
        ON maxhistory.Client_Id = h.Client_Id
           AND maxhistory.Eor_Employee_Id = h.Eor_Employee_Id
           AND maxhistory.Rule_Id = h.Rule_Id
           AND maxhistory.paidYear = h.paidYear
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Rule_Id = c.Rule_Id
WHERE c.isCurrentYear = 1;

UPDATE c
SET c.totalAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                              IIF(sr.Max_Accrual_Per_Year < (c.PYC + c.totalAccruedHours),
                                  IIF(sr.Max_Accrual_Per_Year <= c.PYC,
                                      0,
                                      IIF(sr.Max_Accrual_Per_Year - (c.PYC + c.totalAccruedHours) < 0,
                                          IIF(c.PYC > c.totalAccruedHours,
                                              sr.Max_Accrual_Per_Year - c.PYC,
                                              IIF(c.totalAccruedHours > c.PYC,
                                                  (sr.Max_Accrual_Per_Year - c.PYC),
                                                  c.totalAccruedHours)),
                                          c.totalAccruedHours)),
                                  c.totalAccruedHours),
                              c.totalAccruedHours)
FROM #tempsickhours_C c
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Rule_Id = c.Rule_Id
WHERE c.isCurrentYear = 1;


DROP TABLE IF EXISTS #missingcurrentemployees;
SELECT h.Eor_Employee_Id,
       h.Client_Id,
       h.Rule_Id,
       MAX(h.paidYear) AS paidyear
INTO #missingcurrentemployees
FROM #tempsickhours_H h
WHERE NOT EXISTS
(
    SELECT 1
    FROM #tempsickhours_C c
    WHERE h.Eor_Employee_Id = c.Eor_Employee_Id
          AND h.Client_Id = c.Client_Id
          AND h.Rule_Id = c.Rule_Id
)
GROUP BY h.Eor_Employee_Id,
         h.Client_Id,
         h.Rule_Id;

INSERT INTO #tempsickhours_C
(
    Eor_Employee_Id,
    Client_Id,
    Rule_Id,
    paidYear,
    totalWorkedHours,
    totalAccruedHours,
    totalSickTakenHours,
    totalPrevAccruedHours,
    totalPrevSickTakenHours,
    PYC,
    workedhours,
    isCurrentYear
)
SELECT h.Eor_Employee_Id,
       h.Client_Id,
       h.Rule_Id,
       h.paidYear,
       h.totalWorkedHours,
       h.totalAccruedHours,
       h.totalSickTakenHours,
       h.totalPrevAccruedHours,
       h.totalPrevSickTakenHours,
       h.PYC,
       h.workedhours,
       1 AS isCurrentYear
FROM #tempsickhours_H h
    JOIN #missingcurrentemployees m
        ON m.Client_Id = h.Client_Id
           AND m.Eor_Employee_Id = h.Eor_Employee_Id
           AND m.paidyear = h.paidYear
           AND m.Rule_Id = h.Rule_Id
WHERE NOT EXISTS
(
    SELECT 1
    FROM #tempsickhours_C c
    WHERE h.Eor_Employee_Id = c.Eor_Employee_Id
          AND h.Client_Id = c.Client_Id
          AND h.Rule_Id = c.Rule_Id
);


DROP TABLE IF EXISTS #missingrehireemployees;
SELECT h.Eor_Employee_Id,
       h.Client_Id,
       h.Rule_Id,
       MAX(h.paidYear) AS paidyear
INTO #missingrehireemployees
FROM #tempsickhours_Rehire h
WHERE NOT EXISTS
(
    SELECT 1
    FROM #tempsickhours_C c
    WHERE h.Eor_Employee_Id = c.Eor_Employee_Id
          AND h.Client_Id = c.Client_Id
          AND h.Rule_Id = c.Rule_Id
)
GROUP BY h.Eor_Employee_Id,
         h.Client_Id,
         h.Rule_Id;

INSERT INTO #tempsickhours_C
(
    Eor_Employee_Id,
    Client_Id,
    Rule_Id,
    paidYear,
    totalWorkedHours,
    totalAccruedHours,
    totalSickTakenHours,
    totalPrevAccruedHours,
    totalPrevSickTakenHours,
    PYC,
    workedhours,
    isCurrentYear
)
SELECT h.Eor_Employee_Id,
       h.Client_Id,
       h.Rule_Id,
       h.paidYear,
       h.totalWorkedHours,
       h.totalAccruedHours,
       h.totalSickTakenHours,
       h.totalPrevAccruedHours,
       h.totalPrevSickTakenHours,
       h.PYC,
       h.workedhours,
       1 AS isCurrentYear
FROM #tempsickhours_Rehire h
    JOIN #missingrehireemployees m
        ON m.Client_Id = h.Client_Id
           AND m.Eor_Employee_Id = h.Eor_Employee_Id
           AND m.paidyear = h.paidYear
           AND m.Rule_Id = h.Rule_Id
WHERE NOT EXISTS
(
    SELECT 1
    FROM #tempsickhours_C c
    WHERE h.Eor_Employee_Id = c.Eor_Employee_Id
          AND h.Client_Id = c.Client_Id
          AND h.Rule_Id = c.Rule_Id
);

DROP TABLE IF EXISTS #maxpaidyear_C;
SELECT Client_Id,
       Eor_Employee_Id,
       Rule_Id,
       MAX(paidYear) AS paidYear
INTO #maxpaidyear_C
FROM #tempsickhours_C
GROUP BY Client_Id,
         Eor_Employee_Id,
         Rule_Id;

SELECT cl.Client_Name,
       cl.Am_Customer_Num,
       sr.Rule_Name,
       em.First_Name,
       em.Last_Name,
       RIGHT(em.SSN, 4) AS last4ssn,
       sr.State,
       sr.City,
       t.paidYear,
       t.lastWorkedDate,
       sp.Employee_Accrual_Id,
       sp.Client_Id,
       sp.Eor_Employee_Id,
       sp.rule_id,
       t.totalWorkedHours,
       sp.Total_Worked_Hours,
       t.totalAccruedHours,
       sp.Total_Sick_Time_Availble,
       t.totalSickTakenHours,
       sp.Total_Sick_Time_Taken,
       t.PYC,
       sp.prev_year_sick_time_available,
       sr.Max_Accrual_Per_Year,
       sr.Balance_Carry_Over_Cap,
       sr.Is_Balance_Carry_Over,
       sp.Rehire_Date,
       '--"Total PYC: "' + CONVERT(VARCHAR(100), sp.prev_year_sick_time_available) + CHAR(10)
       + ' UPDATE sp SET sp.prev_year_sick_time_available=' + CONVERT(VARCHAR(100), t.PYC)
       + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
       + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
       + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Rule_Id) + CHAR(10) + 'GO' AS pychoursdiff,
       '--"Total Worked Hours: "' + CONVERT(VARCHAR(100), sp.Total_Worked_Hours) + CHAR(10)
       + ' UPDATE sp SET sp.Total_Worked_Hours=' + CONVERT(VARCHAR(100), t.totalWorkedHours)
       + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
       + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
       + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Rule_Id) + CHAR(10) + 'GO' AS workedhoursdiff,
       '--"Total Accrued Hours: "' + CONVERT(VARCHAR(100), sp.Total_Sick_Time_Availble) + CHAR(10)
       + ' UPDATE sp SET sp.Total_Sick_Time_Availble=' + CONVERT(VARCHAR(100), t.totalAccruedHours)
       + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
       + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
       + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Rule_Id) + CHAR(10) + 'GO' AS AccruedHoursDiff,
       '--"Total Taken Hours: "' + CONVERT(VARCHAR(100), sp.Total_Sick_Time_Taken) + CHAR(10)
       + ' UPDATE sp SET sp.Total_Sick_Time_Taken=' + CONVERT(VARCHAR(100), t.totalSickTakenHours)
       + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
       + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
       + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Rule_Id) + CHAR(10) + 'GO' AS takenhoursdiff
FROM #tempsickhours_C t
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
        ON sp.Client_Id = t.Client_Id
           AND sp.Eor_Employee_Id = t.Eor_Employee_Id
           AND sp.rule_id = t.Rule_Id
           AND sp.is_deleted = 0
    JOIN #test_sick_data ts
        ON ts.Employee_Accrual_Id = sp.Employee_Accrual_Id
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Rule_Id = sp.rule_id
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
    JOIN #maxpaidyear_C mp
        ON mp.Client_Id = t.Client_Id
           AND mp.Eor_Employee_Id = t.Eor_Employee_Id
           AND mp.Rule_Id = t.Rule_Id
           AND mp.paidYear = t.paidYear
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = t.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = t.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
WHERE (
          (
              sp.Total_Worked_Hours != t.totalWorkedHours
              AND
              (
                  (sp.Total_Worked_Hours - t.totalWorkedHours) > 0.1
                  OR (t.totalWorkedHours - sp.Total_Worked_Hours) > 0.1
              )
          )
          OR
          (
              sp.Total_Sick_Time_Availble != t.totalAccruedHours
              AND
              (
                  (sp.Total_Sick_Time_Availble - t.totalAccruedHours) > 0.1
                  OR (t.totalAccruedHours - sp.Total_Sick_Time_Availble) > 0.1
              )
          )
          OR
          (
              sp.Total_Sick_Time_Taken != t.totalSickTakenHours
              AND
              (
                  (sp.Total_Sick_Time_Taken - t.totalSickTakenHours) > 0.1
                  OR (t.totalSickTakenHours - sp.Total_Sick_Time_Taken) > 0.1
              )
          )
          OR
          (
              t.PYC != sp.prev_year_sick_time_available
              AND
              (
                  (sp.prev_year_sick_time_available - t.PYC) > 0.1
                  OR (t.PYC - sp.prev_year_sick_time_available) > 0.1
              )
              AND
              (
                  sr.Is_Carry_On_Rehire = 0
                  OR sr.Rehired_Days > DATEDIFF(DAY, t.lastWorkedDate, @enddate)
              )
          )
      );
	  /*
SELECT sr.Rule_Id,sr.Rule_Name,COUNT(*) AS c
FROM #tempsickhours_C t
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
        ON sp.Client_Id = t.Client_Id
           AND sp.Eor_Employee_Id = t.Eor_Employee_Id
           AND sp.rule_id = t.Rule_Id
           AND sp.is_deleted = 0
    JOIN #test_sick_data ts
        ON ts.Employee_Accrual_Id = sp.Employee_Accrual_Id
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Rule_Id = sp.rule_id
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
    JOIN #maxpaidyear_C mp
        ON mp.Client_Id = t.Client_Id
           AND mp.Eor_Employee_Id = t.Eor_Employee_Id
           AND mp.Rule_Id = t.Rule_Id
           AND mp.paidYear = t.paidYear
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = t.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = t.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
WHERE (
          (
              sp.Total_Worked_Hours != t.totalWorkedHours
              AND
              (
                  (sp.Total_Worked_Hours - t.totalWorkedHours) > 0.1
                  OR (t.totalWorkedHours - sp.Total_Worked_Hours) > 0.1
              )
          )
          OR
          (
              sp.Total_Sick_Time_Availble != t.totalAccruedHours
              AND
              (
                  (sp.Total_Sick_Time_Availble - t.totalAccruedHours) > 0.1
                  OR (t.totalAccruedHours - sp.Total_Sick_Time_Availble) > 0.1
              )
          )
          OR
          (
              sp.Total_Sick_Time_Taken != t.totalSickTakenHours
              AND
              (
                  (sp.Total_Sick_Time_Taken - t.totalSickTakenHours) > 0.1
                  OR (t.totalSickTakenHours - sp.Total_Sick_Time_Taken) > 0.1
              )
          )
          OR
          (
              t.PYC != sp.prev_year_sick_time_available
              AND
              (
                  (sp.prev_year_sick_time_available - t.PYC) > 0.1
                  OR (t.PYC - sp.prev_year_sick_time_available) > 0.1
              )
              AND
              (
                  sr.Is_Carry_On_Rehire = 0
                  OR sr.Rehired_Days < DATEDIFF(DAY, t.lastWorkedDate, @enddate)
              )
          )
      )
	  GROUP BY sr.Rule_Id,sr.Rule_Name
	  ORDER BY c DESC
	  */

--SELECT *
--FROM #tempsickhours_H
--SELECT *
--FROM #tempsickhours_C

----SELECT *
----FROM #tempsickhourdetails_C

--SELECT *
--from CapsPay.Sick_Time_Accrual_Processed_History_Data
--WHERE Eor_Employee_Id=@eoremployeeid AND rule_id=@ruleid
--ORDER BY Processeed_History_Id desc