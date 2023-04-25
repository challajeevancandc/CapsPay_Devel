CREATE PROC CapsPay.rp_exception_rpt_new_jersey_state_unemployment_insurance
AS
		/*
			rp_new_jersey_state_unemployment_insurance.sql
			New Jersey NJ SUI Exceeds 150.03 State Unemployment Insurance (SUI), NJ SUI Exceeds 150.03
			is it 164.95 for 2022
			NJ SUI Exceeds 164.95 State Unemployment Insurance (SUI), NJ SUI Exceeds 150.03
			NJ SUI wage base 2022: 39800, 2021 36200
		*/
	-- new max 150.03
	-- old max 131.58
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
		DECLARE @tax_limit DECIMAL = 164.95;
		select
			CONCAT('NJ SUI Exceeds ', @tax_limit) AS Report_Name
			,mast.Last_Name
			,mast.First_Name
			,CONCAT('xxx-xx-', SUBSTRING(mast.ssn, 6, 4)) AS 'masked_SSN'
			,tax.description as Tax_Description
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
			tax.Description = 'New Jersey SUI'
		AND RTRIM(LTRIM(LEN(mast.ssn))) = 9
		AND LEFT(mast.ssn,3) != '000' 
		AND LEFT(mast.ssn,3) != '666'
		AND SUBSTRING(mast.ssn,4,2) != '00'
		AND RIGHT(mast.ssn,4) != '0000'
		AND mast.ssn NOT LIKE '9%'

		group by
				mast.last_name
			,mast.first_name
			,mast.ssn
			,tax.description
		having
			sum(pstax.amount) > @tax_limit;

END