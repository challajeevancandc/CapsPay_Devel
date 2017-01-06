CREATE PROCEDURE Capspay.usp_dd_to_bank (@P_Bank_Id    TINYINT,
                                         @P_Order_By   VARCHAR(100),
                                         @P_Pageoffset BIGINT,
								 @P_Filter_Param VARCHAR(200))
AS
  BEGIN
  SET NOCOUNT ON;
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Total_Rec_Count INT
	 DECLARE @V_SQL NVARCHAR(4000)

      SELECT     @Total_Rec_Count = COUNT(*)
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                            AND Ig.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment pp ON Pp.pay_sheet_id = Ps.pay_sheet_id
                                          AND Pp.is_deleted = 0
      WHERE      Ig.is_sent_to_accounting = 1
                 AND Pp.is_sent_to_bank = 0
                 AND Pp.cleared_datetime IS NULL
                 AND isnull(Pp.payment_status, '') = ''
                 AND ig.bank_id = @P_Bank_Id
                 AND Pp.payment_type = 'D'
			  AND ps.Pay_Date=CONVERT(DATE,GETDATE())

      SELECT     Pp.check_number AS checkNumber,
                 Ps.payee AS employeeName,
                 Ps.ssn AS ssn,
                 cl.Am_Customer_Num AS amCustomerNumber,
                 Ig.invoice_group_id AS invoiceGroupId,
                 Inv.invoice_num AS invoiceId,
                 Pb.batch_id AS batchId,
                 Pp.amount AS checkAmount,
                 @Total_Rec_Count AS totalCount
      INTO #tmp_results
	 FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                            AND Ig.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment pp ON Pp.pay_sheet_id = Ps.pay_sheet_id
                                          AND Pp.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Ig.invoice_group_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                        AND Pb.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id AND cl.Is_Deleted=0
	 WHERE      Ig.is_sent_to_accounting = 1
                 AND Pp.is_sent_to_bank = 0
                 AND Pp.cleared_datetime IS NULL
                 AND isnull(Pp.payment_status, '') = ''
                 AND ig.bank_id = @P_Bank_Id
                 AND Pp.payment_type = 'D'
			  AND ps.Pay_Date=CONVERT(DATE,GETDATE())
      
	 SET @V_SQL='Select * From #tmp_results Where 1=1 '+IIF(@P_Order_By IS NOT NULL, 'Order By '+@P_Order_By+' Offset '+Convert(Varchar,@P_Pageoffset)+' Rows Fetch Next 500 Rows Only ','Order By checkNumber Desc Offset '+Convert(Varchar,@P_Pageoffset)+' Rows Fetch Next 100 Rows Only')
	 
	 EXEC sp_executesql @V_SQL
  END
