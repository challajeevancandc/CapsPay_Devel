DROP TABLE IF EXISTS #duplicatemailaddress
SELECT RIGHT(empm.SSN,4) AS last4SSN,
empm.First_Name,empm.Last_Name,
CASE WHEN emp.Eor_Id=1 THEN 'CAPS' ELSE 'PAI' END EOR,
emptype.Employee_Type,
emp.Eor_Employee_Id
INTO #duplicatemailaddress
FROM CapsPay.Eo_Eor_Employee emp 
JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = emp.Eor_Employee_Id AND addr.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
JOIN CapsPay.Aa_Employee_Type emptype ON emptype.Employee_Type_Id = emp.Employee_Type_Id AND emptype.Is_Deleted=0
WHERE emp.Is_Deleted=0
AND addr.Addr_Type='M' AND addr.Is_Latest=1
AND EXISTS(SELECT 1
FROM CapsPay.Ps_Pay_Sheet ps
WHERE ps.Pay_Year=2025
AND ps.Is_Deleted=0
AND emp.Eor_Employee_Id=ps.Eor_Employee_Id)
GROUP BY RIGHT(empm.SSN,4),
empm.First_Name,empm.Last_Name,
CASE WHEN emp.Eor_Id=1 THEN 'CAPS' ELSE 'PAI' END,
emptype.Employee_Type,emp.Eor_Employee_Id
HAVING COUNT( DISTINCT addr.Eor_Employee_Address_Id)>1
/* query to generate report */
SELECT 
dup.EOR,dup.last4SSN,dup.First_Name,dup.Last_Name,
addr.Eor_Employee_Address_Id,
       addr.Eor_Employee_Id,
       addr.Effective_Date,
       addr.Addr_Type,
       addr.Addr_Line_1,
       addr.Addr_Line_2,
       addr.City,
       addr.State,
       addr.Zip,
       addr.Country,
       addr.Phone,
       addr.Addr_Geocode,
       addr.Is_Latest
FROM #duplicatemailaddress dup
JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = dup.Eor_Employee_Id AND addr.Is_Deleted=0
WHERE addr.Addr_Type='M' AND addr.Is_Latest=1
ORDER BY dup.EOR
DROP TABLE IF EXISTS #isLatestAddress;
SELECT 
       addr.Eor_Employee_Id,
       MAX(addr.Effective_Date) AS Effective_Date
       INTO #isLatestAddress
FROM #duplicatemailaddress dup
JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = dup.Eor_Employee_Id AND addr.Is_Deleted=0
WHERE addr.Addr_Type='M' AND addr.Is_Latest=1
GROUP BY addr.Eor_Employee_Id

DROP TABLE IF EXISTS #isLatestAddressFinal;
SELECT 
       addr.Eor_Employee_Id,
       MAX(addr.Eor_Employee_Address_Id) AS Eor_Employee_Address_Id
       INTO #isLatestAddressFinal
FROM #isLatestAddress dup
JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = dup.Eor_Employee_Id AND addr.Is_Deleted=0
AND addr.Effective_Date = dup.Effective_Date
WHERE addr.Addr_Type='M' AND addr.Is_Latest=1
GROUP BY addr.Eor_Employee_Id
/* script to mark is_latest=0 for duplicate mailing addresses */
UPDATE addr SET addr.Is_Latest=0
FROM #duplicatemailaddress dup
JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = dup.Eor_Employee_Id
WHERE addr.Addr_Type='M' AND addr.Is_Deleted=0 AND addr.Is_Latest=1
AND NOT EXISTS(SELECT 1 FROM #isLatestAddressFinal lta WHERE lta.Eor_Employee_Id=dup.Eor_Employee_Id
AND lta.Eor_Employee_Address_Id=addr.Eor_Employee_Address_Id)


SELECT *
FROM CapsPay.Eo_Eor_Employee_Address
WHERE Eor_Employee_Id=1543478 AND Is_Deleted=0 AND Addr_Type='M'