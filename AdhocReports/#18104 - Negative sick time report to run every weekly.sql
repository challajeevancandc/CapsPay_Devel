SET NOCOUNT ON;
SET TRAN ISOLATION LEVEL READ UNCOMMITTED;

DROP TABLE IF EXISTS #tmp;
SELECT DISTINCT
       ig.Client_Id,
       ps.Eor_Employee_Id,
	   ig.Hold_Release_On
INTO #tmp
FROM CapsPay.Pr_Invoice_Group ig
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = ig.Client_Id
           AND cl.Is_Deleted = 0
WHERE ig.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
	  --AND ps.Eor_Employee_Id=1835323
      AND ig.Hold_Release_On >= DATEADD(DAY, -7, GETDATE())


--------Regular sick time employees--------------
SELECT DISTINCT
       sph.Client_Id,
       cl.Client_Name,
       cl.Am_Customer_Num,
       sph.Eor_Employee_Id,
       RIGHT(em.SSN, 4) AS last4ssn,
       em.Last_Name,
       em.First_Name,
       sph.rule_id,
       sr.Rule_Name,
       sph.Work_State,
       sph.Total_Sick_Time_Availble,
       sph.Total_Sick_Time_Taken,
       sph.prev_year_sick_time_available,
       (sph.Total_Sick_Time_Availble + sph.prev_year_sick_time_available) - sph.Total_Sick_Time_Taken AS available,
	   sph.Last_Run_Date
FROM #tmp t
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data sph
        ON sph.Client_Id = t.Client_Id
           AND sph.Eor_Employee_Id = t.Eor_Employee_Id
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON sr.Rule_Id = sph.rule_id
           AND sr.Is_Deleted = 0
		   AND sr.Is_Active=1
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = sph.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = sph.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
WHERE ((sph.Total_Sick_Time_Availble + sph.prev_year_sick_time_available) - sph.Total_Sick_Time_Taken) < 0
      AND sph.rule_id != 47
      AND cl.Client_Sick_Time_Pool_Id IS NULL --AND cl.Am_Customer_Num NOT LIKE 'AEGP%' 
ORDER BY cl.Client_Name,
         cl.Am_Customer_Num,
         sph.Eor_Employee_Id;

--------General sick time ------
SELECT DISTINCT
       sph.Client_Id,
       cl.Client_Name,
       cl.Am_Customer_Num,
       sph.Eor_Employee_Id,
       RIGHT(em.SSN, 4) AS last4ssn,
       em.Last_Name,
       em.First_Name,
       sph.rule_id,
       sr.Rule_Name,
       sph.Work_State,
       sph.Total_Sick_Time_Availble,
       sph.Total_Sick_Time_Taken,
       sph.prev_year_sick_time_available,
       (sph.Total_Sick_Time_Availble + sph.prev_year_sick_time_available) - sph.Total_Sick_Time_Taken AS available,
	   sph.Last_Run_Date
FROM #tmp t
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data sph
        ON sph.Client_Id = t.Client_Id
           AND sph.Eor_Employee_Id = t.Eor_Employee_Id
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON sr.Rule_Id = sph.rule_id
           AND sr.Is_Deleted = 0
		   AND sr.Is_Active=1
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = sph.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = sph.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
WHERE ((sph.Total_Sick_Time_Availble + sph.prev_year_sick_time_available) - sph.Total_Sick_Time_Taken) < 0
      AND sph.rule_id = 47 AND sph.Total_Sick_Time_Availble>0
      AND cl.Client_Sick_Time_Pool_Id IS NULL --AND cl.Am_Customer_Num NOT LIKE 'AEGP%' 
ORDER BY cl.Client_Name,
         cl.Am_Customer_Num,
         sph.Eor_Employee_Id;

		 --SELECT * FROM CapsPay.Sick_Time_Accrual_Processed_Data WHERE Eor_Employee_Id=1835323
--------Pool sick time employees--------------
SELECT DISTINCT --cl.Client_Id,
       sph.Client_Sick_Time_Pool_Id,
       psr.Pool_Name,
       --cl.Client_Name,
       --cl.Am_Customer_Num,
       sph.Eor_Employee_Id,
       RIGHT(em.SSN, 4) AS last4ssn,
       em.Last_Name,
       em.First_Name,
       sph.rule_id,
       sr.Rule_Name,
       sph.Work_State,
       sph.Total_Sick_Time_Availble,
       sph.Total_Sick_Time_Taken,
       sph.prev_year_sick_time_available,
       (sph.Total_Sick_Time_Availble + sph.prev_year_sick_time_available) - sph.Total_Sick_Time_Taken AS available,
	   sph.Last_Run_Date
FROM #tmp t
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = t.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Cl_Client_Sick_Time_Pool psr
        ON psr.Client_Sick_Time_Pool_Id = cl.Client_Sick_Time_Pool_Id
           AND psr.Is_Deleted = 0
    JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data sph
        ON sph.Eor_Employee_Id = t.Eor_Employee_Id
           AND sph.Client_Sick_Time_Pool_Id = cl.Client_Sick_Time_Pool_Id
           AND sph.is_deleted = 0
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON sr.Rule_Id = sph.rule_id
           AND sr.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = sph.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
WHERE ((sph.Total_Sick_Time_Availble + sph.prev_year_sick_time_available) - sph.Total_Sick_Time_Taken) < 0
      AND sph.rule_id != 47
      AND cl.Client_Sick_Time_Pool_Id IS NOT NULL --5 AND cl.Am_Customer_Num NOT LIKE 'AEGP%'
ORDER BY sph.Eor_Employee_Id;


--------Pool General sick time ------
SELECT DISTINCT --cl.Client_Id,
       sph.Client_Sick_Time_Pool_Id,
       psr.Pool_Name,
       --cl.Client_Name,
       --cl.Am_Customer_Num,
       sph.Eor_Employee_Id,
       RIGHT(em.SSN, 4) AS last4ssn,
       em.Last_Name,
       em.First_Name,
       sph.rule_id,
       sr.Rule_Name,
       sph.Work_State,
       sph.Total_Sick_Time_Availble,
       sph.Total_Sick_Time_Taken,
       sph.prev_year_sick_time_available,
       (sph.Total_Sick_Time_Availble + sph.prev_year_sick_time_available) - sph.Total_Sick_Time_Taken AS available,
	   sph.Last_Run_Date
FROM #tmp t
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = t.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Cl_Client_Sick_Time_Pool psr
        ON psr.Client_Sick_Time_Pool_Id = cl.Client_Sick_Time_Pool_Id
           AND psr.Is_Deleted = 0
    JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data sph
        ON sph.Eor_Employee_Id = t.Eor_Employee_Id
           AND sph.Client_Sick_Time_Pool_Id = cl.Client_Sick_Time_Pool_Id
           AND sph.is_deleted = 0
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON sr.Rule_Id = sph.rule_id
           AND sr.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = sph.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
WHERE ((sph.Total_Sick_Time_Availble + sph.prev_year_sick_time_available) - sph.Total_Sick_Time_Taken) < 0
      AND sph.rule_id = 47 AND sph.Client_Sick_Time_Pool_Id!=5
      AND cl.Client_Sick_Time_Pool_Id IS NOT NULL --5 AND cl.Am_Customer_Num NOT LIKE 'AEGP%'
ORDER BY sph.Eor_Employee_Id;




