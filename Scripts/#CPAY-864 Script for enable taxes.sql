
UPDATE CapsPay.Pr_Tax_Type
SET Is_Exclude_Billing = 0,
    Is_Exclude_Eor = 0,
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE  Tax_Type IN ('08-000-0000-ER_SUTA_SC-005','08-000-0000-ER_SUTA_SC-063','16-000-0000-ER_SUTA_SC-013','16-000-0000-ER_SUTA_SC-049','46-000-0000-ER_SUTA_SC-033','39-000-1048667-CITY-000','34-000-0000-ER_POP-001')
AND Is_Deleted=0;

--------------------------------------------------------------------------------------------------------------------------------------------



UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Maine Competitive Skills Scholarship Fund',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='23-000-0000-ER_SUTA_SC-041'
AND Is_Deleted=0


UPDATE CapsPay.Pr_Tax_Type
SET Description = 'New Jersey Waterfront Payroll Tax',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='34-000-0000-ER_POP-001'
AND Is_Deleted=0


UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Kentucky Service Capacity Upgrade Fund',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='21-000-0000-ER_SUTA_SC-059'
AND Is_Deleted=0

UPDATE CapsPay.Pr_Tax_Type
SET Description = 'New Jersey Workforce Development/Supplemental Workforce Funds',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='34-000-0000-ER_SUTA_SC-048'
AND Is_Deleted=0



UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Baltimore OH City Tax',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='39-000-1064378-CITY-000'
AND Is_Deleted=0


UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Village of Indian Hill City Tax',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='39-000-1079598-CITY-000'
AND Is_Deleted=0


UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Aliquippa, City of - EIT - Aliquippa S D (040503)',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='42-007-1214861-EIT-040503'
AND Is_Deleted=0



UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Aliquippa, City of - LST - Aliquippa S D (040503)',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='42-007-1214861-LST-040503'
AND Is_Deleted=0


UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Vermont Health Care Fund Contribution Assessment',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='50-000-0000-ER_EHT-000'
AND Is_Deleted=0



UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Washington Paid Family & Medical Leave - Employee',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='53-000-0000-FLI-000'
AND Is_Deleted=0




UPDATE CapsPay.Pr_Tax_Type
SET Description = 'Northern Mariana Islands Wage and Salary Tax',
	Updated_By = 10347,
    Updated_On = GETDATE()
where Tax_Type='69-000-0000-WST-000'
AND Is_Deleted=0







