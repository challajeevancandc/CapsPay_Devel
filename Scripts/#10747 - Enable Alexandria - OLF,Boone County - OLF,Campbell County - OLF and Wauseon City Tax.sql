USE Caps_Pay_Payroll_Dev_Redesign
SELECT * FROM SymmetryTaxes.dbo.version
SELECT * FROM CapsPay.Sys_Security_User WHERE User_Id = 'ktonduru';
UPDATE CapsPay.Pr_Tax_Type SET Is_Exclude_Billing = 0 , Is_Exclude_Eor = 0 WHERE Tax_Type IN ('21-000-485831-OLF-000','21-015-0000-OLF-000','21-037-0000-OLF-000','39-000-1047628-CITY-000')