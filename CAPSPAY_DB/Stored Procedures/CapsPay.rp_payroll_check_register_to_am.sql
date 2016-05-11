SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_payroll_check_register_to_am] 
	@P_Office_Id VARCHAR(50) = NULL,
    @P_Client_Name_From VARCHAR(50) = NULL,
    @P_Client_Name_To VARCHAR(50) = NULL,
    @P_Project_Name_From VARCHAR(50) = NULL,
    @P_Project_Name_To VARCHAR(50) = NULL,
    @P_Job_Number_From VARCHAR(50) = NULL,
    @P_Job_Number_To VARCHAR(50) = NULL,
    @P_Invoice_Group_Id_From VARCHAR(50),
    @P_Invoice_Group_Id_To VARCHAR(50),
    @P_Invoice_Number_From VARCHAR(50) = NULL,
    @P_Invoice_Number_To VARCHAR(50) = NULL,
    @P_Bank_Id_From VARCHAR(50) = NULL,
    @P_Bank_Id_To VARCHAR(50) = NULL,
    @P_SSN_From VARCHAR(50) = NULL,
    @P_SSN_To VARCHAR(50) = NULL,
    @P_Invoice_Date_From VARCHAR(50) = NULL,
    @P_Invoice_Date_To VARCHAR(50) = NULL,
    @P_Check_Date_From VARCHAR(50) = NULL,
    @P_Check_Date_To VARCHAR(50) = NULL,
    @P_Aggregate_By VARCHAR(50) = NULL,
    @P_Order_By VARCHAR(50) = NULL,
    @P_Eor_Id BIGINT,
    @P_User_Id BIGINT 
AS
BEGIN
-- This procedure was converted on Wed Feb 18 19:10:10 2015 using Ispirer SQLWays 6.0 Build 2631 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).

/*
declare
	@P_Office_Id VARCHAR(50) = NULL,
    @P_Client_Name_From VARCHAR(50) = NULL,
    @P_Client_Name_To VARCHAR(50) = NULL,
    @P_Project_Name_From VARCHAR(50) = NULL,
    @P_Project_Name_To VARCHAR(50) = NULL,
    @P_Job_Number_From VARCHAR(50) = NULL,
    @P_Job_Number_To VARCHAR(50) = NULL,
    @P_Invoice_Group_Id_From VARCHAR(50) = '224484',
    @P_Invoice_Group_Id_To VARCHAR(50) = '224484',
    @P_Invoice_Number_From VARCHAR(50) = NULL,
    @P_Invoice_Number_To VARCHAR(50) = NULL,
    @P_Bank_Id_From VARCHAR(50) = NULL,
    @P_Bank_Id_To VARCHAR(50) = NULL,
    @P_SSN_From VARCHAR(50) = NULL,
    @P_SSN_To VARCHAR(50) = NULL,
    @P_Invoice_Date_From VARCHAR(50) = NULL,
    @P_Invoice_Date_To VARCHAR(50) = NULL,
    @P_Check_Date_To VARCHAR(50) = NULL,
    @P_Check_Date_To VARCHAR(50) = NULL,
    @P_Aggregate_By VARCHAR(50) = NULL,
    @P_Order_By VARCHAR(50) = NULL,
    @P_Eor_Id BIGINT = 1,
    @P_User_Id BIGINT = 707;

EXEC [dbo].[rp_payroll_check_register_to_am2] 
	@P_Office_Id = NULL, -- VARCHAR(50),
    @P_Client_Name_From = NULL, -- VARCHAR(50),
    @P_Client_Name_To = NULL, --  VARCHAR(50),
    @P_Project_Name_From = NULL, --  VARCHAR(50),
    @P_Project_Name_To = NULL, --  VARCHAR(50),
    @P_Job_Number_From = NULL, --  VARCHAR(50),
    @P_Job_Number_To = NULL, --  VARCHAR(50),
    @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_From, -- VARCHAR(50),
    @P_Invoice_Group_Id_To = @P_Invoice_Group_Id_To, --VARCHAR(50),
    @P_Invoice_Number_From = NULL, --  VARCHAR(50),
    @P_Invoice_Number_To = NULL, --  VARCHAR(50),
    @P_Bank_Id_From = NULL, --  VARCHAR(50),
    @P_Bank_Id_To = NULL, --  VARCHAR(50),
    @P_SSN_From = NULL, --  VARCHAR(50),
    @P_SSN_To = NULL, --  VARCHAR(50),
    @P_Invoice_Date_From = NULL, --  VARCHAR(50),
    @P_Invoice_Date_To = NULL, --  VARCHAR(50),
    @P_Check_Date_To = NULL, --  VARCHAR(50),
    @P_Check_Date_To = NULL, --  VARCHAR(50),
    @P_Aggregate_By = NULL, --  VARCHAR(50),
    @P_Order_By = NULL, --  VARCHAR(50),
    @P_Eor_Id = 1, --  BIGINT,
    @P_User_Id  = 707 -- BIGINT 

*/
--
-- History:     11/29/2011 - Manus Dennison
--                  Created SP
--              01/02/2012 - Manus
--                  Added new params; tweaked query
--              02/08/2012 - Manus
--                  Added loan-out; tweaked query
--              03/15/2012 - Manus
--                  Deduction schema change
--              04/18/2012 - Manus
--                  Employee Number/SSN change
--                  Optimizations
--              05/11/2012 - Manus
--                  ps_garnishment schema change;
--                  trust fund;
--              6/26/2012 - Manus
--                  tweak for Loan Out (emp type);
--                  use SSN last 4 for emp number
--              05/27/2015 - Dwayne, convert from mysql to mssql
--  
-- --------------------------------------------------------------------------------


SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	----------------------------------------------------------------------------------------------------
	-- Drop Temp tables
	IF object_id('tempdb..#tmpKeys') IS NOT NULL
		DROP TABLE   #tmpKeys
	IF object_id('tempdb..#tmpGross') IS NOT NULL
		DROP TABLE   #tmpGross
	IF object_id('tempdb..#tmpDedAgg') IS NOT NULL
		DROP TABLE   #tmpDedAgg
	IF object_id('tempdb..#tmpDed') IS NOT NULL
		DROP TABLE   #tmpDed
	IF object_id('tempdb..#tmpChk') IS NOT NULL
		DROP TABLE   #tmpChk
	IF object_id('tempdb..#t_out') IS NOT NULL
		DROP TABLE   #t_out
	----------------------------------------------------------------------------------------------------

   CREATE TABLE #tmpKeys 
   (
      Table_Id  BIGINT IDENTITY,
      Invoice_Group_Id  BIGINT,
      Invoice_Id  BIGINT,
      Eor_Employee_Id  BIGINT,
      Project_Employee_Id  BIGINT,
      Pay_Sheet_Id  BIGINT,
      Pay_Card_Id  BIGINT,
      Timecard_Header_Id  BIGINT,
	  Bank_Id BIGINT
      PRIMARY KEY(Table_Id)
   )

--  ---------------------
--  Grab the keys
--  ---------------------

   INSERT INTO #tmpKeys(Invoice_Group_Id,
    Pay_Sheet_Id, Bank_Id)
   SELECT inv_grp.Invoice_Group_Id,
    sheet.Pay_Sheet_Id,
	inv_grp.Bank_Id
   FROM [CapsPay].pr_invoice_group inv_grp
   INNER JOIN [CapsPay].pr_invoice inv
   ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
   AND inv.Is_Deleted = 0
   INNER JOIN [CapsPay].pa_batch batch
   ON inv.Invoice_Id = batch.Invoice_Id
   AND batch.Is_Deleted = 0
            
--  capture all invoices/batches in the group when a single invoice number/batch is supplied            
   INNER JOIN [CapsPay].pr_invoice inv2
   ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
   AND inv2.Is_Deleted = 0
   INNER JOIN [CapsPay].pa_batch batch2
   ON inv2.Invoice_Id = batch2.Invoice_Id
   AND batch2.Is_Deleted = 0
   INNER JOIN [CapsPay].cl_client cli
   ON inv_grp.Client_Id = cli.Client_Id
   AND cli.Is_Deleted = 0
   INNER JOIN [CapsPay].cl_project proj
   ON inv_grp.Project_Id = proj.Project_Id
   AND proj.Is_Deleted = 0
   INNER JOIN [CapsPay].ps_pay_sheet sheet
   ON inv_grp.Invoice_Group_Id = sheet.Invoice_Group_Id
   AND sheet.Is_Deleted = 0
   INNER JOIN [CapsPay].ax_office office
   ON batch.Office_Id = office.Office_Id
   AND office.Is_Deleted = 0
   INNER JOIN [CapsPay].em_project_employee proj_emp
   ON sheet.Project_Employee_Id = proj_emp.Project_Employee_Id
   AND proj_emp.Is_Deleted = 0
   INNER JOIN [CapsPay].em_employee emp
   ON proj_emp.Employee_Id = emp.Employee_Id
   AND emp.Is_Deleted = 0
   INNER JOIN [CapsPay].eo_eor_employee eor_emp
   ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
   AND eor_emp.Is_Deleted = 0
   LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master ON eor_emp.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
--    LEFT JOIN ax_bank bank
--        ON inv_grp.Bank_Id = bank.Bank_Id
--            AND bank.Is_Deleted = 0
   WHERE -- inv_grp.idEOR = peor AND
    (@P_Invoice_Group_Id_From IS NULL OR (inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
   AND (@P_Invoice_Number_From IS NULL OR (inv.invoice_num >= @P_Invoice_Number_From AND inv.invoice_num <= @P_Invoice_Number_To))
   AND (@P_Office_Id IS NULL OR (office.Process_Center_Name = @P_Office_Id))
   AND (@P_Client_Name_From IS NULL OR (cli.client_name >= @P_Client_Name_From AND cli.client_name <= @P_Client_Name_To))
   AND (@P_Project_Name_From IS NULL OR (proj.proj_name >= @P_Project_Name_From AND proj.proj_name <= @P_Project_Name_To))
   AND (@P_Job_Number_From IS NULL OR (proj.job_number >= @P_Job_Number_From AND proj.job_number <= @P_Job_Number_To))
--    AND (pBank_from IS NULL OR (bank.bank_no >= pBank_from AND bank.bank_no <= pBank_to))
   AND (@P_SSN_From IS NULL OR (Eo_Eor_Employee_Master.SSN >= @P_SSN_From AND Eo_Eor_Employee_Master.SSN <= @P_SSN_To))
   AND (@P_Invoice_Date_From IS NULL OR (inv_grp.pay_date >= @P_Invoice_Date_From AND inv_grp.pay_date <= @P_Invoice_Date_To))
   AND (@P_Check_Date_To IS NULL OR (sheet.pay_date >= @P_Check_Date_To AND sheet.pay_date <= @P_Check_Date_To))
   AND inv_grp.Is_Deleted = 0
   GROUP BY inv_grp.Invoice_Group_Id,sheet.Pay_Sheet_Id, inv_grp.Bank_Id
    

--  ---------------------
--  Gross Pay by pay_sheet
--  ---------------------

   CREATE TABLE #tmpGross 
   (
      Table_Id  BIGINT IDENTITY,
      Pay_Sheet_Id  BIGINT,
      occ_code  VARCHAR(50),
      occ_description  VARCHAR(100),
      pay_freq  VARCHAR(50),
      union_id  VARCHAR(50),
      min_work_date  DATETIME,
      max_work_date  DATETIME,
      taxable_gross  DECIMAL(20,2),
      nontaxable_gross  DECIMAL(20,2),
      corp_gross  DECIMAL(20,2),
      total_gross  DECIMAL(20,2),
      rev_mask  CHAR(20),
      exp_mask  CHAR(20),
      rev_mask_corp  CHAR(20),
      exp_mask_corp  CHAR(20),
      Bank_Id  BIGINT,
      bank_no  CHAR(20),
      gl_acct_bank  CHAR(20),
      PRIMARY KEY(Table_Id)
    
   )

   INSERT #tmpGross(Pay_Sheet_Id,
    occ_code,
    occ_description,
    pay_freq,
    union_id,
    min_work_date,
    max_work_date,
    taxable_gross,
    nontaxable_gross,
    corp_gross,
    total_gross,
    rev_mask,
    exp_mask,
    rev_mask_corp,
    exp_mask_corp)
   SELECT #tmpKeys.Pay_Sheet_Id,
    MAX(pcGross.occ_code) AS occ_code,
    MAX(pcGross.occ_description) AS occ_description,
    MAX(tcHeader.pay_freq) AS pay_freq,
    MAX(unionlocal.union_id) AS union_id,
    MIN(pcGross.work_start_date) AS min_work_date,
    MAX(pcGross.work_end_date) AS max_work_date,
    SUM(CASE WHEN LOWER(emp_type.description) <> 'corporation' AND ISNULL(pcGross.is_taxable,1) = 1 THEN pcGross.pay_amount ELSE 0 END) AS taxable_gross,
    SUM(CASE WHEN LOWER(emp_type.description) <> 'corporation' AND ISNULL(pcGross.is_taxable,1) = 0 THEN pcGross.pay_amount ELSE 0 END) AS nontaxable_gross,
    SUM(CASE WHEN LOWER(emp_type.description) = 'corporation' THEN pcGross.pay_amount ELSE 0 END) AS corp_gross,
    SUM(ISNULL(pcGross.pay_amount,0)) AS total_gross,
	  ISNULL(MAX(pcGross.rev_mask),'4010-01-01') AS rev_mask,
	  ISNULL(MAX(pcGross.exp_mask),'5110-01-01') AS exp_mask,
	  ISNULL(MAX(pcGross.rev_mask_corp),'4750-01-01') AS rev_mask_corp,
	  ISNULL(MAX(pcGross.exp_mask_corp),'6850-01-01') AS exp_mask_corp
   FROM #tmpKeys
   INNER JOIN [CapsPay].ps_pay_sheet sheet
   ON #tmpKeys.Pay_Sheet_Id = sheet.Pay_Sheet_Id
   AND sheet.Is_Deleted = 0
   INNER JOIN [CapsPay].tc_timecard_header tcHeader
   ON sheet.Pay_Sheet_Id = tcHeader.Pay_Sheet_Id
   AND tcHeader.Is_Deleted = 0
   INNER JOIN pc_pay_card_gross pcGross
   ON tcHeader.Timecard_Header_Id = pcGross.Timecard_Header_Id
   AND pcGross.Is_Deleted = 0
   INNER JOIN [CapsPay].eo_eor_employee eor_emp
   ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
   AND eor_emp.Is_Deleted = 0
   LEFT JOIN [CapsPay].aa_employee_type emp_type
   ON eor_emp.Employee_Id_type = emp_type.Employee_Id_type
   AND emp_type.Is_Deleted = 0
   LEFT JOIN [CapsPay].ax_union_local unionlocal
   ON pcGross.idUnionlocal = unionlocal.idUnionLocal
   AND unionlocal.Is_Deleted = 0
   GROUP BY #tmpKeys.Pay_Sheet_Id
   -- ,
   -- pcGross.occ_code,pcGross.occ_description,
   -- tcHeader.pay_freq,
   -- unionlocal.union_id

--  ---------------------
--  Deductions (taxes, deductions, garnishments) by pay_sheet
-- ----------------------

   CREATE TABLE #tmpDed 
   (
      Table_Id  BIGINT IDENTITY,
      Pay_Sheet_Id  BIGINT,
      ded_category  CHAR(1),
      ded_type  VARCHAR(20),
      ded_amount  DECIMAL(20,2),
      PRIMARY KEY(Table_Id)
    
   )
    
--  emp taxes
   INSERT #tmpDed(Pay_Sheet_Id,
    ded_category,
    ded_type,
    ded_amount)
   SELECT #tmpKeys.Pay_Sheet_Id,
    'T' AS ded_category,
    CASE WHEN ISNULL(CONVERT(VARCHAR,tax_type.tax_type),'') LIKE '%FICA%' THEN 'tax_FICA'
   WHEN ISNULL(CONVERT(VARCHAR,tax_type.tax_type),'') LIKE '%MEDI%' THEN 'tax_MEDI'
   WHEN ISNULL(CONVERT(VARCHAR,tax_type.tax_type),'') LIKE '%FIT%' THEN 'tax_FIT'
   WHEN ISNULL(CONVERT(VARCHAR,tax_type.tax_type),'') LIKE '%SIT%' THEN 'tax_SIT'
   WHEN ISNULL(tax_type.is_local,0) = 1 THEN 'tax_local'
   ELSE 'tax_other'
   END AS ded_type,
    SUM(ISNULL(emp_tax.amount,0)) AS ded_amount
   FROM #tmpKeys
   INNER JOIN ps_eor_tax emp_tax
   ON #tmpKeys.Pay_Sheet_Id = emp_tax.Pay_Sheet_Id
   AND emp_tax.is_employee_tax = 1
   AND emp_tax.Is_Deleted = 0
   LEFT JOIN pr_tax_type tax_type
   ON emp_tax.idtax_type = tax_type.idtax_type
   AND tax_type.Is_Deleted = 0
   GROUP BY #tmpKeys.Pay_Sheet_Id,CASE WHEN ISNULL(CONVERT(VARCHAR,tax_type.tax_type),'') LIKE '%FICA%' THEN 'tax_FICA'
   WHEN ISNULL(CONVERT(VARCHAR,tax_type.tax_type),'') LIKE '%MEDI%' THEN 'tax_MEDI'
   WHEN ISNULL(CONVERT(VARCHAR,tax_type.tax_type),'') LIKE '%FIT%' THEN 'tax_FIT'
   WHEN ISNULL(CONVERT(VARCHAR,tax_type.tax_type),'') LIKE '%SIT%' THEN 'tax_SIT'
   WHEN ISNULL(tax_type.is_local,0) = 1 THEN 'tax_local'
   ELSE 'tax_other'
   END

--  emp deductions    
   INSERT #tmpDed(Pay_Sheet_Id,
    ded_category,
    ded_type,
    ded_amount)
   SELECT #tmpKeys.Pay_Sheet_Id,
    'D' AS ded_category,
    'Deductions' AS ded_type,
    SUM(ISNULL(deduction.amount,0)) AS ded_amount
   FROM #tmpKeys
   INNER JOIN tc_timecard_header tcHeader
   ON #tmpKeys.Pay_Sheet_Id = tcHeader.Pay_Sheet_Id
   AND tcHeader.Is_Deleted = 0
   INNER JOIN tc_timecard_deduction deduction
   ON tcHeader.Timecard_Header_Id = deduction.Timecard_Header_Id
   AND deduction.Is_Deleted = 0
   AND deduction.is_not_taken = 0
   GROUP BY #tmpKeys.Pay_Sheet_Id

--  garnisments and trust funds
   INSERT #tmpDed(Pay_Sheet_Id,
    ded_category,
    ded_type,
    ded_amount)
   SELECT #tmpKeys.Pay_Sheet_Id,
    'G' AS ded_category,
    'Deductions' AS ded_type,
    SUM(ISNULL(deduction.amount,0)) AS ded_amount
   FROM #tmpKeys
   INNER JOIN ps_deduction deduction
   ON #tmpKeys.Pay_Sheet_Id = deduction.Pay_Sheet_Id
   AND deduction.Is_Deleted = 0
   GROUP BY #tmpKeys.Pay_Sheet_Id

--  ---------------------
--  Payments - by pay_sheet
--  ---------------------

   CREATE TABLE #tmpChk 
   (
      Table_Id  BIGINT IDENTITY,
      Pay_Sheet_Id  BIGINT,
      payment_number  SMALLINT,
      check_number  VARCHAR(20),
      check_amount  DECIMAL(20,2),
      payment_type  VARCHAR(20),
      Bank_Id  BIGINT,
      payment_status  CHAR(1),
      PRIMARY KEY(Table_Id)
    
   )

/* old code 2016-04-07
   INSERT #tmpChk(Pay_Sheet_Id,
    payment_number,
    check_number,
    check_amount,
    payment_type,
    Bank_Id,
    payment_status)
   SELECT #tmpKeys.Pay_Sheet_Id,
    COUNT(ISNULL(payment.payment_number,1)),
    /* CASE WHEN payment.payment_type = 'D' THEN ISNULL(CONVERT(VARCHAR,payment.check_prefix),'')+ CONVERT(VARCHAR, ISNULL(CONVERT(VARCHAR, payment.check_number),'N/A'))
   ELSE ISNULL(CONVERT(VARCHAR,payment.check_prefix),'')+ CONVERT(VARCHAR, ISNULL(CONVERT(VARCHAR, payment.check_number),'N/A'))
   END AS check_number , */
    ISNULL(payment.check_number, SPACE(10)), 
    SUM(ISNULL(payment.amount,0)) AS check_amount,
    MIN(ISNULL(payment.payment_type,'C')) AS payment_type,
    MAX(Bank_Id),
    MAX(payment.payment_status)
   FROM #tmpKeys
   INNER JOIN ps_payment payment
   ON #tmpKeys.Pay_Sheet_Id = payment.Pay_Sheet_Id
   AND payment.Is_Deleted = 0
   GROUP BY #tmpKeys.Pay_Sheet_Id, payment.check_number;
*/

   INSERT #tmpChk(Pay_Sheet_Id,
    payment_number,
    check_number,
    check_amount,
    payment_type,
    Bank_Id,
    payment_status)
   SELECT #tmpKeys.Pay_Sheet_Id,
    payment.payment_number,
    ISNULL(payment.check_number, SPACE(10)), 
    ISNULL(payment.amount,0) AS check_amount,
    ISNULL(payment.payment_type,'C') AS payment_type,
    COALESCE(payment.Bank_Id, #tmpKeys.Bank_Id),
    payment.payment_status
   FROM #tmpKeys
   INNER JOIN ps_payment payment
   ON #tmpKeys.Pay_Sheet_Id = payment.Pay_Sheet_Id
   AND payment.Is_Deleted = 0;
   ;


   SELECT Pay_Sheet_Id,
                SUM(CASE WHEN ded_type = 'tax_FICA' THEN ded_amount ELSE 0 END) AS tax_FICA,
                SUM(CASE WHEN ded_type = 'tax_MEDI' THEN ded_amount ELSE 0 END) AS tax_MEDI,
                SUM(CASE WHEN ded_type = 'tax_FIT' THEN ded_amount ELSE 0 END) AS tax_FIT,
                SUM(CASE WHEN ded_type = 'tax_SIT' THEN ded_amount ELSE 0 END) AS tax_SIT,
                SUM(CASE WHEN ded_type = 'tax_local' THEN ded_amount ELSE 0 END) AS tax_local,
                SUM(CASE WHEN ded_type = 'tax_other' THEN ded_amount ELSE 0 END) AS tax_other,
                SUM(CASE WHEN ded_type = 'deductions' THEN ded_amount ELSE 0 END) AS deduction_amount
	  INTO #tmpDedAgg
      FROM #tmpDed
      GROUP BY Pay_Sheet_Id



--  ---------------------
--  Final resultset
--  ---------------------
CREATE TABLE #t_out (Pay_Sheet_Id	bigint, 
order_col1	bigint ,
Invoice_Group_Id	bigint ,
Process_Center_Name	varchar(45),
Addr_Line_1	varchar(80),
Addr_Line_2	varchar(80),
Addr_City	varchar(45),
Addr_State	varchar(15),
Addr_Zip	varchar(10),
country	varchar(25),
phone	varchar(20),
Client_Id	bigint ,
am_customer_num	varchar(15),
client_name	varchar(100),
client_type	varchar(20),
proj_name	varchar(45),
job_number	varchar(20),
Project_Id	bigint ,
Project_Employee_Id	bigint ,
Eor_Employee_Id	bigint ,
SSN	varchar(10),
SSN_masked	varchar(11),
employee_number	varchar(11),
EmployeeName	varchar(95),
address_1	varchar(80),
address_2	varchar(80),
city	varchar(30),
state	varchar(2),
zip	varchar(10),
country1	varchar(2),
corp_name	varchar(45),
fed_id	varchar(11),
EmployeeType	varchar(200),
res_state	varchar(2),
filing_status	varchar(2),
num_allowances	int ,
batches	varchar(MAX),
pay_date	datetime ,
invoice_numbers	varchar(1024),
check_number	varchar(20),
occ_code	varchar(50),
occ_description	varchar(100),
min_work_date	datetime ,
max_work_date	datetime ,
pay_freq	varchar(50),
union_id	varchar(50),
taxable_gross	decimal(16, 2),
nontaxable_gross	decimal(16, 2) ,
corp_gross	decimal(16, 2) ,
total_gross	decimal(16, 2) ,
tax_FICA	decimal(16, 2) ,
tax_MEDI	decimal(16, 2) ,
tax_FIT	decimal(16, 2) ,
tax_SIT	decimal(16, 2) ,
tax_local	decimal(16, 2) ,
tax_other	decimal(16, 2) ,
deduction_amount	decimal(16, 2) ,
check_amount	decimal(16, 2) ,
payment_type	varchar(20),
aggregate_by	varchar(20),
order_by_1	bigint ,
order_by_2	varchar(90),
UserName	varchar(61),
logo_path	varchar(200),
bank_no	varchar(10),
Last_Name	varchar(45),
First_Name	varchar(45),
rev_mask	char(30),
exp_mask	char(30),
rev_mask_corp	char(30),
exp_mask_corp	char(30),
gl_acct_bank	varchar(30),
payment_status	char(1),
lvoid	smallint ,
middle_initial	varchar(2),
payee	varchar(200)
);


   INSERT INTO #t_out (Pay_Sheet_Id, check_number, check_amount, payment_type, payment_status, bank_no, lvoid, gl_acct_bank)
   SELECT Pay_Sheet_Id, check_number, check_amount, payment_type, payment_status, bank_no, CASE WHEN ISNULL(payment_status, '') = 'V' THEN 1 ELSE 0 END AS lvoid, aa_bank.gl_acc
   FROM #tmpChk JOIN aa_bank on #tmpChk.Bank_Id = aa_bank.Bank_Id and aa_bank.Is_Deleted = 0


   UPDATE #t_out
   SET 
   #t_out.order_col1 = t_header.order_col1,
#t_out.Invoice_Group_Id = t_header.Invoice_Group_Id,
#t_out.Process_Center_Name = LEFT(t_header.Process_Center_Name, 45),
#t_out.Addr_Line_1 = LEFT(t_header.Addr_Line_1, 80),
#t_out.Addr_Line_2 = LEFT(t_header.Addr_Line_2, 80),
#t_out.Addr_City = LEFT(t_header.Addr_City, 45),
#t_out.Addr_State = LEFT(t_header.Addr_State, 15),
#t_out.Addr_Zip = LEFT(t_header.Addr_Zip, 10),
#t_out.country = LEFT(t_header.country, 25),
#t_out.phone = LEFT(t_header.phone, 20),
#t_out.Client_Id = t_header.Client_Id,
#t_out.am_customer_num = LEFT(t_header.am_customer_num, 15),
#t_out.client_name = LEFT(t_header.client_name, 100),
#t_out.client_type = LEFT(t_header.client_type, 20),
#t_out.proj_name = LEFT(t_header.proj_name, 45),
#t_out.job_number = LEFT(t_header.job_number, 20),
#t_out.Project_Id = t_header.Project_Id,
#t_out.Project_Employee_Id = t_header.Project_Employee_Id,
#t_out.Eor_Employee_Id = t_header.Eor_Employee_Id,
#t_out.SSN = LEFT(t_header.SSN, 10),
#t_out.SSN_masked = LEFT(t_header.SSN_masked, 11),
#t_out.employee_number = LEFT(t_header.employee_number, 11),
#t_out.EmployeeName = LEFT(t_header.EmployeeName, 95),
#t_out.address_1 = LEFT(t_header.address_1, 80),
#t_out.address_2 = LEFT(t_header.address_2, 80),
#t_out.city = LEFT(t_header.city, 30),
#t_out.state = LEFT(t_header.state, 2),
#t_out.zip = LEFT(t_header.zip, 10),
#t_out.country1 = LEFT(t_header.country1, 2),
#t_out.corp_name = LEFT(t_header.corp_name, 45),
#t_out.fed_id = LEFT(t_header.fed_id, 11),
#t_out.EmployeeType = LEFT(t_header.EmployeeType, 200),
#t_out.res_state = LEFT(t_header.res_state, 2),
#t_out.filing_status = LEFT(t_header.filing_status, 2),
#t_out.num_allowances = t_header.num_allowances,
#t_out.batches = LEFT(t_header.batches, 250),
#t_out.pay_date = t_header.pay_date,
#t_out.invoice_numbers = LEFT(t_header.invoice_numbers, 250),
#t_out.occ_code = LEFT(t_header.occ_code, 50),
#t_out.occ_description = LEFT(t_header.occ_description, 100),
#t_out.min_work_date = t_header.min_work_date,
#t_out.max_work_date = t_header.max_work_date,
#t_out.pay_freq = LEFT(t_header.pay_freq, 50),
#t_out.union_id = LEFT(t_header.union_id, 50),
#t_out.taxable_gross = t_header.taxable_gross,
#t_out.nontaxable_gross = t_header.nontaxable_gross,
#t_out.corp_gross = t_header.corp_gross,
#t_out.total_gross = t_header.total_gross,
#t_out.tax_FICA = t_header.tax_FICA,
#t_out.tax_MEDI = t_header.tax_MEDI,
#t_out.tax_FIT = t_header.tax_FIT,
#t_out.tax_SIT = t_header.tax_SIT,
#t_out.tax_local = t_header.tax_local,
#t_out.tax_other = t_header.tax_other,
#t_out.deduction_amount = t_header.deduction_amount,
#t_out.aggregate_by = LEFT(t_header.aggregate_by, 15),
#t_out.order_by_1 = t_header.order_by_1,
#t_out.order_by_2 = LEFT(t_header.order_by_2, 90),
#t_out.UserName = LEFT(t_header.UserName, 90),
#t_out.logo_path = LEFT(t_header.logo_path, 200),
#t_out.Last_Name = LEFT(t_header.Last_Name, 45),
#t_out.First_Name = LEFT(t_header.First_Name, 45),
#t_out.rev_mask = LEFT(t_header.rev_mask, 30),
#t_out.exp_mask  = LEFT(t_header.exp_mask, 30),
#t_out.rev_mask_corp = LEFT(t_header.rev_mask_corp, 30),
#t_out.exp_mask_corp = LEFT(t_header.exp_mask_corp, 30),
#t_out.middle_initial = LEFT(t_header.middle_initial, 2),
#t_out.payee = LEFT(t_header.payee, 200)
FROM #t_out
JOIN
(
   SELECT sheet.Pay_Sheet_Id,
     office.Office_Id AS order_col1,
    inv_grp.Invoice_Group_Id,
    office.Process_Center_Name,
    office.Addr_Line_1,
    office.Addr_Line_2,
    office.Addr_City,
    office.Addr_State,
    office.Addr_Zip,
    ISNULL(office.Addr_Country,'US') AS country,
    office.phone,
    cli.Client_Id,
    cli.am_customer_num,
    cli.client_name,
    cli.client_type,
    proj.proj_name,
    proj.job_number,
    proj_emp.Project_Id,
    proj_emp.Project_Employee_Id,
    eor_emp.Eor_Employee_Id,
    eor_emp.SSN,
    'xxx-xx-'+ SUBSTRING(eor_emp.SSN, 6, 4) AS SSN_masked,
    COALESCE(loan_out.fed_id, eor_emp.employee_number) employee_number,    
    (
        ISNULL(CONVERT(VARCHAR,(eor_emp.last_name)+ ', '), '')
        )+
        ISNULL(CONVERT(VARCHAR,(eor_emp.first_name)), '')+(
        ISNULL(CONVERT(VARCHAR,' '+ (eor_emp.middle_initial)), '')
        ) AS EmployeeName,
    SPACE(80) AS address_1,
    SPACE(80) AS address_2,
    SPACE(30) AS city,
    SPACE(2) AS state,
    SPACE(10) AS zip,
	SPACE(2) AS country1,
    ISNULL(loan_out.corp_name, SPACE(45)) AS corp_name,
    ISNULL(loan_out.fed_id, SPACE(11)) AS fed_id,
    emp_type.description AS EmployeeType,
    SPACE(2) AS res_state,
    SPACE(2) AS filing_status,
    1 AS num_allowances,
    dbo.group_concat_batches(@P_Invoice_Group_Id_From) /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT batch.idBatch ORDER BY batch.idBatch)*/ AS batches,
    sheet.pay_date,
    dbo.group_concat_invoices_am(@P_Invoice_Group_Id_From) /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT inv.invoice_num ORDER BY inv.invoice_num)*/ AS invoice_numbers,
    #tmpGross.occ_code,
    #tmpGross.occ_description,
    #tmpGross.min_work_date,
    #tmpGross.max_work_date,
    #tmpGross.pay_freq,
    #tmpGross.union_id,
    #tmpGross.taxable_gross,
    #tmpGross.nontaxable_gross,
    #tmpGross.corp_gross,
    #tmpGross.total_gross,
    Ded.tax_FICA,
    Ded.tax_MEDI,
    Ded.tax_FIT,
    Ded.tax_SIT,
    Ded.tax_local,
    Ded.tax_other,
    Ded.deduction_amount,
	inv_grp.Invoice_Group_Id AS aggregate_by,
    CASE WHEN ISNULL(@P_Order_By,'Invoice') = 'Invoice' THEN inv_grp.Invoice_Group_Id ELSE 'a1' END AS order_by_1,
    CASE WHEN ISNULL(@P_Order_By,'Invoice') = 'Invoice' THEN(
        ISNULL(CONVERT(VARCHAR,eor_emp.last_name+ ', '), '')
        )+
        ISNULL(CONVERT(VARCHAR,eor_emp.first_name), '')+(
        ISNULL(CONVERT(VARCHAR,' '+ eor_emp.middle_initial), '')
        )  ELSE 'a1' END AS order_by_2,
    ISNULL(CONVERT(VARCHAR,usr.first_Name), '')+' '+ISNULL(CONVERT(VARCHAR,usr.last_name), '') AS UserName,
    eor.logo_path,
    aa_bank.bank_no,
    ISNULL(CONVERT(VARCHAR,(sheet.last_name)),'') AS Last_Name,
    ISNULL(CONVERT(VARCHAR,(sheet.first_name)),'') AS First_Name,
	  rev_mask,
	  exp_mask,
	  rev_mask_corp,
	  exp_mask_corp,
    aa_bank.gl_acc AS gl_acct_bank,
    CASE chk.payment_status WHEN 'V' THEN 1 ELSE 0 END AS lvoid,
    ISNULL(CONVERT(VARCHAR,(sheet.middle_initial)),'') AS middle_initial,
    (sheet.payee) AS payee
   FROM #tmpKeys
   INNER JOIN pr_invoice_group inv_grp
   ON #tmpKeys.Invoice_Group_Id = inv_grp.Invoice_Group_Id
   AND inv_grp.Is_Deleted = 0
   INNER JOIN pr_invoice inv
   ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
   AND inv.Is_Deleted = 0
   INNER JOIN pa_batch batch
   ON inv.Invoice_Id = batch.Invoice_Id
   AND batch.Is_Deleted = 0
   INNER JOIN cl_project proj
   ON inv_grp.Project_Id = proj.Project_Id
   AND proj.Is_Deleted = 0
   INNER JOIN cl_client cli
   ON inv_grp.Client_Id = cli.Client_Id
   AND cli.Is_Deleted = 0
   INNER JOIN ps_pay_sheet sheet
   ON #tmpKeys.Pay_Sheet_Id = sheet.Pay_Sheet_Id
   AND sheet.Is_Deleted = 0
   INNER JOIN ps_payment payment
   ON sheet.Pay_Sheet_Id = payment.Pay_Sheet_Id
   AND payment.Is_Deleted = 0
   INNER JOIN ax_office office
   ON batch.Office_Id = office.Office_Id
   AND office.Is_Deleted = 0
   INNER JOIN em_project_employee proj_emp
   ON sheet.Project_Employee_Id = proj_emp.Project_Employee_Id
   AND proj_emp.Is_Deleted = 0
   INNER JOIN em_employee emp
   ON proj_emp.Employee_Id = emp.Employee_Id
   AND emp.Is_Deleted = 0
   INNER JOIN eo_eor_employee eor_emp
   ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
   AND eor_emp.Is_Deleted = 0
   INNER JOIN aa_employee_type emp_type
   ON eor_emp.Employee_Id_type = emp_type.Employee_Id_type
   AND emp_type.Is_Deleted = 0
   INNER JOIN aa_eor eor
   ON eor_emp.ideor = eor.ideor
   AND eor.Is_Deleted = 0
   LEFT JOIN eo_eor_loan_out_corp loan_out
   ON eor_emp.ideor_loan_out_corp = loan_out.ideor_loan_out_corp
   AND UPPER(emp_type.description) = 'CORPORATION'
   AND loan_out.Is_Deleted = 0
   LEFT JOIN #tmpChk chk
   ON sheet.Pay_Sheet_Id = chk.Pay_Sheet_Id
   LEFT JOIN #tmpGross
   ON sheet.Pay_Sheet_Id = #tmpGross.Pay_Sheet_Id
   LEFT JOIN #tmpDedAgg Ded
   ON sheet.Pay_Sheet_Id = Ded.Pay_Sheet_Id
   LEFT JOIN sys_security_user usr
   ON usr.idSecurity_user = @P_User_Id
   JOIN aa_bank ON aa_bank.Bank_Id = COALESCE(payment.Bank_Id,inv_grp.Bank_Id)
   ) t_header
   on #t_out.Pay_Sheet_Id = t_header.Pay_Sheet_Id

   select * from #t_out
   ORDER BY order_by_1, order_by_2, check_number, bank_no;

	----------------------------------------------------------------------------------------------------
	-- Drop Temp tables
	IF object_id('tempdb..#tmpKeys') IS NOT NULL
		DROP TABLE   #tmpKeys
	IF object_id('tempdb..#tmpGross') IS NOT NULL
		DROP TABLE   #tmpGross
	IF object_id('tempdb..#tmpDedAgg') IS NOT NULL
		DROP TABLE   #tmpDedAgg
	IF object_id('tempdb..#tmpDed') IS NOT NULL
		DROP TABLE   #tmpDed
	IF object_id('tempdb..#tmpChk') IS NOT NULL
		DROP TABLE   #tmpChk
	IF object_id('tempdb..#t_out') IS NOT NULL
		DROP TABLE   #t_out
  ----------------------------------------------------------------------------------------------------
END

GO
GRANT EXECUTE ON  [CapsPay].[rp_payroll_check_register_to_am] TO [db_executor]
GO
