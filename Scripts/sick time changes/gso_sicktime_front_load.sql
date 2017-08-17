SELECT distinct ig.Client_Id, sheet.Eor_Employee_Id 
INTO #zz_gso_client_sick_time
FROM CapsPay.Pr_Invoice_Group ig
INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Invoice_Group_Id = ig.Invoice_Group_Id
WHERE ig.Is_Deleted = 0 AND sheet.Is_Deleted = 0
AND YEAR(ig.Pay_Date) = 2016 
AND ig.Client_Id IN (
SELECT Client_Id FROM CapsPay.Cl_Client
WHERE Is_Deleted = 0 
AND (Client_Id = 9551 OR  Client_Parent_Id = 9551)
);


INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data
        ( Client_Id,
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
          rule_id
        )
SELECT t1.Client_Id,
          t1.Eor_Employee_Id,
          'CA' AS Work_State,
          '' AS City,
          0 AS Total_Worked_Hours,
          24 AS Total_Sick_Time_Availble,
          0 AS Total_Sick_Time_Taken,
          '2017-01-01' AS Last_Worked_Date,
          '2017-01-01' AS Last_Paid_Date,
          NULL AS Rehire_Date,
          '2017-01-01' AS Last_Run_Date,
          0 AS Num_Worked_Days,
          1 AS Is_Eligible,
          0 AS prev_year_sick_time_available,
          0 AS partial_hours,
          1 AS rule_id
FROM #zz_gso_client_sick_time t1;



INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
        ( Client_Id,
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
          rule_id
        )
SELECT t1.Client_Id,
          t1.Eor_Employee_Id,
          'CA' AS Work_State,
          '' AS City,
          0 AS Total_Worked_Hours,
          24 AS Total_Sick_Time_Availble,
          0 AS Total_Sick_Time_Taken,
          '2017-01-01' AS Last_Worked_Date,
          '2017-01-01' AS Last_Paid_Date,
          NULL AS Rehire_Date,
          '2017-01-01' AS Last_Run_Date,
          0 AS Num_Worked_Days,
          1 AS Is_Eligible,
          0 AS prev_year_sick_time_available,
          0 AS partial_hours,
          1 AS rule_id
FROM #zz_gso_client_sick_time t1