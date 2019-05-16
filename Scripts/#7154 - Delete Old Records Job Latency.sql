SET NOCOUNT ON;
SET TRAN ISOLATION LEVEL Read Uncommitted;
BEGIN TRY
    DECLARE @Delete_record_count INT;
    DECLARE @sql NVARCHAR(4000);

    SELECT @Delete_record_count = 300000;

    IF OBJECT_ID('tempdb..#table_list') IS NOT NULL
      DROP TABLE #table_list;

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
    FROM   CapsPay.Tc_Timecard_Msgs msg --WITH (INDEX(IX_Tc_Timecard_Msgs_Timecard_Header_Id_Is_Deleted))
    WHERE   msg.is_deleted = 0
		   and exists(select 1 From CapsPay.Tc_Timecard_Header tch WHERE tch.timecard_header_id = msg.timecard_header_id
		   and tch.Is_Deleted=1)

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