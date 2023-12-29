IF NOT EXISTS (SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Is_Deleted=0 and  Tax_Type IN ('08-000-0000-ER_SUTA_SC-063' ,'21-000-497367-OLF-000'))
BEGIN
DECLARE @max_symmetry_id INT=(SELECT MAX(symmetry_id)
FROM CapsPay.Pr_Tax_Type)
DECLARE @max_Sort_Order INT=(SELECT MAX(Sort_Order)
        FROM   CapsPay.Pr_Tax_Type)
INSERT INTO CapsPay.Pr_Tax_Type 
(Tax_Type,
Description,
Symmetry_Id,
Overhead_Type,
Overhead_Type_Cc,
Overhead_Type_Uf,
State,
Is_Employer,
Is_Fed,
Is_State,
Is_Local,
Is_Symmetry,
Is_Rate_Available,
Is_Exclude_Billing,
Is_Exclude_Eor,
Sort_Order,
Rev_Gl_Acct,
Exp_Gl_Acct,
Lia_Gl_Acct,
Mastertax_Code,
Wage_Base_Type,
Is_Deleted,
Update_Count,
Created_On,
Updated_On,
Updated_By)
VALUES 
('08-000-0000-ER_SUTA_SC-063',
'Colorado Support Surcharge',
@max_symmetry_id+1,
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'CO',
1,
0,
1,
0,
1,
0,
0,
0,
@max_Sort_Order+1, -- Sort_Order - smallint
'4250-00-00',
'5610-00-00',
'2470-CO-00',
NULL, -- Mastertax_Code - varchar(30)
NULL, -- Wage_Base_Type - varchar(2)
0, -- Is_Deleted - bit
0, -- Update_Count - int
GETDATE(), -- Created_On - datetime
GETDATE(), -- Updated_On - datetime
10347 -- Updated_By - int 
),(
'21-000-497367-OLF-000',
'Lyndon OLF',
@max_symmetry_id+2,
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'KY',
0,
0,
0,
1,
1,
0,
0,
0,
@max_Sort_Order+2, -- Sort_Order - smallint
'4270-00-00',
'5710-00-00',
'2490-KY-00',
NULL, -- Mastertax_Code - varchar(30)
NULL, -- Wage_Base_Type - varchar(2)
0, -- Is_Deleted - bit
0, -- Update_Count - int
GETDATE(), -- Created_On - datetime
GETDATE(), -- Updated_On - datetime
10347 -- Updated_By - int
)
END
else
begin
select 'Already exist'
end
 
--------------------------------------------------------UPDATE QUERY
 
UPDATE CapsPay.Pr_Tax_Type
SET   Is_Exclude_Billing = 0,
      Is_Exclude_Eor = 0,
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type In ('08-000-0000-ER_SUTA_SC-005','21-037-0000-SCT-000','00-000-0000-ER_RRTA2-000',
'00-000-0000-RRTA2-000','21-007-0000-OLF-000','21-041-0000-OLF-000','39-000-1058142-CITY-000')