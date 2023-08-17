DROP TABLE IF EXISTS #duplicatelist;
SELECT proj.Proj_Name,
       proj.Client_Id,
       proj.Job_Number,
       COUNT(proj.Client_Id) AS countofproject
INTO #duplicatelist
FROM CapsPay.Cl_Project proj
WHERE proj.Is_Deleted = 0
      AND proj.Is_Active = 1
--AND proj.Proj_Name='2019 STAFF CA'
GROUP BY proj.Proj_Name,
         proj.Client_Id,
         proj.Job_Number
HAVING COUNT(proj.Client_Id) > 1;

SELECT *
FROM #duplicatelist
ORDER BY countofproject DESC;

SELECT cl.Client_Id,
       proj.Project_Id,
       cl.Client_Name,
       cl.Am_Customer_Num,
       d.Proj_Name,
       proj.Job_Number
FROM #duplicatelist d
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = d.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Client_Id = cl.Client_Id
           AND proj.Proj_Name = d.Proj_Name
           AND proj.Is_Deleted = 0
ORDER BY cl.Client_Id,
         cl.Client_Name,
         cl.Am_Customer_Num,
         d.Proj_Name;

