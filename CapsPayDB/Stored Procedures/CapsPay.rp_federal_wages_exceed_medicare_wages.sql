USE [Caps_Pay_Payroll_Dev_Redesign]
GO

/****** Object:  StoredProcedure [CapsPay].[rp_federal_wages_exceed_medicare_wages]    Script Date: 3/29/2023 11:40:54 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER OFF
GO


		/*
			rp_federal_wages_exceed_medicare_wages.sql
			Federal Wages Exceed Medicare Wages
		*/
		CREATE PROCEDURE [CapsPay].[rp_federal_wages_exceed_medicare_wages]
		AS
		BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        SELECT corp_code AS 'EOR', 
               last_name AS 'Last Name', 
               first_name AS 'First Name', 
               CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4)) AS 'masked_SSN', 
               Employee_type AS 'Employee Type', 
               citizen_status AS 'Citizen Status', 
               fit AS 'FIT', 
               med AS 'MED'
        FROM
        (
            SELECT corp_code, 
                   last_name, 
                   first_name, 
                   ssn, 
                   Employee_type, 
                   citizen_status, 
                   SUM(FIT) AS fit, 
                   SUM(MED) AS med, 
                   SUM(fit_amount) AS fit_amount, 
                   SUM(med_amount) AS med_amount
            FROM
            (
                SELECT aa_eor.corp_code, 
                       mast.last_name, 
                       mast.first_name, 
                       mast.ssn, 
                       empType.employee_type, 
                       mast.citizen_status, 
                       prgroup.Invoice_Group_Id,
                       CASE
                           WHEN tcbil.Tax_Type_Id = 4529
                           THEN tcbil.Amount_Calculated_On
                           ELSE 0
                       END AS 'FIT',
                       CASE
                           WHEN tcbil.Tax_Type_Id = 4529
                           THEN tcbil.amount
                           ELSE 0
                       END AS 'FIT_Amount',
                       CASE
                           WHEN tcbil.Tax_Type_Id = 4530
                           THEN tcbil.Amount_Calculated_On
                           ELSE 0
                       END AS 'MED',
                       CASE
                           WHEN tcbil.Tax_Type_Id = 4530
                           THEN tcbil.amount
                           ELSE 0
                       END AS 'MED_Amount'
                FROM CapsPay.pr_invoice_group prgroup
                     INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                               AND paysht.Is_deleted = 0
                                                               AND prgroup.Is_deleted = 0
                                                               AND prgroup.is_error = 0
                                                               AND prgroup.is_sent_to_accounting = 1
                     INNER JOIN CapsPay.Tc_Timecard_Header tched ON paysht.Pay_Sheet_id = tched.Pay_Sheet_Id
                                                                    AND tched.Is_Deleted = 0
                     INNER JOIN CapsPay.ps_eor_tax tcbil ON tched.Timecard_Header_Id = tcbil.Timecard_Header_Id
                                                            AND tcbil.Is_Deleted = 0
                     INNER JOIN CapsPay.eo_eor_employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
                     INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_master_id = mast.Eor_employee_master_id
                     INNER JOIN CapsPay.Aa_employee_Type empType ON eor.Employee_type_id = empType.Employee_type_id
                     INNER JOIN CapsPay.pr_tax_type prtax ON tcbil.Tax_Type_Id = prtax.Tax_Type_Id
                     INNER JOIN CapsPay.Aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
                WHERE eor.Employee_Type_Id = 1
                      AND YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
            ) zz
            GROUP BY corp_code, 
                     last_name, 
                     first_name, 
                     ssn, 
                     employee_type, 
                     citizen_status
        ) yy
        WHERE fit > med
              AND RTRIM(LTRIM(LEN(ssn))) = 9
              AND LEFT(ssn, 3) != '000'
              AND LEFT(ssn, 3) != '666'
              AND SUBSTRING(ssn, 4, 2) != '00'
              AND RIGHT(ssn, 4) != '0000'
              AND ssn NOT LIKE '9%'
	OPTION (LOOP JOIN)		  ;
	END
GO


