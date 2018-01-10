UPDATE Capspay.Rp_Report
SET    file_name = 'union_dga.jasper',
       is_crystal = 0,
       updated_on = GETDATE()
WHERE  report_name = 'Union Report - DGA' 
