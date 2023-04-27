
CREATE PROC capspay.rp_exception_rpt_federal_wages_not_equal_to_medicare_wages_with_deductions
		/*
		rp_federal_wages_not_equal_to_medicare_wages_with_deductions.sql
		Federal Wages Not Equal To Medicare Wages with Deductions

		*/
AS
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN


			DECLARE @tempded TABLE
			(
			Eor_Employee_Id	INT,	  
			ded_1	decimal	(38,2),    
			ded_2	decimal	(38,2),    
			ded_3	decimal	(38,2),    
			ded_4	decimal	(38,2),    
			ded_5	decimal	(38,2)    
			)
        -- Deductions
		INSERT INTO @tempded
		(
		    Eor_Employee_Id,
		    ded_1,
		    ded_2,
		    ded_3,
		    ded_4,
		    ded_5
		)
        SELECT Eor_Employee_Id, 
               SUM(ded_1) AS ded_1, 
               SUM(ded_2) AS ded_2, 
               SUM(ded_3) AS ded_3, 
               SUM(ded_4) AS ded_4, 
               SUM(ded_5) AS ded_5
        FROM
        (
            SELECT paysht.Eor_Employee_Id,
                   CASE
                       WHEN class.description = 'S125'
                       THEN tcded.amount
                       ELSE 0
                   END AS ded_1,
                   CASE
                       WHEN class.description = '401k'
                       THEN tcded.amount
                       ELSE 0
                   END AS ded_2,
                   CASE
                       WHEN class.description = '403b'
                       THEN tcded.amount
                       ELSE 0
                   END AS ded_3,
                   CASE
                       WHEN class.description = 'Simple IRA'
                       THEN tcded.amount
                       ELSE 0
                   END AS ded_4,
                   CASE
                       WHEN class.description = 'NQDC'
                       THEN tcded.amount
                       ELSE 0
                   END AS ded_5
            FROM CapsPay.pr_invoice_group prgroup
                 INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                           AND paysht.Is_deleted = 0
                                                           AND prgroup.Is_deleted = 0
                                                           AND prgroup.is_error = 0
                                                           AND prgroup.is_sent_to_accounting = 1
                 INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_id = tched.Pay_Sheet_Id
                                                                AND tched.Is_Deleted = 0
                 INNER JOIN CapsPay.tc_timecard_deduction tcded ON tched.Timecard_Header_Id = tcded.Timecard_Header_Id
                                                                   AND tcded.Is_Deleted = 0
                 INNER JOIN CapsPay.pr_deduction_type ded ON tcded.Deduction_Type_Id = ded.Deduction_Type_Id
                 INNER JOIN CapsPay.cl_client clc ON prgroup.Client_Id = clc.Client_Id
                 INNER JOIN CapsPay.pr_deduction_class class ON ded.Deduction_Class_Id = class.Deduction_Class_Id
            WHERE(ded.Deduction_Class_Id = 1
                  OR ded.Deduction_Class_Id = 2
                  OR ded.Deduction_Class_Id = 3
                  OR ded.Deduction_Class_Id = 14
                  OR ded.Deduction_Class_Id = 9)
                 AND YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
        ) zz
        GROUP BY Eor_Employee_Id;


		DECLARE @temptax TABLE
		(
		Eor_Employee_Id	int ,    
		fit_amount	decimal	(38,2),    
		medicare_amount	decimal	(38,2),    
		ca_wages	decimal	(38,2),    
		sdi_wages	decimal	(38,2)    
		)

		INSERT INTO @temptax
		(
		    Eor_Employee_Id,
		    fit_amount,
		    medicare_amount,
		    ca_wages,
		    sdi_wages
		)
        -- Taxes
        SELECT Eor_Employee_Id, 
               SUM(FIT) AS fit_amount, 
               SUM(Medicare) AS medicare_amount, 
               SUM(ca_wages) AS ca_wages, 
               SUM(sdi_wages) AS sdi_wages
        FROM
        (
            SELECT paysht.Eor_Employee_Id,
                   CASE
                       WHEN pstax.tax_Type_Id = 4529
                       THEN pstax.Amount_calculated_on
                       ELSE 0
                   END AS 'FIT',
                   CASE
                       WHEN pstax.tax_Type_Id = 4530
                       THEN pstax.Amount_calculated_on
                       ELSE 0
                   END AS 'Medicare',
                   CASE
                       WHEN pstax.Tax_Type_Id = 4579
                       THEN pstax.Taxable_Amount
                       ELSE 0
                   END AS CA_Wages,
                   CASE
                       WHEN pstax.Tax_Type_Id = 4578
                       THEN pstax.Amount_Calculated_On
                       ELSE 0
                   END AS SDI_Wages
            FROM CapsPay.pr_invoice_group prgroup
                 INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                           AND paysht.Is_deleted = 0
                                                           AND prgroup.Is_deleted = 0
                                                           AND prgroup.is_error = 0
                                                           AND prgroup.is_sent_to_accounting = 1
                 INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_id = tched.Pay_Sheet_Id
                                                                AND tched.Is_Deleted = 0
                 INNER JOIN CapsPay.ps_eor_tax pstax ON tched.Timecard_Header_Id = pstax.Timecard_Header_Id
                                                        AND pstax.is_Deleted = 0
                 INNER JOIN CapsPay.pr_tax_type tax ON pstax.Tax_Type_Id = tax.Tax_Type_Id
                 INNER JOIN CapsPay.cl_client clc ON prgroup.Client_Id = clc.Client_Id
                 INNER JOIN CapsPay.eo_eor_employee eor ON paysht.Eor_Employee_id = eor.Eor_Employee_id
            WHERE pstax.tax_Type_Id IN(4529, 4530, 4579, 4578)
                 AND YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
        ) zz
        GROUP BY Eor_Employee_id
        HAVING SUM(fit) != SUM(medicare)
               OR SUM(ca_wages) != SUM(sdi_wages);

	  DECLARE @tempgross TABLE
	  (
		corp_code	varchar	(8	),     	     
		last_name	varchar	(50	),     	     
		first_name	varchar	(50	),     	     
		ssn	varchar	(10),	     	     
		employee_type	varchar	(5	),     	     
		Citizen_Status	varchar	(13	),     	     
		resident_state	varchar	(20	),     	     
		eor_employee_id	   INT ,
		pay_amount	decimal	(38 ,2)    
	  )

	  INSERT INTO @tempgross
	  (
	      corp_code,
	      last_name,
	      first_name,
	      ssn,
	      employee_type,
	      Citizen_Status,
	      resident_state,
	      eor_employee_id,
	      pay_amount
	  )
        -- Taxable Gross
        SELECT corp_code, 
               last_name, 
               first_name, 
               ssn, 
               employee_type,
               CASE
                   WHEN Citizen_Status = 'C'
                   THEN 'Citizen'
                   WHEN Citizen_Status = 'G'
                   THEN 'Green Card'
                   WHEN Citizen_Status = 'A'
                   THEN 'Non-res Alien'
                   WHEN Citizen_Status = 'N'
                   THEN 'Non-citizen'
                   ELSE 'NULL'
               END AS Citizen_Status, 
			   SPACE(20) AS resident_state,
               eor_employee_id, 
               SUM(pay_amount) pay_amount
        FROM
        (
            SELECT aa_eor.corp_code, 
                   mast.last_name, 
                   mast.first_name, 
                   mast.ssn, 
                   empType.employee_type, 
                   mast.citizen_status, 
                   paysht.Eor_Employee_Id, 
                   SUM(tcgross.G_Gross) AS pay_amount
            FROM CapsPay.pr_invoice_group prgroup
                 INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                           AND paysht.Is_deleted = 0
                                                           AND prgroup.Is_deleted = 0
                                                           AND prgroup.is_error = 0
                                                           AND prgroup.is_sent_to_accounting = 1
                 INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_Id = tched.Pay_Sheet_Id
                                                                AND tched.Is_Deleted = 0
                 INNER JOIN CapsPay.Tc_Timecard_Gross tcgross ON tched.Timecard_Header_Id = tcgross.Timecard_Header_id
                                                                 AND tcgross.Is_Deleted = 0
                 INNER JOIN CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
                 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_Master_Id = mast.EoR_Employee_Master_Id
                 INNER JOIN CapsPay.Aa_Employee_Type empType ON eor.Employee_Type_Id = empType.Employee_Type_id
                 INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
                 INNER JOIN CapsPay.Pr_Pay_Type pay ON tcgross.Pay_Type_id = pay.Pay_Type_id
            WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                  AND pay.is_taxable = 1
                  AND paysht.Eor_Employee_Id IN
            (
                SELECT DISTINCT 
                       Eor_Employee_Id
                FROM @temptax
            )
            GROUP BY aa_eor.corp_code, 
                     mast.last_name, 
                     mast.first_name, 
                     mast.ssn, 
                     empType.employee_type, 
                     mast.citizen_status, 
                     paysht.Eor_Employee_Id
            UNION ALL
            SELECT aa_eor.corp_code, 
                   mast.last_name, 
                   mast.first_name, 
                   mast.ssn, 
                   empType.employee_type, 
                   mast.citizen_status, 
                   paysht.Eor_Employee_Id, 
                   SUM(expense.expense_amount) AS pay_amount
            FROM CapsPay.pr_invoice_group prgroup
                 INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                           AND paysht.Is_deleted = 0
                                                           AND prgroup.Is_deleted = 0
                                                           AND prgroup.is_error = 0
                                                           AND prgroup.is_sent_to_accounting = 1
                 INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_Id = tched.Pay_Sheet_Id
                                                                AND tched.Is_Deleted = 0
                 INNER JOIN CapsPay.Tc_Expense expense ON tched.Timecard_Header_Id = expense.Timecard_Header_id
                                                          AND expense.Is_Deleted = 0
                 INNER JOIN CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
                 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_Master_Id = mast.EoR_Employee_Master_Id
                 INNER JOIN CapsPay.Aa_Employee_Type empType ON eor.Employee_Type_Id = empType.Employee_Type_id
                 INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
                 INNER JOIN CapsPay.Pr_Pay_Type pay ON expense.Pay_Type_id = pay.Pay_Type_id
            WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                  AND pay.is_taxable = 1
                  AND paysht.Eor_Employee_Id IN
            (
                SELECT DISTINCT 
                       Eor_Employee_Id
                FROM @temptax
            )
            GROUP BY aa_eor.corp_code, 
                     mast.last_name, 
                     mast.first_name, 
                     mast.ssn, 
                     empType.employee_type, 
                     mast.citizen_status, 
                     paysht.Eor_Employee_Id
            UNION ALL
            SELECT aa_eor.corp_code, 
                   mast.last_name, 
                   mast.first_name, 
                   mast.ssn, 
                   empType.employee_type, 
                   mast.citizen_status, 
                   paysht.Eor_Employee_Id, 
                   SUM(other.Other_pay_Total_gross) AS pay_amount
            FROM CapsPay.pr_invoice_group prgroup
                 INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                           AND paysht.Is_deleted = 0
                                                           AND prgroup.Is_deleted = 0
                                                           AND prgroup.is_error = 0
                                                           AND prgroup.is_sent_to_accounting = 1
                 INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_Id = tched.Pay_Sheet_Id
                                                                AND tched.Is_Deleted = 0
                 INNER JOIN CapsPay.Tc_Other_Pay Other ON tched.Timecard_Header_Id = Other.Timecard_Header_id
                                                          AND Other.Is_Deleted = 0
                 INNER JOIN CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
                 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_Master_Id = mast.EoR_Employee_Master_Id
                 INNER JOIN CapsPay.Aa_Employee_Type empType ON eor.Employee_Type_Id = empType.Employee_Type_id
                 INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
                 INNER JOIN CapsPay.Pr_Pay_Type pay ON Other.Pay_Type_id = pay.Pay_Type_id
            WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
                  AND pay.is_taxable = 1
                  AND paysht.Eor_Employee_Id IN
            (
                SELECT DISTINCT 
                       Eor_Employee_Id
                FROM @temptax
            )
            GROUP BY aa_eor.corp_code, 
                     mast.last_name, 
                     mast.first_name, 
                     mast.ssn, 
                     empType.employee_type, 
                     mast.citizen_status, 
                     paysht.Eor_Employee_Id
        ) zz
        GROUP BY corp_code, 
                 last_name, 
                 first_name, 
                 ssn, 
                 employee_type,
                 CASE
                     WHEN Citizen_Status = 'C'
                     THEN 'Citizen'
                     WHEN Citizen_Status = 'G'
                     THEN 'Green Card'
                     WHEN Citizen_Status = 'A'
                     THEN 'Non-res Alien'
                     WHEN Citizen_Status = 'N'
                     THEN 'Non-citizen'
                     ELSE 'NULL'
                 END, 
                 eor_employee_id;


        UPDATE g
		SET resident_state = COALESCE(CASE WHEN LEN(RTRIM(ISNULL(ea.state, ''))) = 0 THEN NULL ELSE ea.state END, ea.country, '')
		FROM @tempgross g
		INNER JOIN Capspay.Eo_Eor_Employee_Address ea
		on g.Eor_Employee_Id = ea.Eor_Employee_Id
		and ea.Is_Latest = 1
		and ea.Addr_Type = 'P';

        -- Final Query
        SELECT tempgross.corp_code AS 'EOR', 
               tempgross.last_name AS 'Last Name', 
               tempgross.first_name AS 'First Name', 
               CONCAT('xxx-xx-', SUBSTRING(tempgross.ssn, 6, 4)) AS 'masked_SSN', 
               tempgross.employee_type AS 'Employee Type', 
               tempgross.citizen_status AS 'Citizen Status', 
			   tempgross.resident_state AS 'Resident State',
               ISNULL(tempded.ded_1, 0) AS 'S125', 
               ISNULL(tempded.ded_2, 0) AS '401k', 
               ISNULL(tempded.ded_3, 0) AS '403B', 
               ISNULL(tempded.ded_4, 0) AS 'Simple IRA', 
               ISNULL(tempded.ded_5, 0) AS 'NQDC', 
               tempgross.pay_amount AS 'Taxable Gross', 
               temptax.fit_amount AS 'FIT Amount', 
               temptax.medicare_amount AS 'Medicare Amount', 
               (temptax.fit_amount - temptax.medicare_amount) AS 'FIT - MED', 
               temptax.ca_wages AS 'CA Taxable Wages', 
               temptax.sdi_wages AS 'SDI Applicable Wages', 
               (temptax.ca_wages - temptax.sdi_wages) AS 'CA - SDI'
        FROM @tempgross tempgross
             LEFT JOIN @tempded tempded ON tempgross.Eor_Employee_id = tempded.Eor_Employee_id
             INNER JOIN @temptax temptax ON tempgross.Eor_Employee_id = temptax.Eor_Employee_id
        WHERE RTRIM(LTRIM(LEN(tempgross.SSN))) = 9
              AND (LEFT(tempgross.SSN, 3) != '000'
                   OR LEFT(tempgross.SSN, 3) != '666')
              AND SUBSTRING(tempgross.SSN, 4, 2) != '00'
              AND RIGHT(tempgross.SSN, 4) != '0000'
              AND tempgross.SSN NOT LIKE '9%'
        ORDER BY 
        corp_code, last_name, first_name;


END
