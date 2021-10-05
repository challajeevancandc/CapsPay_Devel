CREATE Procedure CapsPay.usp_process_funds_receive
(@P_Date DATE,@P_User_Id BIGINT)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
	BEGIN TRY
	
	    IF @P_Date IS NULL 
	    RETURN;
	
		DROP TABLE IF EXISTS #fundsReceiveInvoices;
	
		SELECT inv.Invoice_Num as invoiceNum,
			   ig.Invoice_Group_Id as invoiceGroupId,
			   paid.Amount as amount, 
			   ig.invoice_amount invoiceAmount,
			   case when ig.Invoice_Amount=paid.Amount then 1 else 0 end amtMatched,
			   ig.Eor_Id AS eorId,
			   ig.Is_Finalized AS isFinalized
		Into #fundsReceiveInvoices
		FROM capspay.Pr_Invoice_Payment_Batch iba (NOLOCK)
			INNER JOIN capspay.Pr_Invoice_Payment paid (NOLOCK) ON iba.Invoice_Payment_Batch_Id = paid.Invoice_Payment_Batch_Id AND paid.is_deleted = 0
			INNER JOIN capspay.pr_invoice inv (NOLOCK) ON paid.Invoice_Id = inv.Invoice_Id AND inv.is_deleted = 0
			INNER JOIN capspay.Pr_Invoice_Group ig (NOLOCK) ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND ig.is_deleted = 0
		WHERE iba.Is_Deleted=0 
			AND CONVERT(date, iba.Created_On) = @P_Date
			AND inv.Credit_Terms in ('COD ACH') AND ISNULL(ig.Is_ACH_Debit,0)=1
			AND ISNULL(ig.is_ach_debit_approved,0)=0;

		CREATE INDEX IX_#fundsReceiveInvoices_invoiceGroupId ON #fundsReceiveInvoices(invoiceGroupId) INCLUDE(amtMatched);
	
		BEGIN TRAN;
			UPDATE ig
			SET    is_ach_debit_approved = 1,
			       ach_debit_approve_date = GETDATE(),
				   ig.ACH_Debit_Approve_By = @P_User_Id
			From CapsPay.Pr_Invoice_Group ig
			INNER JOIN #fundsReceiveInvoices fri on fri.invoiceGroupId=ig.Invoice_Group_Id
			WHERE  fri.amtMatched=1
			AND ISNULL(ig.is_ach_debit_approved,0)=0;
		Commit TRAN;
	
		Select invoiceNum,
			   invoiceGroupId,
			   amount,
			   invoiceAmount,
			   amtMatched,
			   eorId,
			   isFinalized
		From #fundsReceiveInvoices;
	
		DROP TABLE IF EXISTS #fundsReceiveInvoices;
	
	END TRY
	BEGIN CATCH
		
		ROLLBACK TRAN;
	    
		THROW;
	
	END CATCH
END