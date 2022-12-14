IF NOT EXISTS (SELECT * FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN ('39-000-1056738-CITY-000','42-000-1176720-ER_POP-012',
'42-000-1213652-ER_POP-011'))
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
VALUES ('39-000-1056738-CITY-000', -- Tax_Type - varchar(50)
'Burbank City Tax', -- Description - varchar(255)
@max_symmetry_id+1, -- Symmetry_Id - bigint
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'OH', -- State - varchar(2)
0, -- Is_Employer - bit
0, -- Is_Fed - bit
0, -- Is_State - bit
1, -- Is_Local - bit
1, -- Is_Symmetry - bit
0, -- Is_Rate_Available - bit
0, -- Is_Exclude_Billing - bit
0, -- Is_Exclude_Eor - bit
@max_Sort_Order+1, -- Sort_Order - smallint
'4250-00-00', -- Rev_Gl_Acct - varchar(30)
'5610-00-00', -- Exp_Gl_Acct - varchar(30)
'2470-OH-00', -- Lia_Gl_Acct - varchar(30)
NULL, -- Mastertax_Code - varchar(30)
NULL, -- Wage_Base_Type - varchar(2)
0, -- Is_Deleted - bit
0, -- Update_Count - int
GETDATE(), -- Created_On - datetime
GETDATE(), -- Updated_On - datetime
10347 -- Updated_By - int
)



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
VALUES ('42-000-1176720-ER_POP-012', -- Tax_Type - varchar(50)
'Hazleton Payroll Preparation Tax', -- Description - varchar(255)
@max_symmetry_id+1, -- Symmetry_Id - bigint
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'PA', -- State - varchar(2)
1, -- Is_Employer - bit
0, -- Is_Fed - bit
0, -- Is_State - bit
1, -- Is_Local - bit
1, -- Is_Symmetry - bit
0, -- Is_Rate_Available - bit
0, -- Is_Exclude_Billing - bit
0, -- Is_Exclude_Eor - bit
@max_Sort_Order+1, -- Sort_Order - smallint
'4270-00-00', -- Rev_Gl_Acct - varchar(30)
'5710-00-00', -- Exp_Gl_Acct - varchar(30)
'2490-PA-00', -- Lia_Gl_Acct - varchar(30)
NULL, -- Mastertax_Code - varchar(30)
NULL, -- Wage_Base_Type - varchar(2)
0, -- Is_Deleted - bit
0, -- Update_Count - int
GETDATE(), -- Created_On - datetime
GETDATE(), -- Updated_On - datetime
10347 -- Updated_By - int
)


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
VALUES ('42-000-1213652-ER_POP-011', -- Tax_Type - varchar(50)
'Scranton Payroll Preparation Tax', -- Description - varchar(255)
@max_symmetry_id+1, -- Symmetry_Id - bigint
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'PA', -- State - varchar(2)
1, -- Is_Employer - bit
0, -- Is_Fed - bit
0, -- Is_State - bit
1, -- Is_Local - bit
1, -- Is_Symmetry - bit
0, -- Is_Rate_Available - bit
0, -- Is_Exclude_Billing - bit
0, -- Is_Exclude_Eor - bit
@max_Sort_Order+1, -- Sort_Order - smallint
'4270-00-00', -- Rev_Gl_Acct - varchar(30)
'5710-00-00', -- Exp_Gl_Acct - varchar(30)
'2490-PA-00', -- Lia_Gl_Acct - varchar(30)
NULL, -- Mastertax_Code - varchar(30)
NULL, -- Wage_Base_Type - varchar(2)
0, -- Is_Deleted - bit
0, -- Update_Count - int
GETDATE(), -- Created_On - datetime
GETDATE(), -- Updated_On - datetime
10347 -- Updated_By - int
)
END

UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 0,
       Is_Exclude_Eor = 0,
	   Updated_On = GETDATE(),
	   Updated_By = 10347
WHERE  Tax_Type IN('39-000-1065150-CITY-000',
'39-000-1058048-CITY-000',
'42-021-1216080-LST-116003',
'42-021-1216085-LST-111303',
'42-031-1216209-LST-161703',
'42-081-1215422-LST-415004',
'42-039-1216322-LST-617203',
'42-107-1217016-LST-547603',
'42-069-1215328-LST-357402')