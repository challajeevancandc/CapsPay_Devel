--USE Caps_Pay_Payroll_Stage
--GO
/*
SELECT emp.Eor_Employee_Id,empm.First_Name,empm.Last_Name,*
FROM capspay.eo_eor_employee_master empm
JOIN capspay.eo_eor_employee emp ON empm.eor_employee_master_id=emp.eor_employee_master_id AND emp.is_deleted=0
WHERE empm.ssn='625097430'
--590291302
--590291302
SELECT empm.SSN,emp.Eor_Employee_Id,emp.Employee_Type_Id,*
FROM CapsPay.Eo_Eor_Employee_Master empm
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id AND emp.Is_Deleted=0
WHERE empm.Last_Name='milkis' AND empm.First_Name='jennifer' AND empm.Is_Deleted=0

SELECT empm.SSN,emp.Eor_Employee_Id,*
FROM CapsPay.Eo_Eor_Employee_Master empm
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id AND emp.Is_Deleted=0
WHERE emp.Eor_Employee_Id=1296342 AND empm.Is_Deleted=0
*/



--SELECT cl.Am_Customer_Num,cl.Client_Name,sp.*
--FROM AdminDB.dbo.Sick_Time_Accrual_Processed_Data_bkp_03222022 sp
--JOIN CapsPay.Cl_Client cl ON cl.Client_Id = sp.Client_Id AND cl.Is_Deleted=0
--WHERE Eor_Employee_Id=1544103

---***PREFIXING , LOOK UP DATA LOAD***-----
DROP TABLE IF EXISTS #Client_Mapping
CREATE TABLE #Client_Mapping ( OLD_CLIENT_ID INT NULL,OLD_AM_CUSTOM_NUM VARCHAR(50) NULL,OLD_CLIENT_NAME VARCHAR(500) NULL,NEW_AM_CUSTOM_NUM VARCHAR(50) NULL , NEW_CLIENT_ID INT NULL) 
INSERT INTO #Client_Mapping
VALUES
(NULL,'AEGL40','AEG PRESENTS - LOS ANGELES','AEGP01',NULL),
(NULL,'AEGL62','AEG PRESENTS MD, LLC','AEGP02',NULL),
(NULL,'AEGL40','AEG PRESENTS - LOS ANGELES','AEGP03',NULL),
(NULL,'AEGL57','AEG PRESENTS MID-ATLANTIC, LLC','AEGP04',NULL),
(NULL,'NULL'  ,'','AEGP05',NULL),
(NULL,'AEGL43','AEG PRESENTS - EAST COAST KESWICK','AEGP06',NULL),
(NULL,'AEGL50','AEG PRESENTS - SF REGENCY','AEGP07',NULL),
(NULL,'AEGL54','AEG PRESENTS - MOUNTAIN WINERY','AEGP08',NULL),
(NULL,'AEGL45','AEG PRESENTS, LLC','AEGP09',NULL),
(NULL,'AEGL45','AEG PRESENTS, LLC','AEGP10',NULL),
(NULL,'NULL'  ,'','AEGP11',NULL),
(NULL,'NULL'  ,'','AEGP12',NULL),
(NULL,'NULL'  ,'','AEGP13',NULL),
(NULL,'AEGL43','AEG PRESENTS - EAST COAST NY REGIONAL','AEGP14',NULL),
(NULL,'AEGL63','ELEVATE TICKETING, LLC','AEGP15',NULL),
(NULL,'AEGL43','AEG PRESENTS - EAST COAST NY REGIONAL','AEGP16',NULL),
(NULL,'AEGL43','AEG PRESENTS - EAST COAST NY REGIONAL','AEGP17',NULL),
(NULL,'AEGL40','AEG PRESENTS - LOS ANGELES','AEGP18',NULL),
(NULL,'AEGL43','AEG PRESENTS - EAST COAST NY REGIONAL','AEGP19',NULL),
(NULL,'AEGL43','AEG PRESENTS - EAST COAST NY REGIONAL','AEGP20',NULL),
(NULL,'AEGL43','AEG PRESENTS - EAST COAST NY REGIONAL','AEGP21',NULL),
(NULL,'AEGL43','AEG PRESENTS - EAST COAST NY REGIONAL','AEGP22',NULL),
(NULL,'AEGL43','AEG PRESENTS - EAST COAST NY REGIONAL','AEGP23',NULL),
(NULL,'AEGL47','AEG PRESENTS NW, LLC','AEGP24',NULL),
(NULL,'AEGL48','AEG PRESENTS - ROCKY MOUNTAINS','AEGP25',NULL),
(NULL,'AEGL58','AEG PRESENTS, LLC','AEGP26',NULL),
(NULL,'AEGL59','HANGOUT MUSIC FEST, LLC','AEGP27',NULL),
(NULL,'AEGL61','AEG PRESENTS GULF COAST, LLC','AEGP28',NULL),
(NULL,'AEGL61','AEG PRESENTS GULF COAST, LLC','AEGP29',NULL),
(NULL,'ELFF01','ELECTRIC FOREST, LLC','AEGP30',NULL),
(NULL,'MADI01','MADISON HOUSE PRESENTS','AEGP31',NULL),
(NULL,'AEGL68','FIREFLY MUSIC FESTIVAL, LLC','AEGP32',NULL),
(NULL,'AEGL70','PW REGION HOLDCO, LLC','AEGP33',NULL),
(NULL,'AEGL46','AEG PRESENTS KC, LLC','AEGP34',NULL),
(NULL,'AEGL42','AEG PRESENTS - TEXAS GULF/TMG ','AEGP35',NULL),
(NULL,'AEGL42','AEG PRESENTS - TEXAS GULF/TMG ','AEGP36',NULL),
(NULL,'AEGL40','AEG PRESENTS - LOS ANGELES','AEGP37',NULL),
(NULL,'AEGL40','AEG PRESENTS - LOS ANGELES','AEGP38',NULL),
(NULL,'AEGL40','AEG PRESENTS - LOS ANGELES','AEGP39',NULL),
(NULL,'AEGL67','AEG PRESENTS NASHVILLE, LLC','AEGP40',NULL)

/*
SELECT * FROM #Client_Mapping
*/

UPDATE C
SET c.NEW_CLIENT_ID = cl.Client_ID
FROM #Client_Mapping C
INNER JOIN capspay.cl_client cl ON C.NEW_AM_CUSTOM_NUM = cl.Am_Customer_Num
WHERE Cl.is_deleted = 0

Update C
SET c.OLD_CLIENT_ID = cl.Client_ID
--SELECT *
FROM #Client_Mapping C
INNER JOIN capspay.cl_client cl ON C.OLD_AM_CUSTOM_NUM = cl.Am_Customer_Num AND cl.client_name = c.OLD_CLIENT_NAME
WHERE Cl.is_deleted = 0

UPDATE #Client_Mapping  -- AEG PRESENTS - ROCKY MOUNTAINS
SET OLD_CLIENT_ID = 8454
WHERE NEW_AM_CUSTOM_NUM = 'AEGP25'

UPDATE #Client_Mapping  -- ELECTRIC FOREST, LLC
SET OLD_CLIENT_ID = 8618
WHERE NEW_AM_CUSTOM_NUM = 'AEGP30'

UPDATE #Client_Mapping  -- AEG PRESENTS - TEXAS GULF/TMG 
SET OLD_CLIENT_ID = 8449
WHERE NEW_AM_CUSTOM_NUM In  ('AEGP35' , 'AEGP36')

----Find Historical Data-----------------
DROP TABLE IF EXISTS #TEMP
;WITH CTE AS (
SELECT [Processeed_History_Id]
      ,sp.[Client_Id]
      ,cl.Am_Customer_Num
      ,cl.Client_Name
      ,sp.[Eor_Employee_Id]
	   ,eem.last_name               
       ,eem.first_name               
       ,eem.ssn   
      ,[Work_State]
      ,[City]
      ,[Total_Worked_Hours]
      ,((sp.Total_Sick_Time_Availble+sp.prev_year_sick_time_available )- sp.Total_Sick_Time_Taken) AS totalAvailableSickTime_New
	   ,sp.Total_Sick_Time_Availble
      ,[Total_Sick_Time_Taken]
      ,[Last_Worked_Date]
      ,[Last_Paid_Date]
      ,[Rehire_Date]
      ,[Last_Run_Date]
      ,[Num_Worked_Days]
      ,[Is_Eligible]
      ,[prev_year_sick_time_available]
      ,[partial_hours]
      ,[rule_id]
      ,sp.[is_deleted]
      ,[processed_week_number]
      ,[All_Years_Worked_Hours]
      ,[First_Worked_Date]
      ,[Is_Covid_Sick_Time]
      ,[Pay_Type_Id]
      ,[Employee_Work_Type]
      ,[Verbiage]
	  , RNO = ROW_NUMBER() OVER(PARTITION BY sp.[Eor_Employee_Id],sp.client_id,sp.rule_id ORDER BY sp.[Processeed_History_Id] DESC)
  FROM [CapsPay].[Sick_Time_Accrual_Processed_History_Data] sp
	JOIN   CapsPay.Cl_Client  cl  ON cl.Client_Id       = sp.Client_Id
               AND  cl.Is_Deleted = 0
	JOIN capspay.eo_eor_employee ee(NOLOCK) ON sp.eor_employee_id = ee.eor_employee_id
											AND ee.is_deleted = 0
	JOIN capspay.eo_eor_employee_master eem(NOLOCK) ON ee.eor_employee_master_id = eem.eor_employee_master_id
													AND eem.is_deleted = 0
	WHERE
        cl.Am_Customer_Num LIKE 'AEGL%'
        AND ((sp.Total_Sick_Time_Availble+sp.prev_year_sick_time_available )- sp.Total_Sick_Time_Taken) != 0
		AND YEAR(sp.Last_Paid_Date) IN (2018,2019 ,2020)
		--AND ee.eor_employee_id = 564947
		--AND cl.Am_Customer_Num = 'AEGL54'
		AND ISNULL(sp.Is_Covid_Sick_Time,0)=0
		--AND sp.Eor_Employee_Id=1296342
		AND sp.Eor_Employee_Id NOT IN (
											1411675,
											1412345,
											1412436,
											1412477,
											1413627,
											1414007,
											1447996,
											1467836,
											1485699,
											1489196,
											1503091,
											1516624,
											1526685,
											1539623,
											1558420,
											1576369,
											1580054,
											1613233,
											1614211,
											1644111,
											1651619,
											1670955,
											1686555,
											1689227,
											1694081,
											1696941,
											1728000,
											1745278,
											1765892,
											1767933,
											1770163,
											1776425,
											1781315,
											1411802,
											1413027,
											1413160,
											1413431,
											1429523,
											1502949,
											1514100,
											1533955,
											1538897,
											1563237,
											1564984,
											1608066,
											1615443,
											1621565,
											1622985,
											1623942,
											1633172,
											1635251,
											1643222,
											1664102,
											1664801,
											1687387,
											1712957,
											1739340,
											1744817,
											1765178,
											1771288,
											1772247,
											1772499,
											1778881
											)

)
SELECT *,0 AS isDeleted,NULL AS mapped_client_Id
INTO #TEMP
FROM CTE 
WHERE Rno = 1

-- Method 1 Part-1 ( for report purpose only)
DROP TABLE IF EXISTS #TotalAEGLClientsWorked
;WITH Hist AS
(
Select eor_employee_id , COUNT(DISTINCT Client_id) AEGLClientsCount
from #TEMP  
--where eor_employee_id =  1544103
GROUP BY eor_employee_id , Client_id 
)
SELECT eor_employee_id, SUM(AEGLClientsCount) TotalAEGLClientsWorked
INTO #TotalAEGLClientsWorked
FROM Hist
GROUP BY eor_employee_id
HAVING SUM(AEGLClientsCount) = 1 

--Select * from #TEMP where  eor_employee_id in ( 1544103)

/* for testing
SELECT * FROM #TEMP T where  T.eor_employee_id  = 1296342 --IN (1828836,1829677) 1738969--566109
SELECT * FROM CapsPay.Sick_Time_Accrual_Processed_Data sp where eor_employee_id = 1296342
SELECT * FROM  #AEGLPData where  eor_employee_id = 1296342
*/
------- Present Data ----------
DROP TABLE IF EXISTS #AEGPData
SELECT	DISTINCT 
		sp.Employee_Accrual_Id,
        cl.Am_Customer_Num,
		CM.NEW_AM_CUSTOM_NUM,
		CM.OLD_AM_CUSTOM_NUM,
		cl.Client_Name AS New_Client_Name,
        cm.NEW_Client_Id,
		cm.OLD_CLient_ID,
        sp.Eor_Employee_Id,
        sp.rule_id,
        sp.Total_Worked_Hours,
        sp.Total_Sick_Time_Availble,
        sp.Total_Sick_Time_Taken,
        sp.prev_year_sick_time_available,
        sp.Last_Paid_Date,
        sp.Last_Run_Date,
		sp.[Is_Eligible],
		0 as RowNumber
INTO #AEGPData
FROM AdminDB.dbo.Sick_Time_Accrual_Processed_Data_bkp_03222022 sp
JOIN   CapsPay.Cl_Client  cl  ON cl.Client_Id       = sp.Client_Id
               AND  cl.Is_Deleted = 0
			   AND cl.Am_Customer_Num LIKE 'AEGP%'
JOIN #Client_Mapping CM ON CM.NEW_CLIENT_ID = cl.CLIENT_ID
WHERE sp.is_deleted = 0
AND ISNULL(sp.Is_Covid_Sick_Time,0)=0
--AND sp.eor_employee_id = 564947

-- Method 1 Part-2 ( for report purpose only)
DROP TABLE IF EXISTS #TotalAEGPClientsWorked
;WITH Hist AS
(
Select eor_employee_id , COUNT(DISTINCT NEW_Client_Id) AEGPClientsCount
from #AEGPData  
--where eor_employee_id =  1544103
GROUP BY eor_employee_id , NEW_Client_Id 
)
SELECT eor_employee_id, SUM(AEGPClientsCount) TotalAEGPClientsWorked
INTO #TotalAEGPClientsWorked
FROM Hist
GROUP BY eor_employee_id
HAVING SUM(AEGPClientsCount) = 1 



/* Testing
Select * from #TEMP where eor_employee_id = 1691249
SELECT * FROM  #AEGPData where eor_employee_id = 1691249  (SELECT eor_employee_id from #temp )
*/

DROP TABLE IF EXISTS #TEMP1
;WITH CTE AS
(
SELECT eor_employee_id , rule_id, COUNT(DISTINCT Client_id) as Cnt
FROM #TEMP
GROUP BY eor_employee_id , rule_id
),
CTE2 AS (
	SELECT p.eor_employee_id , 
		   p.rule_id , max(p.client_id) AS client_id ,
		   SUM((p.Total_Sick_Time_Availble+p.prev_year_sick_time_available )- p.Total_Sick_Time_Taken) totalAvailableSickTime_New
	FROM CTE C
	JOIN #TEMP P ON C.eor_employee_id = P.eor_employee_id AND C.rule_id = p.rule_id 
	GROUP BY p.eor_employee_id , p.rule_id
	)
SELECT * 
INTO #TEMP1
FROM CTE2

--SELECT * FROM #TEMP1
--SELECT * FROM #TEMP


UPDATE T
SET T.totalAvailableSickTime_New = T1.totalAvailableSickTime_New
--SELECT *
FROM #TEMP T
JOIN #TEMP1 T1 ON T.Eor_employee_id = T1.Eor_employee_id AND T.rule_id = T1.rule_id AND T.client_id = T1.client_id

UPDATE t SET t.isDeleted=a.isDeleted,t.mapped_client_Id=a.client_id
FROM #TEMP t
JOIN (
SELECT t.Processeed_History_Id,CASE WHEN t.Client_Id=t1.client_id THEN 0 ELSE 1 END AS isDeleted,t1.client_id
FROM #TEMP t
JOIN #TEMP1 t1 ON t1.Eor_Employee_Id = t.Eor_Employee_Id
AND t1.rule_id = t.rule_id) AS a ON a.Processeed_History_Id = t.Processeed_History_Id

UPDATE b SET b.OLD_CLIENT_ID=c.mapped_client_Id
FROM #AEGPData b
JOIN (
SELECT a.Eor_Employee_Id,a.OLD_CLIENT_ID,a.NEW_CLIENT_ID,a.rule_id,t.mapped_client_Id
FROM #AEGPData a
JOIN #TEMP t ON t.Eor_Employee_Id = a.Eor_Employee_Id AND a.rule_id=t.rule_id AND a.OLD_CLIENT_ID=t.Client_Id) AS c
 ON c.Eor_Employee_Id = b.Eor_Employee_Id AND c.NEW_CLIENT_ID = b.NEW_CLIENT_ID AND c.OLD_CLIENT_ID = b.OLD_CLIENT_ID
 AND c.rule_id = b.rule_id


----***FIND ONE TO MULTIPLE MAPPING***--------
DROP TABLE IF EXISTS #DuplicateMapping
;WITH SSN AS
(
SELECT	DISTINCT 
       sp.Eor_Employee_Id,
	   t.mapped_client_Id AS old_client_id,
		sp.rule_id,
		COUNT(DISTINCT sp.NEW_CLIENT_ID) NoOfNewClientsMappedToOldOne 
FROM
      #AEGPData sp
JOIN #TEMP t ON sp.OLD_CLIENT_ID=t.Client_Id
AND sp.Eor_Employee_Id=t.Eor_Employee_Id AND sp.rule_id=t.rule_id
--JOIN   CapsPay.Cl_Client  cl  ON cl.Client_Id       = sp.NEW_CLIENT_ID
--               AND  cl.Is_Deleted = 0
--			   AND cl.Am_Customer_Num LIKE 'AEGP%'

--JOIN #Client_Mapping CM ON CM.NEW_CLIENT_ID = cl.CLIENT_ID
--WHERE 
--t.isDeleted = 0
--AND ISNULL(sp.Is_Covid_Sick_Time,0)=0
--AND 
--sp.eor_employee_id = 1544103
GROUP BY    sp.Eor_Employee_Id,t.mapped_client_Id,sp.Rule_ID
HAVING COUNT(DISTINCT sp.NEW_CLIENT_ID) > 1
)
--SELECT * FROM SSN
SELECT DISTINCT t.ssn,s.*
INTO #DuplicateMapping
FROm SSN s
INNER JOIN #TEMP T on S.eor_employee_id = t.eor_employee_id AND s.rule_id = T.Rule_id AND s.OLD_CLIENT_ID = T.[Client_Id] 
and t.isDeleted=0
order by 1


----***RANK THE DUPLICATE BY WORKED HOURS***--------
DROP TABLE IF EXISTS #DuplicateCorrection
;WITH DuplicateCorrection AS
(
Select DM.ssn,DM.eor_employee_id,DM.OLD_CLIENT_ID,AP.New_Client_ID ,SUM(AP.Total_worked_Hours) AS TotalWorkedHoursbyNewClient,DM.rule_id
From #DuplicateMapping DM
INNER JOIN #AEGPData AP ON AP.eor_employee_id = DM.eor_employee_id  AND AP.rule_id = DM.Rule_id AND AP.OLD_CLIENT_ID = DM.OLD_CLIENT_ID 
--WHere DM.eor_employee_id = 1544103
GROUP BY  DM.ssn,DM.eor_employee_id,DM.OLD_CLIENT_ID,AP.New_Client_ID,DM.rule_id
)
--SELECT * FROM DuplicateCorrection
Select * 
INTO #DuplicateCorrection
FROM (SELECT eor_employee_id , old_client_id,TotalWorkedHoursbyNewClient , MAX(New_client_id) aS New_client_id,rule_id
FROM DuplicateCorrection
Group by eor_employee_id , old_client_id,TotalWorkedHoursbyNewClient,DuplicateCorrection.rule_id )A

/*
SELECT * FROM #DuplicateMapping -- where eor_employee_id = 1691249
SELECT * FROM #DuplicateCorrection --where eor_employee_id = 1691249
SELECT * FROM #AEGPData T  --WHERE eor_employee_id = 1691249
SELECT * FROM #TEMP
*/

-- ** Update ROw Number to 1 duplcate row by employee**----
--SELECT * FROM #DuplicateCorrection
--SELECT * FROM #finalOne2One
UPDATE T
SET T.RowNumber = 1
--SELECT T.* 
FROM #AEGPData T
JOIN #DuplicateCorrection DC ON Dc.eor_employee_id = T.eor_employee_id and T.New_Client_ID = Dc.New_Client_ID
AND t.rule_id=dc.rule_id
Where TotalWorkedHoursbyNewClient = 0.0

UPDATE a SET a.RowNumber=1
FROM #AEGPData a
LEFT JOIN #DuplicateMapping dm ON dm.Eor_Employee_Id = a.Eor_Employee_Id
AND dm.rule_id = a.rule_id
WHERE dm.Eor_Employee_Id IS NULL;
 
 --Select * from #AEGPData where  eor_employee_id in ( 1544103)
 --Select * from #Temp where  eor_employee_id in ( 1544103)

DROP TABLE IF EXISTS #finalOne2One
SELECT DISTINCT  
		AP.Employee_Accrual_Id,
        T.Eor_Employee_ID,
		T.[Client_Id] AS OLD_CLIENT_ID,
		--T.Am_Customer_Num,
		AP.OLD_AM_CUSTOM_NUM,
		T.Client_Name as Old_Client_Name,
		AP.NEW_CLIENT_ID,
		AP.NEW_AM_CUSTOM_NUM,
		AP.New_Client_Name,
		T.last_name AS LastName,
		T.first_name as FirstName,
		T.ssn as SSN,
		T.Work_State,
		T.City,
		T.Total_Worked_Hours AEGL_Total_Worked_Hours,
		AP.Total_Worked_Hours AS AEGP_Total_Worked_Hours,
		T.Is_Eligible AS Is_eligigle_for_Overide,
		--AP.Is_Eligible AS Is_Already_eligigle,
		--T.totalAvailableSickTime_New AS AEGL_SICK_TIME_BALANCE,
		CASE WHEN AP.RowNumber = 1 THEN T.totalAvailableSickTime_New  ELSE 0.0 END AS AEGL_SICK_TIME_BALANCE,
		AP.Total_Sick_Time_Availble AS AEGP_SICK_TIME_BALANCE,
		CASE WHEN AP.RowNumber = 1 THEN T.Total_Sick_Time_Availble  ELSE 0.0 END AS AEGL_SICK_ACCRUED ,
		AP.Total_Sick_Time_Availble AS AEGP_SICK_ACCRUED ,
		CASE WHEN AP.RowNumber = 1 THEN T.Total_Sick_Time_Taken  ELSE 0.0 END AS AEGL_SICK_TAKEN,
		AP.Total_Sick_Time_Taken AS AEGP_SICK_TAKEN,
		CASE WHEN AP.RowNumber = 1 THEN T.prev_year_sick_time_available  ELSE 0.0 END AS AEGL_PYC,
		AP.prev_year_sick_time_available  AS AEGP_PYC,
--		T.Last_Worked_Date,
--		T.Last_Paid_Date,
		T.Rehire_Date,
--		T.Last_Run_Date,
		T.Num_Worked_Days AEGL_Num_Worked_Days,
		T.partial_hours AEGL_Partial_Hours,
		T.rule_id,
--		T.processed_week_number,
--		T.All_Years_Worked_Hours
--		T.First_Worked_Date
		AP.RowNumber
INTO #finalOne2One
FROM #TEMP T
INNER JOIN #AEGPData AP  ON AP.eor_employee_id = T.eor_employee_id  AND AP.rule_id = T.Rule_id AND AP.OLD_CLIENT_ID = T.[Client_Id] 
WHERE t.isDeleted=0
--Where t.eor_employee_id = 1691249

--select * from #finalOne2One where eor_employee_id =  1544103
--SELECT * FROM #finalOne2One where firstname = 'eric'

--Select eor_employee_id , Client_id , COUNT(*) AEGLClientsCount
--from #TEMP  
--where eor_employee_id =  1544103
--GROUP BY eor_employee_id , Client_id 

-- Method 1 - Part 3 ( for report purpose only)

SELECT * 
FROM #finalOne2One f
INNER JOIN	(Select tl.eor_employee_id
			from #TotalAEGLClientsWorked TL
			 INNER JOIN #TotalAEGPClientsWorked TP ON TL.eor_employee_id = TP.eor_employee_id 
			 --where tl.eor_employee_id in ( 1544103)
			 ) X ON f.eor_employee_id = x.eor_employee_id
--WHERE f.eor_employee_id IN (
--						SELECT   DISTINCT eor_employee_id --,OLD_CLIENT_ID ,rule_id,COUNT(NEW_CLIENT_ID) 
--						FROM #finalOne2One 
--						--where eor_employee_id in ( 1544103)
--						GROUP BY eor_employee_id ,OLD_CLIENT_ID,rule_id
--						HAVING COUNT(NEW_CLIENT_ID)  = 1
--						)


-----No ClientID Mapping-----
DROP TABLE IF EXISTS #finalNoClient
SELECT DISTINCT  
		AP.Employee_Accrual_Id,
        T.Eor_Employee_ID,
		T.[Client_Id] AS OLD_CLIENT_ID,
		--T.Am_Customer_Num,
		AP.OLD_AM_CUSTOM_NUM,
		T.Client_Name as Old_Client_Name,
		AP.NEW_CLIENT_ID,
		AP.NEW_AM_CUSTOM_NUM,
		AP.New_Client_Name,
		T.last_name AS LastName,
		T.first_name as FirstName,
		T.ssn as SSN,
		T.Work_State,
		T.City,
		T.Total_Worked_Hours AEGL_Total_Worked_Hours,
		AP.Total_Worked_Hours AS AEGP_Total_Worked_Hours,
		T.Is_Eligible AS Is_eligigle_for_Overide,
		--AP.Is_Eligible AS Is_Already_eligigle,
		CASE WHEN AP.RowNumber = 1 THEN T.totalAvailableSickTime_New  ELSE 0.0 END AS AEGL_SICK_TIME_BALANCE,
		AP.Total_Sick_Time_Availble AS AEGP_SICK_TIME_BALANCE,
		CASE WHEN AP.RowNumber = 1 THEN T.Total_Sick_Time_Availble  ELSE 0.0 END AS AEGL_SICK_ACCRUED ,
		AP.Total_Sick_Time_Availble AS AEGP_SICK_ACCRUED ,
		CASE WHEN AP.RowNumber = 1 THEN T.Total_Sick_Time_Taken  ELSE 0.0 END AS AEGL_SICK_TAKEN,
		AP.Total_Sick_Time_Taken AS AEGP_SICK_TAKEN,
		CASE WHEN AP.RowNumber = 1 THEN T.prev_year_sick_time_available  ELSE 0.0 END AS AEGL_PYC,
		AP.prev_year_sick_time_available  AS AEGP_PYC,
--		T.Last_Worked_Date,
--		T.Last_Paid_Date,
		T.Rehire_Date,
--		T.Last_Run_Date,
		T.Num_Worked_Days AEGL_Num_Worked_Days,
		T.partial_hours AEGL_Partial_Hours,
		T.rule_id,
--		T.processed_week_number,
--		T.All_Years_Worked_Hours
--		T.First_Worked_Date
		AP.RowNumber
INTO #finalNoClient
FROM #TEMP T
INNER JOIN #AEGPData AP  ON AP.eor_employee_id = T.eor_employee_id  AND AP.rule_id = T.Rule_id --AND AP.OLD_CLIENT_ID = T.[Client_Id] 
WHERE t.isDeleted=0 and
NOT EXISTS (SELECT * FROM #finalOne2One f WHERE f.OLD_CLIENT_ID=t.Client_Id AND f.Eor_Employee_Id=t.Eor_Employee_Id AND f.rule_id=t.rule_id )

--SELECT sph.*
--FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sph
--JOIN (
--SELECT sp.Client_Id,Eor_Employee_Id,rule_id,MAX(Processeed_History_Id) AS Processeed_History_Id 
--FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sp
--JOIN CapsPay.Cl_Client cl ON cl.Client_Id = sp.Client_Id AND cl.Is_Deleted=0
--WHERE sp.Last_Run_Date<='02/06/2022'
--AND cl.Am_Customer_Num LIKE 'AEGP%'
--AND sp.Eor_Employee_Id=1296342 AND rule_id=5 
--GROUP BY sp.Client_Id,Eor_Employee_Id,rule_id

--) AS a ON a.Processeed_History_Id = sph.Processeed_History_Id
--ORDER BY sph.Client_Id

--SELECT sph.*
--FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sph
--JOIN (
--SELECT sp.Client_Id,Eor_Employee_Id,rule_id,MAX(Processeed_History_Id) AS Processeed_History_Id 
--FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sp
--JOIN CapsPay.Cl_Client cl ON cl.Client_Id = sp.Client_Id AND cl.Is_Deleted=0
--WHERE sp.Last_Run_Date<='12/31/2020'
--AND cl.Am_Customer_Num LIKE 'AEGL%'
--AND sp.Eor_Employee_Id=1296342 AND rule_id=5 
--GROUP BY sp.Client_Id,Eor_Employee_Id,rule_id

--) AS a ON a.Processeed_History_Id = sph.Processeed_History_Id
--ORDER BY sph.Client_Id
/*
SELECT clemp.Client_Employee_Alternate_Id,ft.* 
FROM #finalOne2One ft
LEFT JOIN CapsPay.Eo_Eor_Employee_Client clemp ON clemp.Eor_Employee_Id = ft.Eor_Employee_Id
AND ft.NEW_CLIENT_ID=clemp.Client_Id AND clemp.Is_Deleted=0 
where ft.eor_employee_id=1544103
ORDER BY NEW_CLIENT_ID
SELECT clemp.Client_Employee_Alternate_Id,ft.* 
FROM #finalNoClient ft
LEFT JOIN CapsPay.Eo_Eor_Employee_Client clemp ON clemp.Eor_Employee_Id = ft.Eor_Employee_Id
AND ft.NEW_CLIENT_ID=clemp.Client_Id AND clemp.Is_Deleted=0
*/


-- Update one2one Record
UPDATE sp
SET sp.prev_year_sick_time_available=  IIF(sr.Balance_Carry_Over_Cap!=0 AND ((sp.prev_year_sick_time_available+b.AEGL_SICK_TIME_BALANCE)>sr.Balance_Carry_Over_Cap),sr.Balance_Carry_Over_Cap,(sp.prev_year_sick_time_available+b.AEGL_SICK_TIME_BALANCE)) , 
	sp.is_eligible = CASE WHEN b.AEGL_PYC = 0 AND sp.Is_Eligible=0 THEN 0 ELSE 1 END , 
	sp.Last_Run_Date = CAST(GETDATE() AS DATE)
--Select b.Employee_Accrual_Id, sp.prev_year_sick_time_available , b.AEGL_PYC ,(sp.prev_year_sick_time_available+b.AEGL_PYC)
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN #finalOne2One AS b ON b.Eor_Employee_Id = sp.Eor_Employee_Id
AND b.NEW_CLIENT_ID=sp.Client_Id AND b.rule_id=sp.rule_id
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = b.rule_id
WHERE ISNULL(sp.Is_Covid_Sick_Time,0)=0
--where sp.eor_employee_id  = 1738969

-- Update one2one Record
UPDATE sp
SET sp.prev_year_sick_time_available=  IIF(sr.Balance_Carry_Over_Cap!=0 AND ((sp.prev_year_sick_time_available+b.AEGL_SICK_TIME_BALANCE)>sr.Balance_Carry_Over_Cap),sr.Balance_Carry_Over_Cap,(sp.prev_year_sick_time_available+b.AEGL_SICK_TIME_BALANCE)) , 
	sp.is_eligible = CASE WHEN b.AEGL_PYC = 0 AND sp.Is_Eligible=0 THEN 0 ELSE 1 END , 
	sp.Last_Run_Date = CAST(GETDATE() AS DATE)
--Select b.Employee_Accrual_Id, sp.prev_year_sick_time_available , b.AEGL_PYC ,(sp.prev_year_sick_time_available+b.AEGL_PYC)
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN #finalNoClient AS b ON b.Eor_Employee_Id = sp.Eor_Employee_Id
AND b.NEW_CLIENT_ID=sp.Client_Id AND b.rule_id=sp.rule_id
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = b.rule_id
--where sp.eor_employee_id  = 1738969
WHERE ISNULL(sp.Is_Covid_Sick_Time,0)=0

DROP TABLE IF EXISTS #roundingbymaxaccrual;
SELECT sp.Eor_Employee_Id,sp.Client_Id,sp.rule_id,sr.Max_Accrual_Per_Year,((sp.prev_year_sick_time_available+sp.Total_Sick_Time_Availble)-sp.Total_Sick_Time_Taken) AS availablebalance
INTO #roundingbymaxaccrual
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = sp.rule_id AND sr.Is_Deleted=0
WHERE sp.Last_Run_Date=CONVERT(DATE,GETDATE())
AND ((sp.prev_year_sick_time_available+sp.Total_Sick_Time_Availble)-sp.Total_Sick_Time_Taken)>sr.Max_Accrual_Per_Year

UPDATE sp SET sp.prev_year_sick_time_available=sp.prev_year_sick_time_available-(availablebalance-Max_Accrual_Per_Year)
--SELECT *
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN #roundingbymaxaccrual avb ON avb.Eor_Employee_Id = sp.Eor_Employee_Id AND avb.Client_Id = sp.Client_Id
AND avb.rule_id = sp.rule_id
AND avb.availablebalance>avb.Max_Accrual_Per_Year
AND Max_Accrual_Per_Year!=0
AND ISNULL(sp.Is_Covid_Sick_Time,0)=0

-- Insert Into History

INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
    (
        Client_Id,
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
        First_Worked_Date,
        Am_Customer_Num,
        Is_Covid_Sick_Time
    )
SELECT  Client_Id,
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
        First_Worked_Date,
        Am_Customer_Num,
        Is_Covid_Sick_Time
FROM CapsPay.Sick_Time_Accrual_Processed_Data
WHERE Last_Run_Date=CAST(GETDATE() AS DATE)
