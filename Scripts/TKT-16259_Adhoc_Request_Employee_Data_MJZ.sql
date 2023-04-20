/*
-----------------------------------------------------------------------------
Ticket#16259 Adhoc Request - Employee Data - MJZ
-----------------------------------------------------------------------------

Sheet 1 - List total number of employees paid in 2023 and total hours worked for those employees 
(separate columns : for Union, Non-Union, CA residents)
TotalEmployeesPaid	TotalHoursWorked	TotalEmp_NonUnion	TotalEmp_Union	TotalEmployees_CA_Resident

Sheet 2 – List of employees with more than 1530 hours for 2023, separate work hours for CA work locations and all other states.
Payee_ID	FirstName	LastNameOrTag	SSN	PayHours_CA	PayHours_Others

Sheet 3 – List howmany union and non-union crew were on each 2023 job.
EpisodeCode	EpisodeDesc	Crew_NonUnion	Crew_Union

Sheet 4 –Total $ paid per employee in 2023 – separated by Union and Non-Union.
Payee_SSN	Payee_FirstName	Payee_LastName	IsNonUnion_Amount	IsUnion_Amount

*/

/*
select top 10 *
FROM Capspay.Cl_Client
where client_name like '%MORTON JANKEL ZANDER, INC.%' 
and Client_Id in(14899)
*/

IF OBJECT_ID('tempdb..#ClientProject') IS NOT NULL
DROP TABLE #ClientProject

IF OBJECT_ID('tempdb..#Eor_Employee') IS NOT NULL
DROP TABLE #Eor_Employee;

IF OBJECT_ID('tempdb..#Working') IS NOT NULL
DROP TABLE #Working;

IF OBJECT_ID('tempdb..#ProjectUnion') IS NOT NULL
DROP TABLE #ProjectUnion;


DECLARE @Pay_Year int = 2023  ---- ##SELECT YEAR 

DECLARE @clien_id int = 14899--MORTON JANKEL ZANDER, INC.  MJZI01 -- ##SELECT CLIENT


CREATE TABLE #ClientProject (
  ClientId int,
  ProjectId int,
  Proj_Name varchar(200),
  Job_Number varchar(100)
)

CREATE TABLE #Eor_Employee (
  Eor_Employee_Id int PRIMARY KEY,
  SSN varchar(20),
  FirstName varchar(500),
  LastName varchar(500),
);

CREATE TABLE #ProjectUnion (
  Project_Id int,
  Crew_NonUnion bigint,
  Crew_Union bigint
)

INSERT INTO #ClientProject (ClientId, ProjectId, Proj_Name, Job_Number)
  SELECT
    Client_Id,
    Project_Id,
    Proj_Name,
	ISNULL(Job_Number,Am_Job_Num)
  FROM Capspay.Cl_Project
  WHERE Client_Id = @clien_id

--select * from #ClientProject

INSERT INTO #Eor_Employee (Eor_Employee_Id,
SSN,
FirstName,
LastName)
  SELECT DISTINCT
    emp.Eor_Employee_Id,
    emp.Ssn,
    emp.First_Name,
    emp.Last_Name
  FROM CapsPay.em_Employee emp WITH (NOLOCK)
  JOIN capspay.cl_client cli WITH (NOLOCK)
    ON emp.client_id = cli.client_id
  JOIN #ClientProject cp
    ON cp.ClientId = cli.client_id
  WHERE emp.Eor_Employee_Id IS NOT NULL

--select * from #Eor_Employee
CREATE TABLE #Working (
  Eor_Employee_Id int,
  Project_Id int,
  Location varchar(20),
  Union_Id varchar(20),
  G_Hours_Others decimal(9, 2) DEFAULT 0,
  G_Hours_CA decimal(9, 2) DEFAULT 0,
  G_Gross_Others decimal(20, 6) DEFAULT 0,
  G_Gross_CA decimal(20, 6) DEFAULT 0,
  G_Gross_Union decimal(20, 6) DEFAULT 0,
  G_Gross_NonUnion decimal(20, 6) DEFAULT 0,
  G_Gross decimal(20, 6) DEFAULT 0
);

INSERT INTO #Working (
Eor_Employee_Id,
Project_Id,
Location,
Union_Id,
G_Hours_Others,
G_Hours_CA,
G_Gross_Others,
G_Gross_CA,
G_Gross_Union,
G_Gross_NonUnion,
G_Gross)
  SELECT --expense.expense_description AS item_description,	
    tcHed.Eor_Employee_Id,
	batch.Project_Id,
    CASE
      WHEN batch.Location_Id = 1 THEN 'CA'
      ELSE 'OTHERS'
    END,
    tcg.Union_Id,
    CASE
      WHEN batch.Location_Id != 1 THEN tcg.G_Hours
      ELSE 0
    END,
    CASE
      WHEN batch.Location_Id = 1 THEN tcg.G_Hours
      ELSE 0
    END,
    CASE
      WHEN batch.Location_Id != 1 THEN tcg.G_Gross
      ELSE 0
    END,
    CASE
      WHEN batch.Location_Id = 1 THEN tcg.G_Gross
      ELSE 0
    END,
	   CASE
      WHEN UPPER(tcg.Union_Id) != 'NON' THEN tcg.G_Gross
      ELSE 0
    END,
	   CASE
      WHEN UPPER(tcg.Union_Id) = 'NON' THEN tcg.G_Gross
      ELSE 0
    END,
	tcg.G_Gross
  FROM Capspay.Pa_Batch batch WITH (NOLOCK)
  INNER JOIN Capspay.Tc_Timecard_Header tcHed WITH (NOLOCK)
    ON batch.batch_id = tcHed.batch_id
    AND tcHed.is_deleted = 0
  INNER JOIN Capspay.Tc_Timecard_Gross tcg WITH (NOLOCK)
    ON tcHed.timecard_Header_id = tcg.timecard_Header_id
    AND tcg.is_deleted = 0
  INNER JOIN Capspay.Ps_Pay_sheet ps WITH (NOLOCK)
    ON ps.pay_sheet_id = tcHed.Pay_sheet_id
    AND ps.is_Deleted = 0
    AND ps.Pay_Year = @Pay_Year
  INNER JOIN Capspay.Cl_Project clp WITH (NOLOCK)
    ON batch.Project_Id = clp.Project_Id
    AND clp.Client_Id = @clien_id
	
--group by tcHed.Eor_Employee_Id

--select * from #Working
--where Eor_Employee_Id in(1888198,
--1755788
--)

DECLARE @TotalEmp_NonUnion int
DECLARE @TotalEmp_Union int
DECLARE @TotalEmployees_CA_Resident int

SELECT
  @TotalEmp_NonUnion = COUNT(DISTINCT wrk.Eor_Employee_Id)
FROM #working wrk
WHERE UPPER(wrk.Union_Id) != 'NON'

SELECT
  @TotalEmp_Union = COUNT(DISTINCT wrk.Eor_Employee_Id)
FROM #working wrk
WHERE UPPER(wrk.Union_Id) = 'NON'

SELECT
  @TotalEmployees_CA_Resident = COUNT(DISTINCT wrk.Eor_Employee_Id)
FROM #working wrk
WHERE Location = 'CA'

SELECT
  TotalEmployeesPaid = COUNT(DISTINCT wrk.Eor_Employee_Id),
  TotalHoursWorked = ISNULL(SUM(wrk.G_Hours_Others + wrk.G_Hours_CA), 0),
  TotalEmp_NonUnion = ISNULL(@TotalEmp_NonUnion, 0),
  TotalEmp_Union = ISNULL(@TotalEmp_Union, 0),
  TotalEmployees_CA_Resident = ISNULL(@TotalEmployees_CA_Resident, 0)
FROM #working wrk

SELECT 
  em.FirstName,
  em.LastName,
  'XXX-XX-' + Right(em.SSN,4) as SSN,
  PayHoursCA = SUM(wrk.G_Hours_CA),
  PayHours_Others = SUM(wrk.G_Hours_Others)
FROM #working wrk
LEFT JOIN #Eor_Employee em
  ON em.Eor_Employee_Id = wrk.Eor_Employee_Id
GROUP BY em.FirstName,
         em.LastName,
         em.SSN
--select @TotalEmployeesPaid


INSERT INTO #ProjectUnion (Project_Id, Crew_NonUnion, Crew_Union)
  SELECT
    sh.Project_Id,
    SUM(sh.Crew_NonUnion) AS Crew_NonUnion,
    SUM(sh.Crew_Union) AS Crew_Union
    FROM
		(
		SELECT
			wrk.Project_Id,
			COUNT(DISTINCT wrk.Eor_Employee_Id) AS Crew_NonUnion,
			0 AS Crew_Union
		FROM #Working wrk
		WHERE UPPER(wrk.Union_Id) != 'NON'
		GROUP BY Project_Id

		UNION ALL
		
		SELECT
			wrk.Project_Id,
			0 AS Crew_NonUnion,
			COUNT(DISTINCT wrk.Eor_Employee_Id) AS Crew_Union
		FROM #Working wrk
		WHERE UPPER(wrk.Union_Id) = 'NON'
		GROUP BY Project_Id
		) sh
  GROUP BY sh.Project_Id

SELECT
  cp.Job_Number,
  cp.Proj_Name,
  pu.Crew_Union,
  pu.Crew_NonUnion
FROM #ClientProject cp
INNER JOIN #ProjectUnion pu
  ON pu.Project_Id = cp.ProjectId
ORDER BY cp.Job_Number

SELECT 
  'XXX-XX-' + Right(em.SSN,4) as SSN,
  em.FirstName,
  em.LastName,
  NonUnion_Amount = sum(wrk.G_Gross_NonUnion),
  Union_Amount = sum(wrk.G_Gross_Union)
FROM #working wrk
LEFT JOIN #Eor_Employee em
  ON em.Eor_Employee_Id = wrk.Eor_Employee_Id
GROUP BY
  em.SSN,
  em.FirstName,
  em.LastName
ORDER BY em.SSN


-- Peacefully
IF OBJECT_ID('tempdb..#ClientProject') IS NOT NULL
DROP TABLE #ClientProject

IF OBJECT_ID('tempdb..#Eor_Employee') IS NOT NULL
DROP TABLE #Eor_Employee;

IF OBJECT_ID('tempdb..#Working') IS NOT NULL
DROP TABLE #Working;

IF OBJECT_ID('tempdb..#ProjectUnion') IS NOT NULL
DROP TABLE #ProjectUnion;