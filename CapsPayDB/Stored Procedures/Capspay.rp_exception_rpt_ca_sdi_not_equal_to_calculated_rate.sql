
CREATE PROC Capspay.rp_exception_rpt_ca_sdi_not_equal_to_calculated_rate
AS
	/*
	rp_ca_sdi_not_equal_to_calculated_rate.sql
	CA SDI Not Equal To calc_rate
	*/
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
	DECLARE @tax_rate DECIMAL(16, 7) = .011;
	SELECT eor.Corp_Code AS EOR, 
			emas.Last_Name, 
			emas.First_Name, 
			CONCAT('xxx-xx-', SUBSTRING(emas.ssn, 6, 4)) as 'masked_SSN', 
			ety.Employee_Type,
			CASE
				WHEN emas.Citizen_Status = 'C'
				THEN 'Citizen'
				WHEN emas.Citizen_Status = 'G'
				THEN 'Green Card'
				WHEN emas.Citizen_Status = 'A'
				THEN 'Non-res Alien'
				WHEN emas.Citizen_Status = 'N'
				THEN 'Non-citizen'
				ELSE 'NULL'
			END AS Citizen_Status, 
			eadd.State AS Res_State,	 
			tax.State, 
			SUM(tax.Amount_Calculated_On) Applicable_Wages, 
			SUM(tax.Amount) SDI_Withheld, 
			CAST(SUM(tax.Amount_Calculated_On) * @tax_rate AS DECIMAL(10, 2)) Calculated_SDI, 
			(CAST(SUM(tax.Amount_Calculated_On) * @tax_rate AS DECIMAL(10, 2)) - SUM(tax.Amount)) Difference
	FROM capspay.Pr_Invoice_Group ig
			INNER JOIN capspay.Ps_Pay_Sheet ps ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
												AND ps.Is_Deleted = 0
												AND ig.Is_Deleted = 0
												AND ig.Is_Error = 0
												AND ig.Is_Sent_To_Accounting = 1
			INNER JOIN capspay.Tc_Timecard_Header hed ON ps.Pay_Sheet_Id = hed.Pay_Sheet_Id
														AND hed.Is_Deleted = 0
			INNER JOIN capspay.Ps_Eor_Tax tax ON hed.Timecard_Header_Id = tax.Timecard_Header_Id
												AND tax.Is_Deleted = 0
			INNER JOIN capspay.eo_eor_employee emp ON ps.eor_employee_id = emp.eor_employee_id
			INNER JOIN capspay.eo_eor_employee_master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
			INNER JOIN capspay.eo_eor_employee_address eadd ON emp.eor_employee_id = eadd.eor_employee_id
															AND eadd.Is_Latest = 1
															AND eadd.Addr_Type = 'P'
			INNER JOIN capspay.Aa_Employee_Type ety ON ps.Employee_Type_Id = ety.Employee_Type_Id
			INNER JOIN capspay.aa_eor eor ON ig.Eor_Id = eor.Eor_Id
	WHERE YEAR(ig.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
			AND tax.Tax_Type_Id = 4578 -- CA SDI
			AND RTRIM(LTRIM(LEN(emas.ssn))) = 9
			AND LEFT(emas.ssn, 3) != '000'
			AND LEFT(emas.ssn, 3) != '666'
			AND SUBSTRING(emas.ssn, 4, 2) != '00'
			AND RIGHT(emas.ssn, 4) != '0000'
			AND emas.ssn NOT LIKE '9%'
	GROUP BY eor.Corp_Code, 
				emas.Last_Name, 
				emas.First_Name, 
				emas.SSN, 
				ety.Employee_Type,
				CASE
					WHEN emas.Citizen_Status = 'C'
					THEN 'Citizen'
					WHEN emas.Citizen_Status = 'G'
					THEN 'Green Card'
					WHEN emas.Citizen_Status = 'A'
					THEN 'Non-res Alien'
					WHEN emas.Citizen_Status = 'N'
					THEN 'Non-citizen'
					ELSE 'NULL'
				END, 
				eadd.State,            
				tax.State
	HAVING abs(CAST(SUM(tax.Amount_Calculated_On) * @tax_rate AS DECIMAL(10, 2)) - SUM(tax.Amount)) > 0.02
	ORDER BY EOR, 
				emas.Last_Name, 
				emas.First_Name, 
				CONCAT('xxx-xx-', SUBSTRING(emas.ssn, 6, 4)), 
				ety.Employee_Type, 
				Citizen_Status, 
				eadd.State,
				tax.State;
END