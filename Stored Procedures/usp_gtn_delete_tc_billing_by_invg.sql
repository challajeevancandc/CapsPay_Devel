DROP PROCEDURE [CapsPay].[usp_gtn_delete_tc_billing_by_invg]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_delete_tc_billing_by_invg] @P_Invoice_Group_Id BIGINT,
                                                               @P_Linetype         VARCHAR(5)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Sql NVARCHAR(4000)
      DECLARE @V_Line_Type_Desc VARCHAR(50)
      DECLARE @V_Tcb_Tbl VARCHAR(50)='Tc_Timecard_Billing'

      SET @V_Line_Type_Desc=iif(@P_Linetype = 'T', '_Tax', iif(@P_Linetype = 'F', '_Fee', iif(@P_Linetype = 'R', '_Fringe', iif(@P_Linetype = 'D', '_Deduction', iif(@P_Linetype = 'W', '_Workers_Comp',
                                                                                                                                                                 NULL)))))
      SET @V_Tcb_Tbl=iif(@P_Linetype = 'T', @V_Tcb_Tbl + '_Tax', iif(@P_Linetype = 'F', @V_Tcb_Tbl + '_Fee', iif(@P_Linetype = 'R', @V_Tcb_Tbl + '_Fringe', iif(@P_Linetype = 'D',
                                                                                                                                                            @V_Tcb_Tbl + '_Deduction', iif(
                                                                                                                                                                           @P_Linetype = 'W',
                                                                                                                                                            @V_Tcb_Tbl + '_Workers_Comp',
                                                                                                                                                                           NULL))
                                                                                                                                                                        )))

      BEGIN Try
          IF @P_Invoice_Group_Id = 0
            RETURN

          IF OBJECT_ID('tempdb..#tmp_timecard_billing') IS NOT NULL
            DROP TABLE #tmp_timecard_billing;

          SELECT          tcb.timecard_billing_id,
                          tch.timecard_header_id
          INTO            #tmp_timecard_billing
          FROM            Capspay.Tc_Timecard_Header tch
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tch.timecard_header_id = tcha.timecard_header_adjustment_id
                                                                        AND isnull(tcha.is_negative_adjustment, 0) = 0
                                                                        AND tch.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Vw_Timecard_Billing tcb ON tcb.timecard_header_id = tch.timecard_header_id
                                                             AND tcb.line_type = @P_Linetype
                                                             AND tcb.is_deleted = 0
          WHERE           inv.invoice_group_id = @P_Invoice_Group_Id

          SET @Sql='Update CapsPay.' + @V_Tcb_Tbl
                   + ' SET is_deleted=1 From CapsPay.'
                   + @V_Tcb_Tbl
                   + ' as t1 Join  #tmp_timecard_billing x1 ON t1.timecard_billing'
                   + @V_Line_Type_Desc
                   + '_id = x1.timecard_billing_id'

          EXEC sp_executesql
            @Sql

          IF OBJECT_ID('tempdb..#tmp_timecard_billing') IS NOT NULL
            DROP TABLE #tmp_timecard_billing;

          SELECT     pb.batch_id
          INTO       #tmp_timecard_billing1
          FROM       Capspay.Pr_Invoice inv
          INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                            AND pb.is_deleted = 0
                                            AND inv.is_deleted = 0
          WHERE      inv.invoice_group_id = @P_Invoice_Group_Id

          UPDATE Capspay.Pa_Batch_Billing
          SET    is_deleted = 1
          FROM   Capspay.Pa_Batch_Billing t1,
                 #tmp_timecard_billing1 x1
          WHERE  t1.batch_id = x1.batch_id

          IF OBJECT_ID('tempdb..#tmp_timecard_billing1') IS NOT NULL
            DROP TABLE #tmp_timecard_billing1;
      END Try

      BEGIN Catch
          THROW;
      END Catch

      IF OBJECT_ID('tempdb..#tmp_timecard_billing1') IS NOT NULL
        DROP TABLE #tmp_timecard_billing1;
  END

Go 
