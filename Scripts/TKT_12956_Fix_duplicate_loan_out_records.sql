-- Finding Duplciate FedID's
DROP TABLE IF EXISTS #DuplicateFedIDs
select Fed_ID,Count(*) as NoOfRecords 
INTO #DuplicateFedIDs
from [CapsPay].[Eo_Eor_Loan_Out_Corp]  (NOLOCK)
Where is_deleted = 0 
and is_active = 1
--and Fed_id NOT IN ( '111111111' ,'123456789')
Group BY Fed_ID
HAVING COUNT(*) > 1
Order by NoOfRecords DESC


-- Getting The Loan Out ID's for the Duplicate FedID's
DROP TABLE IF EXISTS #TargetLoanOutRecords
SELECT Latest.Eor_Loan_Out_Corp_Id,Latest.Corp_Name,Latest.Fed_Id,Latest.Addr_Line_1,Latest.RowNo , NULL AS New_Eor_Loan_Out_Corp_Id
INTO #TargetLoanOutRecords
FROM 
(
    SELECT Eor_Loan_Out_Corp_Id,Corp_Name,Fed_Id,Addr_Line_1,
        RowNo = ROW_NUMBER() OVER(PARTITION BY Fed_ID ORDER BY updated_on DESC)
    from [CapsPay].[Eo_Eor_Loan_Out_Corp]  (NOLOCK)
    Where is_deleted = 0 
	and is_active = 1
) Latest
INNER JOIN  #DuplicateFedIDs AS Dup ON Latest.Fed_Id = Dup.Fed_id


-- Update New_Eor_Loan_Out_Corp_Id value to Row = 1 ( Latest ) 
UPDATE TR
SET TR.New_Eor_Loan_Out_Corp_Id = TR1.Eor_Loan_Out_Corp_Id
FROM ( SELECT Eor_Loan_Out_Corp_Id , Fed_id FROM  #TargetLoanOutRecords WHERE RowNo = 1
	 ) TR1
INNER JOIN #TargetLoanOutRecords TR ON TR.Fed_id = Tr1.Fed_id

--select * from #TargetLoanOutRecords where RowNo <> 1

UPDATE Eor
SET Eor.Eor_Loan_Out_Corp_Id = tlor.New_Eor_Loan_Out_Corp_Id ,Eor.updated_on = GETDATE() , Eor.Updated_by = 30819
--SELECT  tlor.*,eor.Eor_Loan_Out_Corp_Id AS  Old_Eor_Loan_Out_Corp_Id ,Eor.Eor_Employee_id,empm.first_name , empm.last_name,CONCAT('XXX-XX-',RIGHT(empm.SSN,4)) AS SSN
FROM Capspay.Eo_Eor_Employee Eor
INNER JOIN #TargetLoanOutRecords tlor ON Eor.Eor_Loan_Out_Corp_Id = tlor.Eor_Loan_Out_Corp_Id AND eor.is_deleted = 0
--INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Loan_Out_Corp_Id = tlor.Eor_Loan_Out_Corp_Id AND emp.Is_Deleted=0
--INNER JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = eor.Eor_Employee_Master_Id AND empm.Is_Deleted=0
Where tlor.RowNo <> 1

UPDATE Eor
SET Eor.Eor_Loan_Out_Corp_Id = tlor.New_Eor_Loan_Out_Corp_Id ,Eor.updated_on = GETDATE() , Eor.Updated_by = 30819
--SELECT  tlor.*,eor.Eor_Loan_Out_Corp_Id AS  Old_Eor_Loan_Out_Corp_Id ,Eor.Eor_Employee_id,empm.first_name , empm.last_name,CONCAT('XXX-XX-',RIGHT(empm.SSN,4)) AS SSN
FROM Capspay.Ps_Pay_Sheet Eor
INNER JOIN #TargetLoanOutRecords tlor ON Eor.Eor_Loan_Out_Corp_Id = tlor.Eor_Loan_Out_Corp_Id AND eor.is_deleted = 0
--INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Loan_Out_Corp_Id = tlor.Eor_Loan_Out_Corp_Id AND emp.Is_Deleted=0
--INNER JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = eor.Eor_Employee_Master_Id AND empm.Is_Deleted=0
Where tlor.RowNo <> 1

UPDATE Leor
SET Leor.Eor_Loan_Out_Corp_Id = tlor.New_Eor_Loan_Out_Corp_Id ,Leor.updated_on = GETDATE() , Leor.Updated_by = 30819
--SELECT  tlor.*,Leor.Eor_Loan_Out_Corp_Id AS  Old_Eor_Loan_Out_Corp_Id ,Leor.Eor_Loan_Out_Corp_State_Id,empm.first_name , empm.last_name,CONCAT('XXX-XX-',RIGHT(empm.SSN,4)) AS SSN,Leor.State,Leor.State_Registration_Id
FROM Capspay.Eo_Eor_Loan_Out_Corp_State Leor
INNER JOIN #TargetLoanOutRecords tlor ON Leor.Eor_Loan_Out_Corp_Id = tlor.Eor_Loan_Out_Corp_Id AND Leor.is_deleted = 0
--INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Loan_Out_Corp_Id = tlor.Eor_Loan_Out_Corp_Id AND emp.Is_Deleted=0
--INNER JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
Where tlor.RowNo <> 1


UPDATE eor
SET is_Deleted = 1 ,eor.updated_on = GETDATE() , eor.Updated_by = 30819
--SELECT  eor.*,tlor.*
FROM Capspay.Eo_Eor_Loan_Out_Corp eor
INNER JOIN #TargetLoanOutRecords tlor ON eor.Eor_Loan_Out_Corp_Id = tlor.Eor_Loan_Out_Corp_Id 
										AND eor.Fed_id = tlor.fed_id
										AND eor.is_deleted = 0
Where tlor.RowNo <> 1
and  eor.is_deleted = 0 
and eor.is_active = 1


