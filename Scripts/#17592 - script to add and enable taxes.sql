IF NOT EXISTS (SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Is_Deleted=0 and  Tax_Type IN ('42-085-1176876-EIT-432503','42-085-1176876-LST-432503'))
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
('42-085-1176876-EIT-432503',
'Hermitage City EIT',
@max_symmetry_id+1,
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'PA',
0,
0,
1,
0,
1,
0,
0,
0,
@max_Sort_Order+1, -- Sort_Order - smallint
'4270-00-00',
'5710-00-00',
'2490-PA-00',
NULL, -- Mastertax_Code - varchar(30)
NULL, -- Wage_Base_Type - varchar(2)
0, -- Is_Deleted - bit
0, -- Update_Count - int
GETDATE(), -- Created_On - datetime
GETDATE(), -- Updated_On - datetime
10347 -- Updated_By - int 
),
(
'42-085-1176876-LST-432503',
'Hermitage City LST',
@max_symmetry_id+2,
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'PA',
0,
0,
1,
0,
1,
0,
0,
0,
@max_Sort_Order+2, -- Sort_Order - smallint
'4270-00-00',
'5710-00-00',
'2490-PA-00',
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
 
----------Update Query for TaxType---------------------
UPDATE
    CapsPay.Pr_Tax_Type
SET
    Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
	Updated_By=10347,
	Updated_On=GETDATE()
WHERE  Is_Deleted = 0 AND
    Tax_Type IN (
                    '42-085-1215452-LST-432503', 
					'42-013-1214940-LST-071003',
					'42-123-1217158-LST-628302',
					'42-039-1216301-LST-204703',
					'42-069-1215318-LST-665003',
					'42-035-1216259-LST-183602',
					'42-107-1217002-LST-546003',
					'42-021-1215028-LST-116003',
					'42-089-1216840-LST-452003',
					'42-123-1217175-LST-628302',
					'42-097-1216929-LST-495003',
					'42-065-1216573-LST-330803',
					'42-071-1216618-LST-362403',
					'54-000-1544587-CITY-000'
                );
				
				
-----------Update Query For Description----------------------


UPDATE 
	CapsPay.Pr_Tax_Type
SET 
	Description = 'Parkersburg City Service Fee',
	Updated_By=10347,
	Updated_On=GETDATE()
WHERE 
	Tax_Type = '54-000-1544587-CITY-000'
AND Is_Deleted = 0;
