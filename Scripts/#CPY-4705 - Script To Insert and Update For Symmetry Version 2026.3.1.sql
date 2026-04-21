IF NOT EXISTS (SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Is_Deleted=0 and  Tax_Type IN ('53-000-0000-ER_LTI-000'))
BEGIN
DECLARE @max_symmetry_id INT=(SELECT MAX(symmetry_id)
FROM CapsPay.Pr_Tax_Type)
DECLARE @max_Sort_Order INT=(SELECT MAX(Sort_Order)
        FROM   CapsPay.Pr_Tax_Type)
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
	Updated_By,
	Country,
    W2_Local
)
VALUES 
(
	'53-000-0000-ER_LTI-000',
	'Washington Employer LTI tax',
	@max_symmetry_id+1,
	NULL, -- Overhead_Type - varchar(10)
	NULL, -- Overhead_Type_Cc - varchar(10)
	NULL, -- Overhead_Type_Uf - varchar(10)
	'WA', -- State
	1, 	  -- Is_Employer
	0,    -- Is_Fed
	0,    -- Is_State
	1,	  -- Is_Local
	1,    -- Is_Symmetry
	0,
	0,
	0,
	@max_Sort_Order+1, -- Sort_Order - smallint
	'4270-00-00',		
	'5690-00-00',
	'2490-WA-00',
	NULL, -- Mastertax_Code - varchar(30)
	NULL, -- Wage_Base_Type - varchar(2)
	0, -- Is_Deleted - bit
	0, -- Update_Count - int
	GETDATE(), -- Created_On - datetime
	GETDATE(), -- Updated_On - datetime
	10347, -- Updated_By - int
	'US', -- Country
	NULL  -- W2_Local
)
END
else
begin
select 'Already exist'
end
 
-------------------UPDATE QUERY---------------------------

UPDATE CapsPay.Pr_Tax_Type
SET   Is_Exclude_Billing = 0,
      Is_Exclude_Eor = 0,
	  Mastertax_Code = 'ELSKYCWT',
	  W2_Local = 'Elsmere',
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type = '21-000-491746-OLF-000'
