CREATE PROC CapsPay.rp_exception_rpt_puerto_rico_residents
AS

		/*
		rp_puerto_rico_residents.sql
		Puerto Rico Resident List
		*/

        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
 BEGIN 
  SELECT DISTINCT 
               aa_eor.corp_code AS 'EOR', 
               mast.last_name AS 'Last Name', 
               mast.first_name AS 'First Name', 
               CONCAT('xxx-xx-', SUBSTRING(mast.ssn, 6, 4)) AS 'masked_SSN', 
               clc.client_name AS 'Client Name', 
               clp.proj_name AS 'Project Name', 
               eoa.state AS 'State'
        FROM CapsPay.pr_invoice_group prgroup
             INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                       AND paysht.Is_Deleted = 0
                                                       AND prgroup.Is_Deleted = 0
                                                       AND prgroup.is_error = 0
                                                       AND prgroup.is_sent_to_accounting = 1
             INNER JOIN CapsPay.eo_eor_employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
             INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.eor_Employee_master_id = mast.Eor_Employee_Master_Id
             INNER JOIN CapsPay.eo_eor_employee_address eoa ON eor.Eor_Employee_id = eoa.Eor_Employee_id
                                                               AND eoa.Is_Deleted = 0
                                                               AND eoa.is_latest = 1
             INNER JOIN CapsPay.cl_client clc ON prgroup.Client_id = clc.Client_id
             INNER JOIN CapsPay.cl_project clp ON prgroup.Project_Id = clp.Project_Id
             INNER JOIN CapsPay.aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
        WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
              AND eoa.state = 'PR'
              AND RTRIM(LTRIM(LEN(mast.ssn))) = 9
              AND LEFT(mast.ssn, 3) != '000'
              AND LEFT(mast.ssn, 3) != '666'
              AND SUBSTRING(mast.ssn, 4, 2) != '00'
              AND RIGHT(mast.ssn, 4) != '0000'
              AND mast.ssn NOT LIKE '9%';
END