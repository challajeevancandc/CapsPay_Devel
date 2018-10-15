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
                   'Eo_Eor_Employee_Minor_Trust_Fund_Credit'
            UNION ALL
            SELECT 6 ,
                   'Tc_Timecard_Deduction'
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
                   'Tc_Fringe'
            UNION ALL
            SELECT 14 ,
                   'Tc_Expense'
            UNION ALL
            SELECT 15 ,
                   'Tc_Timecard_Header_Adjustment'
            UNION ALL
            SELECT 16 ,
                   'Tc_Timecard_Header_Tk'
            UNION ALL
            SELECT 17 ,
                   'Tc_Timecard_Day'
            UNION ALL
            SELECT 18 ,
                   'Ps_Eor_Tax'
            UNION ALL
            SELECT 19 ,
                   'Tc_Timecard_Header'
            UNION ALL
            SELECT 20 ,
                   'Pa_Batch_Billing'
            UNION ALL
            SELECT 21 ,
                   'Pa_Batch_Deduction'
            UNION ALL
            SELECT 22 ,
                   'Pa_Batch_Defaults'
            UNION ALL
            SELECT 23 ,
                   'Pa_Batch_Expense_Costcode_Mapping'
            UNION ALL
            SELECT 24 ,
                   'Pa_Batch_Fee'
            UNION ALL
            SELECT 25 ,
                   'Pa_Batch_Gross_Costcode_Mapping'
            UNION ALL
            SELECT 26 ,
                   'Pa_Batch_Other_Pay_Costcode_Mapping'
            UNION ALL
            SELECT 27 ,
                   'Rp_Submit_Report_Audit'
            UNION ALL
            SELECT 28 ,
                   'Pa_Batch'
            UNION ALL
            SELECT 29 ,
                   'Pr_Invoice'
            UNION ALL
            SELECT 30 ,
                   'Pr_Invoice_Messages'
            UNION ALL
            SELECT 31 ,
                   'Pr_Invoice_Sheet'
            UNION ALL
            SELECT 32 ,
                   'Ps_Deduction'
            UNION ALL
            SELECT 33 ,
                   'Ps_Payment'
            UNION ALL
            SELECT 34 ,
                   'Ps_Pay_Sheet'
            UNION ALL
            SELECT 35 ,
                   'Pr_Invoice_Group'
            UNION ALL
            SELECT 36 ,
                   'Su_Text'
            UNION ALL
            SELECT 37 ,
                   'Tc_Timecard_Msgs';

SELECT DISTINCT Tc_Fringe_Payout_Id
INTO #Tc_Fringe_Payout_Id
FROM CapsPay.Tc_Timecard_Gross tcg
WHERE tcg.Tc_Fringe_Payout_Id IS NOT NULL

SELECT *
INTO #tcfTimecard_Day_Id
FROM (
SELECT DISTINCT Timecard_Day_Id
FROM CapsPay.Tc_Fringe tcf
WHERE tcf.Timecard_Day_Id IS NOT NULL
UNION ALL
SELECT DISTINCT Timecard_Day_Id
FROM CapsPay.Tc_Timecard_Gross
WHERE Timecard_Day_Id IS NOT NULL
) AS a


SELECT *
INTO #tcdTimecard_Header_Id
FROM (
SELECT DISTINCT tcd.Timecard_Header_Id
FROM CapsPay.Tc_Timecard_Day tcd
WHERE tcd.Timecard_Header_Id IS NOT NULL
UNION ALL
SELECT DISTINCT Timecard_Header_Id
FROM CapsPay.Tc_Expense
WHERE Timecard_Header_Id IS NOT NULL
UNION ALL
SELECT DISTINCT Timecard_Header_Id
FROM CapsPay.Tc_Other_Pay
WHERE Timecard_Header_Id IS NOT NULL
) AS a



SELECT DISTINCT tc_ded.Batch_Deduction_Id
INTO #tcdBatch_Deduction_Id
FROM CapsPay.Tc_Timecard_Deduction tc_ded
WHERE tc_ded.Batch_Deduction_Id IS NOT NULL

SELECT *
INTO #psTc_Timecard_Header
FROM (
SELECT DISTINCT Pay_Sheet_Id
FROM CapsPay.Tc_Timecard_Header
WHERE Pay_Sheet_Id IS NOT NULL
UNION ALL
SELECT Pay_Sheet_Reprint_Id
FROM CapsPay.Ps_Pay_Sheet
WHERE Pay_Sheet_Reprint_Id IS NOT NULL
UNION ALL
SELECT DISTINCT Pay_Sheet_Id
FROM CapsPay.Ps_Payment
WHERE Pay_Sheet_Id IS NOT NULL
) AS a

SELECT *
INTO #pbBatch_Id
FROM (
SELECT DISTINCT Batch_Id
FROM CapsPay.Tc_Timecard_Header
WHERE Batch_Id IS NOT NULL
UNION ALL
SELECT DISTINCT Batch_Id
FROM CapsPay.Pa_Batch_Defaults
WHERE Batch_Id IS NOT NULL) AS a

SELECT *
INTO #psInvoice_Group_Id
FROM (
SELECT DISTINCT Invoice_Group_Id
FROM CapsPay.Ps_Pay_Sheet
WHERE Pay_Sheet_Id IS NOT NULL
UNION ALL
SELECT Invoice_Group_Id
FROM CapsPay.Pr_Invoice
WHERE Invoice_Group_Id IS NOT NULL
) AS a


SELECT *
INTO #psPs_Payment_Id
FROM (
SELECT DISTINCT Ps_Payment_Void_From_Id
FROM CapsPay.Ps_Payment 
WHERE Ps_Payment_Void_From_Id IS NOT NULL
UNION ALL
SELECT DISTINCT Ps_Payment_Reissue_From_Id
FROM CapsPay.Ps_Payment 
WHERE Ps_Payment_Reissue_From_Id IS NOT NULL
) AS a

DELETE FROM 
CapsPay.Tc_Timecard_Billing_Workers_Comp_wc_code_New_Old_Id
WHERE EXISTS(SELECT 1 FROM CapsPay.Tc_Timecard_Billing_Workers_Comp_wc_code_New_Old_Id)

SELECT *
INTO #pbInvoice_Id
FROM
(SELECT DISTINCT Invoice_Id
FROM CapsPay.Pa_Batch
WHERE Invoice_Id IS NOT NULL) AS a


DECLARE @sql NVARCHAR(4000);

DECLARE @i INT = 1;
DECLARE @c INT = (   SELECT COUNT(*)
                     FROM   #table_list
                 );

DECLARE @r INT = 1;
DECLARE @Max_Delete_Rows_Counter INT=0

WHILE ( @i <= @c )
    BEGIN

        WHILE @r > 0 AND @Max_Delete_Rows_Counter<=300000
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
									  +IIF(tablename='Tc_Timecard_Deduction',
									  ' AND Timecard_deduction_id not in (SELECT DISTINCT Timecard_Deduction_Id FROM CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit WHERE Is_Deleted=0)',
IIF(tablename='Pr_Invoice',' AND Invoice_id not in (Select * From #pbInvoice_Id)',
IIF(tablename='Pr_Invoice_Group',' AND Invoice_Group_id not in  (select * From #psInvoice_Group_Id)',
IIF(tablename='Ps_Pay_Sheet',' AND pay_sheet_id not in (select * From #psTc_Timecard_Header)',
IIF(tablename='Ps_Payment',' AND ISNULL(ps_payment_id,0) not in (Select * From #psPs_Payment_Id)',
IIF(tablename='Pa_Batch',' AND Batch_Id not in (Select * From #pbBatch_Id)',
IIF(tablename='tc_fringe',' AND tc_fringe_id not in (SELECT * From #Tc_Fringe_Payout_Id)',
IIF(tablename='Tc_Timecard_Day',' AND Timecard_Day_Id not in (SELECT * From #tcfTimecard_Day_Id) and timecard_day_id not in (Select DISTINCT * FROM #tcgTimecard_Day_Id)',
IIF(tablename='Tc_Timecard_Header',' AND Timecard_Header_Id not in (SELECT * From #tcdTimecard_Header_Id)',
IIF(tablename='Pa_Batch_Deduction',' AND Batch_Deduction_Id not in (SELECT * From #tcdBatch_Deduction_Id)',''))))))))))
                               FROM   #table_list
                               WHERE  id = @i
                           );

                PRINT @sql;
                EXEC sp_executesql @sql;
                SET @r = @@ROWCOUNT;
                --PRINT 'r is ' + CONVERT(VARCHAR(10), @r);
				SET @Max_Delete_Rows_Counter=@Max_Delete_Rows_Counter+@r
                COMMIT TRANSACTION;

            END;
        PRINT 'r is ' + CONVERT(VARCHAR(10), @r) + ', i is '
              + CONVERT(VARCHAR(10), @i);
        SET @r = 1;
		SET @Max_Delete_Rows_Counter = 0;
        SET @i = @i + 1;
    END