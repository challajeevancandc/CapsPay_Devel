ALTER TABLE dbo.pr_invoice_messages ADD Invoice_Group_Id BIGINT
GO
ALTER TABLE dbo.Pr_Invoice_Messages ADD Severity VARCHAR(3) NULL
GO
ALTER TABLE dbo.Pr_Invoice_Messages ALTER COLUMN idInvoice INT NULL
GO

ALTER TABLE dbo.Pr_Invoice_Messages ALTER COLUMN idInvoice_sheet INT NULL
GO

Alter table Pr_Invoice_Messages Alter Column [Type] VARCHAR(10)
GO
GO

INSERT INTO dbo.Pr_Invoice_Messages
SELECT NULL AS Invoice_Id,
NULL AS Invoice_Sheet_Id,
process_type,
Compute_Msg,
Deleted,
create_datetime,
update_user,
idInvoice_group,
severity
FROM dbo.Tc_Timecard_Msgs
WHERE create_datetime>=DATEADD(WEEK,-3,GETDATE())
ORDER BY create_datetime DESC