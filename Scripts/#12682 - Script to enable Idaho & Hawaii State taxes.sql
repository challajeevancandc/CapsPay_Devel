update [CapsPay].[Pr_Tax_Type] set is_Exclude_Billing=0 
where 
tax_type in 
('16-000-0000-ER_SUTA_SC-049',
'15-000-0000-ER_SUTA_SC-012')