
IF NOT EXISTS(SELECT * FROM CapsPay.Pr_Tax_Type WHERE Tax_Type IN (('21-000-491228-TIF-000'),('21-013-0000-TIF-000'),
('21-107-0000-OLF-000'),('21-000-0000-DAF-001'),('21-107-0000-OLF-000'),('39-000-0000-JEDD-139')))
BEGIN
DECLARE @max_symmetry_id INT=(SELECT MAX(symmetry_id)
FROM CapsPay.Pr_Tax_Type)
INSERT INTO CapsPay.Pr_Tax_Type ( Tax_Type,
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
Updated_By )
VALUES ('21-013-0000-TIF-000', -- Tax_Type - varchar(50)
'Ferguson Blvd TIF', -- Description - varchar(255)
@max_symmetry_id+1, -- Symmetry_Id - bigint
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
601, -- Sort_Order - smallint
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
),
( '21-013-0000-TIF-000', -- Tax_Type - varchar(50)
'Boone''s Ridge TIF', -- Description - varchar(255)
@max_symmetry_id+2, -- Symmetry_Id - bigint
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
602, -- Sort_Order - smallint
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
),
('21-107-0000-OLF-000', -- Tax_Type - varchar(50)
'Hopkins County - OLF', -- Description - varchar(255)
@max_symmetry_id+3, -- Symmetry_Id - bigint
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
603, -- Sort_Order - smallint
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
),
('21-000-0000-DAF-001', -- Tax_Type - varchar(50)
'Warren County ITA Transpark Tax', -- Description - varchar(255)
@max_symmetry_id+4, -- Symmetry_Id - bigint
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
604, -- Sort_Order - smallint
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
),
('21-107-0000-OLF-000', -- Tax_Type - varchar(50)
'Hopkins County - OLF', -- Description - varchar(255)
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
605, -- Sort_Order - smallint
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
),
('39-000-0000-JEDD-139', -- Tax_Type - varchar(50)
'Etna-Reynoldsburg JEDD 7', -- Description - varchar(255)
@max_symmetry_id+6, -- Symmetry_Id - bigint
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
605, -- Sort_Order - smallint
'4270-00-00', -- Rev_Gl_Acct - varchar(30)
'5710-00-00', -- Exp_Gl_Acct - varchar(30)
'2490-OH-00', -- Lia_Gl_Acct - varchar(30)
NULL, -- Mastertax_Code - varchar(30)
NULL, -- Wage_Base_Type - varchar(2)
0, -- Is_Deleted - bit
0, -- Update_Count - int
GETDATE(), -- Created_On - datetime
GETDATE(), -- Updated_On - datetime
10347 -- Updated_By - int
),
END;

