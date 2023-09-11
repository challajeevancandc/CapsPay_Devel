/*
UPDATE pt 
SET pt.Is_Exclude_Billing=1,pt.Is_Exclude_Eor=1,pt.Symmetry_Id=-1
 --Tax_Type    Description    Symmetry_Id
--08-000-0000-ER_FLI-000    Colorado Medical Leave Insurance    36370071
--08-000-0000-FLI-000    Colorado Paid Family    36370070
--41-000-0000-ER_FLI-000    Oregon Medical Leave Tax    36370073
--41-000-0000-FLI-000    Oregon Paid Family    36370072
--SELECT * 
FROM CapsPay.Pr_Tax_Type pt WHERE Description LIKE '%corp%' and state = 'KY' AND Is_Deleted = 0 order by 3
WHERE (Tax_Type IN 
('08-000-0000-ER_FLI-000',
'08-000-0000-FLI-000',
'41-000-0000-ER_FLI-000',
'41-000-0000-FLI-000')
OR Tax_Type_Id IN (5069 ))
AND Is_Employer = 1
GO
SELECT * 
FROM CapsPay.Pr_Tax_Type pt WHERE state = 'KY' AND Is_Deleted = 0 order by 3


*/

INSERT INTO CapsPay.Pr_Tax_Type
(
    Tax_Type,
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
    Updated_By
)
SELECT '21-000-0000-SIT-CORP',
       'Kentucky Corp Tax',
       Symmetry_Id,
       Overhead_Type,
       Overhead_Type_Cc,
       Overhead_Type_Uf,
       'KY',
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
       '2460-KY-10',
       'KYCORP',
       Wage_Base_Type,
       0,
       0,
       Created_On,
       GETDATE(),
       30819 
FROM CapsPay.Pr_Tax_Type
WHERE Tax_Type_Id = 13258
GO