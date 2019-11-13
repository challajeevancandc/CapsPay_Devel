CREATE PROCEDURE CapsPay.usp_update_invoice_net
    (
      @P_Invoice_Group_Id BIGINT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		WITH ignet
		AS
        (SELECT   ISNULL(SUM(ps.Net_Amount), 0.00) AS netAmount ,
                                ps.Invoice_Group_Id ,
                                COALESCE(COUNT(*)
                                         + SUM(COALESCE(pp.Is_Sep_Expense, 0)),
                                         0) AS checksCount
                       FROM     CapsPay.Ps_Pay_Sheet ps
                                LEFT OUTER JOIN CapsPay.Ps_Payment pp ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                              AND pp.Is_Deleted = 0
                                                              AND pp.Is_Sep_Expense = 1
                                                              AND pp.Amount >= 0
                                                              AND pp.Payment_Status != 'V'
                       WHERE    ps.Is_Deleted = 0
                                AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
                                AND ps.Net_Amount >= 0
                       GROUP BY ps.Invoice_Group_Id)
        
		-- update totals
        UPDATE  invg
        SET     invg.Net_Amount = a.netAmount ,
                invg.Check_Count = a.checksCount
        FROM    CapsPay.Pr_Invoice_Group invg
                JOIN ignet AS a ON a.Invoice_Group_Id = invg.Invoice_Group_Id
                               AND invg.Is_Deleted = 0
                               AND invg.Invoice_Group_Id = @P_Invoice_Group_Id;

	UPDATE pb SET pb.Is_Do_Not_Display_Checks=1
	FROM CapsPay.Pr_Invoice_Group ig
	JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0
	JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
	WHERE ig.Is_Deleted=0 AND ig.Invoice_Group_Id=@P_Invoice_Group_Id AND ig.Net_Amount=0
	AND pb.Batch_Type IN ('Adjustment','Reissue-Checks')

    END;