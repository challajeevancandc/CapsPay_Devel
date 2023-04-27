CREATE PROC Capspay.rp_exception_rpt_pseeid_not_equal_to_tceeid
AS
		/*
		rp_pseeid_not_equal_to_tceeid.sql
		Paysheet-Timecard ee id Not Matching
		*/ 
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
        SELECT DISTINCT 
               eor.corp_code AS EOR, 
               paysht.Check_Number, 
               hed.Batch_ID AS Batch_Num, 
               paysht.eor_employee_id AS Paysheet_eeid, 
               emas.Last_Name AS PS_LN, 
               emas.First_Name AS PS_FN, 
               CONCAT('xxx-xx-', SUBSTRING(emas.ssn, 6, 4)) AS 'ps_masked_SSN', 
               hed.eor_employee_id AS TC_eeid, 
               emastc.Last_Name AS TC_LN, 
               emastc.First_Name AS TC_FN, 
               CONCAT('xxx-xx-', SUBSTRING(emastc.ssn, 6, 4)) AS 'tc_masked_SSN',
               CASE
                   WHEN emas.Last_Name <> emastc.Last_Name
                   THEN 'NO'
                   ELSE 'Yes'
               END AS LN_Match,
               CASE
                   WHEN emas.First_Name <> emastc.First_Name
                   THEN 'NO'
                   ELSE 'Yes'
               END AS FN_Match,
               CASE
                   WHEN emas.SSN <> emastc.SSN
                   THEN 'NO'
                   ELSE 'Yes'
               END AS SSN_Match
        FROM capspay.pr_invoice_group igrp
             INNER JOIN capspay.ps_pay_sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                       AND igrp.Is_Deleted = 0
                                                       AND igrp.Is_Error = 0
                                                       AND igrp.Is_Sent_To_Accounting = 1
                                                       AND paysht.Is_Deleted = 0
             INNER JOIN capspay.tc_timecard_header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                          AND hed.Is_Deleted = 0
             INNER JOIN capspay.aa_eor eor ON igrp.eor_id = eor.eor_id
             ------
             INNER JOIN capspay.eo_eor_employee emp ON paysht.eor_employee_id = emp.eor_employee_id
             INNER JOIN capspay.eo_eor_employee_master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
             ------
             INNER JOIN capspay.eo_eor_employee emptc ON hed.eor_employee_id = emptc.eor_employee_id
             INNER JOIN capspay.eo_eor_employee_master emastc ON emptc.eor_employee_master_id = emastc.eor_employee_master_id
        WHERE YEAR(igrp.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
              AND paysht.eor_employee_id <> hed.eor_employee_id
              AND RTRIM(LTRIM(LEN(emas.ssn))) = 9
              AND LEFT(emas.ssn, 3) != '000'
              AND LEFT(emas.ssn, 3) != '666'
              AND SUBSTRING(emas.ssn, 4, 2) != '00'
              AND RIGHT(emas.ssn, 4) != '0000'
              AND emas.ssn NOT LIKE '9%'
        ORDER BY EOR, 
                 paysht.Check_Number, 
                 Batch_Num, 
                 Paysheet_eeid, 
                 emas.Last_Name, 
                 emas.First_Name, 
                 CONCAT('xxx-xx-', SUBSTRING(emas.SSN, 6, 4)), 
                 TC_eeid, 
                 emastc.Last_Name, 
                 emastc.First_Name, 
                 CONCAT('xxx-xx-', SUBSTRING(emastc.SSN, 6, 4));
END