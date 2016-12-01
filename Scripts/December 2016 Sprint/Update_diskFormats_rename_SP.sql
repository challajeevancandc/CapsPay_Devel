UPDATE CapsPay.Ax_Disk_Format SET Disk_Format = 'CPAS_FTV' WHERE Disk_Format_Id = 40
UPDATE CapsPay.Ax_Disk_Format SET Disk_Format = 'CPAS_Cons' WHERE Disk_Format_Id = 50
UPDATE CapsPay.Rp_Report SET Sproc = 'rp_cost_code_export_cpas_ftv' WHERE Report_Id = 1000 -- rp_cost_code_export_cpas_bmp
