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
                   'Tc_Timecard_Msgs'
            UNION ALL
            SELECT 20 ,
                   'Tc_Timecard_Header'
            UNION ALL
            SELECT 21 ,
                   'Pa_Batch_Billing'
            UNION ALL
            SELECT 22 ,
                   'Pa_Batch_Deduction'
            UNION ALL
            SELECT 23 ,
                   'Pa_Batch_Defaults'
            UNION ALL
            SELECT 24 ,
                   'Pa_Batch_Expense_Costcode_Mapping'
            UNION ALL
            SELECT 25 ,
                   'Pa_Batch_Fee'
            UNION ALL
            SELECT 26 ,
                   'Pa_Batch_Gross_Costcode_Mapping'
            UNION ALL
            SELECT 27 ,
                   'Pa_Batch_Other_Pay_Costcode_Mapping'
            UNION ALL
            SELECT 28 ,
                   'Pa_Batch'
            UNION ALL
            SELECT 29 ,
                   'Pr_Invoice_Messages'
            UNION ALL
            SELECT 30 ,
                   'Pr_Invoice'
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
                   'Eo_Eor_Employee_Deduction'
            UNION ALL
            SELECT 36 ,
                   'Pr_Invoice_Group'
            UNION ALL
            SELECT 37 ,
                   'Su_Text';

SELECT DISTINCT Tc_Fringe_Payout_Id
INTO #Tc_Fringe_Payout_Id
FROM CapsPay.Tc_Timecard_Gross tcg
WHERE tcg.Tc_Fringe_Payout_Id IS NOT NULL

SELECT distinct *
INTO #tcfTimecard_Day_Id
FROM (
SELECT Timecard_Day_Id
FROM CapsPay.Tc_Fringe tcf
WHERE tcf.Timecard_Day_Id IS NOT NULL
UNION ALL
SELECT Timecard_Day_Id
FROM CapsPay.Tc_Timecard_Gross
WHERE Timecard_Day_Id IS NOT NULL
) AS a


SELECT *
INTO #tcgaTimecard_Gross_Id
FROM (
SELECT DISTINCT Timecard_Gross_Id
FROM CapsPay.Tc_Timecard_Gross_Alloc
WHERE Timecard_Gross_Id IS NOT NULL) AS a


SELECT *
INTO #empdTimecard_Deduction_Id
FROM (
SELECT DISTINCT Eor_Employee_Deduction_Id
FROM CapsPay.Tc_Timecard_Deduction
WHERE Eor_Employee_Deduction_Id IS NOT NULL) AS a

SELECT *
INTO #empmtcTimecard_Deduction_Id
FROM (
SELECT DISTINCT Timecard_Deduction_Id
FROM   CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit
WHERE  Timecard_Deduction_Id IS NOT NULL
) AS a


SELECT distinct *
INTO #tcdTimecard_Header_Id
FROM (
SELECT  tcd.Timecard_Header_Id
FROM CapsPay.Tc_Timecard_Day tcd
WHERE tcd.Timecard_Header_Id IS NOT NULL
UNION ALL
SELECT Timecard_Header_Id
FROM CapsPay.Tc_Expense
WHERE Timecard_Header_Id IS NOT NULL
UNION ALL
SELECT Timecard_Header_Id
FROM CapsPay.Tc_Other_Pay
WHERE Timecard_Header_Id IS NOT NULL
UNION ALL
SELECT Timecard_Header_Id
FROM CapsPay.Tc_Fringe
WHERE Timecard_Header_Id IS NOT NULL
UNION ALL
SELECT Timecard_Header_Id
FROM CapsPay.Tc_Timecard_Deduction
WHERE Timecard_Header_Id IS NOT NULL
UNION ALL
SELECT Timecard_Header_Id
FROM CapsPay.Tc_Timecard_Billing_Workers_Comp
WHERE Timecard_Header_Id IS NOT NULL
UNION ALL
SELECT Timecard_Header_Id
FROM CapsPay.Ps_Eor_Tax
WHERE Timecard_Header_Id IS NOT NULL
UNION ALL
SELECT Timecard_Header_Void_Id
FROM CapsPay.Ps_Eor_Tax
WHERE Timecard_Header_Void_Id IS NOT NULL
UNION ALL
SELECT Timecard_Header_Id
FROM CapsPay.Tc_Timecard_Gross
WHERE Timecard_Header_Id IS NOT NULL
UNION ALL
SELECT Timecard_Header_Id
FROM CapsPay.Vi_Interface_Timecard
WHERE Timecard_Header_Id IS NOT NULL
UNION ALL
SELECT Timecard_Header_Void_Id
FROM CapsPay.Ps_Payment
WHERE Timecard_Header_Void_Id IS NOT NULL
UNION ALL
SELECT Timecard_Header_Id
FROM CapsPay.Tc_Timecard_Header_Adjustment
WHERE Timecard_Header_Id IS NOT NULL
) AS a

create index IX_#tcdTimecard_Header_Id on #tcdTimecard_Header_Id(Timecard_Header_Id)

Select top 300000 tch.Timecard_Header_Id
into #deletetc
From capspay.Tc_Timecard_Header tch with (nolock)
Left Join #tcdTimecard_Header_Id tcd with (nolock) on tch.Timecard_Header_Id=tcd.timecard_header_id
where tcd.timecard_header_id is null and tch.Is_Deleted=1
and year(updated_on)=YEAR(GETDATE()) - 2

SELECT *
INTO #tcdBatch_Deduction_Id
FROM (
SELECT DISTINCT tc_ded.Batch_Deduction_Id
FROM CapsPay.Tc_Timecard_Deduction tc_ded
WHERE tc_ded.Batch_Deduction_Id IS NOT NULL
) AS a

SELECT distinct *
INTO #psTc_Timecard_Header
FROM (
/*
SELECT DISTINCT Pay_Sheet_Id
FROM CapsPay.Tc_Timecard_Header
WHERE Pay_Sheet_Id IS NOT NULL
UNION ALL*/
SELECT Pay_Sheet_Reprint_Id as Pay_Sheet_Id
FROM CapsPay.Ps_Pay_Sheet
WHERE Pay_Sheet_Reprint_Id IS NOT NULL
UNION ALL
SELECT Pay_Sheet_Id
FROM CapsPay.Ps_Payment
WHERE Pay_Sheet_Id IS NOT NULL
UNION ALL
SELECT Pay_Sheet_Id
FROM CapsPay.Ps_Deduction
WHERE Pay_Sheet_Id IS NOT NULL
) AS a

SELECT DISTINCT *
INTO #pbBatch_Id
FROM (
SELECT Batch_Id
FROM CapsPay.Tc_Timecard_Header
WHERE Batch_Id IS NOT NULL
UNION ALL
SELECT Batch_Id
FROM CapsPay.Pa_Batch_Defaults
WHERE Batch_Id IS NOT NULL
UNION ALL
SELECT Batch_Id
FROM CapsPay.Pa_Batch_Am_Tran
WHERE Batch_Id IS NOT NULL
UNION ALL
SELECT Batch_Id
FROM CapsPay.Pa_Batch_Fee
WHERE Batch_Id IS NOT NULL
UNION ALL
SELECT Batch_Id
FROM CapsPay.Tc_Timecard_Msgs
WHERE Batch_Id IS NOT NULL
UNION ALL
SELECT Batch_Id
FROM CapsPay.Pa_Batch_Billing
WHERE Batch_Id IS NOT NULL
UNION ALL
SELECT Batch_Id
FROM CapsPay.Pa_Batch_Deduction
WHERE Batch_Id IS NOT NULL
UNION ALL
SELECT Batch_Id
FROM CapsPay.Vi_Interface_Batch
WHERE Batch_Id IS NOT NULL
) AS a

SELECT distinct *
INTO #psInvoice_Group_Id
FROM (
SELECT Invoice_Group_Id
FROM CapsPay.Ps_Pay_Sheet
WHERE Invoice_Group_Id IS NOT NULL
UNION ALL
SELECT Invoice_Group_Id
FROM CapsPay.Pr_Invoice
WHERE Invoice_Group_Id IS NOT NULL
UNION ALL
SELECT Invoice_Group_Id
FROM CapsPay.Aa_Bank_Check_Num_Audit
WHERE Invoice_Group_Id IS NOT NULL
UNION ALL
SELECT Invoice_Group_Id
FROM CapsPay.Rp_Print_Audit
WHERE Invoice_Group_Id IS NOT NULL
UNION ALL
SELECT Invoice_Group_Id
FROM CapsPay.Eo_Eor_Employee_Deduction
WHERE Invoice_Group_Id IS NOT NULL
UNION ALL
SELECT Invoice_Group_Id
FROM CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit
WHERE Invoice_Group_Id IS NOT NULL
UNION ALL
SELECT Invoice_Group_Id
FROM CapsPay.Eo_Eor_Employee_Garnishment_Credit
WHERE Invoice_Group_Id IS NOT NULL
UNION ALL
SELECT Invoice_Group_Id
FROM CapsPay.Pr_Invoice_Messages
WHERE Invoice_Group_Id IS NOT NULL
) AS a


SELECT distinct *
INTO #psPs_Payment_Id
FROM (
SELECT Ps_Payment_Void_From_Id
FROM CapsPay.Ps_Payment 
WHERE Ps_Payment_Void_From_Id IS NOT NULL
UNION ALL
SELECT Ps_Payment_Reissue_From_Id
FROM CapsPay.Ps_Payment 
WHERE Ps_Payment_Reissue_From_Id IS NOT NULL
) AS a

DELETE FROM 
CapsPay.Tc_Timecard_Billing_Workers_Comp_wc_code_New_Old_Id
WHERE EXISTS(SELECT 1 FROM CapsPay.Tc_Timecard_Billing_Workers_Comp_wc_code_New_Old_Id)

UPDATE garncred SET garncred.Invoice_Group_Id=NULL,garncred.Timecard_Deduction_Id=NULL
FROM CapsPay.Eo_Eor_Employee_Garnishment_Credit garncred
WHERE garncred.Is_Deleted=1
AND YEAR(garncred.Updated_On)<=YEAR(GETDATE()) - 2

UPDATE invmsg SET invmsg.Is_Deleted=1,invmsg.Invoice_Id=NULL
FROM CapsPay.Pr_Invoice_Messages invmsg
JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = invmsg.Invoice_Id
WHERE inv.Is_Deleted=1 AND invmsg.Is_Deleted=0

UPDATE invmsg SET invmsg.Is_Deleted=1,invmsg.Invoice_Sheet_Id=NULL
FROM CapsPay.Pr_Invoice_Messages invmsg
JOIN CapsPay.Pr_Invoice_Sheet inv ON inv.Invoice_Id = invmsg.Invoice_Id
WHERE inv.Is_Deleted=1 AND invmsg.Is_Deleted=0

UPDATE invmsg SET invmsg.Is_Deleted=1,invmsg.Invoice_Group_Id=NULL
FROM CapsPay.Pr_Invoice_Messages invmsg
JOIN CapsPay.Pr_Invoice_Group inv ON inv.Invoice_Group_Id = invmsg.Invoice_Group_Id
WHERE inv.Is_Deleted=1 AND invmsg.Is_Deleted=0

UPDATE msg SET msg.Is_Deleted=1,msg.Timecard_Header_Id=NULL,msg.Batch_Id=NULL
FROM CapsPay.Tc_Timecard_Msgs msg
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = msg.Timecard_Header_Id
WHERE tch.Is_Deleted=1 AND msg.Is_Deleted=0

SELECT distinct *
INTO #pbInvoice_Id
FROM
(SELECT Invoice_Id
FROM CapsPay.Pa_Batch
WHERE Invoice_Id IS NOT NULL
UNION ALL
SELECT Invoice_Id
FROM CapsPay.Pr_Invoice_Sheet
) AS a


CREATE NONCLUSTERED INDEX IX#tcdTimecard_Header_Id_Timecard_Header_Id
ON [dbo].[#tcdTimecard_Header_Id] ([Timecard_Header_Id])

CREATE NONCLUSTERED INDEX IX_#pbBatch_Id_Batch_Id
ON [dbo].[#pbBatch_Id] ([Batch_Id])

CREATE NONCLUSTERED INDEX IX_#pbInvoice_Id_Invoice_Id
ON [dbo].[#pbInvoice_Id] ([Invoice_Id])

CREATE NONCLUSTERED INDEX IX_#psInvoice_Group_Id_Invoice_Group_Id
ON [dbo].[#psInvoice_Group_Id] ([Invoice_Group_Id])


Print 'Delete Started'
Print getdate()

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
                SET @sql = (   SELECT 'Delete top(300000) From capspay.'
                                      + tablename
                                      + ' WHERE Is_Deleted=1 AND YEAR('
                                      + IIF(
                                            tablename IN ( 'Tc_Timecard_Msgs' ,
                                                           'Pr_Invoice_Messages'
                                                         ) ,
                                            'Created_On' ,
                                            'Updated_On') + ')<='
                                      + CONVERT(VARCHAR, YEAR(GETDATE()) - 2)+
IIF(tablename='Tc_Timecard_Deduction',' AND Timecard_deduction_id not in (SELECT * From #empmtcTimecard_Deduction_Id)',
IIF(tablename='Pr_Invoice',' AND Invoice_id not in (Select * From #pbInvoice_Id)',
IIF(tablename='Eo_Eor_Employee_Deduction',' AND Eor_Employee_Deduction_Id not in (Select * From #empdTimecard_Deduction_Id)',
IIF(tablename='Pr_Invoice_Group',' AND Invoice_Group_id not in  (select * From #psInvoice_Group_Id)',
IIF(tablename='Ps_Pay_Sheet',' AND pay_sheet_id not in (select * From #psTc_Timecard_Header)
and not exists(Select 1 From capspay.tc_timecard_header tch where tch.pay_sheet_id=Ps_Pay_Sheet.pay_sheet_id)',
IIF(tablename='Ps_Payment',' AND ISNULL(ps_payment_id,0) not in (Select * From #psPs_Payment_Id)',
IIF(tablename='Pa_Batch',' AND Batch_Id not in (Select * From #pbBatch_Id)',
IIF(tablename='tc_fringe',' AND tc_fringe_id not in (SELECT * From #Tc_Fringe_Payout_Id)',
IIF(tablename='Tc_Timecard_Day',' AND Timecard_Day_Id not in (SELECT * From #tcfTimecard_Day_Id)',
IIF(tablename='Tc_Timecard_Gross',' AND Timecard_Gross_Id not in (SELECT * From #tcgaTimecard_Gross_Id)',''))))))))))+
--IIF(tablename='Tc_Timecard_Header',' AND Timecard_Header_Id not in (SELECT * From #tcdTimecard_Header_Id)',
--IIF(tablename='Tc_Timecard_Header',' AND not exists (SELECT 1 From #tcdTimecard_Header_Id tcdh where tcdh.Timecard_header_id=Tc_Timecard_Header.Timecard_header_id)',
IIF(tablename='Tc_Timecard_Header',' AND exists (SELECT 1 From #deletetc tcdh where tcdh.Timecard_header_id=Tc_Timecard_Header.Timecard_header_id)',
IIF(tablename='Pa_Batch_Deduction',' AND Batch_Deduction_Id not in (SELECT * From #tcdBatch_Deduction_Id)',''))
                               FROM   #table_list
                               WHERE  id = @i							   
                           );

                PRINT @sql;
                EXEC sp_executesql @sql;
                SET @r = @@ROWCOUNT;
                PRINT 'r is ' + CONVERT(VARCHAR(10), @r);
				SET @Max_Delete_Rows_Counter=@Max_Delete_Rows_Counter+@r
                COMMIT TRANSACTION;

            END;
			Print getdate()
        PRINT 'r is ' + CONVERT(VARCHAR(10), @r) + ', i is '
              + CONVERT(VARCHAR(10), @i);
        SET @r = 1;
		SET @Max_Delete_Rows_Counter = 0;
        SET @i = @i + 1;
    END