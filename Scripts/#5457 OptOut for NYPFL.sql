ALTER TABLE CapsPay.Pr_Tax_Type
  ADD is_head_tax BIT DEFAULT 0, is_allow_eor_opt_out BIT DEFAULT 0

UPDATE CapsPay.Pr_Tax_Type
SET    is_head_tax = 1,
       is_allow_eor_opt_out = 1
WHERE  tax_type = '36-000-0000-FLI-000'

UPDATE CapsPay.Eo_Eor_Employee_Head_Tax_Opt_Out
SET    tax_non_symmetry_id = (SELECT Tax_Type_Id FROM CapsPay.Pr_Tax_Type WHERE Tax_Type='36-000-0000-FLI-000')
WHERE  tax_non_symmetry_id = 64 AND Eo_Eor_Employee_Head_Tax_Opt_Out.Is_Deleted=0

