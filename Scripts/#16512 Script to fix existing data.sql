
DROP TABLE IF EXISTS #affectedlistdetails;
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
	   pay.Pay_Type,
	   tcg.Timecard_Gross_Id,
       tcg.G_Hours AS sick_taken_hours,
                 CASE
                   WHEN EXISTS(SELECT 1
                               FROM   CapsPay.Sick_Time_Accrual_Rule sickRule
							   LEFT JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping sickzip ON sickzip.sick_rule_id=sickRule.rule_id 
							   AND sickzip.is_deleted=0
							   LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule csr ON csr.Sick_Time_Rule_Id = sickRule.Rule_Id
							   AND csr.Is_Deleted=0 AND csr.Is_Active=1
                               WHERE  sickRule.state = tcg.work_state
                                      AND sickRule.is_deleted = 0
                                      AND sickrule.is_active = 1
                                      AND (sickzip.Sick_Time_City_Zip_Code_Mapping_Id IS NULL OR sickRule.city = COALESCE(map.city, ''))
                                      AND ( (cl.client_id = csr.client_id
                                                AND csr.Client_Sick_Time_Accrual_Rule_Id IS NOT NULL) -- Client sick rule
												OR csr.Client_Sick_Time_Accrual_Rule_Id IS NULL)
                                      AND tcg.work_start_date >= sickRule.effective_date) THEN
                     tcg.G_Hours
                   ELSE
                     0
                 END AS worked_hours,
                 COALESCE(map.city, '') AS city
INTO #affectedlistdetails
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
      AND pay.Pay_Type IN ( '704','sick1' )
      AND YEAR(ps.Pay_Date) = '2023'
      AND YEAR(tcg.Work_Start_Date) = '2023'
      AND ig.Is_Sent_To_Accounting = 1
	  AND ig.Pay_Date<='06/04/2023'
	  AND tch.Is_Sick_Time_Processed=1
	  AND EXISTS(SELECT 1
	  FROM CapsPay.Sick_Time_Accrual_Rule sr
	  WHERE sr.Is_Deleted=0 AND sr.Is_Active=1
	  AND sr.State=tcg.Work_State)

	  DROP TABLE IF EXISTS #affectedlist;
	  SELECT Client_Id,Eor_Employee_Id,SUM(worked_hours) AS sick_taken_hours,Work_State,city
	  INTO #affectedlist
	  FROM #affectedlistdetails
	  --WHERE sick_taken_hours!=worked_hours
	  GROUP BY Client_Id,Eor_Employee_Id,Work_State,city

	  INSERT INTO #affectedlist(Client_Id, Eor_Employee_Id,sick_taken_hours, Work_State,city)
	  SELECT Client_Id,Eor_Employee_Id,SUM(sick_taken_hours) AS sick_taken_hours,Work_State,sr.city
	  FROM #affectedlist a
	  JOIN CapsPay.Sick_Time_Accrual_Rule sr
	  ON a.Work_State=sr.State AND sr.Is_Deleted=0 AND sr.Is_Active=1
	  WHERE ISNULL(sr.City,'')=''
	  AND ISNULL(a.city,'')!=''
	  --AND Eor_Employee_Id=1652798
	  GROUP BY Client_Id,Eor_Employee_Id,Work_State,sr.City




SELECT RIGHT(empm.SSN,4) AS last4SSN,empm.First_Name,empm.Last_Name,sp.Eor_Employee_Id,cl.Am_Customer_Num,a.Work_State,a.city,SP.rule_id,sp.Total_Worked_Hours,SP.Total_Sick_Time_Availble,SP.Total_Sick_Time_Taken,SP.prev_year_sick_time_available,a.sick_taken_hours AS additionSickTaken,SP.Total_Sick_Time_Taken + a.sick_taken_hours AS updatedSickTaken,(SP.Total_Sick_Time_Availble+SP.prev_year_sick_time_available)-SP.Total_Sick_Time_Taken AS currentAvailable,
((SP.Total_Sick_Time_Availble+SP.prev_year_sick_time_available)-SP.Total_Sick_Time_Taken)-a.sick_taken_hours AS updatedAvailable
FROM #affectedlist a
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data SP
        ON SP.Client_Id = a.Client_Id
           AND SP.Eor_Employee_Id = a.Eor_Employee_Id
           AND SP.Work_State = a.Work_State
           AND SP.City = a.City
		JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = SP.Eor_Employee_Id
		JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
		JOIN CapsPay.Cl_Client cl ON cl.Client_Id = SP.Client_Id
		JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id=sp.rule_id
		AND sr.Rule_Id NOT IN (45,42,29,30,27,28);




UPDATE SP
SET SP.Total_Sick_Time_Taken = SP.Total_Sick_Time_Taken + a.sick_taken_hours,
SP.Last_Run_Date=GETDATE()
FROM #affectedlist a
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data SP
        ON SP.Client_Id = a.Client_Id
           AND SP.Eor_Employee_Id = a.Eor_Employee_Id
           AND SP.Work_State = a.Work_State
           AND SP.City = a.City
		JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id=sp.rule_id
		AND sr.Rule_Id NOT IN (45,42,29,30,27,28);

INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data(Client_Id, Eor_Employee_Id, Work_State, City, Total_Worked_Hours, Total_Sick_Time_Availble, Total_Sick_Time_Taken, Last_Worked_Date, Last_Paid_Date, Rehire_Date, Last_Run_Date, Num_Worked_Days, Is_Eligible, prev_year_sick_time_available, partial_hours, rule_id, is_deleted, processed_week_number, All_Years_Worked_Hours, First_Worked_Date, Am_Customer_Num, Is_Covid_Sick_Time, Pay_Type_Id, Employee_Work_Type, Verbiage)

SELECT Client_Id, Eor_Employee_Id, Work_State, City, Total_Worked_Hours, Total_Sick_Time_Availble, Total_Sick_Time_Taken, Last_Worked_Date, Last_Paid_Date, Rehire_Date, Last_Run_Date, Num_Worked_Days, Is_Eligible, prev_year_sick_time_available, partial_hours, rule_id, is_deleted, processed_week_number, All_Years_Worked_Hours, First_Worked_Date, Am_Customer_Num, Is_Covid_Sick_Time, Pay_Type_Id, Employee_Work_Type, Verbiage
FROM CapsPay.Sick_Time_Accrual_Processed_Data
WHERE Last_Run_Date = CONVERT(DATE, GETDATE());



