IF NOT EXISTS (SELECT 1 FROM CapsPay.Pr_Tax_Type WHERE Is_Deleted=0 and  Tax_Type IN ('39-000-1064788-CITY-000', '26-000-621144-CITY-000'))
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
	'39-000-1064788-CITY-000',
	'Hanover City Tax',
	@max_symmetry_id+1,
	NULL, -- Overhead_Type - varchar(10)
	NULL, -- Overhead_Type_Cc - varchar(10)
	NULL, -- Overhead_Type_Uf - varchar(10)
	'OH', -- State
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
	'2490-OH-00',
	'HANOHCWT', -- Mastertax_Code - varchar(30)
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
	'26-000-621144-CITY-000',
	'Benton Harbor City Tax',
	@max_symmetry_id+2,
	NULL, -- Overhead_Type - varchar(10)
	NULL, -- Overhead_Type_Cc - varchar(10)
	NULL, -- Overhead_Type_Uf - varchar(10)
	'MI', -- State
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
	'2490-MI-00',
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

--Updating Iowa(IA) State W4 params for FILING STATUS

UPDATE capspay.symmetry_taxes_state_parms 
SET regex = '^(O|H|M|QS)$', 
	regexdescription = 'O-other, H-head of household, M-married filing jointly, or QS-qualifying surviving spouse',
	listvalues = 'O=Other, H=Head Of Household, M=Married Filing Jointly, QS=Qualifying Surviving Spouse',
	helptext = 'O-other, H-head of household, M-married filing jointly, or QS-qualifying surviving spouse'
where id = 30 
AND stateabbrev = 'IA' 
AND internalparmname = 'FILINGSTATUS' 
AND Is_Deleted = 0


-- Updating Description
UPDATE CapsPay.Pr_Tax_Type
SET   Description = 'Rhode Island TDI/TCI',
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type = '44-000-0000-SDI-000'

-- Enabling Taxes
UPDATE CapsPay.Pr_Tax_Type
SET   Is_Exclude_Billing = 0,
      Is_Exclude_Eor = 0,
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type In (
					'39-000-0000-SCHL-8701',
					'39-000-0000-SCHL-1402',
					'39-000-0000-SCHL-5402',
					'39-000-0000-SCHL-1505',
					'39-000-0000-SCHL-8603',
					'39-000-0000-SCHL-3204',
					'39-000-0000-SCHL-5505',
					'39-000-0000-SCHL-0505',
					'39-000-0000-SCHL-2514'
				  )
				  
-- Updating MasterTax_Code

UPDATE CapsPay.Pr_Tax_Type 
SET   Mastertax_Code = 'BOWLGRSD',
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type ='39-000-0000-SCHL-8701'

UPDATE CapsPay.Pr_Tax_Type 
SET   Mastertax_Code = 'CLMASLSD',
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type ='39-000-0000-SCHL-1402'

UPDATE CapsPay.Pr_Tax_Type 
SET   Mastertax_Code = 'COLDEVSD',
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type ='39-000-0000-SCHL-5402'

UPDATE CapsPay.Pr_Tax_Type 
SET   Mastertax_Code = 'FINDLCSD',
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type ='39-000-0000-SCHL-3204'

UPDATE CapsPay.Pr_Tax_Type 
SET   Mastertax_Code = 'MIUNEVSD',
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type ='39-000-0000-SCHL-5505'

UPDATE CapsPay.Pr_Tax_Type 
SET   Mastertax_Code = 'TRIMBLSD',
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type ='39-000-0000-SCHL-0505'

UPDATE CapsPay.Pr_Tax_Type 
SET   Mastertax_Code = 'WESTECSD',
	  Updated_By=10347,
	  Updated_On=GETDATE()
WHERE Tax_Type ='39-000-0000-SCHL-2514'