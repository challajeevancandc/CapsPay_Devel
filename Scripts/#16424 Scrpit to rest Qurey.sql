SELECT DISTINCT
       'FLUF01' AS Client_num,
       RIGHT(em.SSN, 4) AS last4ssn,
       em.Last_Name,
       em.First_Name,
       sp.Work_State,
       sr.Rule_Name,
       sp.Total_Worked_Hours,
       sp.Total_Sick_Time_Availble AS current_year_Hours_accured,
       sp.Total_Sick_Time_Taken,
       sp.Total_Sick_Time_Availble - sp.Total_Sick_Time_Taken AS Total_sick_avaliable,
       IIF(sp.Is_Eligible = 1, 'Y', 'N') AS Eligible
FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sp
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = sp.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON sr.Rule_Id = sp.rule_id
WHERE ee.Eor_Employee_Id IN ( 1708969, 1782573, 1802466, 1802469, 1802473, 1802545, 1802670, 1836361, 1839991, 1841017,
                              1845055, 1845156, 1845500, 1848283, 1849260, 1849265, 1850602, 1850619, 1850639, 1850640,
                              1854503, 1879910, 1879911, 1884203, 1888062, 1900945, 1901866, 1901873, 1901920, 1901942,
                              1901994, 1902091, 1902107, 1902308, 1902328, 1902332, 1902454, 1903081, 1903193, 1903357,
                              1903435, 1904372, 1904455, 1905613, 1905920, 1907030, 1908501, 1908509, 1908522, 1908945,
                              1909151, 1909405, 1909407, 1909412, 1909422, 1910587, 1910599, 1910675, 1910784, 1917803,
                              1917808, 1918215, 1918216, 1918480, 1919724, 1920366
                            );
--AND sp.Is_Eligible=1;


SELECT DISTINCT
       'SMED01' AS Client_num,
       RIGHT(em.SSN, 4) AS last4ssn,
       em.Last_Name,
       em.First_Name,
       sp.Work_State,
       sr.Rule_Name,
       sp.Total_Worked_Hours,
       sp.Total_Sick_Time_Availble AS current_year_Hours_accured,
       sp.Total_Sick_Time_Taken,
       sp.Total_Sick_Time_Availble - sp.Total_Sick_Time_Taken AS Total_sick_avaliable,
       IIF(sp.Is_Eligible = 1, 'Y', 'N') AS Eligible
FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sp
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = sp.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON sr.Rule_Id = sp.rule_id
WHERE ee.Eor_Employee_Id IN ( 1768724, 1809112, 1813519, 1813708, 1814173, 1815304, 1815314, 1819327, 1823425, 1826991,
                              1832043, 1834031, 1836897, 1837186, 1838109, 1840068, 1840323, 1843195, 1866949, 1867060,
                              1871804, 1871814, 1872877, 1882978, 1885562, 1885563, 1896340, 1896350, 1897479, 1897483,
                              1897486, 1899018, 1899510, 1899519, 1900612, 1902952, 1907973, 1908998, 1909017, 1910176,
                              1910178, 1910259, 1917677, 1917680, 1917814, 1918785, 1918974, 1918975, 1918979, 1918988,
                              1918991, 1919102, 1919251, 1919552, 1919735, 1919738, 1919740, 1919741, 1920166, 1920365,
                              1920838, 1921337, 1921537, 1922335, 1922336, 1922337, 1922352, 1923760, 1924814, 1925531
                            );
--AND sp.Is_Eligible=1;
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


DROP TABLE IF EXISTS #test_sick_data;
SELECT DISTINCT sp.*
INTO #test_sick_data
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
	JOIN (SELECT DISTINCT sp.Client_Id,sp.Eor_Employee_Id,sp.rule_id
FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sp
WHERE sp.Total_Sick_Time_Availble IS NULL) AS a
ON a.Client_Id = sp.Client_Id AND a.Eor_Employee_Id = sp.Eor_Employee_Id
AND a.rule_id = sp.rule_id;

DROP TABLE IF EXISTS #previous_data;
SELECT stdata.Client_Id,
       sthis.rule_id,
       stdata.Eor_Employee_Id,
       MAX(sthis.Processeed_History_Id) AS Processeed_History_Id
INTO #previous_data
FROM #test_sick_data stdata
    JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data sthis
        ON sthis.Eor_Employee_Id = stdata.Eor_Employee_Id
           AND stdata.Client_Id = sthis.Client_Id
           AND sthis.rule_id = stdata.rule_id
WHERE /*stdata.Last_Run_Date = sthis.Last_Run_Date
AND*/
    sthis.Last_Run_Date < '2023-04-28'
--AND sthis.Eor_Employee_Id=1556147
GROUP BY stdata.Client_Id,
         sthis.rule_id,
         stdata.Eor_Employee_Id;

INSERT INTO #previous_data
(
    Client_Id,
    rule_id,
    Eor_Employee_Id,
    Processeed_History_Id
)
SELECT stdata.Client_Id,
       sthis.rule_id,
       stdata.Eor_Employee_Id,
       MAX(sthis.Processeed_History_Id) AS Processeed_History_Id
FROM #test_sick_data stdata
    JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data sthis
        ON sthis.Eor_Employee_Id = stdata.Eor_Employee_Id
           AND stdata.Client_Id = sthis.Client_Id
           AND sthis.rule_id = stdata.rule_id
WHERE /*stdata.Last_Run_Date = sthis.Last_Run_Date
AND*/
    sthis.Last_Run_Date <= '2023-04-28'
	AND sthis.Total_Sick_Time_Availble IS NOT NULL
    AND NOT EXISTS
(
    SELECT 1
    FROM #previous_data p
    WHERE stdata.Eor_Employee_Id = p.Eor_Employee_Id
          AND stdata.Client_Id = p.Client_Id
          AND stdata.rule_id = p.rule_id
)
GROUP BY stdata.Client_Id,
         sthis.rule_id,
         stdata.Eor_Employee_Id;

		 SELECT COUNT(*) FROM #test_sick_data
		 SELECT COUNT(*) FROM #previous_data

		 SELECT *
		 FROM #test_sick_data t
		 LEFT JOIN #previous_data p ON p.Client_Id = t.Client_Id
		 AND p.Eor_Employee_Id = t.Eor_Employee_Id
		 AND p.rule_id = t.rule_id
		 WHERE p.Client_Id IS NULL

UPDATE sp
SET sp.Total_Worked_Hours = ISNULL(sph.Total_Worked_Hours, 0),
    sp.Total_Sick_Time_Availble = ISNULL(sph.Total_Sick_Time_Availble, 0),
    sp.Total_Sick_Time_Taken = ISNULL(sph.Total_Sick_Time_Taken, 0),
    sp.Last_Worked_Date = sph.Last_Worked_Date,
    sp.Last_Paid_Date = sph.Last_Paid_Date,
    sp.Rehire_Date = sph.Rehire_Date,
    sp.Last_Run_Date = sph.Last_Run_Date,
    sp.Num_Worked_Days = ISNULL(sph.Num_Worked_Days, 0),
    sp.Is_Eligible = ISNULL(sph.Is_Eligible, 0),
    sp.prev_year_sick_time_available = ISNULL(sph.prev_year_sick_time_available, 0),
    sp.partial_hours = ISNULL(sph.partial_hours, 0),
    sp.processed_week_number = ISNULL(sph.processed_week_number, 0),
    sp.All_Years_Worked_Hours = ISNULL(sph.All_Years_Worked_Hours, 0),
    sp.First_Worked_Date = sph.First_Worked_Date,
    sp.Am_Customer_Num = sph.Am_Customer_Num,
    sp.Is_Covid_Sick_Time = ISNULL(sph.Is_Covid_Sick_Time, 0),
    sp.Pay_Type_Id = sph.Pay_Type_Id,
    sp.Employee_Work_Type = sph.Employee_Work_Type,
    sp.Verbiage = sph.Verbiage,
    sp.City = sph.City,
    sp.Work_State = sph.Work_State
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
    LEFT JOIN #previous_data p
        ON p.Eor_Employee_Id = sp.Eor_Employee_Id
           AND p.Client_Id = sp.Client_Id
           AND p.rule_id = sp.rule_id
    LEFT JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data sph
        ON p.Processeed_History_Id = sph.Processeed_History_Id
WHERE sp.Employee_Accrual_Id IN
      (
          SELECT Employee_Accrual_Id FROM #test_sick_data
      );

--SELECT * FROM CapsPay.Sick_Time_Accrual_Processed_Data WHERE Eor_Employee_Id=1908998
		-- UPDATE sp
		--SET is_deleted=1
		-- FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sp JOIN #previous_data p
		-- ON p.Client_Id = sp.Client_Id
		-- AND p.Eor_Employee_Id = sp.Eor_Employee_Id
		-- AND p.rule_id=sp.rule_id
		-- --AND  p.Processeed_History_Id = sp.Processeed_History_Id
		-- WHERE sp.Processeed_History_Id>p.Processeed_History_Id

DROP TABLE IF EXISTS #timecards;
SELECT DISTINCT
       ps.Eor_Employee_Id,
       ps.Pay_Date,
       sp.Last_Paid_Date,
       tch.Timecard_Header_Id
INTO #timecards
--UPDATE tch
--SET tch.Is_Sick_Time_Processed = 0
FROM #test_sick_data t
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
        ON sp.Employee_Accrual_Id = t.Employee_Accrual_Id
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
           AND ps.Pay_Date > sp.Last_Paid_Date
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
		      JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location proloc
        ON proloc.Project_Location_Id = tcg.Project_Location_Id
           AND proloc.Is_Deleted = 0
    JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.sick_rule_id = sp.rule_id
           AND zip.is_deleted = 0
           AND proloc.Zip
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = proj.Client_Id
           AND cl.Is_Deleted = 0
           AND cl.Client_Id = t.Client_Id
WHERE tch.Is_Sick_Time_Processed = 1;

INSERT INTO #timecards
(
    Eor_Employee_Id,
    Pay_Date,
    Last_Paid_Date,
    Timecard_Header_Id
)
SELECT DISTINCT
       ps.Eor_Employee_Id,
       ps.Pay_Date,
       sp.Last_Paid_Date,
       tch.Timecard_Header_Id
--UPDATE tch
--SET tch.Is_Sick_Time_Processed = 0
FROM #test_sick_data t
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
        ON sp.Employee_Accrual_Id = t.Employee_Accrual_Id
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
           AND ps.Pay_Date >= sp.Last_Paid_Date
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
		      JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location proloc
        ON proloc.Project_Location_Id = tcg.Project_Location_Id
           AND proloc.Is_Deleted = 0
    JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.sick_rule_id = sp.rule_id
           AND zip.is_deleted = 0
           AND proloc.Zip
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = proj.Client_Id
           AND cl.Is_Deleted = 0
           AND cl.Client_Id = t.Client_Id
WHERE tch.Is_Sick_Time_Processed = 1
      AND NOT EXISTS
(
    SELECT 1 FROM #timecards it WHERE t.Eor_Employee_Id = it.Eor_Employee_Id
);

UPDATE tch
SET tch.Is_Sick_Time_Processed = 0
FROM CapsPay.Tc_Timecard_Header tch
    JOIN #timecards tc
        ON tc.Timecard_Header_Id = tch.Timecard_Header_Id;

DROP TABLE IF EXISTS #deleted_data;
SELECT stdwee.Accrual_Data_Id
INTO #deleted_data
FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data stdwee
    JOIN #test_sick_data t
        ON t.Eor_Employee_Id = stdwee.Eor_Employee_Id
           AND t.Client_Id = stdwee.Client_Id
           --AND t.rule_id = stdwee.Rule_Id
           AND stdwee.is_deleted = 0
WHERE stdwee.Last_Run_Date >= '04/28/2023';

DELETE FROM CapsPay.Sick_Time_Accrual_Caps_Weekly_Data
WHERE Accrual_Data_Id IN
      (
          SELECT * FROM #deleted_data
      );
GO




EXEC CapsPay.usp_sick_time_process @P_Invoice_Group_Ids = NULL,        -- varchar(max)
                                   @P_Rerun_Start_Date = '04/24/2023', -- varchar(100)
                                   @P_Rerun_End_Date = '04/30/2023',   -- varchar(100)
                                   @P_SSN = NULL;                      -- varchar(20)
GO

EXEC CapsPay.usp_sick_time_process @P_Invoice_Group_Ids = NULL,        -- varchar(max)
                                   @P_Rerun_Start_Date = '05/01/2023', -- varchar(100)
                                   @P_Rerun_End_Date = '05/07/2023',   -- varchar(100)
                                   @P_SSN = NULL;                      -- varchar(20)
GO
EXEC CapsPay.usp_sick_time_process @P_Invoice_Group_Ids = NULL,        -- varchar(max)
                                   @P_Rerun_Start_Date = '05/08/2023', -- varchar(100)
                                   @P_Rerun_End_Date = '05/14/2023',   -- varchar(100)
                                   @P_SSN = NULL;                      -- varchar(20)
GO
EXEC CapsPay.usp_sick_time_process @P_Invoice_Group_Ids = NULL,        -- varchar(max)
                                   @P_Rerun_Start_Date = '05/15/2023', -- varchar(100)
                                   @P_Rerun_End_Date = '05/21/2023',   -- varchar(100)
                                   @P_SSN = NULL;                      -- varchar(20)
GO
