IF NOT EXISTS (SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Is_Deleted=0 and  Tax_Type IN ('42-071-1215339-LST-363603', '22-000-0000-ER_FLI-000'))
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
	'42-071-1215339-LST-363603',
	'City of Lancaster - LST',
	-1,
	NULL, -- Overhead_Type - varchar(10)
	NULL, -- Overhead_Type_Cc - varchar(10)
	NULL, -- Overhead_Type_Uf - varchar(10)
	'PA', -- State
	0, 	  -- Is_Employer
	0,    -- Is_Fed
	0,    -- Is_State
	1,	  -- Is_Local
	1,    -- Is_Symmetry
	0,
	0,
	0,
	@max_Sort_Order+1, -- Sort_Order - smallint
	'4270-00-00',		
	'5710-00-00',
	'2490-PA-00',
	'PALST 363603', -- Mastertax_Code - varchar(30)
	NULL, -- Wage_Base_Type - varchar(2)
	0, -- Is_Deleted - bit
	0, -- Update_Count - int
	GETDATE(), -- Created_On - datetime
	GETDATE(), -- Updated_On - datetime
	10347, -- Updated_By - int
	'US', -- Country
	NULL  -- W2_Local
)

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
	'22-000-0000-ER_FLI-000',
	'Maine PFML Non Resident Rate',
	@max_symmetry_id+1,
	NULL, -- Overhead_Type - varchar(10)
	NULL, -- Overhead_Type_Cc - varchar(10)
	NULL, -- Overhead_Type_Uf - varchar(10)
	'ME', -- State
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
	'5710-00-00',
	'2460-ME-00',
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
 
--------------------------------------

-- Enabling Taxes
UPDATE CapsPay.Pr_Tax_Type
SET   Is_Exclude_Billing = 0,
      Is_Exclude_Eor = 0,
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type = '42-107-1216997-LST-540803'
				  
UPDATE CapsPay.Pr_Tax_Type
SET   Is_Exclude_Billing = 0,
      Is_Exclude_Eor = 0,
	  Mastertax_Code = 'GALLIOHCWT',
	  W2_Local = 'GALLIPOLIS',
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type = '39-000-1077526-CITY-000'

UPDATE CapsPay.Pr_Tax_Type
SET   W2_Local = '58',
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type = '42-115-1215612-EIT-586503'