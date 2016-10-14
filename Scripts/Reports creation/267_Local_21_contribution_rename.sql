UPDATE CapsPay.Rp_Report
SET    file_name = 'local_21_contribution.jasper',
       updated_on = GETDATE(),
       update_count = update_count + 1
WHERE  report_id = 591
       AND is_deleted = 0 
