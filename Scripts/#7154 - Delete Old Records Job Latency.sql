SET NOCOUNT ON;
SET TRAN ISOLATION LEVEL Read Uncommitted;
BEGIN TRY
    DECLARE @Delete_record_count INT;
    DECLARE @sql NVARCHAR(4000);

    SELECT @Delete_record_count = 300000;

    IF OBJECT_ID('tempdb..#table_list') IS NOT NULL
      DROP TABLE #table_list;

    IF OBJECT_ID('tempdb..#Tc_Fringe_Payout_Id') IS NOT NULL
      DROP TABLE #Tc_Fringe_Payout_Id;

    IF OBJECT_ID('tempdb..#tcfTimecard_Day_Id') IS NOT NULL
      DROP TABLE #tcfTimecard_Day_Id;

    IF OBJECT_ID('tempdb..#tcgaTimecard_Gross_Id') IS NOT NULL
      DROP TABLE #tcgaTimecard_Gross_Id;

    IF OBJECT_ID('tempdb..#tcgaTimecard_Expense_Id') IS NOT NULL
      DROP TABLE #tcgaTimecard_Expense_Id;

    IF OBJECT_ID('tempdb..#empdTimecard_Deduction_Id') IS NOT NULL
      DROP TABLE #empdTimecard_Deduction_Id;

    IF OBJECT_ID('tempdb..#empmtcTimecard_Deduction_Id') IS NOT NULL
      DROP TABLE #empmtcTimecard_Deduction_Id;

    IF OBJECT_ID('tempdb..#tcdTimecard_Header_Id') IS NOT NULL
      DROP TABLE #tcdTimecard_Header_Id;

    IF OBJECT_ID('tempdb..#tcdBatch_Deduction_Id') IS NOT NULL
      DROP TABLE #tcdBatch_Deduction_Id;

    IF OBJECT_ID('tempdb..#psTc_Timecard_Header') IS NOT NULL
      DROP TABLE #psTc_Timecard_Header;

    IF OBJECT_ID('tempdb..#pbBatch_Id') IS NOT NULL
      DROP TABLE #pbBatch_Id;

    IF OBJECT_ID('tempdb..#psInvoice_Group_Id') IS NOT NULL
      DROP TABLE #psInvoice_Group_Id;

    IF OBJECT_ID('tempdb..#psPs_Payment_Id') IS NOT NULL
      DROP TABLE #psPs_Payment_Id;

    IF OBJECT_ID('tempdb..#pbInvoice_Id') IS NOT NULL
      DROP TABLE #pbInvoice_Id;

    CREATE TABLE #table_list
      (
         id        INT,
         tablename VARCHAR(500)
      );
	  Create Index IX_#table_list_tablename on #table_list(tablename);
    INSERT INTO #table_list
    SELECT 1,
           'vw_Deleted_Records_Tc_Timecard_Gross_Alloc'
    UNION ALL
    SELECT 2,
           'vw_Deleted_Records_Tc_Timecard_Expense_Alloc'
    UNION ALL
    SELECT 3,
           'vw_Deleted_Records_Tc_Timecard_Deduction_Alloc'
    UNION ALL
    SELECT 4,
           'vw_Deleted_Records_Eo_Eor_Employee_Garnishment_Credit'
    UNION ALL
    SELECT 5,
           'vw_Deleted_Records_Eo_Eor_Employee_Minor_Trust_Fund_Credit'
    UNION ALL
    SELECT 6,
           'vw_Deleted_Records_Tc_Timecard_Deduction'
    UNION ALL
    SELECT 7,
           'vw_Deleted_Records_Tc_Timecard_Billing_Workers_Comp'
    UNION ALL
    SELECT 8,
           'vw_Deleted_Records_Tc_Timecard_Billing_Tax'
    UNION ALL
    SELECT 9,
           'vw_Deleted_Records_Tc_Timecard_Billing_Fee'
    UNION ALL
    SELECT 10,
           'vw_Deleted_Records_Tc_Timecard_Billing_Deduction'
    UNION ALL
    SELECT 11,
           'vw_Deleted_Records_Tc_Other_Pay'
    UNION ALL
    SELECT 12,
           'vw_Deleted_Records_Tc_Timecard_Gross'
    UNION ALL
    SELECT 13,
           'vw_Deleted_Records_Tc_Fringe'
    UNION ALL
    SELECT 14,
           'vw_Deleted_Records_Tc_Expense'
    UNION ALL
    SELECT 15,
           'vw_Deleted_Records_Tc_Timecard_Header_Adjustment'
    UNION ALL
    SELECT 16,
           'vw_Deleted_Records_Tc_Timecard_Header_Tk'
    UNION ALL
    SELECT 17,
           'vw_Deleted_Records_Tc_Timecard_Day'
    UNION ALL
    SELECT 18,
           'vw_Deleted_Records_Ps_Eor_Tax'
    UNION ALL
    SELECT 19,
           'vw_Deleted_Records_Tc_Timecard_Msgs'
    UNION ALL
    SELECT 20,
           'vw_Deleted_Records_Tc_Timecard_Header'
    UNION ALL
    SELECT 21,
           'vw_Deleted_Records_Pa_Batch_Billing'
    UNION ALL
    SELECT 22,
           'vw_Deleted_Records_Pa_Batch_Deduction'
    UNION ALL
    SELECT 23,
           'vw_Deleted_Records_Pa_Batch_Defaults'
    UNION ALL
    SELECT 24,
           'vw_Deleted_Records_Pa_Batch_Expense_Costcode_Mapping'
    UNION ALL
    SELECT 25,
           'vw_Deleted_Records_Pa_Batch_Fee'
    UNION ALL
    SELECT 26,
           'vw_Deleted_Records_Pa_Batch_Gross_Costcode_Mapping'
    UNION ALL
    SELECT 27,
           'vw_Deleted_Records_Pa_Batch_Other_Pay_Costcode_Mapping'
    UNION ALL
    SELECT 28,
           'vw_Deleted_Records_Pa_Batch'
    UNION ALL
    SELECT 29,
           'vw_Deleted_Records_Pr_Invoice_Messages'
    UNION ALL
    SELECT 30,
           'vw_Deleted_Records_Pr_Invoice'
    UNION ALL
    SELECT 31,
           'vw_Deleted_Records_Pr_Invoice_Sheet'
    UNION ALL
    SELECT 32,
           'vw_Deleted_Records_Ps_Deduction'
    UNION ALL
    SELECT 33,
           'vw_Deleted_Records_Ps_Payment'
    UNION ALL
    SELECT 34,
           'vw_Deleted_Records_Ps_Pay_Sheet'
    UNION ALL
    SELECT 35,
           'vw_Deleted_Records_Eo_Eor_Employee_Deduction'
    UNION ALL
    SELECT 36,
           'vw_Deleted_Records_Pr_Invoice_Group'
    UNION ALL
    SELECT 37,
           'vw_Deleted_Records_Su_Text';

    SELECT DISTINCT
           tc_fringe_payout_id
    INTO   #Tc_Fringe_Payout_Id
    FROM   CapsPay.Tc_Timecard_Gross tcg
    WHERE  tcg.tc_fringe_payout_id IS NOT NULL

	Create Index IX_#Tc_Fringe_Payout_Id on #Tc_Fringe_Payout_Id(tc_fringe_payout_id)

    SELECT DISTINCT
           *
    INTO   #tcfTimecard_Day_Id
    FROM   (SELECT timecard_day_id
            FROM   CapsPay.Tc_Fringe tcf
            WHERE  tcf.timecard_day_id IS NOT NULL
            UNION ALL
            SELECT timecard_day_id
            FROM   CapsPay.Tc_Timecard_Gross
            WHERE  timecard_day_id IS NOT NULL) AS a

	Create Index IX_#tcfTimecard_Day_Id on #tcfTimecard_Day_Id(timecard_day_id)

    SELECT *
    INTO   #tcgaTimecard_Gross_Id
    FROM   (SELECT DISTINCT
                   timecard_gross_id
            FROM   CapsPay.Tc_Timecard_Gross_Alloc
            WHERE  timecard_gross_id IS NOT NULL) AS a
	Create Index IX_#tcgaTimecard_Gross_Id on #tcgaTimecard_Gross_Id(timecard_gross_id)

    SELECT *
    INTO   #tcgaTimecard_Expense_Id
    FROM   (SELECT DISTINCT
                   timecard_expense_id
            FROM   CapsPay.Tc_Timecard_Expense_Alloc
            WHERE  timecard_expense_id IS NOT NULL) AS a
	Create Index IX_#tcgaTimecard_Expense_Id on #tcgaTimecard_Expense_Id(timecard_expense_id)
    SELECT *
    INTO   #empdTimecard_Deduction_Id
    FROM   (SELECT DISTINCT
                   eor_employee_deduction_id
            FROM   CapsPay.Tc_Timecard_Deduction
            WHERE  eor_employee_deduction_id IS NOT NULL) AS a
	Create Index IX_#empdTimecard_Deduction_Id on #empdTimecard_Deduction_Id(eor_employee_deduction_id)
    SELECT *
    INTO   #empmtcTimecard_Deduction_Id
    FROM   (SELECT DISTINCT
                   timecard_deduction_id
            FROM   CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit
            WHERE  timecard_deduction_id IS NOT NULL) AS a
	Create Index IX_#empmtcTimecard_Deduction_Id on #empmtcTimecard_Deduction_Id(timecard_deduction_id)
    SELECT DISTINCT
           *
    INTO   #tcdTimecard_Header_Id
    FROM   (SELECT tcd.timecard_header_id
            FROM   CapsPay.Tc_Timecard_Day tcd
            WHERE  tcd.timecard_header_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_id
            FROM   CapsPay.Tc_Expense
            WHERE  timecard_header_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_id
            FROM   CapsPay.Tc_Other_Pay
            WHERE  timecard_header_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_id
            FROM   CapsPay.Tc_Fringe
            WHERE  timecard_header_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_id
            FROM   CapsPay.Tc_Timecard_Deduction
            WHERE  timecard_header_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_id
            FROM   CapsPay.Tc_Timecard_Billing_Workers_Comp
            WHERE  timecard_header_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_id
            FROM   CapsPay.Ps_Eor_Tax
            WHERE  timecard_header_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_void_id
            FROM   CapsPay.Ps_Eor_Tax
            WHERE  timecard_header_void_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_id
            FROM   CapsPay.Tc_Timecard_Gross
            WHERE  timecard_header_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_id
            FROM   CapsPay.Vi_Interface_Timecard
            WHERE  timecard_header_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_void_id
            FROM   CapsPay.Ps_Payment
            WHERE  timecard_header_void_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_id
            FROM   CapsPay.Tc_Timecard_Header_Adjustment
            WHERE  timecard_header_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_id
            FROM   CapsPay.Tc_Timecard_Header_Tk
            WHERE  timecard_header_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_adjusted_from_id
            FROM   CapsPay.Tc_Timecard_Header
            WHERE  timecard_header_adjusted_from_id IS NOT NULL
            UNION ALL
            SELECT timecard_header_overriden_from_id
            FROM   CapsPay.Tc_Timecard_Header
            WHERE  timecard_header_overriden_from_id IS NOT NULL) AS a

    CREATE INDEX IX_#tcdTimecard_Header_Id ON #tcdTimecard_Header_Id(timecard_header_id)

	  IF OBJECT_ID('tempdb..#deletetc') IS NOT NULL
	  DROP TABLE #deletetc

	  CREATE TABLE #deletetc
	  (timecard_header_id BIGINT NULL);

    SET @sql='Insert Into #deletetc SELECT    TOP '
             + CONVERT(VARCHAR, @Delete_record_count)
             + ' tch.timecard_header_id
    FROM      capspay.Tc_Timecard_Header tch WITH (nolock)
    LEFT JOIN #tcdTimecard_Header_Id tcd WITH (nolock) ON tch.timecard_header_id = tcd.timecard_header_id
    WHERE     tcd.timecard_header_id IS NULL
              AND tch.is_deleted = 1
              AND YEAR(updated_on) = YEAR(GETDATE()) - 2'

    EXEC sp_executesql
      @sql

    SELECT *
    INTO   #tcdBatch_Deduction_Id
    FROM   (SELECT DISTINCT
                   tc_ded.batch_deduction_id
            FROM   CapsPay.Tc_Timecard_Deduction tc_ded
            WHERE  tc_ded.batch_deduction_id IS NOT NULL) AS a
	
	CREATE INDEX IX_#tcdBatch_Deduction_Id ON #tcdBatch_Deduction_Id(batch_deduction_id)

    SELECT DISTINCT
           *
    INTO   #psTc_Timecard_Header
    FROM   (
           /*
           SELECT DISTINCT Pay_Sheet_Id
           FROM CapsPay.Tc_Timecard_Header
           WHERE Pay_Sheet_Id IS NOT NULL
           UNION ALL*/
           SELECT pay_sheet_reprint_id AS Pay_Sheet_Id
           FROM   CapsPay.Ps_Pay_Sheet
           WHERE  pay_sheet_reprint_id IS NOT NULL
           UNION ALL
           SELECT pay_sheet_id
           FROM   CapsPay.Ps_Payment
           WHERE  pay_sheet_id IS NOT NULL
            UNION ALL
            SELECT pay_sheet_id
            FROM   CapsPay.Ps_Deduction
            WHERE  pay_sheet_id IS NOT NULL) AS a
	
	CREATE INDEX IX_#psTc_Timecard_Header ON #psTc_Timecard_Header(Pay_Sheet_Id)

    SELECT DISTINCT
           *
    INTO   #pbBatch_Id
    FROM   (SELECT batch_id
            FROM   CapsPay.Tc_Timecard_Header
            WHERE  batch_id IS NOT NULL
            UNION ALL
            SELECT batch_id
            FROM   CapsPay.Pa_Batch_Defaults
            WHERE  batch_id IS NOT NULL
            UNION ALL
            SELECT batch_id
            FROM   CapsPay.Pa_Batch_Am_Tran
            WHERE  batch_id IS NOT NULL
            UNION ALL
            SELECT batch_id
            FROM   CapsPay.Pa_Batch_Fee
            WHERE  batch_id IS NOT NULL
            UNION ALL
            SELECT batch_id
            FROM   CapsPay.Tc_Timecard_Msgs
            WHERE  batch_id IS NOT NULL
            UNION ALL
            SELECT batch_id
            FROM   CapsPay.Pa_Batch_Billing
            WHERE  batch_id IS NOT NULL
            UNION ALL
            SELECT batch_id
            FROM   CapsPay.Pa_Batch_Deduction
            WHERE  batch_id IS NOT NULL
            UNION ALL
            SELECT batch_id
            FROM   CapsPay.Vi_Interface_Batch
            WHERE  batch_id IS NOT NULL) AS a

    CREATE INDEX IX_#pbBatch_Id ON #pbBatch_Id(batch_id)
	
	SELECT DISTINCT
           *
    INTO   #psInvoice_Group_Id
    FROM   (SELECT invoice_group_id
            FROM   CapsPay.Ps_Pay_Sheet
            WHERE  invoice_group_id IS NOT NULL
            UNION ALL
            SELECT invoice_group_id
            FROM   CapsPay.Pr_Invoice
            WHERE  invoice_group_id IS NOT NULL
            UNION ALL
            SELECT invoice_group_id
            FROM   CapsPay.Aa_Bank_Check_Num_Audit
            WHERE  invoice_group_id IS NOT NULL
            UNION ALL
            SELECT invoice_group_id
            FROM   CapsPay.Rp_Print_Audit
            WHERE  invoice_group_id IS NOT NULL
            UNION ALL
            SELECT invoice_group_id
            FROM   CapsPay.Eo_Eor_Employee_Deduction
            WHERE  invoice_group_id IS NOT NULL
            UNION ALL
            SELECT invoice_group_id
            FROM   CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit
            WHERE  invoice_group_id IS NOT NULL
            UNION ALL
            SELECT invoice_group_id
            FROM   CapsPay.Eo_Eor_Employee_Garnishment_Credit
            WHERE  invoice_group_id IS NOT NULL
            UNION ALL
            SELECT invoice_group_id
            FROM   CapsPay.Pr_Invoice_Messages
            WHERE  invoice_group_id IS NOT NULL) AS a

    CREATE INDEX IX_#psInvoice_Group_Id ON #psInvoice_Group_Id(invoice_group_id)
	
	SELECT DISTINCT
           *
    INTO   #psPs_Payment_Id
    FROM   (SELECT ps_payment_void_from_id
            FROM   CapsPay.Ps_Payment
            WHERE  ps_payment_void_from_id IS NOT NULL
            UNION ALL
            SELECT ps_payment_reissue_from_id
            FROM   CapsPay.Ps_Payment
            WHERE  ps_payment_reissue_from_id IS NOT NULL) AS a

    CREATE INDEX IX_#psPs_Payment_Id ON #psPs_Payment_Id(ps_payment_void_from_id)
	
	DELETE FROM CapsPay.Tc_Timecard_Billing_Workers_Comp_Wc_Code_New_Old_Id
    WHERE  EXISTS(SELECT 1
                  FROM   CapsPay.Tc_Timecard_Billing_Workers_Comp_Wc_Code_New_Old_Id)

    UPDATE garncred
    SET    garncred.Invoice_Group_Id = NULL,
           garncred.Timecard_Deduction_Id = NULL
    FROM   CapsPay.Eo_Eor_Employee_Garnishment_Credit garncred
    WHERE  garncred.is_deleted = 1
           AND YEAR(garncred.updated_on) <= YEAR(GETDATE()) - 2

    UPDATE invmsg
    SET    invmsg.Is_Deleted = 1,
           invmsg.Invoice_Id = NULL
    FROM   CapsPay.Pr_Invoice_Messages invmsg
           JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = invmsg.invoice_id
    WHERE  inv.is_deleted = 1
           AND invmsg.is_deleted = 0

    UPDATE invmsg
    SET    invmsg.Is_Deleted = 1,
           invmsg.Invoice_Sheet_Id = NULL
    FROM   CapsPay.Pr_Invoice_Messages invmsg
           JOIN CapsPay.Pr_Invoice_Sheet inv ON inv.invoice_id = invmsg.invoice_id
    WHERE  inv.is_deleted = 1
           AND invmsg.is_deleted = 0

    UPDATE invmsg
    SET    invmsg.Is_Deleted = 1,
           invmsg.Invoice_Group_Id = NULL
    FROM   CapsPay.Pr_Invoice_Messages invmsg
           JOIN CapsPay.Pr_Invoice_Group inv ON inv.invoice_group_id = invmsg.invoice_group_id
    WHERE  inv.is_deleted = 1
           AND invmsg.is_deleted = 0

    UPDATE msg
    SET    msg.Is_Deleted = 1,
           msg.Timecard_Header_Id = NULL,
           msg.Batch_Id = NULL
    FROM   CapsPay.Tc_Timecard_Msgs msg
           JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = msg.timecard_header_id
    WHERE  tch.is_deleted = 1
           AND msg.is_deleted = 0

    SELECT DISTINCT
           *
    INTO   #pbInvoice_Id
    FROM   (SELECT invoice_id
            FROM   CapsPay.Pa_Batch
            WHERE  invoice_id IS NOT NULL
            UNION ALL
            SELECT invoice_id
            FROM   CapsPay.Pr_Invoice_Sheet) AS a

    CREATE INDEX IX_#pbInvoice_Id ON #pbInvoice_Id(invoice_id)

    Print 'Delete Started'
    Print getdate()
    DECLARE @i INT = 1;
    DECLARE @c INT = (SELECT COUNT(*)
       FROM   #table_list);
    DECLARE @r INT = 1;

    WHILE (@i <= @c)
      BEGIN
                BEGIN TRANSACTION;
                SET @sql = (SELECT 'Delete top('
                                   + CONVERT(VARCHAR, @Delete_record_count)
                                   + ') From capspay.' + tablename
                                   + ' WHERE Is_Deleted>=1 AND YEAR('
                                   + iif( tablename IN ( 'vw_Deleted_Records_Tc_Timecard_Msgs', 'vw_Deleted_Records_Pr_Invoice_Messages' ), 'Created_On', 'Updated_On')
                                   + ')<='
                                   + CONVERT(VARCHAR, YEAR(GETDATE()) - 2)
                                   + iif(tablename='vw_Deleted_Records_Tc_Timecard_Deduction', ' AND Timecard_deduction_id not in (SELECT * From #empmtcTimecard_Deduction_Id)'
								   , iif(tablename='vw_Deleted_Records_Pr_Invoice',' AND Invoice_id not in (Select * From #pbInvoice_Id)'
								   , iif(tablename='vw_Deleted_Records_Eo_Eor_Employee_Deduction',' AND Eor_Employee_Deduction_Id not in (Select * From #empdTimecard_Deduction_Id)'
                                   , iif(tablename='vw_Deleted_Records_Pr_Invoice_Group', ' AND Invoice_Group_id not in  (select * From #psInvoice_Group_Id)'
								   , iif(tablename='vw_Deleted_Records_Ps_Pay_Sheet',' AND pay_sheet_id not in (select * From #psTc_Timecard_Header) and not exists(Select 1 From capspay.tc_timecard_header tch where tch.pay_sheet_id=vw_Deleted_Records_Ps_Pay_Sheet.pay_sheet_id)'
								   , iif(tablename='vw_Deleted_Records_Ps_Payment',' AND ISNULL(ps_payment_id,0) not in (Select * From #psPs_Payment_Id)'
								   , iif(tablename='vw_Deleted_Records_Pa_Batch', ' AND Batch_Id not in (Select * From #pbBatch_Id)'
								   , iif(tablename='vw_Deleted_Records_tc_fringe',' AND tc_fringe_id not in (SELECT * From #Tc_Fringe_Payout_Id)'
								   , iif(tablename='vw_Deleted_Records_Tc_Timecard_Day', ' AND Timecard_Day_Id not in (SELECT * From #tcfTimecard_Day_Id)'
								   , iif(tablename='vw_Deleted_Records_Tc_Timecard_Gross', ' AND Timecard_Gross_Id not in (SELECT * From #tcgaTimecard_Gross_Id)', ''))))))))))
                                   +
                                   --IIF(tablename='Tc_Timecard_Header',' AND Timecard_Header_Id not in (SELECT * From #tcdTimecard_Header_Id)',
                                   --IIF(tablename='Tc_Timecard_Header',' AND not exists (SELECT 1 From #tcdTimecard_Header_Id tcdh where tcdh.Timecard_header_id=Tc_Timecard_Header.Timecard_header_id)',
                                   iif(tablename='vw_Deleted_Records_Tc_Timecard_Header', ' AND exists (SELECT 1 From #deletetc tcdh where tcdh.Timecard_header_id=vw_Deleted_Records_Tc_Timecard_Header.Timecard_header_id)'
								   , iif(tablename='vw_Deleted_Records_Pa_Batch_Deduction',' AND Batch_Deduction_Id not in (SELECT * From #tcdBatch_Deduction_Id)', ''))
                                   + iif(tablename='vw_Deleted_Records_Tc_Expense', ' AND Timecard_Expense_Id not in (SELECT * From #tcgaTimecard_Expense_Id)', '')
                            FROM   #table_list
                            WHERE  id = @i);

                PRINT @sql;
                EXEC sp_executesql
                  @sql;

                SET @r = @@ROWCOUNT;
				Print getdate();
                PRINT 'r is ' + CONVERT(VARCHAR(10), @r);                

			COMMIT TRANSACTION;

          Print getdate()
          PRINT 'r is ' + CONVERT(VARCHAR(10), @r) + ', i is '
                + CONVERT(VARCHAR(10), @i);

          SET @i = @i + 1;
      END
END TRY

BEGIN Catch
rollback tran;
    DECLARE @ErrorMessage NVARCHAR(4000);
    DECLARE @ErrorSeverity INT;
    DECLARE @ErrorState INT;

    SET @ErrorMessage = error_message();
    SET @ErrorSeverity = error_severity();
    SET @ErrorState = error_state();

    RAISERROR (@ErrorMessage,-- Message text.
               @ErrorSeverity,-- Severity.
               @ErrorState -- State.
    );
END Catch;