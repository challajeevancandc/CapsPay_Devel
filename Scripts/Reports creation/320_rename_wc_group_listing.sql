UPDATE Capspay.Rp_Report
SET    file_name = 'wc_group_listing.jasper',
       update_count = update_count + 1,
       updated_on = GETDATE()
WHERE  report_id = 702 
