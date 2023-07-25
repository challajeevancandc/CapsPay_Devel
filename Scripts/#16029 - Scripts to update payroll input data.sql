IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Rp_Report
    WHERE Report_Code = 'TJ_TIMECARD_CREATION_PAYLOAD'
          AND Sproc = 'rp_payroll_input_data'
)
BEGIN

    UPDATE rpt
    SET rpt.File_Name = NULL,
        rpt.Sproc = 'rp_payroll_input_data',
        rpt.Report_Formats = 'xlsx'
    FROM CapsPay.Rp_Report rpt
    WHERE rpt.Report_Code = 'TJ_TIMECARD_CREATION_PAYLOAD';


END;
ELSE
BEGIN
    PRINT 'Already EXISTS';
END;



