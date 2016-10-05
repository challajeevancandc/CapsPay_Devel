UPDATE Capspay.Rp_Report
SET    file_name = 'local_tax_deposit_residency.jasper',
       update_count = update_count + 1,
       updated_on = GETDATE()
WHERE  report_id = 692 