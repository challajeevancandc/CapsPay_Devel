DROP TABLE IF EXISTS #704;
SELECT ig.Client_Id,
       ps.Eor_Employee_Id,
       CASE
           WHEN schde.Description LIKE '%exempt%'
                OR ig.Eor_Id = 3 THEN
               1
           ELSE
               0
       END AS isexempt,
       tcg.Work_State,
       SUM(tcg.G_Hours) AS sick_taken_hours,
       map.City
INTO #704
FROM CapsPay.Pr_Pay_Type pay
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Pay_Type_Id = pay.Pay_Type_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = ig.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Cl_Client CL
        ON CL.Client_Id = ig.Client_Id
           AND CL.Is_Deleted = 0
    JOIN CapsPay.Hg_Schedule_Occupation schde
        ON schde.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
           AND schde.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location loc
        ON loc.Project_Location_Id = tcg.Project_Location_Id
           AND loc.Is_Deleted = 0
    LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH (NOLOCK)
        ON map.State = loc.State
           AND loc.Zip
           BETWEEN map.zip_from AND map.zip_to
           AND (tcg.Work_Start_Date >= map.effective_date)
           AND map.is_deleted = 0
WHERE pay.Is_Deleted = 0
      AND pay.Pay_Type IN ( '704' ) --, 'sick1' )
      AND YEAR(ps.Pay_Date) = '2023'
      AND YEAR(tcg.Work_Start_Date) = '2023'
      AND ig.Is_Sent_To_Accounting = 1
      AND CL.Client_Sick_Time_Pool_Id IS NULL
GROUP BY ig.Client_Id,
         ps.Eor_Employee_Id,
         tcg.Work_State,
         map.City,
         CASE
             WHEN schde.Description LIKE '%exempt%'
                  OR ig.Eor_Id = 3 THEN
                 1
             ELSE
                 0
         END;



DROP TABLE IF EXISTS #sick1;
SELECT ig.Client_Id,
       ps.Eor_Employee_Id,
       pay.Pay_Type,
       CASE
           WHEN schde.Description LIKE '%exempt%'
                OR ig.Eor_Id = 3 THEN
               1
           ELSE
               0
       END AS isexempt,
       tcg.Work_State,
       SUM(tcg.G_Hours) AS sick_taken_hours,
       map.City
INTO #sick1
FROM CapsPay.Pr_Pay_Type pay
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Pay_Type_Id = pay.Pay_Type_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = ig.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Cl_Client CL
        ON CL.Client_Id = ig.Client_Id
           AND CL.Is_Deleted = 0
    JOIN CapsPay.Hg_Schedule_Occupation schde
        ON schde.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
           AND schde.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location loc
        ON loc.Project_Location_Id = tcg.Project_Location_Id
           AND loc.Is_Deleted = 0
    LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping map WITH (NOLOCK)
        ON map.State = loc.State
           AND loc.Zip
           BETWEEN map.zip_from AND map.zip_to
           AND (tcg.Work_Start_Date >= map.effective_date)
           AND map.is_deleted = 0
WHERE pay.Is_Deleted = 0
      --AND tch.Eor_Employee_Id = 1887990
      AND pay.Pay_Type IN ( 'SICK1' ) --, 'sick1' )
      AND YEAR(ps.Pay_Date) = '2023'
      AND CL.Client_Sick_Time_Pool_Id IS NULL
      AND ig.Is_Sent_To_Accounting = 1
GROUP BY ig.Client_Id,
         pay.Pay_Type,
         ps.Eor_Employee_Id,
         tcg.Work_State,
         map.City,
         CASE
             WHEN schde.Description LIKE '%exempt%'
                  OR ig.Eor_Id = 3 THEN
                 1
             ELSE
                 0
         END;

UPDATE SP
SET SP.Total_Worked_Hours = SP.Total_Worked_Hours - #704.sick_taken_hours,
    SP.Total_Sick_Time_Taken = SP.Total_Sick_Time_Taken + sick_taken_hours
FROM #704
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data SP
        ON SP.Client_Id = #704.Client_Id
           AND SP.Eor_Employee_Id = #704.Eor_Employee_Id
           AND SP.Work_State = #704.Work_State
           AND SP.City = #704.City;



UPDATE SP
SET SP.Total_Worked_Hours = SP.Total_Worked_Hours - #sick1.sick_taken_hours,
    SP.Total_Sick_Time_Taken = SP.Total_Sick_Time_Taken + #sick1.sick_taken_hours
FROM #sick1
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data SP
        ON SP.Client_Id = #sick1.Client_Id
           AND SP.Eor_Employee_Id = #sick1.Eor_Employee_Id
           AND SP.Work_State = #sick1.Work_State
           AND SP.City = #sick1.City;


INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data
(
    Client_Sick_Time_Pool_Id,
    Eor_Employee_Id,
    Work_State,
    City,
    Total_Worked_Hours,
    Total_Sick_Time_Availble,
    Total_Sick_Time_Taken,
    Last_Worked_Date,
    Last_Paid_Date,
    Rehire_Date,
    Last_Run_Date,
    Num_Worked_Days,
    Is_Eligible,
    prev_year_sick_time_available,
    partial_hours,
    rule_id,
    is_deleted,
    processed_week_number,
    All_Years_Worked_Hours,
    First_Worked_Date
)
SELECT Client_Sick_Time_Pool_Id,
       Eor_Employee_Id,
       Work_State,
       City,
       Total_Worked_Hours,
       Total_Sick_Time_Availble,
       Total_Sick_Time_Taken,
       Last_Worked_Date,
       Last_Paid_Date,
       Rehire_Date,
       Last_Run_Date,
       Num_Worked_Days,
       Is_Eligible,
       prev_year_sick_time_available,
       partial_hours,
       rule_id,
       is_deleted,
       processed_week_number,
       All_Years_Worked_Hours,
       First_Worked_Date
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data
WHERE Last_Run_Date = CONVERT(DATE, GETDATE());



