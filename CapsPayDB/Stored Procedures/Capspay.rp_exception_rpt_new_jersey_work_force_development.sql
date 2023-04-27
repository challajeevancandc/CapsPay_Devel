CREATE PROC capspay.rp_exception_rpt_new_jersey_work_force_development
AS

/*
		rp_new_jersey_work_force_development.sql
		New Jersey Work Force Development NJ WFD gt $15.38
*/

        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
		DECLARE @tax_limit DECIMAL(18,2) = 15.38;
select
	CONCAT('NJ WFD Exceeds ', @tax_limit) AS Report_Name
	,mast.Last_Name
	,mast.First_Name
	,CONCAT('xxx-xx-', SUBSTRING(mast.ssn, 6, 4)) AS 'masked_SSN'
	,tax.description as Tax_Decription
	,sum(pstax.amount_calculated_on) as Tax_Wages
	,sum(pstax.amount) Tax_Amount
FROM
	CapsPay.Pr_Invoice_Group prgroup
INNER JOIN
	CapsPay.Ps_Pay_Sheet paysht			on prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
										and prgroup.is_deleted = 0
										and paysht.is_deleted = 0
										and prgroup.Is_Error = 0
										and prgroup.Is_Sent_To_Accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched	on paysht.Pay_Sheet_Id = tched.Pay_Sheet_Id
										and tched.is_deleted = 0
INNER JOIN
	CapsPay.Ps_Eor_Tax pstax			on tched.Timecard_Header_Id = pstax.Timecard_Header_Id
										and pstax.is_deleted = 0
INNER JOIN
	CapsPay.Eo_Eor_Employee emp			on paysht.eor_employee_id = emp.Eor_Employee_Id
INNER JOIN
	CapsPay.Eo_Eor_Employee_Master mast		on emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
INNER JOIN
	CapsPay.Pr_Tax_type tax				on pstax.Tax_Type_Id = tax.Tax_Type_Id
where
	year(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
and
	tax.tax_type = '34-000-0000-ER_SUTA_SC-048'
              AND RTRIM(LTRIM(LEN(mast.ssn))) = 9
              AND LEFT(mast.ssn, 3) != '000'
              AND LEFT(mast.ssn, 3) != '666'
              AND SUBSTRING(mast.ssn, 4, 2) != '00'
              AND RIGHT(mast.ssn, 4) != '0000'
              AND mast.ssn NOT LIKE '9%'
group by
		mast.last_name
	,mast.first_name
	,mast.ssn
	,tax.description
having
	sum(pstax.amount) > @tax_limit;

END