UPDATE
    CapsPay.Rp_Report
SET
    Report_Name = 'Invoice Fringe Extended by CPJN',
    Report_Code = 'TJ_INVOICE_FRINGE_EXTENDED_BY_CPJN'
WHERE
    Report_Code = 'TJ_COST_CODE_REPORT_OCC_XLSX';

UPDATE
    CapsPay.Rp_Report
SET
    Is_Deleted = 1,
    Updated_On = GETDATE()
WHERE
    Report_Code = 'TJ_INVOICE LEDGER CONDENSED';

UPDATE
    CapsPay.Rp_Report
SET
    Is_Deleted = 1,
    Updated_On = GETDATE()
WHERE
    Report_Code = 'TJ_GLSUMMARY';

