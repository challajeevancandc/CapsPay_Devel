IF NOT EXISTS (SELECT 1 FROM CapsPay.Pr_Tax_Type  WHERE Tax_Type in ('08-000-0000-FLI-000','08-000-0000-ER_FLI-000','41-000-0000-FLI-000','41-000-0000-ER_FLI-000','21-000-499923-OLF-000'))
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
VALUES ('08-000-0000-FLI-000', -- Tax_Type - varchar(50)
'Colorado Paid Family', -- Description - varchar(255)
@max_symmetry_id+1, -- Symmetry_Id - bigint
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'CO', -- State - varchar(2)
0, -- Is_Employer - bit
0, -- Is_Fed - bit
0, -- Is_State - bit
1, -- Is_Local - bit
1, -- Is_Symmetry - bit
0, -- Is_Rate_Available - bit
0, -- Is_Exclude_Billing - bit
0, -- Is_Exclude_Eor - bit
@max_sort_order+1, -- Sort_Order - smallint
'4270-00-00', -- Rev_Gl_Acct - varchar(30)
'5710-00-00', -- Exp_Gl_Acct - varchar(30)
'2490-CO-00', -- Lia_Gl_Acct - varchar(30)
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
VALUES ('08-000-0000-ER_FLI-000', -- Tax_Type - varchar(50)
'Colorado Medical Leave Insurance', -- Description - varchar(255)
@max_symmetry_id+2, -- Symmetry_Id - bigint
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'CO', -- State - varchar(2)
0, -- Is_Employer - bit
0, -- Is_Fed - bit
0, -- Is_State - bit
1, -- Is_Local - bit
1, -- Is_Symmetry - bit
0, -- Is_Rate_Available - bit
0, -- Is_Exclude_Billing - bit
0, -- Is_Exclude_Eor - bit
@max_sort_order+2, -- Sort_Order - smallint
'4270-00-00', -- Rev_Gl_Acct - varchar(30)
'5710-00-00', -- Exp_Gl_Acct - varchar(30)
'2490-CO-00', -- Lia_Gl_Acct - varchar(30)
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
VALUES ('41-000-0000-FLI-000', -- Tax_Type - varchar(50)
'Oregon Paid Family', -- Description - varchar(255)
@max_symmetry_id+3, -- Symmetry_Id - bigint
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'OR', -- State - varchar(2)
0, -- Is_Employer - bit
0, -- Is_Fed - bit
0, -- Is_State - bit
1, -- Is_Local - bit
1, -- Is_Symmetry - bit
0, -- Is_Rate_Available - bit
0, -- Is_Exclude_Billing - bit
0, -- Is_Exclude_Eor - bit
@max_sort_order+1, -- Sort_Order - smallint
'4270-00-00', -- Rev_Gl_Acct - varchar(30)
'5710-00-00', -- Exp_Gl_Acct - varchar(30)
'2490-OR-00', -- Lia_Gl_Acct - varchar(30)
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
VALUES ('41-000-0000-ER_FLI-000', -- Tax_Type - varchar(50)
'Oregon Medical Leave Tax', -- Description - varchar(255)
@max_symmetry_id+4, -- Symmetry_Id - bigint
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'OR', -- State - varchar(2)
1, -- Is_Employer - bit
0, -- Is_Fed - bit
0, -- Is_State - bit
1, -- Is_Local - bit
1, -- Is_Symmetry - bit
0, -- Is_Rate_Available - bit
0, -- Is_Exclude_Billing - bit
0, -- Is_Exclude_Eor - bit
@max_sort_order+4, -- Sort_Order - smallint
'4270-00-00', -- Rev_Gl_Acct - varchar(30)
'5710-00-00', -- Exp_Gl_Acct - varchar(30)
'2490-OR-00', -- Lia_Gl_Acct - varchar(30)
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
VALUES ('21-000-499923-OLF-000', -- Tax_Type - varchar(50)
'Olive Hill OLF tax', -- Description - varchar(255)
@max_symmetry_id+5, -- Symmetry_Id - bigint
NULL, -- Overhead_Type - varchar(10)
NULL, -- Overhead_Type_Cc - varchar(10)
NULL, -- Overhead_Type_Uf - varchar(10)
'KY', -- State - varchar(2)
0, -- Is_Employer - bit
0, -- Is_Fed - bit
0, -- Is_State - bit
1, -- Is_Local - bit
1, -- Is_Symmetry - bit
0, -- Is_Rate_Available - bit
0, -- Is_Exclude_Billing - bit
0, -- Is_Exclude_Eor - bit
580, -- Sort_Order - smallint
'4270-00-00', -- Rev_Gl_Acct - varchar(30)
'5710-00-00', -- Exp_Gl_Acct - varchar(30)
'2490-KY-00', -- Lia_Gl_Acct - varchar(30)
NULL, -- Mastertax_Code - varchar(30)
NULL, -- Wage_Base_Type - varchar(2)
0, -- Is_Deleted - bit
0, -- Update_Count - int
GETDATE(), -- Created_On - datetime
GETDATE(), -- Updated_On - datetime
10347 -- Updated_By - int
)
END


