CREATE PROCEDURE Capspay.usp_dd_to_bank (@P_Bank_Id      TINYINT,
                                        @P_Order_By     VARCHAR(100),
                                        @P_Pageoffset   BIGINT,
                                        @P_Filter_Param VARCHAR(200))
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Total_Rec_Count INT
      DECLARE @V_Sql NVARCHAR(4000)

      CREATE TABLE #tmp_results
        (
           checknumber      BIGINT,
           employeename     VARCHAR(300),
           ssn              VARCHAR(15),
           amcustomernumber VARCHAR(20),
           invoicegroupid   BIGINT,
           invoiceid        BIGINT,
           batchid          BIGINT,
           checkamount      DECIMAL(18, 2),
           totalcount       INT
        )

      SET @V_Sql='Insert Into #tmp_results Select *
	 From (
	 SELECT     Pp.check_number AS checkNumber,
                 concat(Ps.first_name, '' '', Ps.middle_initial, '' '', Ps.last_name) AS employeeName,
                 Ps.ssn AS ssn,
                 cl.Am_Customer_Num AS amCustomerNumber,
                 Ig.invoice_group_id AS invoiceGroupId,
                 Inv.invoice_num AS invoiceId,
                 Pb.batch_id AS batchId,
                 Pp.amount AS checkAmount,
                 0 AS totalCount			  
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
                 AND isnull(Pp.payment_status, '''') = ''''
                 AND ig.bank_id = '
                 + CONVERT(VARCHAR, @P_Bank_Id)
                 + '
                 AND Pp.payment_type = ''D''
			  AND ps.Pay_Date=CONVERT(DATE, GETDATE())  ) as a Where 1=1 '
                 + @P_Filter_Param

      EXEC sp_executesql
        @V_Sql

      UPDATE #tmp_results
      SET    totalcount = (SELECT COUNT(*) #tmp_results)

      SET @V_Sql='Select * From #tmp_results '
                 + iif(@P_Order_By IS NOT NULL, 'Order By '+@P_Order_By+' Offset '+CONVERT(VARCHAR, @P_Pageoffset)+' Rows Fetch Next 500 Rows Only ', 'Order By checkNumber Desc Offset '+CONVERT(
                 VARCHAR
                 ,
                 @P_Pageoffset)+' Rows Fetch Next 100 Rows Only')

      EXEC sp_executesql
        @V_Sql
  END 
