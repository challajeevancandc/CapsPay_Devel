SET NOCOUNT ON;
SET TRAN ISOLATION LEVEL READ Uncommitted;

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

    CREATE INDEX IX_#table_list_tablename
      ON #table_list(tablename);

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

EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Gross_Alloc';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Expense_Alloc';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Deduction_Alloc';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Eo_Eor_Employee_Garnishment_Credit';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Eo_Eor_Employee_Minor_Trust_Fund_Credit';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Deduction';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Billing_Workers_Comp';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Billing_Tax';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Billing_Fee';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Billing_Deduction';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Other_Pay';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Gross';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Fringe';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Expense';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Header_Adjustment';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Header_Tk';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Day';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Ps_Eor_Tax';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Msgs';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Tc_Timecard_Header';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Pa_Batch_Billing';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Pa_Batch_Deduction';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Pa_Batch_Defaults';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Pa_Batch_Expense_Costcode_Mapping';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Pa_Batch_Fee';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Pa_Batch_Gross_Costcode_Mapping';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Pa_Batch_Other_Pay_Costcode_Mapping';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Pa_Batch';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Pr_Invoice_Messages';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Pr_Invoice';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Pr_Invoice_Sheet';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Ps_Deduction';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Ps_Payment';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Ps_Pay_Sheet';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Eo_Eor_Employee_Deduction';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Pr_Invoice_Group';
EXEC sp_refreshview N'CapsPay.vw_Deleted_Records_Su_Text';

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
    WHERE  msg.is_deleted = 0
           AND EXISTS(SELECT 1
                      FROM   CapsPay.Tc_Timecard_Header tch
                      WHERE  tch.timecard_header_id = msg.timecard_header_id
                             AND tch.is_deleted = 1)

    PRINT 'Delete Started'

    PRINT GETDATE()

    DECLARE @i INT = 1;
    DECLARE @c INT = (SELECT COUNT(*)
       FROM   #table_list);

    IF OBJECT_ID('tempdb..#tmp_id') IS NOT NULL
      DROP TABLE #tmp_id

    CREATE TABLE #tmp_id
      (
         id BIGINT PRIMARY KEY,
		 is_deleted INT,
		 Last_Updated_On DATETIME
      )

    IF OBJECT_ID('tempdb..#tmp_id_all') IS NOT NULL
      DROP TABLE #tmp_id_all

    CREATE TABLE #tmp_id_all
      (
         id BIGINT,
		 is_deleted INT,
		 Last_Updated_On DATETIME,
		 table_name VARCHAR(500)
      )


	WHILE (@i <= @c)
      BEGIN
                SET @sql = (SELECT 'INSERT INTO #tmp_id_all Select top('
                                   + CONVERT(VARCHAR, @Delete_record_count)
                                   + ') *,'''+tablename+''' From capspay.' + tablename
                                   + ' WHERE Is_Deleted>=1 AND YEAR(Last_Updated_On)<='
                                   + CONVERT(VARCHAR, YEAR(GETDATE()) - 2)+' Order By 1'
                            FROM   #table_list
                            WHERE  id = @i);
							PRINT @sql;
          EXEC sp_executesql
            @sql;

			SET @i=@i+1;
	END

	SET @i=1;

    DECLARE @where VARCHAR(8000)='';
    DECLARE @tablename VARCHAR(1000);
    DECLARE @ids VARCHAR(max);
	DECLARE @iterator INT=1;
	WHILE (@iterator<@Delete_record_count)
	BEGIN
    WHILE (@i <= @c)
      BEGIN

          SELECT @tablename = tablename
          FROM   #table_list
          WHERE  id = @i;

		   SET @sql=N'INSERT INTO #tmp_id (   id ,
		                          is_deleted ,
		                          Last_Updated_On
		                      )
			SELECT id,is_deleted,Last_Updated_On
			FROM #tmp_id_all
			WHERE table_name='''+@tablename+
			''' ORDER BY id OFFSET 0 ROWS FETCH NEXT 1000 ROWS ONLY'
			print @sql;
			EXEC sp_executesql @sql;		

          IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Gross_Alloc')
            BEGIN
                SET @where = 'Timecard_Gross_Alloc_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Expense_Alloc')
            BEGIN
                SET @where = 'Timecard_Expense_Alloc_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Deduction_Alloc')
            BEGIN
                SET @where = 'Timecard_Deduction_Alloc_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Eo_Eor_Employee_Garnishment_Credit')
            BEGIN
                SET @where = 'Eor_Employee_Garnishment_Credit_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Eo_Eor_Employee_Minor_Trust_Fund_Credit')
            BEGIN
                SET @where = 'Eor_Employee_Minor_Trust_Fund_Credit_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Deduction')
            BEGIN
                SET @where = 'Timecard_Deduction_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Billing_Workers_Comp')
            BEGIN
                SET @where = 'Timecard_Billing_Workers_Comp_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Billing_Tax')
            BEGIN
                SET @where = 'Timecard_Billing_Tax_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Billing_Fee')
            BEGIN
                SET @where = 'Timecard_Billing_Fee_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Billing_Deduction')
            BEGIN
                SET @where = 'Timecard_Billing_Deduction_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Other_Pay')
            BEGIN
                SET @where = 'Timecard_Other_Pay_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Gross')
            BEGIN
                SET @where = 'Timecard_Gross_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Fringe')
            BEGIN
                SET @where = 'Tc_Fringe_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Expense')
            BEGIN
                SET @where = 'Timecard_Expense_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Header_Adjustment')
            BEGIN
                SET @where = 'Timecard_Header_Adjustment_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Header_Tk')
            BEGIN
                SET @where = 'Timecard_Header_Tk_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Day')
            BEGIN
                SET @where = 'Timecard_Day_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Ps_Eor_Tax')
            BEGIN
                SET @where = 'Ps_Eor_Tax_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Msgs')
            BEGIN
                SET @where = 'Message_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Tc_Timecard_Header')
            BEGIN
                SET @where = 'Timecard_Header_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Pa_Batch_Billing')
            BEGIN
                SET @where = 'Batch_Billing_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Pa_Batch_Deduction')
            BEGIN
                SET @where = 'Batch_Deduction_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Pa_Batch_Defaults')
            BEGIN
                SET @where = 'Batch_Defaults_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Pa_Batch_Expense_Costcode_Mapping')
            BEGIN
                SET @where = 'Batch_Expense_Costcode_Mapping_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Pa_Batch_Fee')
            BEGIN
                SET @where = 'Batch_Fee_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Pa_Batch_Gross_Costcode_Mapping')
            BEGIN
                SET @where = 'Batch_Gross_Costcode_Mapping_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Pa_Batch_Other_Pay_Costcode_Mapping')
            BEGIN
                SET @where = 'Batch_Other_Pay_Costcode_Mapping_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Pa_Batch')
            BEGIN
                SET @where = 'Batch_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Pr_Invoice_Messages')
            BEGIN
                SET @where = 'Invoice_Messages_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Pr_Invoice')
            BEGIN
                SET @where = 'Invoice_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Pr_Invoice_Sheet')
            BEGIN
                SET @where = 'Invoice_Sheet_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Ps_Deduction')
            BEGIN
                SET @where = 'Ps_Deduction_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Ps_Payment')
            BEGIN
                SET @where = 'Ps_Payment_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Ps_Pay_Sheet')
            BEGIN
                SET @where = 'Pay_Sheet_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Eo_Eor_Employee_Deduction')
            BEGIN
                SET @where = 'Eor_Employee_Deduction_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Pr_Invoice_Group')
            BEGIN
                SET @where = 'Invoice_Group_Id'
            END
          ELSE IF(@tablename = 'vw_Deleted_Records_Su_Text')
            BEGIN
                SET @where = 'Text_Id'
            END

          SET @where=' Where Is_Deleted>=1 AND ' + @where
                     + ' in (Select id From #tmp_id)'

                --BEGIN TRANSACTION Delete_Records;

          IF ((SELECT COUNT(*)
               FROM   #tmp_id) > 0)
            BEGIN

		  Update tcd set tcd.timecard_header_id=null,tcd.is_deleted=1
		  From CapsPay.Tc_Timecard_Day tcd
		  join #tmp_id tid on tcd.timecard_header_id=tid.id
		  where @tablename='vw_Deleted_Records_Tc_Timecard_Header'

		  Update tcd set tcd.timecard_header_id=null,tcd.is_deleted=1
		  From CapsPay.Tc_Timecard_Msgs tcd
		  join #tmp_id tid on tcd.timecard_header_id=tid.id
		  where @tablename='vw_Deleted_Records_Tc_Timecard_Header'

		  Update tcd set tcd.timecard_header_id=null,tcd.is_deleted=1
		  From CapsPay.Tc_Timecard_Billing_Deduction tcd
		  join #tmp_id tid on tcd.timecard_header_id=tid.id
		  where @tablename='vw_Deleted_Records_Tc_Timecard_Header'

		  Update tcd set tcd.timecard_header_overriden_from_id=null,tcd.is_deleted=1
		  From CapsPay.Tc_Timecard_Header tcd
		  join #tmp_id tid on tcd.timecard_header_overriden_from_id=tid.id
		  where @tablename='vw_Deleted_Records_Tc_Timecard_Header'

                SET @sql = (SELECT 'Delete From capspay.' + tablename + @where
                            FROM   #table_list
                            WHERE  id = @i);

                PRINT @sql;

                EXEC sp_executesql
                  @sql;
            END;

                --COMMIT TRANSACTION Delete_Records;


          DELETE FROM #tmp_id_all WHERE id IN (SELECT id FROM #tmp_id);
		  TRUNCATE TABLE #tmp_id;

          SET @i = @i + 1;
      END
	  print @iterator;
	  SET @iterator=@iterator+1000;
	  SET @i=1;
	END
END TRY

BEGIN Catch
    --ROLLBACK TRANSACTION Delete_Records;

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