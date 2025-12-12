-- CPY-1695 
-- 02870688: Symmetry tax - turn off NY Re-Employment Service Fund Employer tax

/*
Please turn off Symmetry tax: New York Re-Employment Service Fund.

*/

update CAPSPAY.Pr_Tax_Type 
set Is_Exclude_Billing = 1,	Is_Exclude_Eor = 1
-- select * from CAPSPAY.Pr_Tax_Type
where tax_type_id=5070