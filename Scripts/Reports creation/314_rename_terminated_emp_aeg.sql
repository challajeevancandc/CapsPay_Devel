UPDATE Capspay.Rp_Report
SET    file_name = 'terminated_emp_aeg.jasper',
       update_count = update_count + 1,
       updated_on = GETDATE()
WHERE  report_id = 593 
