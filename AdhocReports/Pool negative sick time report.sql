SET NOCOUNT ON;
SET TRAN ISOLATION LEVEL READ UNCOMMITTED;

DROP TABLE IF EXISTS #tmp;
SELECT DISTINCT
       cl.Client_Sick_Time_Pool_Id,
       ps.Eor_Employee_Id,
       ps.Pay_Date,
       MAX(sph.Pool_Processeed_History_Id) AS Pool_Processeed_History_Id
INTO #tmp
FROM CapsPay.Pr_Invoice_Group ig
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = ig.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
           AND projloc.Is_Deleted = 0
    JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.State = tcg.Work_State
           AND projloc.Zip
           BETWEEN zip.zip_from AND zip.zip_to
           AND zip.is_deleted = 0
           AND tcg.Work_Start_Date >= zip.effective_date
    JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sph
        ON sph.Client_Sick_Time_Pool_Id = cl.Client_Sick_Time_Pool_Id
           AND sph.Eor_Employee_Id = ps.Eor_Employee_Id
           AND sph.is_deleted = 0
           AND sph.Last_Paid_Date < ps.Pay_Date
           AND sph.rule_id = zip.sick_rule_id
WHERE ig.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND ig.Hold_Release_On >= DATEADD(DAY, -7, GETDATE())
      AND cl.Client_Sick_Time_Pool_Id IS NOT NULL
	  --AND sph.rule_id=!47
GROUP BY cl.Client_Sick_Time_Pool_Id,
         ps.Eor_Employee_Id,
         ps.Pay_Date;




INSERT INTO #tmp
(
    Client_Sick_Time_Pool_Id,
    Eor_Employee_Id,
    Pay_Date,
    Pool_Processeed_History_Id
)
SELECT DISTINCT
      cl.Client_Sick_Time_Pool_Id,
       ps.Eor_Employee_Id,
       ps.Pay_Date,
       MAX(sph.Pool_Processeed_History_Id) AS Pool_Processeed_History_Id
--INTO #tmp
FROM CapsPay.Pr_Invoice_Group ig
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = ig.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
           AND projloc.Is_Deleted = 0
    JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sph
        ON sph.Client_Sick_Time_Pool_Id = cl.Client_Sick_Time_Pool_Id
           AND sph.Eor_Employee_Id = ps.Eor_Employee_Id
           AND sph.is_deleted = 0
           AND sph.Last_Paid_Date < ps.Pay_Date
WHERE ig.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND ig.Hold_Release_On >= DATEADD(DAY, -7, GETDATE())
      AND ISNULL(sph.City, '') = ''
      AND cl.Client_Sick_Time_Pool_Id IS NOT NULL
GROUP BY cl.Client_Sick_Time_Pool_Id,
         ps.Eor_Employee_Id,
         ps.Pay_Date;

SELECT DISTINCT --cl.Client_Id,
       sph.Client_Sick_Time_Pool_Id,
       --cl.Client_Name,
       --cl.Am_Customer_Num,
       sph.Eor_Employee_Id,
       RIGHT(em.SSN,4) AS last4ssn,
       em.Last_Name,
       em.First_Name,
       sph.rule_id,
       sph.Work_State,
       sph.Total_Sick_Time_Availble,
       sph.Total_Sick_Time_Taken,
       sph.prev_year_sick_time_available,
       (sph.Total_Sick_Time_Availble + sph.prev_year_sick_time_available) - sph.Total_Sick_Time_Taken AS available
FROM #tmp t
    JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_History_Data sph
        ON sph.Pool_Processeed_History_Id = t.Pool_Processeed_History_Id
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Sick_Time_Pool_Id = sph.Client_Sick_Time_Pool_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = sph.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
WHERE ((sph.Total_Sick_Time_Availble + sph.prev_year_sick_time_available) - sph.Total_Sick_Time_Taken) < 0
AND sph.rule_id!=47  AND cl.Am_Customer_Num NOT LIKE 'AEGP%'
ORDER BY sph.Eor_Employee_Id



