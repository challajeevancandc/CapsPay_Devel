IF NOT EXISTS (SELECT 1 FROM CapsPay.Pr_Tax_Type  WHERE Tax_Type in ('25-000-0000-ER_EMACS-000'))
BEGIN
DECLARE @max_symmetry_id INT=(SELECT MAX(symmetry_id)
FROM CapsPay.Pr_Tax_Type),
@max_sort_order INT =(SELECT MAX(Sort_Order)
FROM CapsPay.Pr_Tax_Type)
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
VALUES ('25-000-0000-ER_EMACS-000', -- Tax_Type - varchar(50)
'Massachusetts EMACS', -- Description - varchar(255)
@max_symmetry_id+1, -- Symmetry_Id - bigint
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'MA', -- State - varchar(2)
0, -- Is_Employer - bit
0, -- Is_Fed - bit
0, -- Is_State - bit
1, -- Is_Local - bit
1, -- Is_Symmetry - bit
0, -- Is_Rate_Available - bit
0, -- Is_Exclude_Billing - bit
0, -- Is_Exclude_Eor - bit
@max_sort_order+1, -- Sort_Order - smallint
'4250-00-00', -- Rev_Gl_Acct - varchar(30)
'5610-00-00', -- Exp_Gl_Acct - varchar(30)
'2470-MA-00', -- Lia_Gl_Acct - varchar(30)
NULL, -- Mastertax_Code - varchar(30)
NULL, -- Wage_Base_Type - varchar(2)
0, -- Is_Deleted - bit
0, -- Update_Count - int
GETDATE(), -- Created_On - datetime
GETDATE(), -- Updated_On - datetime
10347 -- Updated_By - int
)
END;

UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 0,
       Is_Exclude_Eor = 0,
	   Updated_On = GETDATE(),
	   Updated_By = 10347
WHERE  Tax_Type IN('42-017-1214970-LST-097203',
'42-133-1217310-LST-671803',
'39-000-1084030-CITY-000',
'39-000-1056789-CITY-000',
'39-000-1049225-CITY-000');


UPDATE CapsPay.Pr_Tax_Type
SET    Is_Exclude_Billing = 1,
       Is_Exclude_Eor = 1,
	   Updated_On = GETDATE(),
	   Updated_By = 10347
WHERE  Tax_Type IN('39-000-1064318-CITY-000');