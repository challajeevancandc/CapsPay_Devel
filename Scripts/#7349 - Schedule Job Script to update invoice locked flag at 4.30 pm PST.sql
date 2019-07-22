UPDATE inv
SET    inv.Is_Invoice_Locked_For_ACH_Debit = 1,
       inv.Invoice_Locked_Date = GETDATE()
FROM   CapsPay.Pr_Invoice_Group inv
WHERE  inv.is_deleted = 0
       AND inv.is_sent_to_accounting = 0
       AND inv.is_ach_debit = 1
       AND inv.is_invoice_locked_for_ach_debit = 0
       AND inv.status = 'Processed';