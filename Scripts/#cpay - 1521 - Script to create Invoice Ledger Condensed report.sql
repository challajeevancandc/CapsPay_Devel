IF EXISTS
(
    SELECT 1
    FROM CapsPay.Rp_Report
    WHERE Report_Code = 'INVOICE_LEDGER_CONDENSED'
          AND Is_Deleted = 0
)
    PRINT 'Not adding: INVOICE_LEDGER_CONDENSED already exists in rp_report';
ELSE
    INSERT INTO CapsPay.Rp_Report
    (
        Report_Code,
        Report_Name,
        Is_Usercol,
        Is_Kodak_Report,
        Export_Dir,
        Child_Report_Code,
        Is_Exportpdf,
        Is_Check,
        Is_Run_By_Invoice,
        Is_Run_By_Cpjn,
        Is_Generic_Disk_Export,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Crystal,
        File_Name,
        Output_File_Name_Style,
        Is_Database_Connection,
        Report_Formats,
        Sproc
    )
    VALUES
    ('INVOICE_LEDGER_CONDENSED', 'Invoice Ledger - Condensed', 0, 0, NULL, NULL, 0, 0, 0, 0, 0, 0, 0, GETDATE(), 10347,
     0  , NULL, 0, 0, 'PDF,CSV', 'rp_invoice_ledger_Condensed');

IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Rp_Report_Param
    WHERE Param_Id IN ( 92, 8 )
          AND Report_Id IN
              (
                  SELECT Report_Id
                  FROM CapsPay.Rp_Report
                  WHERE Report_Code = 'INVOICE_LEDGER_CONDENSED'
                        AND Is_Deleted = 0
              )
          AND Is_Deleted = 0
)
    INSERT INTO CapsPay.Rp_Report_Param
    (
        Report_Id,
        Param_Id,
        Display_Order,
        Param_Code,
        Param_Prompt,
        Source_Sql,
        Default_Sql,
        Is_Required,
        Is_Ignore_If_Empty,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    VALUES
    (
        (
            SELECT Report_Id
            FROM CapsPay.Rp_Report
            WHERE Report_Code = 'INVOICE_LEDGER_CONDENSED'
        ), 92, 1, 'Customer#', 'Customer#', '', '', 0, NULL, 0, 0, GETDATE(), 10347),
    (
        (
            SELECT Report_Id
            FROM CapsPay.Rp_Report
            WHERE Report_Code = 'INVOICE_LEDGER_CONDENSED'
        ), 8, 2, NULL, NULL, '', '', 0, NULL, 0, 0, GETDATE(), 6736);
ELSE
    SELECT 'Already Exist';
