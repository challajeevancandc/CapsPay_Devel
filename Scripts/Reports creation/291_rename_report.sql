UPDATE Capspay.Rp_Report
SET    file_name = 'production_tax_credit.jasper',
       update_count = update_count + 1,
       is_crystal = 0,
       updated_on = GETDATE()
WHERE  report_id = 604
       AND report_code = 'TJ_PRODTAX' 
