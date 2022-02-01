
-- Finding Duplciate FedID's
DROP TABLE IF EXISTS #DuplicateFedIDs
select Fed_ID,Corp_Name,Count(*) as NoOfRecords 
INTO #DuplicateFedIDs
from [CapsPay].[Eo_Eor_Loan_Out_Corp]  (NOLOCK)
Where is_deleted = 0 
and is_active = 1
and Fed_id NOT IN ( '111111111' ,'123456789')
Group BY Fed_ID,Corp_Name
HAVING COUNT(*) > 1
Order by NoOfRecords desc

--Select * from #DuplicateFedIDs order by NoOfRecords desc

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
--WHERE Latest.RowNo = 1
--AND Dup.Fed_id IN ('462143042','524971185','453978354')

-- Update New_Eor_Loan_Out_Corp_Id value to Row = 1 ( Latest ) 
UPDATE TR
SET TR.New_Eor_Loan_Out_Corp_Id = TR1.Eor_Loan_Out_Corp_Id
FROM ( SELECT Eor_Loan_Out_Corp_Id , Fed_id FROM  #TargetLoanOutRecords WHERE RowNo = 1
	 ) TR1
INNER JOIN #TargetLoanOutRecords TR ON TR.Fed_id = Tr1.Fed_id


--select * from #TargetLoanOutRecords

/*
SELECT      c.name  AS 'ColumnName'
            ,t.name AS 'TableName'
FROM        sys.columns c
JOIN        sys.tables  t   ON c.object_id = t.object_id
WHERE       c.name LIKE '%Eor_Loan_Out_Corp_Id%'
ORDER BY    TableName
            ,ColumnName;

Eo_Eor_Employee
Eo_Eor_Loan_Out_Corp
Eo_Eor_Loan_Out_Corp_State

--Select * from #TargetLoanOutRecords where fed_id IN ('453277237','954867281','061732308')
--Select * from #TargetLoanOutRecords where rowno <> 1
--Select 191+199 = 390


Select is_deleted,* from Capspay.Eo_Eor_Employee (NOLOCK)
Where Eor_Loan_Out_Corp_Id  IN (9800,10703,10239)
And is_deleted = 0

Select * from [CapsPay].[Eo_Eor_Loan_Out_Corp] Where Eor_Loan_Out_Corp_Id  IN (10124,326)

Select TLR.* ,emp.*
from Capspay.Eo_Eor_Employee (NOLOCK) emp
INNER JOIN #TargetLoanOutRecords TLR ON emp.Eor_Loan_Out_Corp_Id = TLR.Eor_Loan_Out_Corp_Id AND emp.is_deleted = 0 -- 239 active records
Where TLR.RowNo <> 1 -- 44 Records Needs to updated
Order by TLR.Fed_ID

Select top 10 * from CapsPay.Eo_Eor_Loan_Out_Corp_State
Select * from #TargetLoanOutRecords
*/


UPDATE Eor
SET Eor.Eor_Loan_Out_Corp_Id = tlor.New_Eor_Loan_Out_Corp_Id ,Eor.updated_on = GETDATE() , Eor.Updated_by = 30819
--SELECT  tlor.*,eor.Eor_Loan_Out_Corp_Id AS  Old_Eor_Loan_Out_Corp_Id ,Eor.Eor_Employee_id
FROM Capspay.Eo_Eor_Employee Eor
INNER JOIN #TargetLoanOutRecords tlor ON Eor.Eor_Loan_Out_Corp_Id = tlor.Eor_Loan_Out_Corp_Id AND eor.is_deleted = 0
Where tlor.RowNo <> 1
--Order by Fed_id

UPDATE Leor
SET Leor.Eor_Loan_Out_Corp_Id = tlor.New_Eor_Loan_Out_Corp_Id ,Leor.updated_on = GETDATE() , Leor.Updated_by = 30819
--SELECT  tlor.*,Leor.Eor_Loan_Out_Corp_Id AS  Old_Eor_Loan_Out_Corp_Id ,Leor.Eor_Loan_Out_Corp_State_Id
FROM Capspay.Eo_Eor_Loan_Out_Corp_State Leor
INNER JOIN #TargetLoanOutRecords tlor ON Leor.Eor_Loan_Out_Corp_Id = tlor.Eor_Loan_Out_Corp_Id AND Leor.is_deleted = 0
Where tlor.RowNo <> 1
--Order by Fed_id
