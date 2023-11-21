set nocount on;
set transaction isolation level read uncommitted;

DECLARE
@StartDate DATE = '2022-01-01',
@EndDate DATE = '2023-12-31'

DROP TABLE IF EXISTS #grosslist;
SELECT Eor_Employee_Master_Id, Eor_Id, id, qtr,
    G_Gross as gross_wages,
    yr
INTO #grosslist
FROM
    (
		SELECT distinct em.Eor_Employee_Master_ID, 
			ig.Eor_Id,
			tcg.Timecard_Gross_Id as id,
            tcg.G_Gross,
            DATEPART(QUARTER, ps.Pay_Date) AS Qtr,
            YEAR(ps.pay_date) AS Yr
        FROM CapsPay.Ps_Pay_Sheet ps
            JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                AND ig.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                AND tch.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
                AND pb.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                AND tcg.Is_Deleted = 0
			JOIN CapsPay.Eo_Eor_Employee ee 
			ON ee.Eor_Employee_ID = ps.Eor_Employee_ID
			JOIN CapsPay.Eo_Eor_Employee_Master em
			ON em.Eor_Employee_Master_ID = ee.Eor_Employee_Master_ID
        WHERE ps.Is_Deleted = 0
            AND ps.Pay_Date BETWEEN @StartDate AND @EndDate
            AND pb.Batch_Type NOT IN ( 'Adjustment', 'PensionOnly', 'Reissue-Checks', 'Accr-Payout' )
            AND ig.Is_Sent_To_Accounting = 1
			AND ee.Employee_Type_Id = 1  -- W2 only
    UNION ALL
        SELECT distinct em.Eor_Employee_Master_ID, 
			ig.Eor_Id,
			tcg.Timecard_Expense_Id as id,
            tcg.Expense_Amount,
            DATEPART(QUARTER, ps.Pay_Date) AS Qtr,
            YEAR(ps.pay_date) AS Yr
        FROM CapsPay.Ps_Pay_Sheet ps
            JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                AND ig.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                AND tch.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
                AND pb.Is_Deleted = 0
            JOIN CapsPay.tc_expense tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                AND tcg.Is_Deleted = 0
			JOIN CapsPay.Eo_Eor_Employee ee 
			ON ee.Eor_Employee_ID = ps.Eor_Employee_ID
			JOIN CapsPay.Eo_Eor_Employee_Master em
			ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_ID
        WHERE ps.Is_Deleted = 0
            AND ps.Pay_Date BETWEEN @StartDate AND @EndDate
            AND pb.Batch_Type NOT IN ( 'Adjustment', 'PensionOnly', 'Reissue-Checks', 'Accr-Payout' )
            AND ig.Is_Sent_To_Accounting = 1
			AND ee.Employee_Type_Id = 1  -- W2 only
    UNION ALL
        SELECT distinct em.Eor_Employee_Master_ID, 
			ig.Eor_Id,
			tcg.Timecard_Other_Pay_Id as id,
            tcg.Other_Pay_Total_Gross,
            DATEPART(QUARTER, ps.Pay_Date) AS Qtr,
            YEAR(ps.pay_date) AS Yr
        FROM CapsPay.Ps_Pay_Sheet ps
            JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                AND ig.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                AND tch.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
                AND pb.Is_Deleted = 0
            JOIN CapsPay.Tc_Other_Pay tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                AND tcg.Is_Deleted = 0
			JOIN CapsPay.Eo_Eor_Employee ee 
			ON ee.Eor_Employee_ID = ps.Eor_Employee_ID
			JOIN CapsPay.Eo_Eor_Employee_Master em
			ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_ID
        WHERE ps.Is_Deleted = 0
            AND ps.Pay_Date BETWEEN @StartDate AND @EndDate
            AND pb.Batch_Type NOT IN ( 'Adjustment', 'PensionOnly', 'Reissue-Checks', 'Accr-Payout' )
            AND ig.Is_Sent_To_Accounting = 1
			AND ee.Employee_Type_Id = 1  -- W2 only
) a;

--testing
--select * from #grosslist where eor_id = 3 and yr = 2022 and qtr = 3 order by Eor_Employee_Master_Id

--aggregate per employee per quarter per eor
drop table if EXISTS #aggregatedGross
select yr, eor_id, qtr, Eor_Employee_Master_Id, sum(gross_wages) AS gross_wages
into #aggregatedGross
from #grosslist
group by eor_id,qtr,Eor_Employee_Master_Id,yr


--final report
SELECT yr, IIF(eor_id=1,'CAPS','PAI') AS EOR, concat('Quarter-',qtr) as Quarter,
    sum(gross_wages)/count(distinct Eor_Employee_Master_Id) AS 'Average salary',
    sum(iif(gross_wages<=5000,1,0)) AS 'Count of employees under $5000', sum(iif(gross_wages<=12500,1,0)) AS 'Count of employees lessthan $12500', sum(iif(gross_wages>12500,1,0)) AS 'Count of employees greater than $12500'
FROM #aggregatedGross
group by yr,IIF(eor_id=1,'CAPS','PAI'),qtr
ORDER BY yr,IIF(eor_id=1,'CAPS','PAI'),qtr
