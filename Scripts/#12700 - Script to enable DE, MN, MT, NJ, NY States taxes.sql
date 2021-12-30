update [CapsPay].[Pr_Tax_Type] set is_Exclude_Billing=0 
where 
tax_type in 
('10-000-0000-ER_SUTA_SC-008',
'27-000-0000-ER_SUTA_SC-019',
'27-000-0000-ER_SUTA_SC-042',
'30-000-0000-ER_SUTA_SC-022',
'34-000-0000-ER_SUTA_SC-048',
'36-000-0000-ER_SUTA_SC-025')