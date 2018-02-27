CREATE TRIGGER trgPr_Invoice_Group_Is_ACH_Debit ON CapsPay.Pr_Invoice_Group
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
	IF UPDATE(Is_Checks_Printed) OR UPDATE(Is_DD_Created)
	BEGIN
		UPDATE CapsPay.Pr_Invoice_Group
			SET Is_ACH_Debit = 1,
				ACH_Debit_Date = GETDATE()
		FROM inserted
		JOIN capspay.pr_invoice_group ig
			ON inserted.invoice_group_id = ig.invoice_group_id
			AND ig.is_deleted = 0
			AND inserted.is_deleted = 0
			AND inserted.Is_ACH_Debit = 0
			AND (inserted.Is_Checks_Printed = 1 OR inserted.Is_Dd_Created = 1)
		JOIN capspay.cl_client cli
		ON inserted.client_id = cli.client_id
		AND inserted.is_deleted = 0
		AND cli.is_deleted = 0
		JOIN capspay.cl_project proj
		ON cli.client_id = proj.client_id
		AND proj.is_deleted = 0
		AND COALESCE(CASE WHEN LEN(RTRIM(LTRIM(proj.Credit_Terms)))=0 THEN NULL ELSE proj.Credit_terms END, cli.credit_terms) = 'COD ACH'
	END
END

