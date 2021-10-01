Create Procedure CapsPay.usp_auto_checks_print_schedule_invoice_List
AS
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET NOCOUNT ON;
BEGIN

	SELECT ig.invoice_group_id as invoiceGroupId, 
		   ig.eor_id as eorId, 
		   ig.client_id as clientId, 
		   ig.project_id as projectId, 
		   ig.is_finalized as isFinalized, 
		   ig.pay_date as payDate, 
		   IIF(ISNULL(ig.Is_Auto_Mode,0)=1,'Y','N') as isAutoMode, 
		   ig.approval_status as approvalStatus, 
		   ig.check_Print_Date as checkPrintDate, 
		   ofc.bank_id as bankId, 
		   ig.office_id as officeId,
		   ISNull(Ig.Is_ach_debit_approved, 0) AS isAchdebitapproved, 
		   inv.Credit_Terms as creditTerms
	FROM capspay.pr_invoice_group ig with (NOLOCK)
	INNER JOIN capspay.ax_office ofc with (NOLOCK) on ig.office_id = ofc.office_id and ofc.is_deleted=0
	INNER JOIN capspay.Pr_Invoice inv with (NOLOCK) on ig.invoice_group_id = inv.invoice_group_id and inv.is_deleted=0
	WHERE ig.Status='PROCESSED' 
			AND (ig.is_ready_to_print=0 OR ig.is_ready_to_print IS NULL)
			AND ig.Is_Auto_Mode=1
			AND (ig.Is_Checks_Printed=0 or ig.Is_Checks_Printed IS NULL)
			AND ig.check_Print_Date = convert(date,sysdatetime())
END