IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Schedule_Jobs
    WHERE Schedule_Job = 'Auto_Send_Invoice_Report_Mail'
          AND Is_Deleted = 0
)
BEGIN

    UPDATE CapsPay.Schedule_Jobs
    SET Is_Deleted = 0
    WHERE Schedule_Job = 'Auto_Send_Invoice_Report_Mail';


END;
ELSE
BEGIN
    PRINT 'Already EXISTS';
END;

