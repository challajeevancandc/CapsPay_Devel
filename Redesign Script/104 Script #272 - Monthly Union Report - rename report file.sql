IF EXISTS(SELECT 1 FROM capspay.rp_report WHERE report_code = 'TJ_MOUNION' AND Is_Deleted=0 AND File_name != 'monthly_union.jasper')
	UPDATE capspay.rp_report SET File_Name = 'monthly_union.jasper' WHERE report_code = 'TJ_MOUNION' AND Is_Deleted = 0 AND File_name != 'monthly_union.jasper'
ELSE
	PRINT 'Not updated:  TJ_MOUNION was already updated with the jasper report:  monthly_union.jasper'


