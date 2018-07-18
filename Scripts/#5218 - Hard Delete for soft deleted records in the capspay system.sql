SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#table_list') IS NOT NULL
    DROP TABLE #table_list;
CREATE TABLE #table_list
    (
        id INT ,
        tablename VARCHAR(500)
    );

INSERT INTO #table_list
            SELECT 1 ,
                   'Tc_Timecard_Gross_Alloc'
            UNION ALL
            SELECT 2 ,
                   'Tc_Timecard_Expense_Alloc'
            UNION ALL
            SELECT 3 ,
                   'Tc_Timecard_Deduction_Alloc'
            UNION ALL
            SELECT 4 ,
                   'Eo_Eor_Employee_Garnishment_Credit'
            UNION ALL
            SELECT 5 ,
                   'Tc_Timecard_Deduction'
            UNION ALL
            SELECT 6 ,
                   'Tc_Fringe'
            UNION ALL
            SELECT 7 ,
                   'Tc_Timecard_Billing_Workers_Comp'
            UNION ALL
            SELECT 8 ,
                   'Tc_Timecard_Billing_Tax'
            UNION ALL
            SELECT 9 ,
                   'Tc_Timecard_Billing_Fee'
            UNION ALL
            SELECT 10 ,
                   'Tc_Timecard_Billing_Deduction'
            UNION ALL
            SELECT 11 ,
                   'Tc_Other_Pay'
            UNION ALL
            SELECT 12 ,
                   'Tc_Timecard_Gross'
            UNION ALL
            SELECT 13 ,
                   'Tc_Expense'
            UNION ALL
            SELECT 14 ,
                   'Tc_Timecard_Header_Adjustment'
            UNION ALL
            SELECT 15 ,
                   'Tc_Timecard_Header_Tk'
            UNION ALL
            SELECT 16 ,
                   'Tc_Timecard_Day'
            UNION ALL
            SELECT 17 ,
                   'Ps_Eor_Tax'
            UNION ALL
            SELECT 18 ,
                   'Tc_Timecard_Header'
            UNION ALL
            SELECT 19 ,
                   'Pa_Batch_Billing'
            UNION ALL
            SELECT 20 ,
                   'Pa_Batch'
            UNION ALL
            SELECT 21 ,
                   'Pr_Invoice'
            UNION ALL
            SELECT 22 ,
                   'Pr_Invoice_Messages'
            UNION ALL
            SELECT 23 ,
                   'Pr_Invoice_Sheet'
            UNION ALL
            SELECT 24 ,
                   'Ps_Deduction'
            UNION ALL
            SELECT 25 ,
                   'Ps_Payment'
            UNION ALL
            SELECT 26 ,
                   'Ps_Pay_Sheet'
            UNION ALL
            SELECT 27 ,
                   'Pr_Invoice_Group'
            UNION ALL
            SELECT 28 ,
                   'Su_Text'
            UNION ALL
            SELECT 29 ,
                   'Tc_Timecard_Msgs'
            UNION ALL
            SELECT 30 ,
                   'Cc_Cost_Group_Detail'
            UNION ALL
            SELECT 31 ,
                   'Cc_Cost_Group_Overhead';

DECLARE @i INT = 1;
DECLARE @c INT = (   SELECT COUNT(*)
                     FROM   #table_list
                 );

DECLARE @r INT = 1;
DECLARE @Max_Delete_Rows_Counter INT=0


DECLARE @sql NVARCHAR(4000);
WHILE ( @i <= @c )
    BEGIN

        WHILE @r > 0 AND @Max_Delete_Rows_Counter<=100000
            BEGIN

                BEGIN TRANSACTION;
                SET @sql = (   SELECT 'Delete top(10000) From capspay.'
                                      + tablename
                                      + ' WHERE Is_Deleted=1 AND YEAR('
                                      + IIF(
                                            tablename IN ( 'Tc_Timecard_Msgs' ,
                                                           'Pr_Invoice_Messages'
                                                         ) ,
                                            'Created_On' ,
                                            'Updated_On') + ')<='
                                      + CONVERT(VARCHAR, YEAR(GETDATE()) - 2)
                               FROM   #table_list
                               WHERE  id = @i
                           );

                --PRINT @sql;
                EXEC sp_executesql @sql;
                SET @r = @@ROWCOUNT;
                --PRINT 'r is ' + CONVERT(VARCHAR(10), @r);
				SET @Max_Delete_Rows_Counter=@Max_Delete_Rows_Counter+@r
                COMMIT TRANSACTION;

            END;
        --PRINT 'r is ' + CONVERT(VARCHAR(10), @r) + ', i is '
        --      + CONVERT(VARCHAR(10), @i);
        SET @r = 1;
        SET @i = @i + 1;
    END;