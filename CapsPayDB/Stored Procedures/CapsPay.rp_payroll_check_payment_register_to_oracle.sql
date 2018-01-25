SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_payroll_check_payment_register_to_oracle] 
(
	@P_Office_Id_From INT ,
    @P_Client_Name_From VARCHAR(100) ,
    @P_Client_Name_To VARCHAR(100) ,
    @P_Proj_Name_From VARCHAR(100) ,
    @P_Proj_Name_To VARCHAR(100) ,
    @P_Invoice_Group_Id_From INT ,
    @P_Invoice_Group_Id_To INT ,
    @P_Invoice_Number_From BIGINT,
    @P_Invoice_Number_To BIGINT,
    @P_Batch_Id_From         INT,
    @P_Batch_Id_To           INT,
    @P_Invoice_Date_From DATE ,
    @P_Invoice_Date_To DATE ,
    @P_Check_Date_From DATE ,
    @P_Check_Date_To DATE ,
	@P_Invoice_State         SMALLINT,--  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = Any State (default)
    @P_Order_By VARCHAR(100) ,
    @P_Eor_Id TINYINT,
    @P_User_Id INT 
)
AS
BEGIN
/*
#2603: Payroll issued checks interface

         select ig.eor_id, ig.pay_date, ig.invoice_group_id, inv.invoice_num
         from capspay.pr_invoice_group ig
         join capspay.pr_invoice inv
      	on ig.invoice_group_id = inv.invoice_group_id
      	and ig.is_deleted = 0
      	and inv.is_deleted = 0
      	and ig.is_sent_to_accounting = 1
		and ig.pay_date between '2017-01-10' and '2017-01-10'
      	and ig.pay_date between '2017-02-23' and '2017-02-23'
      eor_id = null, 2017-02-16, 4127
	  eor_id = 1, 2017-02-16, 3449
	  eor_id = 3, 2017-02-16,  678
	  select * from capspay.ps_payment where check_number = 600460754;
	  select * from capspay.ps_payment where check_number = 600460791 and is_deleted = 0;240243
	  select * from capspay.ps_pay_sheet where first_name = 'MARY' and last_name = 'KACZKA' AND is_deleted = 0 order by pay_date;
	  select d600460791
      	DECLARE @RC int
      	DECLARE @P_Office_Id_From int
      	DECLARE @P_Client_Name_From varchar(100)
      	DECLARE @P_Client_Name_To varchar(100)
      	DECLARE @P_Proj_Name_From varchar(100)
      	DECLARE @P_Proj_Name_To varchar(100)
      	DECLARE @P_Invoice_Group_Id_From int -- = 304180
      	DECLARE @P_Invoice_Group_Id_To int -- = 304180
      	DECLARE @P_Invoice_Number_From bigint
      	DECLARE @P_Invoice_Number_To bigint
      	DECLARE @P_Batch_Id_From int
      	DECLARE @P_Batch_Id_To int
      	DECLARE @P_Invoice_Date_From date = '2017-03-20'
      	DECLARE @P_Invoice_Date_To date = '2017-03-20'
      	DECLARE @P_Work_Start_Date_From date
      	DECLARE @P_Work_Start_Date_To date
      	DECLARE @P_Invoice_State smallint
      	DECLARE @P_Order_By varchar(100) = 'Invoice'
      	DECLARE @P_Eor_Id tinyint 
      	DECLARE @P_User_Id int = 707

EXECUTE @RC = [CapsPay].[rp_payroll_check_payment_register_to_oracle] 
   @P_Office_Id_From
  ,@P_Client_Name_From
  ,@P_Client_Name_To
  ,@P_Proj_Name_From
  ,@P_Proj_Name_To
  ,@P_Invoice_Group_Id_From
  ,@P_Invoice_Group_Id_To
  ,@P_Invoice_Number_From
  ,@P_Invoice_Number_To
  ,@P_Batch_Id_From
  ,@P_Batch_Id_To
  ,@P_Invoice_Date_From
  ,@P_Invoice_Date_To
  ,@P_Work_Start_Date_From
  ,@P_Work_Start_Date_To
  ,@P_Invoice_State
  ,@P_Order_By
  ,@P_Eor_Id
  ,@P_User_Id
GO








*/

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @P_Aggregate_By VARCHAR(50) , 
		@P_Job_Number_From VARCHAR(20) ,
		@P_Job_Number_To VARCHAR(20) ,
		@P_Bank_Id_From TINYINT ,
		@P_Bank_Id_To TINYINT ,
		@P_SSN_From VARCHAR(10) ,
		@P_SSN_To VARCHAR(10);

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
	  Batch_Id BIGINT,
      Pay_Sheet_Id  BIGINT,
      PRIMARY KEY(Table_Id)
   )

--  ---------------------
--  Grab the keys
--  ---------------------

   INSERT INTO #tmpKeys(Invoice_Group_Id,
    Pay_Sheet_Id)
   SELECT DISTINCT inv_grp.Invoice_Group_Id,
    sheet.Pay_Sheet_Id
   FROM [CapsPay].pr_invoice_group inv_grp
   INNER JOIN [CapsPay].pr_invoice inv
   ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
   AND inv.Is_Deleted = 0
   INNER JOIN [CapsPay].pa_batch batch
   ON inv.Invoice_Id = batch.Invoice_Id
   AND batch.Is_Deleted = 0
   INNER JOIN [CapsPay].pr_invoice inv2
   ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
   AND inv2.Is_Deleted = 0
   INNER JOIN [CapsPay].pa_batch batch2
   ON inv2.Invoice_Id = batch2.Invoice_Id
   AND batch2.Is_Deleted = 0
   INNER JOIN [CapsPay].cl_project proj
   ON batch.Project_Id = proj.Project_Id
   AND proj.Is_Deleted = 0
   INNER JOIN [CapsPay].cl_client cli
   ON proj.Client_Id = cli.Client_Id
   AND cli.Is_Deleted = 0
   INNER JOIN [CapsPay].ps_pay_sheet sheet
   ON inv_grp.Invoice_Group_Id = sheet.Invoice_Group_Id
   AND sheet.Is_Deleted = 0
   left JOIN [CapsPay].ax_office office
   ON batch.Office_Id = office.Office_Id
   AND office.Is_Deleted = 0
   WHERE( @P_Eor_Id IS NULL OR inv_grp.Eor_Id = @P_Eor_Id)
   AND (inv_grp.Is_Sent_To_Accounting = 1)
   AND (@P_Invoice_Group_Id_From IS NULL OR (inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
   AND (@P_Invoice_Number_From IS NULL OR (inv.invoice_num >= @P_Invoice_Number_From AND inv.invoice_num <= @P_Invoice_Number_To))
   AND (@P_Office_Id_From IS NULL OR (office.Process_Center_Name = @P_Office_Id_From))
   AND (@P_Client_Name_From IS NULL OR (cli.client_name >= @P_Client_Name_From AND cli.client_name <= @P_Client_Name_To))
   AND (@P_Proj_Name_From IS NULL OR (proj.proj_name >= @P_Proj_Name_From AND proj.proj_name <= @P_Proj_Name_To))
   AND (@P_Job_Number_From IS NULL OR (proj.job_number >= @P_Job_Number_From AND proj.job_number <= @P_Job_Number_To))
   AND (@P_Invoice_Date_From IS NULL OR (inv_grp.pay_date >= @P_Invoice_Date_From AND inv_grp.pay_date <= @P_Invoice_Date_To))
   AND (@P_Check_Date_To IS NULL OR (sheet.pay_date >= @P_Check_Date_To AND sheet.pay_date <= @P_Check_Date_To))
   AND inv_grp.Is_Deleted = 0
   GROUP BY inv_grp.Invoice_Group_Id,sheet.Pay_Sheet_Id;

      SELECT	ps_pay_sheet.pay_sheet_id AS idPay_Sheet,
				Pr_Invoice_Group.Invoice_Group_Id as idInvoice_group,
				MAX(office.[Process_Center_Name]) as Process_Center_Name,
			    MAX(cl_client.Client_Id) AS idClient,
				MAX(Cl_Client.am_customer_num) AS am_customer_num,
				MAX(Cl_Client.client_name) AS Client_Name,
                MAX(Cl_Client_Type.client_type) AS client_type,
				MAX(proj.proj_name) as Proj_Name,
				MAX(proj.project_id) as idProject,
				MAX(Ps_Pay_Sheet.Eor_Employee_Id) AS ideor_employee,
				MAX(Ps_Pay_Sheet.ssn) AS SSN_unmasked,
                MAX(Ps_Pay_Sheet.pay_date) AS pay_date,
				MAX(inv.invoice_num) AS invoice_numbers,
				COALESCE(ps_payment.check_number, ps_pay_sheet.check_number) as check_number,
				MAX(Ps_Pay_Sheet.net_amount) AS check_amount,
                Ps_Payment.amount as item_amount,
				Ps_Payment.payment_type,
				Aa_Bank.bank_no,
                ISNULL(Ps_Payment.payment_status, '') AS payment_status,
                REPLACE(MAX(ISNULL(Ps_Pay_Sheet.payee, '')), '''', ' ') AS payee,
				Ps_Payment.payment_number,
				COALESCE(CONVERT(VARCHAR(20), CASE WHEN ISNULL(ps_payment.dd_batch_num, 0) = 0  THEN NULL WHEN ps_payment.payment_type = 'C' THEN NULL ELSE ps_payment.dd_batch_num END), '         ')  AS direct_deposit_batch
      FROM  #tmpKeys 
		JOIN CapsPay.Pr_Invoice_Group
			ON #tmpKeys.invoice_group_id = pr_invoice_group.invoice_group_id
      JOIN      CapsPay.Ps_Pay_Sheet ON Ps_Pay_Sheet.Invoice_Group_Id = Pr_Invoice_Group.Invoice_Group_Id
		AND Pr_Invoice_Group.is_Deleted = 0
		AND ps_pay_sheet.pay_sheet_id = #tmpKeys.pay_sheet_id
		AND ps_pay_sheet.is_deleted = 0
      JOIN      CapsPay.Ps_Payment ON Ps_Pay_Sheet.Pay_Sheet_Id = Ps_Payment.Pay_Sheet_Id
	    AND ps_payment.Is_Deleted = 0
-- 		AND ps_payment.is_sent_to_bank = 1
		AND ps_payment.check_number IS NOT NULL
		AND ps_payment.Amount != 0
		--  and ps_pay_sheet.net_amount != 0
	  JOIN      Capspay.pr_invoice inv
			on pr_invoice_group.invoice_group_id = inv.invoice_group_id
			and inv.is_deleted = 0
	  JOIN      Capspay.pa_batch ba
				ON inv.invoice_id = ba.invoice_id
				AND ba.is_deleted = 0
	  JOIN      Capspay.cl_project proj
				 ON ba.project_id = proj.project_id
				 AND proj.is_deleted = 0
      JOIN      CapsPay.Cl_Client ON Cl_Client.Client_Id = proj.Client_Id
		and cl_client.is_Deleted = 0
	  JOIN      CapsPay.Cl_Client_Type ON Cl_Client.Client_Type_Id = Cl_Client_Type.Client_Type_Id
		and cl_client_type.is_deleted = 0
      JOIN      CapsPay.Aa_Bank ON Aa_Bank.Bank_Id = COALESCE(Ps_Payment.Bank_Id, Pr_Invoice_Group.Bank_Id)
		and aa_bank.is_deleted = 0
      JOIN      CapsPay.Aa_Eor ON Aa_Bank.Eor_Id = Aa_Eor.Eor_Id
		and aa_eor.is_deleted = 0
      JOIN      CapsPay.Eo_Eor_Employee ON Ps_Pay_Sheet.Eor_Employee_Id = Eo_Eor_Employee.Eor_Employee_Id
		and eo_eor_employee.is_deleted = 0
	  LEFT JOIN  CapsPay.Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
	  and eo_eor_employee_master.is_deleted = 0
      LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp ON Eo_Eor_Employee.Eor_loan_out_corp_Id = corp.Eor_loan_out_corp_Id
                                             AND Eo_Eor_Employee.Eor_Id = corp.Eor_Id
	   left JOIN capspay.ax_office office
		   ON pr_invoice_group.Office_Id = office.Office_Id
		   AND office.Is_Deleted = 0

      WHERE     Pr_Invoice_Group.Is_Deleted = 0
                AND Ps_Pay_Sheet.Is_Deleted = 0
                AND Ps_Payment.Is_Deleted = 0
                AND Cl_Client.Is_Deleted = 0
                AND Aa_Bank.Is_Deleted = 0
                AND Aa_Eor.Is_Deleted = 0
      GROUP     BY
		ps_pay_sheet.pay_sheet_id,
        Pr_Invoice_Group.Invoice_Group_Id,
        Eo_Eor_Employee.Eor_Employee_Id,
        Ps_Payment.check_number,
		ps_pay_sheet.check_number,
        Ps_Payment.check_number,
        Ps_Payment.payment_number,
		Ps_Payment.dd_batch_num,
        COALESCE(Ps_Payment.Bank_Id, Pr_Invoice_Group.Bank_Id),
        Aa_Bank.bank_no,
        COALESCE(corp.fed_id, Eo_Eor_Employee_Master.ssn),
        Ps_Payment.payment_status,
        Ps_Payment.payment_type,
        Ps_Payment.bank_name,
        Ps_Payment.bank_acct,
        Ps_Payment.bank_route,
        Ps_Payment.acct_type,
        Ps_Payment.amount
      ORDER     BY
        Ps_Payment.check_number,
        Ps_Payment.payment_number;


  END


GO
