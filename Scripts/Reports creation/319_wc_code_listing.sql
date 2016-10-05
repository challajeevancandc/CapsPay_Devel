UPDATE Capspay.Rp_Report
SET    file_name = 'wc_code_listing.jasper',
       updated_on = GETDATE(),
       update_count = update_count + 1
WHERE  report_id = 701 

 