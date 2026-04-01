
update capspay.pr_tax_type
set is_exclude_billing = 0,
	is_exclude_eor = 0,
	updated_on = getdate(), 
	updated_by = 50498
where state = 'OH'
and tax_type_id = 5356