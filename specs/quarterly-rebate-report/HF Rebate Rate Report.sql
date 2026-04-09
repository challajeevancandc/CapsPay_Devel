SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  

DROP TABLE IF EXISTS #tmpkeys
DROP TABLE IF EXISTS #tmpHandlingFees;
DROP TABLE IF EXISTS #tmpWages;
DROP TABLE IF EXISTS #B4final;

--DECLARE @InvoiceNum BIGINT = 100

DECLARE			@P_Invoice_Start DATE,
				@P_Invoice_End	 DATE


SET @P_Invoice_Start = '2025-10-01'
SET @P_Invoice_End   = '2025-12-31'

DROP TABLE IF EXISTS #tmpKeys
SELECT  
	inv.Invoice_Id
	,pr.project_id
	,SUM(DISTINCT ig.invoice_amount) invoice_amount

INTO #tmpKeys
FROM 
	CapsPay.Pr_Invoice_Group ig
INNER JOIN 
	CapsPay.Pr_Invoice inv					ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
											AND ig.Is_Deleted = 0
											AND inv.Is_Deleted = 0 
INNER JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
INNER JOIN CapsPay.Cl_Project pr ON pr.Project_Id = pb.Project_Id
INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = pr.Client_Id
WHERE
	--ig.pay_date BETWEEN @P_Invoice_Start and @P_Invoice_End
	ig.Hold_Release_On BETWEEN @P_Invoice_Start AND @P_Invoice_End
--	AND cl.am_customer_num='MJZI01'
AND 
	ig.is_finalized = 1 AND ig.is_checks_printed = 1 AND ig.is_sent_to_accounting = 1
	--AND inv.Invoice_Num=1001397123
	AND cl.Client_Id=8188
GROUP BY 	inv.Invoice_Id
	,pr.project_id;

	



SELECT project_id,invoice_id,pay_date,SUM(Taxable_gross) Taxable_gross,SUM(NonTaxable_Gross)Nontaxable_Gross
,SUM(Corp_Gross) Corp_gross
INTO #tmpWages
FROM
(
	SELECT  pr.Project_Id,
		inv.Invoice_Id,
		ig.pay_date,
		case when ps.employee_type_id !=2 and pt.Is_Taxable = 1 then  tcg.g_gross else 0 end Taxable_Gross,
		case when ps.employee_type_id !=2 and pt.Is_Taxable = 0 then  tcg.g_gross else 0 end NonTaxable_Gross,
		case when ps.employee_type_id =2 and pt.Is_Taxable = 1 then  tcg.g_gross else 0 end Corp_Gross
	FROM  CapsPay.Pr_Invoice_Group ig
	JOIN Capspay.ps_pay_sheet ps on ps.invoice_group_id = ig.invoice_group_id
						AND ig.Is_Deleted = 0 AND ps.Is_Deleted = 0 and ig.is_sent_to_accounting=1
	INNER JOIN CapsPay.Tc_Timecard_Header tched	ON ps.pay_sheet_id = tched.pay_sheet_id AND tcHed.Is_Deleted = 0
	INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tched.Timecard_Header_Id = tcg.Timecard_Header_Id AND tcg.Is_Deleted = 0
	INNER JOIN CapsPay.Pr_Pay_Type pt ON tcg.Pay_Type_Id = pt.Pay_Type_Id AND pt.Is_Deleted = 0
	INNER JOIN CapsPay.Pa_Batch b ON tched.batch_id = b.batch_id AND b.Is_Deleted = 0
	INNER JOIN CapsPay.Cl_Project pr ON pr.Project_Id = b.Project_Id AND pr.Is_Deleted = 0
	INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = pr.Client_Id AND cl.Is_Deleted = 0
	INNER JOIN  CapsPay.Pr_Invoice inv		ON b.invoice_id = inv.invoice_id and inv.is_deleted=0
	JOIN #tmpKeys k on k.invoice_id = inv.invoice_id
	UNION ALL
	SELECT  pr.Project_Id,
		inv.Invoice_Id,
		ig.pay_date,
		case when ps.employee_type_id !=2 and pt.Is_Taxable = 1 then  tcg.expense_amount else 0 end Taxable_Gross,
		case when ps.employee_type_id !=2 and pt.Is_Taxable = 0 then  tcg.expense_amount else 0 end NonTaxable_Gross,
		case when ps.employee_type_id =2 and pt.Is_Taxable = 1 then  tcg.expense_amount else 0 end Corp_Gross
	FROM  CapsPay.Pr_Invoice_Group ig
	JOIN Capspay.ps_pay_sheet ps on ps.invoice_group_id = ig.invoice_group_id
						AND ig.Is_Deleted = 0 AND ps.Is_Deleted = 0 and ig.is_sent_to_accounting=1
	INNER JOIN CapsPay.Tc_Timecard_Header tched	ON ps.pay_sheet_id = tched.pay_sheet_id AND tcHed.Is_Deleted = 0
	INNER JOIN CapsPay.tc_expense tcg ON tched.Timecard_Header_Id = tcg.Timecard_Header_Id AND tcg.Is_Deleted = 0
	INNER JOIN CapsPay.Pr_Pay_Type pt ON tcg.Pay_Type_Id = pt.Pay_Type_Id
	INNER JOIN CapsPay.Pa_Batch b ON tched.batch_id = b.batch_id AND b.Is_Deleted = 0
	INNER JOIN CapsPay.Cl_Project pr ON pr.Project_Id = b.Project_Id
	INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = pr.Client_Id
	INNER JOIN  CapsPay.Pr_Invoice inv		ON b.invoice_id = inv.invoice_id and inv.is_deleted=0
	JOIN #tmpKeys k on k.invoice_id = inv.invoice_id
	UNION ALL
	SELECT  pr.Project_Id,
		inv.Invoice_Id,
		ig.pay_date,
		case when ps.employee_type_id !=2 and pt.Is_Taxable = 1 then  tcg.other_pay_total_gross else 0 end Taxable_Gross,
		case when ps.employee_type_id !=2 and pt.Is_Taxable = 0 then  tcg.other_pay_total_gross else 0 end NonTaxable_Gross,
		case when ps.employee_type_id =2 and pt.Is_Taxable = 1 then  tcg.other_pay_total_gross else 0 end Corp_Gross
	FROM  CapsPay.Pr_Invoice_Group ig
	JOIN Capspay.ps_pay_sheet ps on ps.invoice_group_id = ig.invoice_group_id
						AND ig.Is_Deleted = 0 AND ps.Is_Deleted = 0 and ig.is_sent_to_accounting=1
	INNER JOIN CapsPay.Tc_Timecard_Header tched	ON ps.pay_sheet_id = tched.pay_sheet_id AND tcHed.Is_Deleted = 0
	INNER JOIN CapsPay.tc_other_pay tcg ON tched.Timecard_Header_Id = tcg.Timecard_Header_Id AND tcg.Is_Deleted = 0
	INNER JOIN CapsPay.Pr_Pay_Type pt ON tcg.Pay_Type_Id = pt.Pay_Type_Id
	INNER JOIN CapsPay.Pa_Batch b ON tched.batch_id = b.batch_id AND b.Is_Deleted = 0
	INNER JOIN CapsPay.Cl_Project pr ON pr.Project_Id = b.Project_Id
	INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = pr.Client_Id
	INNER JOIN  CapsPay.Pr_Invoice inv		ON b.invoice_id = inv.invoice_id and inv.is_deleted=0
	JOIN #tmpKeys k on k.invoice_id = inv.invoice_id
)A
GROUP BY project_id,invoice_id,pay_date


SELECT 
	pr.Project_Id,
	pb.Invoice_Id, 
	SUM(ISNULL(fee.Amount_Billed_On,0)) AS Applicable_wages, 
	SUM(ISNULL(amount, 0))	AS handling_fees 
	,ft.fee_type
	,ft.description FeeTypeDesc
	,clfee.Rebate_Rate
INTO #tmpHandlingFees
FROM CapsPay.Tc_Timecard_Header tch
INNER JOIN CapsPay.Tc_Timecard_Billing_Fee fee ON fee.Timecard_Header_Id = tch.Timecard_Header_Id AND fee.Is_Deleted = 0 and tch.is_deleted=0
INNER JOIN CapsPay.Cf_Fee_Type ft			ON ft.Fee_Type_Id = fee.Fee_Type_Id AND fee.Is_Deleted=0
INNER JOIN CapsPay.Cc_Overhead_Type ot		ON ft.Overhead_Type_Id =  ot.Overhead_Type_Id AND ot.overhead_type = 'HAND'
INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
INNER JOIN CapsPay.Cl_Project pr ON pr.Project_Id = pb.Project_Id
INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = pr.Client_Id
INNER JOIN CapsPay.Cl_Client_Fee clfee ON clfee.Fee_Type_Id = ft.Fee_Type_Id AND clfee.Client_Id = cl.Client_Id AND clfee.Is_Deleted=0
INNER JOIN #tmpKeys k ON k.Invoice_Id = pb.Invoice_Id AND k.Project_Id = pb.Project_Id
--WHERE ft.fee_type IN ('POS', 'POST', 'POSG', 'COUR')
GROUP BY 
	pr.Project_Id,
	pb.Invoice_Id
	,clfee.Rebate_Rate
	,ft.fee_type
	,ft.description 

SELECT 
	cl.am_customer_num Client#
	,cl.Client_Name
	,inv.Invoice_Num Invoice_Number
	,w.Pay_date
	,pr.proj_name Project_Name
	,CONCAT(CASE WHEN LEN(cl.cc_prodco)=4  THEN '1'+CAST(cl.cc_prodco AS VARCHAR(20))
		ELSE CAST(cl.cc_prodco AS VARCHAR(20)) END,
		CASE WHEN 5-LEN(pr.cc_project)>0  THEN REPLICATE('0',5-LEN(pr.cc_project))+CAST(pr.cc_project AS VARCHAR(20))
		ELSE CAST(pr.cc_project AS VARCHAR(20)) END) AS Client_Project
	,SUM(DISTINCT w.Taxable_gross) Taxable_gross
	,SUM(DISTINCT w.NonTaxable_gross) NonTaxable_gross
	,SUM(DISTINCT w.Corp_gross) Corp_gross
	,SUM(DISTINCT hf.Applicable_wages) Handling_fees_Applicable_wages
	,SUM(hf.handling_fees) handling_fees
	,CASE WHEN Applicable_wages = 0 THEN 0 
		  ELSE (handling_fees / (1.00*(Applicable_wages)))*100
	 END	AS 'Billing Rate'
	,sum(distinct k.Invoice_amount) Invoice_Total
	,isnull(hf.rebate_rate,0) rebate_rate
	,Fee_Type
	,FeeTypeDesc
	--,SUM(DISTINCT hf.Applicable_wages)*isnull(hf.rebate_rate,0) as rebate_rate
into #B4final
FROM #tmpWages w
left join #tmpkeys k on k.invoice_id = w.invoice_id and k.project_id = w.project_id
LEFT JOIN #tmpHandlingFees hf on w.invoice_id = hf.invoice_id and w.project_id = hf.project_id
JOIN Capspay.pr_invoice inv on inv.invoice_id = isnull(w.invoice_id,hf.invoice_id) and inv.is_deleted=0
JOIN Capspay.cl_project pr on pr.project_id = isnull(w.project_id,hf.project_id) AND pr.Is_Deleted = 0
JOIN Capspay.cl_client cl on cl.client_id = pr.client_id AND cl.Is_Deleted = 0
GROUP BY
cl.am_customer_num
	,cl.Client_Name
	,inv.Invoice_Num 
	,w.Pay_date
	,pr.proj_name 
	,CONCAT(CASE WHEN LEN(cl.cc_prodco)=4  THEN '1'+CAST(cl.cc_prodco AS VARCHAR(20))
		ELSE CAST(cl.cc_prodco AS VARCHAR(20)) END,
		CASE WHEN 5-LEN(pr.cc_project)>0  THEN REPLICATE('0',5-LEN(pr.cc_project))+CAST(pr.cc_project AS VARCHAR(20))
		ELSE CAST(pr.cc_project AS VARCHAR(20)) END)
	,CASE WHEN Applicable_wages = 0 THEN 0 
			  ELSE (handling_fees / (1.00*(Applicable_wages)))*100 
		 END	
	,isnull(hf.rebate_rate,0)
	,Fee_Type
	,FeeTypeDesc

SELECT *,ISNULL(NULLIF((Handling_fees_Applicable_wages*isnull(rebate_rate,0)),0)/100,0) as rebate_amount
FROM #B4final
