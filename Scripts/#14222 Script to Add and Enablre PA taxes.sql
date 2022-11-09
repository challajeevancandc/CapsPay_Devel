IF NOT EXISTS (SELECT * FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN ('42-041-1216336-LST-216503','42-007-1214884-EIT-045453'))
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
VALUES ('42-041-1216336-LST-216503', -- Tax_Type - varchar(50)
'Lower Allen, Township of - LST', -- Description - varchar(255)
@max_symmetry_id+1, -- Symmetry_Id - bigint
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'PA', -- State - varchar(2)
0, -- Is_Employer - bit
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
VALUES ('42-007-1214884-EIT-045453', -- Tax_Type - varchar(50)
'Monaca, Borough of - EIT', -- Description - varchar(255)
@max_symmetry_id+1, -- Symmetry_Id - bigint
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'PA', -- State - varchar(2)
0, -- Is_Employer - bit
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
WHERE  Tax_Type IN('42-007-1214884-LST-042003',
'42-007-1214884-LST-045453',
'42-011-1214938-LST-069353',
'42-017-1216020-LST-098202',
'42-027-1215062-LST-177003',
'42-029-1216143-LST-158503',
'42-029-1216152-LST-158503',
'42-045-1215176-LST-234103',
'42-045-1215181-EIT-239652',
'42-045-1215185-LST-239652',
'42-045-1216378-LST-158503',
'42-045-1216383-LST-234502',
'42-063-1216533-LST-030603',
'42-125-1215681-LST-633903',
'42-127-1215689-LST-648903')