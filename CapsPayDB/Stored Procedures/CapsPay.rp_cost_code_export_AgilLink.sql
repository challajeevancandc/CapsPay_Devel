SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE [CapsPay].[rp_cost_code_export_AgilLink]
(
                                                        @P_Invoice_Number_From BIGINT,
                                                        @P_Invoice_Number_To   BIGINT,
                                                        @P_Rpt_Format          VARCHAR(50)='CSV',
                                                        @P_User_Id             INT,
                                                        @P_Eor_Id              TINYINT
)
AS SPROC:
      BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	  DECLARE @Debug_On SMALLINT = 0;
      DECLARE @Field_Delimiter VARCHAR(2)
      IF @P_Rpt_Format = 'CSV'
        SET @Field_Delimiter = ',';
      ELSE
        SET @Field_Delimiter = CHAR(9); 

/*
use Caps_Pay_Payroll_Dev_Redesign
select df.disk_format, ba.batch_id, ba.invoice_id, inv.invoice_num, ig.invoice_group_id, ig.is_on_hold, 
ig.invoice_amount, ig.check_count,
ig.is_ach_debit, is_ach_debit_approved, ach_debit_approve_date, inv.is_deleted, ig.is_deleted, ig.hold_release_on, ig.finalized_date, ig.pay_date, df.disk_format, inv.credit_terms, inv.payment_due_on, 
ig.check_count, ig.invoice_amount
FROM capspay.pa_batch ba (nolock)
join capspay.pr_invoice inv (nolock)
on ba.invoice_id = inv.invoice_id
and inv.is_deleted = 0
join capspay.pr_invoice_group ig (nolock)
on inv.invoice_group_id = ig.invoice_group_id
and ig.is_deleted = 0
and ig.is_check_numbers_assigned = 1
join capspay.cl_project proj (nolock)
on ba.project_id = proj.project_id
join capspay.cl_client cli (nolock)
on proj.client_id = cli.client_id
join capspay.ax_disk_format df (nolock)
on df.disk_format_id = coalesce(proj.disk_format_id, cli.disk_format_id)
where df.disk_format like '%datafaction%'
and cli.cost_group_id is not null
and ig.pay_date between CONVERT(DATE, DATEADD(YEAR, -1, GETDATE())) AND CONVERT(DATE, DATEADD(DAY, 1, GETDATE()))
AND ig.is_sent_to_accounting = 1
-- and cli.am_customer_num like '%TEST%'
-- and inv.invoice_num=1000230799
ORDER BY ig.pay_date

"1001149951","2023-01-09","NEW CAPS, LLC","","",0.00,2318.83,," ABC-12345"," ABC-12345",2318.83,""

1001168887
1001149951

1480169, 1500122421

select * from capspay.pr_invoice where invoice_num = 1500122151  --1500133215
select * from capspay.pr_invoice_group where invoice_group_id = 1046528
select * from capspay.pa_batch where invoice_id = 1045219
select * from capspay.cl_project where project_id in (18686, 92326)
select * from capspay.cl_client where client_id in (9274, 12851)
select * from capspay.cc_cost_group where cost_group_id in (2435, 4522)-- 'MAGUS'
SELECT * from capspay.cc_cost_group_detail where cost_group_id = 4522
SELECT * from capspay.cc_cost_group_overhead where cost_group_id = 4522 and Cat_Type_Id = 1754
select * from capspay.cc_cost_code where cost_code_id in (SELECT cost_code_id from capspay.cc_cost_group_detail where cost_group_id = 4522)
select * from capspay.Cc_Cat_Type where Cat_Type_Id in (SELECT Cat_Type_Id from capspay.cc_cost_group_overhead where cost_group_id = 4522)
select * from capspay.Cc_Overhead_Type where Overhead_Type_Id in (SELECT Overhead_Type_Id from capspay.cc_cost_group_overhead where cost_group_id in (4522, 4523))
SELECT B.Cat_Type, A.* from capspay.cc_cost_group_overhead A
inner join capspay.Cc_Cat_Type B on B.Cat_Type_Id = A.Cat_Type_Id
where cost_group_id = 4522

DECLARE @RC int
DECLARE @P_Invoice_Number_From bigint=1500133215
DECLARE @P_Invoice_Number_To bigint=1500133215
DECLARE @P_Rpt_Format varchar(50)='CSV'
DECLARE @P_User_Id int=707
DECLARE @P_Eor_Id tinyint=3

EXECUTE @RC = [CapsPay].[rp_cost_code_export_AgilLink] 
   @P_Invoice_Number_From
  ,@P_Invoice_Number_To
  ,@P_Rpt_Format
  ,@P_User_Id
  ,@P_Eor_Id
GO

*/


	  DROP TABLE IF EXISTS #t_ee_info;
	  DROP TABLE IF EXISTS #t_ee_taxes;
	  DROP TABLE IF EXISTS #t_net_pay;
	  DROP TABLE IF EXISTS #tResult;
	  DROP TABLE IF EXISTS #tResultFinal;
	  DROP TABLE IF EXISTS #tExport;
	  DROP TABLE IF EXISTS #tWorking;
  	  DROP TABLE IF EXISTS #tcat_e_i;
	  DROP TABLE IF EXISTS #tout;

      CREATE TABLE #tResult
        (
           record_type                 VARCHAR(50),
           po_number                   VARCHAR(20),
           invoice_number              VARCHAR(255),
           invoice_date                DATE,
           work_date                   DATE,
           tk1_val                     VARCHAR(20),
           tk1_val_fringe              VARCHAR(20),
           tk1                         VARCHAR(20),
           employee_name               VARCHAR(100),
           employee_number             VARCHAR(15),
           rate                        DECIMAL(20, 6),
           transaction_amount          DECIMAL(18, 2),
           check_date                  DATE,
           week_ending_date            DATE,
           check_date_thursday_of_week DATE,
           cvouchno                    VARCHAR(10),
           lcdigits                    VARCHAR(30),
           segment1                    VARCHAR(10),
           cattype                     VARCHAR(10),
           gl_code                     VARCHAR(20),
		   client_id				   BIGINT,
		   am_customer_num			   VARCHAR(20),
		   gl_code_debit               VARCHAR(20),
		   gl_code_credit			   VARCHAR(20),
		   overhead_type			   VARCHAR(10),
		   grouping_level              VARCHAR(10),
		   project_name                VARCHAR(45),
		   masked_social_security      VARCHAR(15),
		   check_number                INT,
		   eor_id                      BIGINT,
		   corp_code                   VARCHAR(45),
		   corp_name                   VARCHAR(100),
		   [External_Client_Id]        VARCHAR(40),
		   fringe_code               VARCHAR(100),
		   payment_type                VARCHAR(1),
		   payment_type_description    VARCHAR(50),
		   Eor_Employee_Id             BIGINT
        )

      CREATE TABLE #tExport
        (
           rec_id       BIGINT IDENTITY NOT NULL,
           record_order BIGINT,
           data_record  VARCHAR(1000),
           PRIMARY KEY(rec_id)
        )

      CREATE TABLE #tWorking
        (
           recid                     BIGINT IDENTITY NOT NULL,
           ideor                     BIGINT,
           record_type               VARCHAR(50),
           idpay_card_gross          BIGINT,
           idpay_card_gross_related  BIGINT,
           idpay_card                BIGINT,
           idInvoice                 BIGINT,
           idtimecard_billing        BIGINT,
           idtimecard_header         BIGINT,
           idtimecard_day            BIGINT,
           idpay_sheet               BIGINT,
           idtc_fringe               BIGINT,
           idinvoice_group           BIGINT,
           idBatch                   BIGINT,
           idbatch_billing           BIGINT,
           idEor_employee            BIGINT,
           invoice_number            VARCHAR(255),
           idClient                  BIGINT,
           client_name               VARCHAR(100),
           client_cost_code_label    VARCHAR(50),
           project_name              VARCHAR(45),
           idProject                 VARCHAR(255),
           invoice_date              DATE,
           work_date                 DATE,
           original_work_date        DATE,
           idcost_code               BIGINT,
           idCost_group              BIGINT,
           idcat_type                BIGINT,
           idfee_type                BIGINT,
           cost_code                 VARCHAR(100),
           tk1_val                   VARCHAR(20),
           tk2_val                   VARCHAR(20),
           tk3_val                   VARCHAR(20),
           tk4_val                   VARCHAR(20),
           tk5_val                   VARCHAR(20),
           tk6_val                   VARCHAR(20),
           tk7_val                   VARCHAR(20),
           tk8_val                   VARCHAR(20),
           tk9_val                   VARCHAR(20),
           tk10_val                  VARCHAR(20),
           tk1_val_fringe            VARCHAR(20),
           idscheduleoccupation      VARCHAR(15),
           occupation                VARCHAR(50),
           idunionlocal              BIGINT,
           union_name                VARCHAR(50),
           is_corp                   SMALLINT,
           employee_first_name       VARCHAR(45),
           employee_last_name        VARCHAR(45),
           employee_middle_initial   VARCHAR(2),
           employee_name             VARCHAR(100),
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           masked_social_security    VARCHAR(15),
           idpay_type                BIGINT,
           pay_type                  VARCHAR(20),
           is_regular_pay            SMALLINT,
           is_ot_pay                 SMALLINT,
           rate                      DECIMAL(20, 6),
           regular_unit              DECIMAL(18, 2) DEFAULT 0,
           regular_amount            DECIMAL(18, 2) DEFAULT 0,
           overtime_unit             DECIMAL(18, 2) DEFAULT 0,
           overtime_amount           DECIMAL(18, 2) DEFAULT 0,
           other_unit                DECIMAL(18, 2) DEFAULT 0,
           other_amount              DECIMAL(18, 2) DEFAULT 0,
           reimbursable_unit         DECIMAL(18, 2) DEFAULT 0,
           reimbursable_amount       DECIMAL(18, 2) DEFAULT 0,
           earnings_units            DECIMAL(18, 2) DEFAULT 0,
           earnings_amount           DECIMAL(18, 2) DEFAULT 0,
           billing_amount            DECIMAL(18, 2) DEFAULT 0,
           fringe_amount             DECIMAL(18, 2) DEFAULT 0,
           transaction_amount        DECIMAL(18, 2) DEFAULT 0,
           fica                      DECIMAL(18, 2) DEFAULT 0,
           medicare                  DECIMAL(18, 2) DEFAULT 0,
           fui                       DECIMAL(18, 2) DEFAULT 0,
           sui                       DECIMAL(18, 2) DEFAULT 0,
           wc                        DECIMAL(18, 2) DEFAULT 0,
           other_tax                 DECIMAL(18, 2) DEFAULT 0,
           phw                       DECIMAL(18, 2) DEFAULT 0,
           vacation                  DECIMAL(18, 2) DEFAULT 0,
           vacation_paid             DECIMAL(18, 2) DEFAULT 0,
           holiday                   DECIMAL(18, 2) DEFAULT 0,
           holiday_paid              DECIMAL(18, 2) DEFAULT 0,
           other2                    DECIMAL(18, 2) DEFAULT 0,
           handling_fee              DECIMAL(18, 2) DEFAULT 0,
           cattype                   VARCHAR(10),
           catdesc                   VARCHAR(40),
           po_number                 VARCHAR(20),
           custprdno                 VARCHAR(20),
           prddesc                   VARCHAR(40),
           costdesc                  VARCHAR(40),
           empyco                    VARCHAR(40),
           fedid                     VARCHAR(11),
           process_center_name       VARCHAR(50),
           pc_addr_line_1            VARCHAR(50),
           pc_addr_line_2            VARCHAR(50),
           pc_addr_city              VARCHAR(50),
           pc_addr_state             VARCHAR(50),
           pc_addr_zip               VARCHAR(50),
           pc_country                VARCHAR(50),
           pc_phone                  VARCHAR(50),
           amount_paid               DECIMAL(18, 2),
           check_number              INT,
           check_date                DATETIME,
           check_week_ending_date    DATE,
           employee_address1         VARCHAR(50),
           employee_address2         VARCHAR(50),
           employee_city             VARCHAR(50),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           week_ending_date          DATE,
           tax_rebate                DECIMAL(18, 2),
           fringe_code               VARCHAR(100),
           is_standard_earnings_flag SMALLINT,
           idoverhead_type           BIGINT,
           overhead_type             VARCHAR(10),
           overhead_type_description VARCHAR(50),
		   grouping_level            VARCHAR(10),
		   net_check_amount          DECIMAL(18, 2),
		   [External_Client_Id]      varchar(40),
		   payment_type                VARCHAR(1),
		   payment_type_description    VARCHAR(50)
           PRIMARY KEY(recid)
        )

      CREATE INDEX idx_tWorking_idpay_sheet
        ON #tWorking (idpay_sheet)

      CREATE INDEX idx_tWorking_idpaycardgross
        ON #tWorking (idpay_card_gross)

      CREATE INDEX idx_tWorking_recordtype
        ON #tWorking (record_type, idpay_card_gross)

      CREATE INDEX idx_tWorking_idinvoicegroup
        ON #tWorking (idinvoice_group)

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT data_record
            FROM   #tExport
            ORDER  BY
              record_order,
              rec_id

            RETURN
        END


      EXECUTE [CapsPay].rp_stt_cost_code_export
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Invoice_Number_From,
        @P_Invoice_Number_To,
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Eor_Id

	--TESTING
	--SELECT '#tWorking', * FROM #tWorking where idEor_Employee = 1937832 --1786026

	  UPDATE #tworking SET overhead_type = 'EARNINGS', fringe_code='EARNINGS' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ((ISNULL(earnings_amount,0) != 0) OR (ISNULL(vacation_paid,0) != 0) OR (ISNULL(holiday_paid,0) != 0) OR record_type = 'EARNINGS')
	  UPDATE #tworking SET overhead_type = 'TAX' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ( (ISNULL(fica,0) + ISNULL(medicare,0) + ISNULL(fui,0) + ISNULL(sui,0) + ISNULL(other_tax,0) != 0) OR fringe_code in ('FICA', 'FUI', 'SUI', 'MED'))
	  UPDATE #tworking SET overhead_type = 'WC' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ((ISNULL(wc,0) != 0) OR fringe_code in ('WC'))
	  UPDATE #tworking SET overhead_type = 'HAND' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ((ISNULL(handling_fee,0) != 0) OR fringe_code like '%hf%')
	  UPDATE #tworking SET overhead_type = 'PHW' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ((ISNULL(phw,0) != 0) OR fringe_code in ('WC'))
	  UPDATE #tworking SET overhead_type = 'REIMB' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ((ISNULL(reimbursable_amount,0) != 0))
	  UPDATE #tworking SET overhead_type = '401' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ISNULL(overhead_type_description, '') LIKE '%401%' AND fringe_code in ('DEDUCTION')
	  UPDATE #tworking SET overhead_type = 'TRANSIT' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND (ISNULL(overhead_type_description, '') LIKE '%TRANSIT%' OR ISNULL(overhead_type_description, '') LIKE '%COMMUT%') AND fringe_code in ('DEDUCTION')
	  UPDATE #tworking SET overhead_type = 'MEDICAL' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND (ISNULL(overhead_type_description, '') LIKE '%MEDICAL%' OR ISNULL(overhead_type_description, '') LIKE '%VISI%' OR ISNULL(overhead_type_description, '') LIKE '%DENT%' OR ISNULL(overhead_type_description, '') LIKE '%PRE%' OR ISNULL(overhead_type_description, '') LIKE '%POS%') AND fringe_code in ('DEDUCTION')
	  UPDATE #tworking SET overhead_type = 'DEDUCTION' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = ''  AND fringe_code in ('DEDUCTION')
	  UPDATE #tworking SET grouping_level = '4';
	  UPDATE #tworking SET grouping_level = '1' WHERE overhead_type = 'EARNINGS';
	  UPDATE #tworking SET grouping_level = '2' WHERE reimbursable_amount != 0;
	  UPDATE #tworking SET grouping_level = '3' WHERE occupation like '%KIT RENT%';

	  UPDATE #tWorking SET payment_type_description = 'Paychex Taxpay' where overhead_type = 'TAX';
	  UPDATE #tWorking SET payment_type_description = CONCAT('', check_number, '') where record_type IN ('EARNINGS');
	  UPDATE #tWorking SET payment_type_description = CONCAT('', check_number, '') where record_type IN ('FRINGE', 'BILLING') AND overhead_type in ('HAND', 'WC', 'PHW');

	  --TESTING
      --SELECT '#tWorking after', * FROM #tWorking where idEor_Employee = 1937832 --1786026

	  SELECT DISTINCT ideor, idpay_sheet, idEor_employee AS Eor_Employee_Id,  employee_name, employee_last_name, employee_first_name, employee_middle_initial, 
	  employee_address1, employee_address2, employee_city, employee_state, employee_zip, masked_social_security, social_security, check_number, check_date,
	  client_name, project_name, po_number, [External_Client_Id], idinvoice_group, idInvoice, invoice_number, idBatch, idClient, idProject, invoice_date, overhead_type
	  INTO #t_ee_info
	  FROM #tWorking w


	  drop table if exists #t_net_pay
	  SELECT ps.pay_sheet_id, ps.net_amount, chk.payment_type, 
	  chk.check_number,
	  SUM(chk.amount) amount, 
	  chk.payment_number, ps.ssn, ps.Last_Name, ps.first_name, ps.Payee, ps.pay_date, ps.Eor_Employee_Id, 'NET_PAY' as record_type,
	  CONVERT(VARCHAR(50), SPACE(1)) AS payment_type_description,
	  'NET_PAY' as fringe_code, 'NET_PAY' as overhead_type
	  INTO #t_net_pay
	  FROM  (select distinct idPay_sheet FROM #tWorking) w
	  --JOIN capspay.tc_timecard_header tch		-- CPAY-1706: this causes duplication if a paysheet has multiple timecards
	  --on w.idpay_sheet = tch.pay_sheet_id
	  --and tch.is_deleted = 0
	  JOIN capspay.ps_pay_sheet ps
	  on w.idpay_sheet = ps.pay_sheet_id
	  and ps.is_deleted = 0
	  join capspay.ps_payment chk
	  on ps.pay_sheet_id = chk.pay_sheet_id
	  and chk.is_deleted = 0
	  group by  ps.pay_sheet_id, chk.payment_type, chk.check_number, chk.payment_number, ps.net_amount, ps.ssn, ps.Last_Name, ps.first_name, ps.Payee, ps.pay_date, ps.Eor_Employee_Id;


	  UPDATE #t_net_pay
	  SET payment_type_description = 'PayChex DirDep/RCX'
	  WHERE Payment_Type = 'D';

	  --TESTING
	  --select '#t_net_pay', * FROM #t_net_pay


	  drop table if exists #t_ee_taxes
	  SELECT tch.pay_sheet_id, tch.Eor_Employee_Id, SUM(tax.amount) as total_ee_taxes, 'EE_TAX' as record_type, 
	  CONVERT(BIGINT, 0) AS check_number,
	  CONVERT(VARCHAR(50), SPACE(1)) as payment_type,
	  CONVERT(VARCHAR(50), SPACE(1)) AS payment_type_description,
	  'EE_TAX' as fringe_code,
	  'EE_TAX' AS overhead_type
	  INTO #t_ee_taxes
	  FROM  (select distinct idPay_sheet FROM #tWorking) w
	  JOIN capspay.tc_timecard_header tch 
	  on w.idpay_sheet = tch.pay_sheet_id
	  and tch.is_deleted = 0
	  JOIN capspay.ps_eor_tax tax
	  on tch.timecard_header_id = tax.timecard_header_id
	  and tax.is_deleted = 0
	  and tax.Is_Employee_Tax = 1
	  group by  tch.pay_sheet_id, tch.Eor_Employee_Id;


	  UPDATE t
	  SET t.Check_Number = chk.check_number,
	  t.payment_type_description = CONCAT('', chk.check_number, ''),
	  t.payment_type = chk.payment_type
	  FROM #t_ee_taxes t
	  JOIN capspay.ps_pay_sheet ps
	  ON t.Pay_Sheet_Id = ps.pay_sheet_id
	  and ps.is_deleted = 0
	  join capspay.ps_payment chk
	  on ps.pay_sheet_id = chk.pay_sheet_id
	  and chk.is_deleted = 0;

	  --select * from #t_ee_taxes

--	  UPDATE #t_ee_taxes
--	  SET payment_type_description = 'PayChex Taxpay'
--	  WHERE Payment_Type = 'D';
  
	  drop table if exists #t_ee_deductions
	  SELECT tch.pay_sheet_id, tch.Eor_Employee_Id, SUM(ded.amount) as total_ee_deductions, 'EE_DEDUCTION' as record_type, 
	  CONVERT(BIGINT, 0) AS check_number,
	  CONVERT(VARCHAR(50), SPACE(1)) as payment_type,
	  CONVERT(VARCHAR(50), SPACE(1)) AS payment_type_description,
	  'EE_DEDUCTION' AS fringe_code,
	  overhead_type
	  INTO #t_ee_deductions
	  FROM   #tWorking w
	  JOIN capspay.tc_timecard_header tch 
	  on w.idtimecard_header = tch.timecard_header_id
	  and tch.is_deleted = 0
	  JOIN capspay.tc_timecard_deduction ded
	  on tch.timecard_header_id = ded.timecard_header_id
	  and ded.is_deleted = 0
	  group by  tch.pay_sheet_id, tch.Eor_Employee_Id, overhead_type


	  INSERT INTO #t_ee_deductions (pay_sheet_id, Eor_Employee_Id, total_ee_deductions, record_type, fringe_code, overhead_type)
	  SELECT pay_sheet_id, eor_employee_id, sum(amount) as total_ee_deductions, 'EE_DEDUCTION', 'EE_DEDUCTION', overhead_type
	  FROM
	  (
	  SELECT DISTINCT tch.pay_sheet_id, tch.Eor_Employee_Id, ded.Ps_Deduction_Id, ded.amount, overhead_type
	  FROM   #tWorking w
	  JOIN capspay.tc_timecard_header tch 
	  on w.idtimecard_header = tch.timecard_header_id
	  and tch.is_deleted = 0
	  JOIN capspay.ps_deduction ded
	  on tch.pay_sheet_id = ded.pay_sheet_id
	  and ded.is_deleted = 0
	  ) details
	  group by  pay_sheet_id, Eor_Employee_Id, overhead_type

	  UPDATE d
	  SET d.Check_Number = chk.check_number,
	  d.payment_type = chk.payment_type
	  FROM #t_ee_deductions d
	  JOIN capspay.ps_pay_sheet ps
	  ON d.Pay_Sheet_Id = ps.pay_sheet_id
	  and ps.is_deleted = 0
	  join capspay.ps_payment chk
	  on ps.pay_sheet_id = chk.pay_sheet_id

	  UPDATE w
	  SET w.payment_type = chk.payment_type
	  FROM #tWorking w
	  JOIN capspay.ps_pay_sheet ps
	  ON w.idpay_sheet = ps.pay_sheet_id
	  and ps.is_deleted = 0
	  join capspay.ps_payment chk
	  on ps.pay_sheet_id = chk.pay_sheet_id
	  and chk.is_deleted = 0

	  --TESTING
	  --SELECT '#t_ee_deductions', * FROM #t_ee_deductions WHERE eor_employee_id = 1868100

	  UPDATE #t_ee_deductions
	  SET payment_type_description = 'PayChex Taxpay'
	  WHERE Payment_Type = 'D';



	  INSERT INTO #tWorking (idEor_employee, idpay_sheet, other_amount, record_type, transaction_amount, check_number, payment_type, payment_type_description, fringe_code, overhead_type)
	  SELECT eor_employee_id, pay_sheet_id, amount, record_type, amount, Check_Number, payment_type, payment_type_description, fringe_code, overhead_type
	  FROM #t_net_pay;

	  INSERT INTO #tWorking (idEor_employee, idpay_sheet, other_amount, record_type, transaction_amount, check_number, payment_type, payment_type_description, fringe_code, overhead_type)
	  SELECT eor_employee_id, pay_sheet_id, total_ee_taxes, record_type, total_ee_taxes, check_number, payment_type, payment_type_description, fringe_code, overhead_type
	  FROM #t_ee_taxes;

	  INSERT INTO #tWorking (idEor_employee, idpay_sheet, other_amount, record_type, transaction_amount, check_number, payment_type, payment_type_description, fringe_code, overhead_type)
	  SELECT eor_employee_id, pay_sheet_id, total_ee_deductions, record_type, total_ee_deductions, check_number, payment_type, payment_type_description, fringe_code, overhead_type
	  FROM #t_ee_deductions


	  	  /* hard coding these
1001-0001 Cash
2000 Accrued Payroll
2001 Health Insurance Payable
2002 Garn payable
7000 Salaries & Wages
7200 Payroll Taxes
7300 EXPENSE_ACCOUNTS: 




	  */
	  UPDATE w
	  SET w.idinvoice = ee.idinvoice_group,
	  w.invoice_number = ee.invoice_number,
	  w.invoice_date = ee.invoice_date,
	  w.client_name = ee.client_name,
	  w.project_name = ee.project_name, 
	  w.po_number = ee.po_number, 
	  w.[External_Client_Id] = ee.External_Client_Id, 
	  w.idinvoice_group = ee.idinvoice_group, 
	  w.idBatch = ee.idBatch, 
	  w.idClient = ee.idClient, 
	  w.idProject = ee.idProject,
	  w.masked_social_security = ee.masked_social_security, 
	  w.social_security=ee.social_security, 
	  w.check_number=ee.check_number, 
	  w.check_date=ee.check_date,
	  w.employee_name=ee.employee_name, 
	  w.employee_last_name=ee.employee_last_name, 
	  w.employee_first_name=ee.employee_first_name, 
	  w.employee_middle_initial=ee.employee_middle_initial, 
	  w.employee_address1=ee.employee_address1, 
	  w.employee_address2=ee.employee_address2, 
	  w.employee_city=ee.employee_city, 
	  w.employee_state=ee.employee_state, 
	  w.employee_zip=ee.employee_zip,
	  w.cost_code = CASE WHEN record_type = 'NET_PAY' THEN '1001-0001' 
						WHEN record_type = 'EE_TAX' THEN '2250-0010' 
						ELSE '2301-002' 
					END,
	  w.tk1_val = CASE WHEN record_type = 'NET_PAY' THEN '1001-0001' 
					WHEN record_type = 'EE_TAX' THEN '2250-0010' 
					ELSE '2301-002' 
				  END,
	  w.ideor = ee.ideor
	  /*idpay_sheet, idEor_employee,  
	  */
	  FROM #tworking  w 
	  JOIN #t_ee_info ee
	  ON w.idEor_employee = ee.Eor_Employee_Id
	  and w.idpay_sheet = ee.idpay_sheet
	  WHERE record_type IN ('NET_PAY', 'EE_TAX', 'EE_DEDUCTION')


      UPDATE w
	  SET w.employee_address1 = ee.employee_address1,
	  w.employee_address2 = ee.employee_address2,
	  w.employee_city = ee.employee_city,
	  w.employee_zip = ee.employee_zip,
	  w.employee_first_name = ee.employee_first_name,
	  w.employee_last_name = ee.employee_last_name,
	  w.employee_name = ee.employee_name,
	  w.client_name = ee.client_name,
	  w.project_name = ee.project_name,
	  w.po_number = ee.po_number,
	  w.External_Client_Id = ee.External_Client_Id
	  FROM #tWorking w
	  JOIN #t_ee_info ee
	  on w.idEor_employee = ee.Eor_Employee_Id
	  and w.idpay_sheet  = ee.idpay_sheet
	  AND w.record_type in ('NET_PAY', 'EE_TAX', 'EE_DEDUCTION');


      INSERT INTO #tResult
                  (record_type,
                   po_number,
                   invoice_number,
				   invoice_date,
                   work_date,
                   tk1_val,
                   tk1_val_fringe,
                   tk1,
                   employee_name,
                   employee_number,
                   rate,
                   transaction_amount,
                   check_date,
                   week_ending_date,
                   check_date_thursday_of_week,
                   cvouchno,
                   lcdigits,
                   segment1,
                   cattype,
				   client_id,
				   am_customer_num,
				   gl_code_debit,
				   gl_code_credit,
				   overhead_type,
				   grouping_level,
				   project_name,
				   masked_social_security,
		           check_number,
		           eor_id,
		           corp_code,
				   corp_name,
				   [External_Client_Id],
				   fringe_code, 
				   payment_type, 
				   payment_type_description,
				   Eor_Employee_Id
				   )
      SELECT record_type,
             po_number,
             invoice_number,
			 invoice_date,
             work_date,
             tk1_val,
             tk1_val_fringe,
             (CASE
                WHEN record_type IN ('earnings', 'NET_PAY', 'EE_TAX', 'EE_DEDUCTION') THEN
                  tk1_val
                ELSE
                  tk1_val_fringe
              END) AS tk1,
             CONCAT(LTRIM(RTRIM(isnull(employee_first_name, ''))), case when len(LTRIM(RTRIM(isnull(employee_first_name, '')))) > 0 then ' ' else '' end, LTRIM(RTRIM(isnull(employee_last_name, '')))) AS employee_name,
             eo_eor_employee_master.ssn,
             rate,
             isnull(transaction_amount, 0) AS transaction_amount,
             check_date,
             week_ending_date,
             /*	(CASE WHEN dbo.WEEKDAY(check_date) IN(0,1,2) THEN DATEADD(DAY,(3 -dbo.WEEKDAY(check_date)),check_date)
                WHEN dbo.WEEKDAY(check_date) IN(4,5,6) THEN DATEADD(DAY,(10 -dbo.WEEKDAY(check_date)),check_date)
                ELSE check_date
                END) AS check_date_thursday_of_week,
                */
             /* DATEADD(dd, 7-(DATEPART(dw, check_date)), check_date);  */
             (CASE
                WHEN DATEPART(dw, check_date) IN(1, 2, 3, 4) THEN
                  DATEADD(dd, (5 - DATEPART(dw, check_date)), check_date)
                WHEN DATEPART(dw, check_date) IN(6, 7) THEN
                  DATEADD(dd, (12 - DATEPART(dw, check_date)), check_date)
                ELSE
                  check_date
              END) AS check_date_thursday_of_week,
             (CASE
                WHEN isnull(CONVERT(VARCHAR, cl_client.external_client_id), '') = '' THEN
                  '37'
                ELSE
                  isnull(CONVERT(VARCHAR, cl_client.external_client_id), '')
              END) AS cvouchno,
			 /* ticket #5008 */
             CASE WHEN ISNULL(cl_client.Am_Customer_Num, '') = 'WDSH01' AND ISNULL(eo_eor_employee_master.ssn, '') = '560634210' THEN '17' ELSE '11' END AS lcdigits,
             (CASE
                WHEN Eo_Eor_Employee_Master.ssn = '609686762' THEN
                  'MIG'
                ELSE
                  '000'
              END) AS segment1,
             cattype,
			 #tWorking.idClient,
			 ISNULL(cl_client.Am_Customer_Num, SPACE(20)),
             CONCAT(CASE WHEN ISNULL(cl_client.Am_Customer_Num, '') = 'WDSH01' AND ISNULL(eo_eor_employee_master.ssn, '') = '560634210' THEN '17' ELSE '11' END, '-000-120.'),
             CONCAT(CASE WHEN ISNULL(cl_client.Am_Customer_Num, '') = 'WDSH01' AND ISNULL(eo_eor_employee_master.ssn, '') = '560634210' THEN '17' ELSE '11' END,  '-000-401.'),
			 overhead_type,
			 grouping_level,
			 project_name,
		     masked_social_security,
		     check_number,
		     eor.eor_id,
		     eor.corp_code,
			 eor.Corp_Name,
			 cl_client.[External_Client_Id],
			 case when len(ltrim(rtrim(isnull(fringe_code, '')))) > 0 then fringe_code else overhead_type end,
			 payment_type, 
			 payment_type_description,
			 Eor_Employee_Id
      FROM   #tWorking
             LEFT JOIN [CapsPay].cl_client
                    ON cl_client.Client_Id = #tWorking.idClient
             LEFT JOIN [CapsPay].aa_eor eor
                    ON cl_client.eor_Id = eor.Eor_Id
             LEFT JOIN [CapsPay].eo_eor_employee
                    ON eo_eor_employee.eor_employee_id = #tWorking.idEor_employee
             LEFT JOIN [CapsPay].Eo_Eor_Employee_Master
                    ON eo_eor_employee_master.Eor_Employee_Master_Id = eo_eor_employee.Eor_Employee_Master_Id
					
	UPDATE r
	SET tk1_val = tk1_val_fringe
	FROM #tResult r
	WHERE Record_type not in ('Earnings', 'NET_PAY', 'EE_TAX', 'EE_DEDUCTION');
					

	  UPDATE #tResult SET po_number = '' WHERE po_number IS NULL;
	  	   

/*
	  UPDATE #tresult SET gl_code_debit = '7000', gl_code_credit = '' WHERE record_type = 'EARNINGS';
	  UPDATE #tresult SET gl_code_debit = '7300', gl_code_credit = '1000' WHERE record_type = 'NET_PAY';
	 -- UPDATE #tresult SET gl_code_debit = '7300', gl_code_credit = '1000' WHERE record_type != 'EARNINGS';
	  UPDATE #tresult SET gl_code_debit = '7300', gl_code_credit = '2001' WHERE overhead_type = 'WC' ;
	  UPDATE #tresult SET gl_code_debit = '', gl_code_credit = '' WHERE overhead_type = 'HAND';
	  UPDATE #tresult SET gl_code_debit = '7000', gl_code_credit = '' WHERE overhead_type = 'REIMB';
	  UPDATE #tresult SET gl_code_debit = '', gl_code_credit = '2001' WHERE overhead_type = '401';
	  UPDATE #tresult SET gl_code_debit = '7000', gl_code_credit = '' WHERE overhead_type = 'TRANSIT';
	  UPDATE #tresult SET gl_code_debit = '', gl_code_credit = '2001' WHERE overhead_type = 'MEDICAL';
	  UPDATE #tresult SET gl_code_debit = '', gl_code_credit = '2002' WHERE overhead_type = 'GARNISHMENT';
	  UPDATE #tresult SET gl_code_debit = '', gl_code_credit = '2001' WHERE overhead_type = 'EE_DEDUCTION';
	  UPDATE #tresult SET gl_code_debit = '', gl_code_credit = '2000' WHERE overhead_type = 'EE_TAX';
	  UPDATE #tresult SET gl_code_debit = '7200', gl_code_credit = '2000' WHERE overhead_type = 'ER_TAX';
*/	  	   	   	  	 
	  CREATE TABLE #tResultFinal (
	  corp_code varchar(50),
	  [description] varchar(100),
	  cvouchno      VARCHAR(40),
	  po_number varchar(20), 
	  invoice_number varchar(255), 
	  invoice_date   DATE,
	  check_number varchar(50),
	  branch_number varchar(50),
	  client_number varchar(50),
	  debit_amount decimal(18, 2),
	  credit_amount decimal(18, 2),
	  employee_name varchar(100), 
	  transaction_amount decimal(18, 2), 
	  tk1_val varchar(20), 
	  tk1_val_fringe varchar(20), 
	  gl_code varchar(20), 
	  gl_code_debit varchar(20), 
	  gl_code_credit varchar(20), 
	  cattype varchar(10), 
	  project_name varchar(45),
	  masked_social_security varchar(20),
	  [External_Client_Id]        VARCHAR(40),
		fringe_code               VARCHAR(100),
		record_type               varchar(50),
		payment_type varchar(1),
		payment_type_description varchar(50),
		overhead_type VARCHAR(10),
		Eor_Employee_Id BIGINT,
	  sequence bigint identity);


	  INSERT INTO #tResultFinal
	  (
	  po_number, 
	  invoice_number, 
	  invoice_date,
	  employee_name, 
	  transaction_amount, 
	  tk1_val, 
	  tk1_val_fringe, 
	  gl_code,
	  gl_code_debit, 
	  gl_code_credit, 
	  cattype,
	  cvouchno,
	  project_name,
	  [description],
	  fringe_code,
	  corp_code,
	  check_number,
	  debit_amount,
	  credit_amount,
	  masked_social_security,
	  External_Client_Id,
	  record_type,
	  payment_type,
	  payment_type_description,
	  overhead_type,
	  Eor_Employee_Id
	  )
      SELECT isnull(po_number, '') AS po_number,
             isnull(invoice_number, '') AS invoice_number,
			 invoice_date,
             employee_name,
             sum(transaction_amount) AS transaction_amount,
             tk1_val,
			 tk1_val_fringe,
			 gl_code,
			 gl_code_debit,
			 gl_code_credit,
			 cattype,
			 cvouchno,
			 isnull(project_name, ''),
			 LTRIM(RTRIM(CONCAT(LTRIM(RTRIM(ISNULL(Corp_Name, ''))), CASE WHEN LEN(LTRIM(RTRIM(ISNULL(Corp_Name, '')))) > 0 THEN ' ' ELSE '' END, 'PAYROLL'))),
			 fringe_code,
			 corp_code,
			 check_number,
			 sum(transaction_amount) AS debit_amount,
			 sum(transaction_amount) AS credit_amount,
			 masked_social_security,
			 External_Client_Id,
			 record_type,
			 payment_type, 
			 payment_type_description,
			 overhead_type,
			 Eor_Employee_Id
      FROM   #tResult
      GROUP  BY
        po_number,
        invoice_number,
		invoice_date,
        employee_name,
        tk1_val,
		tk1_val_fringe,
		gl_code,
		gl_code_debit,
		gl_code_credit,
		overhead_type,
		cattype,
		cvouchno,
		grouping_level,
		project_name,
		corp_code,
		corp_name,
		check_number,
		masked_social_security,
		External_Client_Id,
		fringe_code,
		record_type, 
		payment_type, 
		payment_type_description,
		overhead_type,
		Eor_Employee_Id
      ORDER  BY
        po_number,
        invoice_number,
        employee_name,
		overhead_type,
		fringe_code,
        tk1_val,
		tk1_val_fringe,
		gl_code_debit,
		gl_code_credit,
		cattype,
		cvouchno,
		grouping_level,
		project_name
--		select * from #tWORKING
--		select * from #tresult
--		select * from #tresultfinal

		UPDATE f
		SET f.payment_type_description = CONCAT('', check_number, '')
		FROM #tResultFinal f
		WHERE ISNULL(f.payment_type, '') != 'D';
		
		UPDATE f
			set transaction_amount = -transaction_amount
		FROM #tResultFinal f
	    WHERE record_type IN ('NET_PAY', 'EE_TAX', 'EE_DEDUCTION')
		OR (record_type = 'BILLING' and overhead_type = 'TAX')

/*		select invoice_number, invoice_date, check_number, 
		project, [Project Task], [Cost Code], 
		[Transaction Description], [Debit Amount],  [Credit Amount], 
		[Account], gl_code_debit, gl_code_credit, 
		[description], [employee_name], [masked_social_security], 
		transaction_amount, [payment_type_description], [External_client_id], 
		corp_code, sequence, record_type
		into #tout
		from
		(
*/

	  UPDATE #tResultFinal SET gl_code_debit = '7000', gl_code_credit = '' WHERE record_type = 'EARNINGS';
	  UPDATE #tResultFinal SET gl_code_debit = '', gl_code_credit = '1001-0001' WHERE fringe_code = 'NET_PAY';
	 -- UPDATE #tresult SET gl_code_debit = '7300', gl_code_credit = '1001-0001' WHERE record_type != 'EARNINGS';
	  UPDATE #tResultFinal SET gl_code_debit = '7300', gl_code_credit = '2001' WHERE overhead_type = 'WC' ;
	  UPDATE #tResultFinal SET gl_code_debit = '7200', gl_code_credit = '2000' WHERE overhead_type = 'HAND' and record_type='Billing';
	  UPDATE #tResultFinal SET gl_code_debit = '7000', gl_code_credit = '' WHERE overhead_type = 'REIMB';
	  UPDATE #tResultFinal SET gl_code_debit = '', gl_code_credit = '2001' WHERE overhead_type = '401';
	  UPDATE #tResultFinal SET gl_code_debit = '7000', gl_code_credit = '' WHERE overhead_type = 'TRANSIT';
	  UPDATE #tResultFinal SET gl_code_debit = '', gl_code_credit = '2001' WHERE overhead_type = 'MEDICAL';
	  UPDATE #tResultFinal SET gl_code_debit = '', gl_code_credit = '2002' WHERE overhead_type = 'GARNISHMENT';
	  UPDATE #tResultFinal SET gl_code_debit = '', gl_code_credit = '2001' WHERE overhead_type = 'EE_DEDUCTION';
	  UPDATE #tResultFinal SET gl_code_debit = '', gl_code_credit =  '2000' WHERE fringe_code = 'EE_TAX';
	  UPDATE #tResultFinal SET gl_code_debit = '7200', gl_code_credit = '2000' WHERE overhead_type = 'TAX' and record_type='Billing';

 		    -- select invoice_number,  CASE WHEN ISNULL(project_name, '') = 'STAFF' THEN concat(cvouchno, 'OH') WHEN ISNULL(project_name, '') = 'OVERHEAD' THEN concat(cvouchno, 'OH') WHEN ISNULL(project_name, '') = 'OH' THEN concat(cvouchno, project_name) WHEN ISNULL(po_number, '') = '' THEN 'X' ELSE concat(cvouchno, '',po_number ) END as Project, CASE WHEN ISNULL(po_number, '') = '' THEN '' ELSE '01' END as [Project Task], CONCAT(CASE WHEN ISNULL(po_number, '') = '' THEN '' ELSE '0' END, cattype, tk1_val) AS [Cost Code], employee_name AS [Transaction Description], transaction_amount as  [Debit Amount],  0 as [Credit Amount], gl_code_debit AS [Account], sequence from #tResultFinal
			if ISNULL(@Debug_On, 0) = 1
				SELECT * from #tResultFinal;

			select invoice_number,  invoice_date, check_number,
						[Cost Code],
						[Transaction Description], 
						[Debit Amount],  
						[Credit Amount], 
						[Account],  
						case when ISNULL(@Debug_On, 0) = 1 THEN gl_code ELSE [Account] END AS gl_code,
						gl_code_debit,
						gl_code_credit, 
						 amount,
						 [description], 
						[employee_name], 
						[masked_social_security], 
						Eor_Employee_Id,
						payment_type_description, 
						overhead_type,
						 fringe_code,
						External_Client_Id, 
						corp_code,
						sequence, record_type 
						into #tout
			From
			(
			select invoice_number,  invoice_date, check_number,
						ISNULL(tk1_val, SPACE(10)) AS [Cost Code],
						employee_name AS [Transaction Description], 
						CASE WHEN ISNULL(gl_code_debit, '') != '' THEN abs(transaction_amount) END AS  [Debit Amount],  
						-- CASE WHEN ISNULL(gl_code_credit, '') != '' THEN -transaction_amount END	AS 
						null as [Credit Amount], 
						tk1_val AS [Account],  
						gl_code_debit as gl_code,
						gl_code_debit,
						-- abs(convert(bigint, ISNULL(gl_code_debit, ''))) AS gl_code_debit,
						-- ISNULL(gl_code_credit, '') AS 
						space(20) as gl_code_credit, 
						 case when [Transaction_amount] < 0 then -[Transaction_amount] else [Transaction_amount] end as amount,
						CONCAT([description], ' (', ISNULL(fringe_code,'') , ')') as [description], 
						[employee_name], 
						[masked_social_security], 
						Eor_Employee_Id,
						payment_type_description, 
						overhead_type,
						ISNULL(fringe_code,'')  as fringe_code,
						External_Client_Id, 
						corp_code,
						sequence, record_type 
						from #tResultFinal 
						where LEN(ISNULL(gl_code_debit, '')) > 0
			union all
			select invoice_number,  invoice_date,check_number,
						ISNULL(tk1_val, SPACE(10)) AS [Cost Code],
						employee_name AS [Transaction Description], 
						-- CASE WHEN ISNULL(gl_code_debit, '') != '' THEN transaction_amount END AS  
						null as [Debit Amount],  
						CASE WHEN ISNULL(gl_code_credit, '') != '' THEN abs(transaction_amount) END	AS [Credit Amount], 
						tk1_val AS [Account],  
						gl_code_credit as gl_code,
						space(20) AS gl_code_debit,
						 -- abs(convert(bigint, ISNULL(gl_code_credit, ''))) AS gl_code_credit, 
						 gl_code_credit, 
						 case when [Transaction_amount] > 0 then -[Transaction_amount] else [Transaction_amount] end as amount,
						CONCAT([description], ' (', ISNULL(fringe_code,'') , ')') as [description], 
						[employee_name], 
						[masked_social_security], 
						Eor_Employee_Id,
						payment_type_description, 
						overhead_type,
						ISNULL(fringe_code,'') as fringe_code,
						External_Client_Id, 
						corp_code,
						sequence, record_type 
						from #tResultFinal 
						where len(ISNULL(gl_code_credit, '')) > 0

		) agg
		order by sequence

--TESTING
--select * from #tWorking
--select * from #tResult
--select * from #tResultFinal
--select '#tout', * from #tout where Eor_Employee_Id = 1868100

	  --misc. updates
	  update #tout set payment_type_description = check_number where [Debit Amount] is not null and payment_type_description = 'Paychex Taxpay'
	  update #tout set payment_type_description = 'Paychex Taxpay' where record_type = 'EE_TAX' --and [Credit Amount] is not null  --#16865
	  update #tout set gl_code = '1001-0001' where ([description] like '%(HFMU)' or [description] like '%(WC)' or [description] like '%(POS)') and [Credit Amount] is not null  -- HF/WC/POS credit records should code to cash account

	  --generate unique random 'check number' for HF and WC records
	  declare @rand int =  ABS(CHECKSUM(NEWID()))
	  update #tout set employee_name = 'CAPS Invoice', check_number = @rand, payment_type_description = @rand where ([description] like '%(HFMU)' or [description] like '%(WC)') 
	  update #tout set employee_name = 'CAPS Invoice'  --#16865

	  --final result
	  INSERT INTO #texport (data_record, record_order)
	  -- SELECT 'Account,Project/Contract,Project Task,Cost Code,Ref. Number,Debit Amount,Credit Amount,Transaction Description' AS data_out, 0 as record_order;
	  SELECT '"Journal Number","Date","Description","Account Number","Name","Debit Amount","Credit Amount","Check Number","Branch Number","Client Number","Amount","Emp Nbr"' AS data_out, 0 as record_order;

	  INSERT INTO #texport (data_record, record_order)
      SELECT 
	  		 CONCAT(
			 '"', isnull(CONVERT(varchar(255), [check_number]), ''), '"',
			 @Field_Delimiter ,CONCAT('"', isnull(CONVERT(varchar(255), [Invoice_Date]), ''), '"'),
			 @Field_Delimiter ,CONCAT('"', isnull(CONVERT(varchar(255), [description]), ''), '"'),
			 @Field_Delimiter , CONCAT('"', isnull(CONVERT(VARCHAR, [gl_code]), ''), '"') ,
			 @Field_Delimiter , CONCAT('"', isnull(CONVERT(VARCHAR, [employee_name]), ''), '"') ,
			 @Field_Delimiter , isnull(convert(varchar(50), [Debit Amount]), '') ,
			 @Field_Delimiter , isnull(convert(varchar(50), [Credit Amount]), ''),
			 @Field_Delimiter , isnull(convert(varchar(50), [payment_type_description]), ''),
			 @Field_Delimiter , CONCAT('"', isnull(convert(varchar(50), [corp_code]), ''), '"') ,
			 @Field_Delimiter , CONCAT('"', isnull(convert(varchar(50), [External_Client_id]), ''), '"') ,
			 @Field_Delimiter , isnull(convert(varchar(50), [amount]), ''),
			 @Field_Delimiter , CONCAT('"', isnull(CONVERT(VARCHAR, [Eor_Employee_Id]), ''),  '"') 
			 ),
			 sequence
      FROM  #tout ORDER BY sequence, [Transaction Description], [Cost Code], CASE WHEN [Account] = '74010' THEN '99999' ELSE [Account] END

--TESTING
--	  select fringe_code, sum([debit amount]) debit_amount, sum([credit amount]) credit_amount from #tout group by fringe_code

      SELECT data_record
      FROM   #tExport
      ORDER  BY
        record_order

	  DROP TABLE IF EXISTS #t_ee_info;
	  DROP TABLE IF EXISTS #t_ee_taxes;
	  DROP TABLE IF EXISTS #t_net_pay;
	  DROP TABLE IF EXISTS #tResult;
	  DROP TABLE IF EXISTS #tResultFinal;
	  DROP TABLE IF EXISTS #tExport;
	  DROP TABLE IF EXISTS #tWorking;
  	  DROP TABLE IF EXISTS #tcat_e_i;
	  DROP TABLE IF EXISTS #tout;

END

