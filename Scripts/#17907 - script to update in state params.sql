UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET regexdescription = 'The total withholding allowance dollar amount from Form IA W-4',
    certificatelineno = 'Form IA W-4, Line 6',
    helptext = 'The total withholding allowance dollar amount from Form IA W-4'
WHERE uTaxID = '19-000-0000-SIT-000';


UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '13-000-0000-SIT-000'
WHERE stateabbrev = 'GA';


UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET helptext = 'A-Single, B-Married Filing Separate or Married Filing Joint both spouses
working, C-Married Filing Joint one spouse working, or D-Head of Household'
WHERE stateabbrev = 'GA'
      AND description = 'Filing status';