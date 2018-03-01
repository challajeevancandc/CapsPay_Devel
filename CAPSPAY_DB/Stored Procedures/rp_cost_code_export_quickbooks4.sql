SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE [CapsPay].[rp_cost_code_export_quickbooks4]  
														@P_Invoice_Number_From BIGINT,
                                                        @P_Invoice_Number_To   BIGINT,
                                                        @P_Rpt_Format          VARCHAR(50),
                                                        @P_User_Id             INT,
                                                        @P_Eor_Id              TINYINT
AS sproc:
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
   DECLARE @SWGV_field_delimiter VARCHAR(8000)
   DECLARE @SWGV_username VARCHAR(8000)
   DECLARE @SWGV_earnings_record_count VARCHAR(8000)
   DECLARE @SWGV_m_idEor VARCHAR(8000)
   DECLARE @SWGV_m_idInvoice_group VARCHAR(8000)
   DECLARE @SWGV_m_idoverhead_type VARCHAR(8000)
   /*

   exec [CapsPay].[rp_cost_code_export_quickbooks4]  @P_Invoice_Number_From = '1000609411',
      	@P_Invoice_Number_To  = '1000609411',
      	@P_Rpt_Format = 'TXT',
      	@P_User_Id = 707,
      	@P_Eor_Id= 1; 
   */

   IF object_id('tempdb..#tResult') IS NOT NULL
      DROP TABLE   #tResult
   IF object_id('tempdb..#tResultEarnings') IS NOT NULL
      DROP TABLE   #tResultEarnings
   IF object_id('tempdb..#tResultFringes') IS NOT NULL
      DROP TABLE   #tResultFringes
   IF object_id('tempdb..#tExport') IS NOT NULL
      DROP TABLE   #tExport
   IF object_id('tempdb..#tWorking') IS NOT NULL
      DROP TABLE   #tWorking
   IF object_id('tempdb..#stt_payments') IS NOT NULL
      DROP TABLE   #stt_payments
   IF object_id('tempdb..#stt_deductions') IS NOT NULL
      DROP TABLE   #stt_deductions
   IF object_id('tempdb..#ee_taxes') IS NOT NULL
      DROP TABLE   #ee_taxes
   IF object_id('tempdb..#stt_taxes') IS NOT NULL
      DROP TABLE   #stt_taxes
   IF object_id('tempdb..#t_cpjn') IS NOT NULL
      DROP TABLE   #t_cpjn
   IF object_id('tempdb..#tFringeDescriptions') IS NOT NULL
      DROP TABLE   #tFringeDescriptions
   IF object_id('tempdb..#t_bank') IS NOT NULL
      DROP TABLE   #t_bank
   IF object_id('tempdb..#tmpInvoiceList') IS NOT NULL
      DROP TABLE   #tmpInvoiceList
   IF object_id('tempdb..#t_total') IS NOT NULL
      DROP TABLE   #t_total
   IF object_id('tempdb..#t_offset') IS NOT NULL
      DROP TABLE   #t_offset
   IF object_id('tempdb..#tmpInv') IS NOT NULL
      DROP TABLE   #tmpInv

   CREATE TABLE #stt_payments
   (
      idps_payment  BIGINT,
      idpay_sheet  BIGINT,
      idInvoice_group  BIGINT,
      pay_sheet_pay_date  DATE,
      pay_year  INT,
      pay_year_month  INT,
      pay_period_d  INT,
      pay_period_w  INT,
      pay_period_bw  INT,
      pay_period_sm  INT,
      pay_period_q  INT,
      pay_period_sa  INT,
      payment_type  CHAR(1),
      payment_number  SMALLINT,
      payment_amount  DECIMAL(18,2),
      check_number  INT,
      idproject_employee  BIGINT,
      ideor_employee  BIGINT,
      eor_employee_last_name  VARCHAR(45),
      eor_employee_first_name  VARCHAR(45),
      eor_employee_middle_initial  VARCHAR(2),
      eor_employee_ssn  VARCHAR(10),
      ideor  BIGINT,
      eor_corp_code  VARCHAR(8),
      eor_corp_name  VARCHAR(45),
      idoffice  BIGINT,
      process_center_name  VARCHAR(45),
      idclient  BIGINT,
      client_name  VARCHAR(100),
      idproject  BIGINT,
      proj_name  VARCHAR(45),
      job_number  VARCHAR(20),
      idbank  BIGINT,
      bank_no  VARCHAR(10),
      bank_name  VARCHAR(35),
      bank_account  VARCHAR(20),
      bank_description  VARCHAR(35),
      bank_route  VARCHAR(9),
      bank_address_1  VARCHAR(40),
      bank_address_2  VARCHAR(40),
      bank_city  VARCHAR(20),
      bank_state  VARCHAR(15),
      bank_zip  VARCHAR(10),
      bank_country  VARCHAR(25),
      is_checks_printed  SMALLINT,
      is_sent_to_accounting  SMALLINT,
      invoice_group_finalized_date  DATETIME
   )

	CREATE TABLE #stt_deductions
	   (
		  idtimecard_deduction  BIGINT,
		  idTimecard_header  BIGINT,
		  idpay_sheet  BIGINT,
		  idinvoice_group  BIGINT,
		  idPay_Card  BIGINT,
		  idBatch  BIGINT,
		  idInvoice  BIGINT,
		  Batch_Type  VARCHAR(15),
		  invoice_num  VARCHAR(10),
		  iddeduction_type  BIGINT,
		  is_dga_ee_pension  SMALLINT,
		  deduction_date  DATE,
		  pay_sheet_pay_date  DATE,
		  deduction_type  VARCHAR(50),
		  deduction_description  VARCHAR(50),
		  deduction_short_description  VARCHAR(50),
		  deduction_class   VARCHAR(50),
		  deduction_amount  DECIMAL(18,2),
		  deduction_calculated_on  DECIMAL(18,2),
		  idunionlocal  BIGINT,
		  union_id  VARCHAR(20),
		  union_description  VARCHAR(255),
		  idcontract  BIGINT,
		  contract_name  VARCHAR(128),
		  contract_description  VARCHAR(255),
		  contract_type  VARCHAR(20),
		  occ_code  VARCHAR(20),
		  occ_description  VARCHAR(128),
		  idproject_employee  BIGINT,
		  ideor_employee  BIGINT,
		  eor_employee_last_name  VARCHAR(45),
		  eor_employee_first_name  VARCHAR(45),
		  eor_employee_middle_initial  VARCHAR(2),
		  eor_employee_ssn  VARCHAR(10),
		  am_employee_num  VARCHAR(15),
		  ideor  BIGINT,
		  eor_corp_code  VARCHAR(8),
		  eor_corp_name  VARCHAR(45),
		  idoffice  BIGINT,
		  process_center_name  VARCHAR(45),
		  idclient  BIGINT,
		  client_name  VARCHAR(100),
		  idproject  BIGINT,
		  Proj_Name  VARCHAR(45),
		  job_number  VARCHAR(20),
		  is_checks_printed  SMALLINT,
		  is_sent_to_accounting  SMALLINT,
		  idclient_prod_job_num  BIGINT,
		  prod_job_num  VARCHAR(15),
		  prod_job_description  VARCHAR(60)
	   )

   CREATE TABLE #tResult
   (
      record_type  VARCHAR(50),
      idpay_card_gross_related  BIGINT,
      po_number  VARCHAR(20),
      tk1_val  VARCHAR(20),
      tk1_val_fringe  VARCHAR(20),
      cost_code  VARCHAR(250),
      employee_name  VARCHAR(250),
      check_date  DATE,
      social_security  VARCHAR(15),
      formatted_social_security  VARCHAR(15),
      transaction_amount  DECIMAL(18,2) DEFAULT 0,
      check_number  INT,
      invoice_number  VARCHAR(255),
      invoice_date  DATE,
      idscheduleoccupation  BIGINT,
      occupation  VARCHAR(250),
      employee_address1  VARCHAR(40),
      employee_address2  VARCHAR(40),
      employee_city  VARCHAR(30),
      employee_state  VARCHAR(2),
      employee_zip  VARCHAR(10),
      idcost_group  BIGINT,
      idcat_type  BIGINT,
      idfee_type  BIGINT,
      overhead_type_description  VARCHAR(250),
      fringe_description  VARCHAR(250),
      Proj_Name  VARCHAR(255),
      cpj_description  VARCHAR(250)
   )

   CREATE TABLE #tExport
   (
      rec_id  BIGINT IDENTITY NOT NULL,
      record_order  INT,
      data_record  VARCHAR(1000),
      social_security  VARCHAR(15),
      employee_name  VARCHAR(250),
      overhead_type_description  VARCHAR(250),
      Proj_Name  VARCHAR(255),
      cpj_description  VARCHAR(250),
      PRIMARY KEY(rec_id)
   )
    CREATE TABLE #tWorking
   (
      recid  BIGINT IDENTITY NOT NULL,
      ideor  BIGINT,
      record_type  VARCHAR(50),
      idpay_card_gross  BIGINT,
      idpay_card_gross_related  BIGINT,
      idpay_card  BIGINT,
      idInvoice  BIGINT,
      idtimecard_billing  BIGINT,
      idtimecard_header  BIGINT,
      idtimecard_day  BIGINT,
      idpay_sheet  BIGINT,
      idtc_fringe  BIGINT,
      idinvoice_group  BIGINT,
      idBatch  BIGINT,
      idbatch_billing  BIGINT,
      idEor_employee  BIGINT,
      invoice_number  VARCHAR(255),
      idClient  BIGINT,
      client_name  VARCHAR(100),
      client_cost_code_label  VARCHAR(50),
      project_name  VARCHAR(45),
      idProject  VARCHAR(255),
      invoice_date  DATE,
      work_date  DATE,
      original_work_date  DATE,
      idcost_code  BIGINT,
      idCost_group  BIGINT,
      idcat_type  BIGINT,
      idfee_type  BIGINT,
      cost_code  VARCHAR(100),
      tk1_val  VARCHAR(20),
      tk2_val  VARCHAR(20),
      tk3_val  VARCHAR(20),
      tk4_val  VARCHAR(20),
      tk5_val  VARCHAR(20),
      tk6_val  VARCHAR(20),
      tk7_val  VARCHAR(20),
      tk8_val  VARCHAR(20),
      tk9_val  VARCHAR(20),
      tk10_val  VARCHAR(20),
      tk1_val_fringe  VARCHAR(20),
      idscheduleoccupation  VARCHAR(15),
      occupation  VARCHAR(50),
      idunionlocal  BIGINT,
      union_name  VARCHAR(50),
      is_corp  SMALLINT,
      employee_first_name  VARCHAR(45),
      employee_last_name  VARCHAR(45),
      employee_middle_initial  VARCHAR(2),
      employee_name  VARCHAR(100),
      social_security  VARCHAR(15),
      formatted_social_security  VARCHAR(15),
      masked_social_security  VARCHAR(15),
      idPay_type  BIGINT,
      pay_type  VARCHAR(20),
      is_regular_pay  SMALLINT,
      is_ot_pay  SMALLINT,
      rate  DECIMAL(20,6),
      regular_unit  DECIMAL(18,2) DEFAULT 0,
      regular_amount  DECIMAL(18,2) DEFAULT 0,
      overtime_unit  DECIMAL(18,2) DEFAULT 0,
      overtime_amount  DECIMAL(18,2) DEFAULT 0,
      other_unit  DECIMAL(18,2) DEFAULT 0,
      other_amount  DECIMAL(18,2) DEFAULT 0,
      reimbursable_unit  DECIMAL(18,2) DEFAULT 0,
      reimbursable_amount  DECIMAL(18,2) DEFAULT 0,
      earnings_units  DECIMAL(18,2) DEFAULT 0,
      earnings_amount  DECIMAL(18,2) DEFAULT 0,
      billing_amount  DECIMAL(18,2) DEFAULT 0,
      fringe_amount  DECIMAL(18,2) DEFAULT 0,
      transaction_amount  DECIMAL(18,2) DEFAULT 0,
      fica  DECIMAL(18,2) DEFAULT 0,
      medicare  DECIMAL(18,2) DEFAULT 0,
      fui  DECIMAL(18,2) DEFAULT 0,
      sui  DECIMAL(18,2) DEFAULT 0,
      wc  DECIMAL(18,2) DEFAULT 0,
      other_tax  DECIMAL(18,2) DEFAULT 0,
      phw  DECIMAL(18,2) DEFAULT 0,
      vacation  DECIMAL(18,2) DEFAULT 0,
      vacation_paid  DECIMAL(18,2) DEFAULT 0,
      holiday  DECIMAL(18,2) DEFAULT 0,
      holiday_paid  DECIMAL(18,2) DEFAULT 0,
      other2  DECIMAL(18,2) DEFAULT 0,
      handling_fee  DECIMAL(18,2) DEFAULT 0,
      cattype  VARCHAR(10),
      catdesc  VARCHAR(40),
      po_number  VARCHAR(20),
      custprdno  VARCHAR(20),
      prddesc  VARCHAR(40),
      costdesc  VARCHAR(40),
      empyco  VARCHAR(40),
      fedid  VARCHAR(11),
      process_center_name  VARCHAR(50),
      pc_addr_line_1  VARCHAR(50),
      pc_addr_line_2  VARCHAR(50),
      pc_addr_city  VARCHAR(50),
      pc_addr_state  VARCHAR(50),
      pc_addr_zip  VARCHAR(50),
      pc_country  VARCHAR(50),
      pc_phone  VARCHAR(50),
      amount_paid  DECIMAL(18,2),
      check_number  INT,
      check_date  DATE,
      check_week_ending_date  DATE,
      employee_address1  VARCHAR(40),
      employee_address2  VARCHAR(40),
      employee_city  VARCHAR(30),
      employee_state  VARCHAR(2),
      employee_zip  VARCHAR(10),
      week_ending_date  DATE,
      tax_rebate  DECIMAL(18,2),
      fringe_code  VARCHAR(100),
      is_standard_earnings_flag  SMALLINT,
      idoverhead_type  BIGINT,
      overhead_type  VARCHAR(10),
      overhead_type_description  VARCHAR(40),
      PRIMARY KEY(recid)
   )

  
  
   CREATE TABLE #stt_taxes
   (
      idps_eor_tax  BIGINT,
      idpay_card_void  BIGINT,
      idpay_sheet  BIGINT,
      idinvoice_group  BIGINT,
      pay_sheet_pay_date  DATE,
      pay_year  INT,
      pay_year_month  INT,
      pay_period_d  INT,
      pay_period_w  INT,
      pay_period_bw  INT,
      pay_period_sm  INT,
      pay_period_q  INT,
      pay_period_sa  INT,
      idtax_type  BIGINT,
      tax_type  VARCHAR(50),
      tax_type_description  VARCHAR(255),
      tax_type_state  VARCHAR(2),
      tax_type_is_employer  SMALLINT,
      tax_type_is_fed  SMALLINT,
      tax_type_is_state  SMALLINT,
      tax_type_is_local  SMALLINT,
      tax_amount  DECIMAL(18,2),
      er_fica  DECIMAL(18,2),
      er_medicare  DECIMAL(18,2),
      ee_fica  DECIMAL(18,2),
      ee_medicare  DECIMAL(18,2),
      er_futa  DECIMAL(18,2),
      er_suta  DECIMAL(18,2),
      ee_futa  DECIMAL(18,2),
      ee_suta  DECIMAL(18,2),
      ee_wc  DECIMAL(18,2),
      idproject_employee  BIGINT,
      ideor_employee  BIGINT,
      eor_employee_last_name  VARCHAR(45),
      eor_employee_first_name  VARCHAR(45),
      eor_employee_middle_initial  VARCHAR(2),
      eor_employee_ssn  VARCHAR(10),
      ideor  BIGINT,
      eor_corp_code  VARCHAR(8),
      eor_corp_name  VARCHAR(45),
      idoffice  BIGINT,
      process_center_name  VARCHAR(45),
      idclient  BIGINT,
      client_name  VARCHAR(100),
      idproject  BIGINT,
      proj_name  VARCHAR(45),
      job_number  VARCHAR(20),
      is_checks_printed  SMALLINT,
      is_sent_to_accounting  SMALLINT,
      check_number  BIGINT
   )
	
-- We need this here because when running report, crystal does a database verify
-- with all NULL parameters and it takes a long time if this code isn't here
   IF @P_Eor_Id IS NULL
   BEGIN
      SELECT   data_record FROM #tExport ORDER BY record_order,rec_id
      RETURN
   END


   IF UPPER(@P_Rpt_Format) = 'CSV'
      SET @SWGV_field_delimiter =','
ELSE
   
   SET @SWGV_field_delimiter =CHAR(9); 
   --SET @SWGV_field_delimiter =SPACE(4); 
   --SET @SWGV_field_delimiter ='\t'

   SET @SWGV_username =(SELECT	CONCAT(ISNULL(first_Name,''),' ',ISNULL(last_name,''))
   FROM CapsPay.sys_security_user WHERE Is_Deleted = 0 AND Security_user_Id = @P_User_Id)
					
   EXECUTE CapsPay.rp_stt_cost_code_export_v4 NULL,NULL,NULL,NULL,@P_Invoice_Number_From,@P_Invoice_Number_To,NULL,NULL,NULL,NULL,@P_Eor_Id
   EXECUTE CapsPay.rp_stt_deductions_v4 @P_Eor_Id,NULL,NULL,NULL,NULL,@P_Invoice_Number_From,@P_Invoice_Number_To,NULL,NULL,NULL,NULL,
   NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,
   NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
-- results go into -> stt_deductions
/*   2014-12-18: Ticket 3743 add project name and client production job name to temporary tables for output later  */
   ALTER TABLE #tWorking 
   ADD fringe_description  VARCHAR(255),
   Proj_Name  VARCHAR(255), 
   idclient_prod_job_num  BIGINT,
   prod_job_num  VARCHAR(15), 
   cpj_description VARCHAR(250)
   
   UPDATE #tWorking  SET employee_name = CONCAT(employee_first_name, ' ',employee_last_name)
   

   
   SELECT t.recid,
	t.idpay_card_gross,
	t.idpay_card_gross_related,
	pcg.idclient_prod_job_num,
	cpj.prod_job_num,
	cpj.description AS cpj_description
   INTO #t_cpjn 
--   FROM pc_pay_card_gross pcg
   FROM CapsPay.tc_timecard_card_gross pcg
   JOIN #tWorking t ON pcg.idpay_card_gross = COALESCE(t.idpay_card_gross,t.idpay_card_gross_related)
   LEFT JOIN CapsPay.cl_client_prod_job_num cpj ON pcg.client_prod_job_num_id = cpj.client_prod_job_num_id
   
   UPDATE #tWorking SET Proj_Name = p.proj_name FROM #tWorking t
   JOIN CapsPay.cl_project p ON t.Project_Id = p.Project_Id WHERE t.Proj_Name IS NULL
   
   UPDATE #tWorking SET idclient_prod_job_num = c.idclient_prod_job_num,prod_job_num = c.prod_job_num,
   cpj_description = c.cpj_description FROM #tWorking t JOIN #t_cpjn c ON t.recid = c.recid
   

   
   SELECT DISTINCT t.tk1_val_fringe,
	cgd.description AS fringe_description
   INTO #tFringeDescriptions FROM #tWorking t JOIN CapsPay.cc_cost_group_detail cgd ON t.idCost_group = cgd.cost_group_id
   JOIN CapsPay.cc_cost_code cc ON t.tk1_val_fringe = cc.tk1_val
   AND cgd.cost_code_id = cc.cost_code_id;

-- 2015-01-22 : review the following
   UPDATE #tWorking SET fringe_description = f.fringe_description FROM #tWorking w
   JOIN #tFringeDescriptions f ON w.tk1_val_fringe = f.tk1_val_fringe
	
/* 2015-01-22 : changed to the following */
   --UPDATE #tWorking SET fringe_description = cgd.description FROM #tWorking w
   --JOIN cc_cost_group_detail cgd
   --ON w.idcost_code = cgd.idcost_code WHERE w.overhead_type_description NOT IN('WC','SUI','FUI','FICA','MED','HANDLING')

   UPDATE #tWorking SET fringe_description = (Select top 1 cgd.description From CapsPay.cc_cost_group_detail cgd Where w.idcost_code = cgd.cost_code_id)
   FROM #tWorking w
   Where w.overhead_type_description NOT IN('WC','SUI','FUI','FICA','MED','HANDLING')

   INSERT INTO #tResult(record_type,
	idpay_card_gross_related,
	po_number,
	tk1_val,
	tk1_val_fringe,
	cost_code,
	employee_name,
	check_date,
	social_security,
	formatted_social_security,
	transaction_amount,
	check_number,
	invoice_number,
	invoice_date,
	idscheduleoccupation,
	occupation,
	employee_address1,
	employee_address2,
	employee_city,
	employee_state,
	employee_zip,
	idcost_group,
	idcat_type,
	idfee_type,
	overhead_type_description,
	fringe_description,
	Proj_Name,
	cpj_description)
   SELECT
   tWorking.record_type,
	tWorking.idpay_card_gross_related,
	tWorking.po_number,
	tWorking.tk1_val,
	tWorking.tk1_val_fringe,
	tWorking.cost_code,
	tWorking.employee_name,
	tWorking.check_date,
	tWorking.social_security,
	tWorking.formatted_social_security,
	tWorking.transaction_amount,
	tWorking.check_number,
	tWorking.invoice_number,
	tWorking.invoice_date,
	tWorking.idscheduleoccupation,
	tWorking.occupation,
	tWorking.employee_address1,
	tWorking.employee_address2,
	tWorking.employee_city,
	tWorking.employee_state,
	tWorking.employee_zip,
	idcost_group,
	idcat_type,
	idfee_type,
	UPPER(CASE WHEN record_type = 'fringe' THEN fringe_code WHEN record_type = 'billing' THEN overhead_type_description ELSE '' END) AS overhead_type_description,
	tWorking.fringe_description,
	tWorking.Proj_Name,
	tWorking.cpj_description
   FROM #tWorking tWorking

   UPDATE #tResult  SET Proj_Name = REPLACE(Proj_Name,'OVERHEAD - TIME CAPTURE','')
   SELECT
   record_type,
	po_number,
	tk1_val,
	employee_name,
	check_date,
	social_security,
	formatted_social_security,
	SUM(transaction_amount) AS transaction_amount,
	check_number,
	invoice_number,
	occupation,
	employee_address1,
	employee_address2,
	employee_city,
	employee_state,
	employee_zip,
	Proj_Name,
	cpj_description
   INTO #tResultEarnings 
   FROM #tResult
   WHERE record_type = 'Earnings'
   GROUP BY
   record_type,po_number,tk1_val,employee_name,check_date,social_security,
   formatted_social_security,check_number,invoice_number,occupation,employee_address1,
   employee_address2,employee_city,employee_state,employee_zip,
   Proj_Name,cpj_description

-- If there are no earnings records, then it is a batch fee only billing and we must create a "dummy employee" earnings record using fringe record info
--
   SET @SWGV_earnings_record_count =(SELECT COUNT(*) FROM #tResult WHERE record_type = 'Earnings')
   IF @SWGV_earnings_record_count < 1
      INSERT INTO #tResultEarnings(record_type,
		po_number,
		tk1_val,
		employee_name,
		check_date,
		social_security,
		formatted_social_security,
		transaction_amount,
		check_number,
		invoice_number,
		occupation,
		employee_address1,
		employee_address2,
		employee_city,
		employee_state,
		employee_zip,
		Proj_Name,
		cpj_description)
      SELECT
      'Earnings' AS record_type,
		po_number,
		'001' AS tk1_val,
		'EMPLOYEE, TEST' AS employee_name,
		COALESCE(MAX(check_date),MAX(invoice_date)) AS check_date,
		'123456789' AS social_security,
		'123-45-6789' AS formatted_social_security,
		0 AS transaction_amount,
		NULL AS check_number,
		invoice_number,
		'EARNINGS' AS occupation,
		'' AS employee_address1,
		'' AS employee_address2,
		'' AS employee_city,
		'' AS employee_state,
		'' AS employee_zip,
		Proj_Name,
		cpj_description
      FROM #tResult
      WHERE ISNULL(record_type,'') <> 'Earnings'
      GROUP BY
      po_number,invoice_number,Proj_Name,cpj_description

-- 	overhead_type_description,


 SELECT
   po_number,
	tk1_val_fringe,
--	overhead_type_description,
	'FRINGES' AS overhead_type_description,
	COALESCE(check_date,invoice_date) AS check_date,
	social_security,
	formatted_social_security,
	SUM(transaction_amount) AS transaction_amount,
	check_number,
	invoice_number,
	'' AS employee_address1,
	'' AS employee_address2,
	'' AS employee_city,
	'' AS employee_state,
	'' AS employee_zip,
	fringe_description,
	Proj_Name,
	cpj_description,
	MAX(overhead_type_description) AS fee_type,
	employee_name
   INTO #tResultFringes FROM #tResult
   WHERE ISNULL(record_type,'') <> 'Earnings'
   AND (#tResult.overhead_type_description  NOT LIKE '%PER DIEM%')
   GROUP BY
   po_number,tk1_val_fringe,COALESCE(check_date,invoice_date),invoice_number,
   fringe_description,Proj_Name,cpj_description,social_security,formatted_social_security,
   overhead_type_description,
   check_number,employee_name;

/*
2015-01-21
*/
   UPDATE #tResultFringes  SET fringe_description = 'OVERHEAD EXPENSES:PAYROLL TAXES' WHERE fringe_description = 'PAYROLL TAXES'
   UPDATE #tResultFringes  SET fringe_description = 'LIABILITIES:CURRENT LIABILITIES:PAYROLL RELATED ITEMS:401 K PLAN',Proj_Name = '',cpj_description = '' WHERE fringe_description = '401K PLAN'
   UPDATE #tResultFringes  SET fringe_description = 'LIABILITIES:CURRENT LIABILITIES:PAYROLL RELATED ITEMS:MEDICAL INSURANCE COLLECTED',Proj_Name = '',cpj_description = ''  WHERE fringe_description = 'MEDICAL INSURANCE COLLECTED'
   TRUNCATE TABLE #tExport


  INSERT INTO #tExport(record_order, data_record)
VALUES(1, Concat('!TRNS',@SWGV_field_delimiter,'TRNSID',@SWGV_field_delimiter,'TRNSTYPE',@SWGV_field_delimiter,'DATE',@SWGV_field_delimiter,'ACCNT',@SWGV_field_delimiter,'NAME',@SWGV_field_delimiter,'CLASS',@SWGV_field_delimiter,'AMOUNT',@SWGV_field_delimiter,'DOCNUM',@SWGV_field_delimiter,'MEMO'))

   INSERT INTO #tExport(record_order, data_record)
VALUES(2, Concat('!SPL',@SWGV_field_delimiter,'SPLID',@SWGV_field_delimiter,'TRNSTYPE',@SWGV_field_delimiter,'DATE',@SWGV_field_delimiter,'ACCNT',@SWGV_field_delimiter,'NAME',@SWGV_field_delimiter,'CLASS',@SWGV_field_delimiter,'AMOUNT',@SWGV_field_delimiter,'DOCNUM',@SWGV_field_delimiter,'MEMO'))

   INSERT INTO #tExport(record_order, data_record)
VALUES(3, '!ENDTRNS')

   INSERT #tExport(record_order, data_record, social_security, employee_name, overhead_type_description, Proj_Name, cpj_description)
   SELECT
   5 AS record_order,
	CONCAT('SPL',@SWGV_field_delimiter,'', @SWGV_field_delimiter,
	'GENERAL JOURNAL',@SWGV_field_delimiter,
	(CASE  WHEN  check_date  IS  NULL  THEN  SPACE(8)  ELSE  FORMAT(check_date,'MM/dd/yy')  END),@SWGV_field_delimiter,
	ISNULL((UPPER(occupation)), ''),@SWGV_field_delimiter,
	ISNULL((Proj_Name),''),@SWGV_field_delimiter,
	ISNULL((cpj_description), ''),@SWGV_field_delimiter,
	ISNULL(CONVERT(VARCHAR,transaction_amount),''),@SWGV_field_delimiter,
	ISNULL(check_number,'000000'),@SWGV_field_delimiter,
	ISNULL((employee_name),''),@SWGV_field_delimiter),
	social_security,
	employee_name,
	dbo.RPAD(ISNULL((UPPER(occupation)),''),30,' ') AS overhead_type_description, Proj_Name, cpj_description
   FROM #tResultEarnings tResult
   ORDER BY invoice_number,Proj_Name,cpj_description,employee_name,check_number


/* 2014-12-04: add per diem deductions to output */
   INSERT #tExport(record_order, data_record, social_security, employee_name, overhead_type_description, Proj_Name, cpj_description)
   SELECT
   5 AS record_order,
	CONCAT('SPL',@SWGV_field_delimiter,'', @SWGV_field_delimiter,
	'GENERAL JOURNAL',@SWGV_field_delimiter,
	(CASE  WHEN  check_date  IS  NULL  THEN  SPACE(8)  ELSE  FORMAT(check_date,'MM/dd/yy')  END),@SWGV_field_delimiter,
	ISNULL((UPPER(occupation)), ''),@SWGV_field_delimiter,
	ISNULL((Proj_Name),''),@SWGV_field_delimiter,
	ISNULL((cpj_description), ''),@SWGV_field_delimiter,
	ISNULL(CONVERT(VARCHAR,transaction_amount),''),@SWGV_field_delimiter,
	ISNULL(check_number,'000000'),@SWGV_field_delimiter,
	ISNULL((employee_name),''),@SWGV_field_delimiter),
	social_security,
	employee_name,
	overhead_type_description, Proj_Name, cpj_description
   FROM #tResult WHERE ISNULL((record_type),'') <> 'Earnings'
   AND (#tResult.overhead_type_description  LIKE '%PER DIEM%')
-- ORDER BY invoice_number, tk1_val_fringe
   ORDER BY invoice_number,Proj_Name,cpj_description,employee_name,check_number,occupation, 
   tk1_val_fringe


   INSERT #tExport(record_order, data_record, overhead_type_description, Proj_Name, cpj_description)
   SELECT
   6 AS record_order,
	CONCAT('SPL',@SWGV_field_delimiter,'', @SWGV_field_delimiter,
	'GENERAL JOURNAL', @SWGV_field_delimiter,
	(CASE  WHEN  check_date  IS  NULL  THEN  SPACE(8)  ELSE  FORMAT(check_date,'MM/dd/yy')  END),@SWGV_field_delimiter,
	ISNULL((UPPER(fringe_description)), ''),@SWGV_field_delimiter,
	--ISNULL((Proj_Name),''),@SWGV_field_delimiter,
	ISNULL('',''),@SWGV_field_delimiter,
	ISNULL('', ''),@SWGV_field_delimiter,
	--ISNULL(CONVERT(VARCHAR,transaction_amount),''),@SWGV_field_delimiter,
	dbo.RPAD(ISNULL(CONVERT(VARCHAR,transaction_amount),''),10,' '),@SWGV_field_delimiter,
	ISNULL(check_number,'000000'),@SWGV_field_delimiter,
	ISNULL(employee_name,'')),
	fringe_description AS overhead_type_description, Proj_Name, cpj_description
   FROM #tResultFringes tResult
-- ORDER BY invoice_number, tk1_val_fringe
   ORDER BY invoice_number,Proj_Name,cpj_description,employee_name,check_number,fringe_description, 
   tk1_val_fringe --,Proj_Name --,cpj_description

  
   INSERT #tExport(record_order, data_record)
VALUES(10, 'ENDTRNS')

-- IF EXISTS(SELECT * FROM dbo.sysobjects WHERE id = object_id(N'#t_total') AND OBJECTPROPERTY(id,N'ISUSERTABLE') = 1)
--      DROP TABLE   #t_total

--SELECT -SUM(tResult.transaction_amount) transaction_amount, 
--	MAX(check_date) check_date, 
--	MIN(invoice_number) invoice_number, 
--	ISNULL('', '') Proj_Name,
--	ISNULL('', '') cpj_description,
--	MIN('') po_number,
--	'DIRECT DEPOSIT' AS memo
-- FROM #tResult 

 -- GROUP BY Proj_Name, cpj_description
 /*
 
CHECKING / SAVINGS ACCOUNTS:UB PAYROLL CHECKING (8871) -159953.81 DIRECT DEPOSIT
CHECKING / SAVINGS ACCOUNTS:UB PAYROLL CHECKING (8871) -1592.62 GARNISHMENT PAYMENT SERVICE
CHECKING / SAVINGS ACCOUNTS:UB PAYROLL CHECKING (8871) -291.72 ELECTRONIC INVOICE PAYMENT
CHECKING / SAVINGS ACCOUNTS:UB PAYROLL CHECKING (8871) -28717.23 NET PAY LIVE CHECKS 
 
 
 */
/* 
DROP TEMPORARY TABLE IF EXISTS t_total;
CREATE TEMPORARY TABLE t_total
SELECT -SUM(tResult.transaction_amount) transaction_amount, 
	MAX(check_date) check_date, 
	MIN(invoice_number) invoice_number, 
	ISNULL('', '') Proj_Name,
	ISNULL('', '') cpj_description,
	MIN('') po_number,
	'DIRECT DEPOSIT' AS memo
 FROM tResult ;
 */
 
 
 


   
   SELECT TOP(1) description
   INTO #t_bank FROM(SELECT DISTINCT description
      FROM cc_cost_group_detail JOIN #tResult
      ON cc_cost_group_detail.idcost_group = #tResult.idCost_group
      AND cc_cost_group_detail.description = 'CHECKING / SAVINGS ACCOUNTS:UB PAYROLL CHECKING (8871)') tBank

   EXECUTE rp_stt_payments @SWGV_m_idEor,@SWGV_m_idInvoice_group,@SWGV_m_idInvoice_group,NULL,NULL,
   NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
   ALTER TABLE #stt_payments ADD invoice_number  VARCHAR(100)
   

   
   SELECT DISTINCT #stt_payments.idInvoice_group, NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT pr_invoice.invoice_num)*/ AS invoice_number
   INTO #tmpInvoiceList FROM #stt_payments 
   JOIN CapsPay.pr_invoice ON #stt_payments.idInvoice_group = pr_invoice.Invoice_group_Id
   GROUP BY #stt_payments.idInvoice_group;

   UPDATE #stt_payments SET invoice_number = #tmpInvoiceList.invoice_number FROM #stt_payments
   JOIN #tmpInvoiceList
   ON #stt_payments.idInvoice_group = #tmpInvoiceList.idInvoice_group


   
   SELECT -SUM(payment_amount) transaction_amount,
	MAX(pay_sheet_pay_date) check_date,
	MIN(invoice_number) invoice_number,
	ISNULL('','') Proj_Name,
	ISNULL('','') cpj_description,
	MIN('') po_number,
	CASE payment_type WHEN 'D' THEN dbo.RPAD('DIRECT DEPOSIT',50,' ') ELSE dbo.RPAD('NET PAY LIVE CHECKS',50,' ') END AS memo
   INTO #t_total FROM #stt_payments
   GROUP BY payment_type
   INSERT INTO #t_total
   SELECT -SUM(transaction_amount) transaction_amount,
	MAX(check_date) check_date,
	MIN(invoice_number) invoice_number,
	ISNULL('','') Proj_Name,
	ISNULL('','') cpj_description,
	MIN('') po_number,
	fee_type AS memo
   FROM #tResultFringes GROUP BY fee_type


   
   SELECT * INTO #t_offset FROM #t_total, #t_bank
   
   INSERT #tExport(record_order, data_record, social_security, employee_name, overhead_type_description)
   SELECT
   4 AS record_order,
	CONCAT('TRNS',@SWGV_field_delimiter,'', @SWGV_field_delimiter,
	'GENERAL JOURNAL',@SWGV_field_delimiter,
	(CASE  WHEN  check_date  IS  NULL  THEN  SPACE(8)  ELSE  FORMAT(check_date,'MM/dd/yy')  END),@SWGV_field_delimiter,
	#t_offset.description,@SWGV_field_delimiter,
	ISNULL((#t_offset.Proj_Name),''),@SWGV_field_delimiter,
	ISNULL((#t_offset.cpj_description), ''),@SWGV_field_delimiter,
	ISNULL(CONVERT(VARCHAR,transaction_amount),''),@SWGV_field_delimiter,
	ISNULL(invoice_number,'000000'),@SWGV_field_delimiter,
	ISNULL(CONVERT(VARCHAR,#t_offset.memo),''),@SWGV_field_delimiter),
	NULL,
	NULL,
	NULL AS overhead_type_description
   FROM #t_offset


   SELECT DISTINCT ig.eor_id, ig.Invoice_group_id, inv.invoice_num
   INTO #tmpInv 
   FROM CapsPay.pr_invoice_group ig 
   JOIN CapsPay.pr_invoice inv ON ig.Invoice_group_Id = inv.Invoice_group_id
   AND ig.Is_Deleted = 0
   AND inv.Is_Deleted = 0
   AND inv.invoice_num = @P_Invoice_Number_From
   
   SELECT  TOP(1) @SWGV_m_idEor = ideor
   FROM #tmpInv

   SELECT  TOP(1) @SWGV_m_idInvoice_group = idInvoice_group
   FROM #tmpInv

	
   EXECUTE CapsPay.rp_stt_taxes_v4 @SWGV_m_idEor,@SWGV_m_idInvoice_group,@SWGV_m_idInvoice_group,NULL,NULL,
   NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL
   ALTER TABLE #stt_taxes ADD idcost_group  BIGINT
   ALTER TABLE #stt_taxes ADD idoverhead_type  BIGINT
   ALTER TABLE #stt_taxes ADD idcost_code  BIGINT
   ALTER TABLE #stt_taxes ADD tk1_val  VARCHAR(20)
   ALTER TABLE #stt_taxes ADD cc_description  VARCHAR(120)
   SELECT   @SWGV_m_idoverhead_type = overhead_type_id
   FROM CapsPay.cc_overhead_type ot
   WHERE ot.Is_Deleted = 0
   AND ot.Eor_Id = @SWGV_m_idEor
   AND ot.overhead_type = 'PR'
   
   UPDATE #stt_taxes SET idcost_group = COALESCE(p.idcost_group,c.idcost_group),idoverhead_type = @SWGV_m_idoverhead_type FROM #stt_taxes, cl_client c
   JOIN CapsPay.cl_project p ON c.Client_Id = p.Client_Id
   AND c.Is_Deleted = 0
   AND p.Is_Deleted = 0
   -- AND #stt_taxes.idproject = p.idProject
   UPDATE #stt_taxes  SET cc_description = 'OVERHEAD EXPENSES:PAYROLL TAXES'
  
   SELECT MAX(proj_name) AS proj_name,
	MAX(pay_sheet_pay_date) AS check_date,
	MAX(client_name) AS client_name,
	eor_employee_ssn AS ssn,
	CONCAT(MAX(eor_employee_first_name), ' ',MAX(eor_employee_last_name)) AS ee_name,
	SUM(tax_amount) transaction_amount,
	MAX(cc_description) AS cc_description,
	ISNULL(MAX(check_number),SPACE(20)) AS check_number,
	ISNULL(SPACE(20),SPACE(20)) AS invoice_number,
	NULL AS memo
   INTO #ee_taxes FROM #stt_taxes WHERE tax_type_is_employer = 0
   GROUP BY eor_employee_ssn --,proj_name,pay_sheet_pay_date,client_name,cc_description

INSERT #tExport
	(record_order, data_record, social_security, employee_name, overhead_type_description)
SELECT
	7 AS record_order,
	CONCAT(
	'SPL',@SWGV_field_delimiter,	
	'', @SWGV_field_delimiter,	
	'GENERAL JOURNAL',@SWGV_field_delimiter,	
	(CASE WHEN check_date IS NULL THEN SPACE(8) ELSE FORMAT(check_date,'MM/dd/yy') END),
	@SWGV_field_delimiter,
	cc_description,@SWGV_field_delimiter,
	ISNULL(proj_name,''),@SWGV_field_delimiter,		
	ISNULL(proj_name, ''),@SWGV_field_delimiter,	
	--ISNULL(CONVERT(VARCHAR,transaction_amount),''),@SWGV_field_delimiter,
	dbo.RPAD(ISNULL(CONVERT(VARCHAR,transaction_amount),''),10,' '),			
	COALESCE(check_number,invoice_number, '000000'),@SWGV_field_delimiter,	
	ISNULL(ee_name,''),@SWGV_field_delimiter			
	),
	ssn,
	ee_name,
	cc_description AS overhead_type_description
FROM #ee_taxes
;


INSERT #tExport
	(record_order, data_record, social_security, employee_name, overhead_type_description)
SELECT
	8 AS record_order,
	CONCAT(
	'SPL',@SWGV_field_delimiter,	
	'', @SWGV_field_delimiter,	
	'GENERAL JOURNAL',@SWGV_field_delimiter,	
	(CASE WHEN check_date IS NULL THEN SPACE(8) ELSE FORMAT(check_date,'MM/dd/yy') END),@SWGV_field_delimiter,
	cc_description,@SWGV_field_delimiter,
	ISNULL(proj_name,''),@SWGV_field_delimiter,		
	proj_name,@SWGV_field_delimiter,	
	--ISNULL(CONVERT(VARCHAR,-transaction_amount),''),@SWGV_field_delimiter,
	dbo.RPAD(ISNULL(CONVERT(VARCHAR,-transaction_amount),''),10,' '),				
	COALESCE(check_number,invoice_number, '000000'),@SWGV_field_delimiter,	
	ISNULL(ee_name,''),@SWGV_field_delimiter			
	),
	ssn,
	ee_name,
	cc_description AS overhead_type_description
FROM #ee_taxes


   
   SELECT data_record FROM #tExport ORDER BY record_order,Proj_Name,cpj_description,employee_name,overhead_type_description, 
   rec_id 


  -- Clearing temp table usage.
   IF object_id('tempdb..#tResult') IS NOT NULL
      DROP TABLE   #tResult
   IF object_id('tempdb..#tResultEarnings') IS NOT NULL
      DROP TABLE   #tResultEarnings
   IF object_id('tempdb..#tResultFringes') IS NOT NULL
      DROP TABLE   #tResultFringes
   IF object_id('tempdb..#tExport') IS NOT NULL
      DROP TABLE   #tExport
   IF object_id('tempdb..#tWorking') IS NOT NULL
      DROP TABLE   #tWorking
   IF object_id('tempdb..#stt_payments') IS NOT NULL
      DROP TABLE   #stt_payments
   IF object_id('tempdb..#stt_deductions') IS NOT NULL
      DROP TABLE   #stt_deductions
   IF object_id('tempdb..#ee_taxes') IS NOT NULL
      DROP TABLE   #ee_taxes
   IF object_id('tempdb..#stt_taxes') IS NOT NULL
      DROP TABLE   #stt_taxes
   IF object_id('tempdb..#t_cpjn') IS NOT NULL
      DROP TABLE   #t_cpjn
   IF object_id('tempdb..#tFringeDescriptions') IS NOT NULL
      DROP TABLE   #tFringeDescriptions
   IF object_id('tempdb..#t_bank') IS NOT NULL
      DROP TABLE   #t_bank
   IF object_id('tempdb..#tmpInvoiceList') IS NOT NULL
      DROP TABLE   #tmpInvoiceList
   IF object_id('tempdb..#t_total') IS NOT NULL
      DROP TABLE   #t_total
   IF object_id('tempdb..#t_offset') IS NOT NULL
      DROP TABLE   #t_offset
   IF object_id('tempdb..#tmpInv') IS NOT NULL
      DROP TABLE   #tmpInv
	   --End---
END




GO
GRANT EXECUTE ON  [CapsPay].[rp_cost_code_export_quickbooks4] TO [db_executor]
GO
