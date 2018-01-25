SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_lajitweekly] @P_Invoice_From VARCHAR(50),
	@P_Invoice_To BIGINT,
	@P_Rpt_Fmt VARCHAR(50),
	@P_User_Id BIGINT,
	@P_Eor BIGINT 
AS sproc:
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

--
--Test Case
--
--
--EXEC rp_cost_code_export_lajitweekly
--'1000492281', -- @P_Invoice_From VARCHAR(50),
--'1000492281', -- @P_Invoice_To VARCHAR(50),
--NULL, -- @P_Rpt_Fmt VARCHAR(50),
--6737, -- @P_User_Id BIGINT,
--1  -- @P_Eor BIGINT 

-- --------------------------------------------------------------------------------
   DECLARE @P_Field_Delimiter VARCHAR(8000)
   DECLARE @Username VARCHAR(8000)

   IF object_id('tempdb..#tResult') IS NOT NULL
      DROP TABLE   #tResult
   IF object_id('tempdb..#tResultFinal') IS NOT NULL
      DROP TABLE   #tResultFinal
   IF object_id('tempdb..#tResultTemp') IS NOT NULL
      DROP TABLE   #tResultTemp
   IF object_id('tempdb..#tExport') IS NOT NULL
      DROP TABLE   #tExport
	 IF object_id('tempdb..#tWorking') IS NOT NULL
      DROP TABLE   #tWorking

   CREATE TABLE #tResult
   (
      record_type  VARCHAR(50),
      invoice_number  VARCHAR(255),
      invoice_date  DATE,
      work_date  DATE,
      pono  VARCHAR(20),
      cattype  VARCHAR(10),
      tk1_val  VARCHAR(15),
      tk2_val  VARCHAR(15),
      tk3_val  VARCHAR(15),
      tk4_val  VARCHAR(15),
      tk5_val  VARCHAR(15),
      tk6_val  VARCHAR(15),
      tk7_val  VARCHAR(15),
      tk8_val  VARCHAR(15),
      tk9_val  VARCHAR(15),
      tk10_val  VARCHAR(15),
      tk1_val_fringe  VARCHAR(20),
      fringe_code  VARCHAR(100),
      social_security  VARCHAR(15),
      formatted_social_security  VARCHAR(15),
      masked_social_security  VARCHAR(15),
      employee_name  VARCHAR(100),
      earnings_units  DECIMAL(18,2) DEFAULT 0,
      rate  DECIMAL(20,6),
      transaction_amount  DECIMAL(18,2),
      overtime_amount  DECIMAL(18,2) DEFAULT 0,
      earnings_amount  DECIMAL(18,2) DEFAULT 0,
      check_number  INT,
      check_date  DATE,
      employee_address1  VARCHAR(40),
      employee_address2  VARCHAR(40),
      employee_city  VARCHAR(30),
      employee_state  VARCHAR(2),
      employee_zip  VARCHAR(10),
      fica  DECIMAL(18,2) DEFAULT 0,
      medicare  DECIMAL(18,2) DEFAULT 0,
      fui  DECIMAL(18,2) DEFAULT 0,
      sui  DECIMAL(18,2) DEFAULT 0,
      wc  DECIMAL(18,2) DEFAULT 0,
      handling_fee  DECIMAL(18,2) DEFAULT 0,
      phw  DECIMAL(18,2) DEFAULT 0,
      week_ending_date  DATE,
      check_week_ending_date  DATE
   )
   CREATE TABLE #tWorking
(
	recid BIGINT IDENTITY NOT NULL,
	ideor BIGINT,
	record_type VARCHAR(50),
	idpay_card_gross BIGINT,
	idpay_card_gross_related BIGINT,
	idpay_card BIGINT,
	idinvoice BIGINT,
	idtimecard_billing BIGINT,
	idtimecard_header BIGINT,
	idtimecard_day BIGINT,
	idpay_sheet BIGINT,
	idtc_fringe BIGINT,
	idinvoice_group BIGINT,
	idbatch BIGINT,
	idbatch_billing BIGINT,
	ideor_employee BIGINT,
	invoice_number VARCHAR(255),
	idclient BIGINT,
	client_name VARCHAR(100),
	client_cost_code_label VARCHAR(50),
	project_name VARCHAR(45),
	idproject VARCHAR(255),
	invoice_date DATE,
	work_date DATE,
	original_work_date DATE,
	idcost_code BIGINT,
	idcost_group BIGINT,
	idcat_type BIGINT,
	idfee_type BIGINT,
	cost_code VARCHAR(100),
	tk1_val VARCHAR(15),
	tk2_val VARCHAR(15),
	tk3_val VARCHAR(15),
	tk4_val VARCHAR(15),
	tk5_val VARCHAR(15),
	tk6_val VARCHAR(15),
	tk7_val VARCHAR(15),
	tk8_val VARCHAR(15),
	tk9_val VARCHAR(15),
	tk10_val VARCHAR(15),	
	tk1_val_fringe VARCHAR(20),
	idscheduleoccupation VARCHAR(15),		
	occupation VARCHAR(50),
	idunionlocal BIGINT,	
	union_name VARCHAR(50),
	is_corp TINYINT,
	employee_first_name VARCHAR(45),
	employee_last_name VARCHAR(45),
	employee_middle_initial VARCHAR(2),
	employee_name VARCHAR(100),
	social_security VARCHAR(15),
	formatted_social_security VARCHAR(15),
	masked_social_security VARCHAR(15),
	idpay_type BIGINT,
	pay_type VARCHAR(20),
	is_regular_pay TINYINT,
	is_ot_pay TINYINT,
	rate DECIMAL(20,6),
	regular_unit DECIMAL(18,2) DEFAULT 0,
	regular_amount DECIMAL(18,2) DEFAULT 0,
	overtime_unit DECIMAL(18,2) DEFAULT 0,
	overtime_amount DECIMAL(18,2) DEFAULT 0,
	other_unit DECIMAL(18,2) DEFAULT 0,
	other_amount DECIMAL(18,2) DEFAULT 0,
	reimbursable_unit DECIMAL(18,2) DEFAULT 0,
	reimbursable_amount DECIMAL(18,2) DEFAULT 0,
	earnings_units DECIMAL(18,2) DEFAULT 0,
	earnings_amount DECIMAL(18,2) DEFAULT 0,
	billing_amount DECIMAL(18,2) DEFAULT 0,
	fringe_amount DECIMAL(18,2) DEFAULT 0,
	transaction_amount DECIMAL(18,2) DEFAULT 0,
	fica DECIMAL(18,2) DEFAULT 0,
	medicare DECIMAL(18,2) DEFAULT 0,
	fui DECIMAL(18,2) DEFAULT 0,
	sui DECIMAL(18,2) DEFAULT 0,
	wc DECIMAL(18,2) DEFAULT 0,
	other_tax DECIMAL(18,2) DEFAULT 0,
	phw DECIMAL(18,2) DEFAULT 0,
	vacation DECIMAL(18,2) DEFAULT 0,
	vacation_paid DECIMAL(18,2) DEFAULT 0,
	holiday DECIMAL(18,2) DEFAULT 0,
	holiday_paid DECIMAL(18,2) DEFAULT 0,
	other2 DECIMAL(18,2) DEFAULT 0,
	handling_fee DECIMAL(18,2) DEFAULT 0,
	cattype VARCHAR(10),
	catdesc VARCHAR(40),
	po_number VARCHAR(20),
	custprdno VARCHAR(20),
	prddesc VARCHAR(40),
	costdesc VARCHAR(40),
	empyco VARCHAR(40),
	fedid VARCHAR(11),	
	process_center_name VARCHAR(50),
	pc_addr_line_1 VARCHAR(50),
	pc_addr_line_2 VARCHAR(50),
	pc_addr_city VARCHAR(50),
	pc_addr_state VARCHAR(50),
	pc_addr_zip VARCHAR(50),
	pc_country VARCHAR(50),
	pc_phone VARCHAR(50),
	amount_paid DECIMAL(18,2),
	check_number INT,
	check_date DATE,
	check_week_ending_date DATE,
	employee_address1 VARCHAR(40),
	employee_address2 VARCHAR(40),
	employee_city VARCHAR(30),
	employee_state VARCHAR(2),
	employee_zip VARCHAR(10),
	week_ending_date DATE,
	tax_rebate DECIMAL(18,2),
	fringe_code VARCHAR(100),
	is_standard_earnings_flag TINYINT,
	idoverhead_type BIGINT,
	overhead_type VARCHAR(10),
	overhead_type_description VARCHAR(40),
	PRIMARY KEY (recid)
)

-- We need this here because when running report, crystal does a database verify
-- with all NULL parameters and it takes a long time if this code isn't here
   --IF @P_Eor IS NULL
   --BEGIN
   --   SELECT   data_record FROM #tExport ORDER BY record_order,rec_id
   --   RETURN
   --END


   IF UPPER(@P_Rpt_Fmt) = 'CSV'
      SET @P_Field_Delimiter ='|'
ELSE
   SET @P_Field_Delimiter = ''


   SET @Username = (SELECT	CONCAT(ISNULL(first_Name,''),' ',ISNULL(last_name,''))
   FROM CapsPay.Sys_Security_User WHERE Is_Deleted = 0 AND Security_User_Id = @P_User_Id) 
					
   EXECUTE CapsPay.rp_stt_cost_code_export NULL,NULL,NULL,NULL,@P_Invoice_From,@P_Invoice_To,NULL,NULL,NULL,NULL,@P_Eor
	
   CREATE TABLE #tExport
   (
      rec_id  BIGINT IDENTITY NOT NULL,
      record_order  INT,
      data_record  VARCHAR(1000),
      PRIMARY KEY(rec_id)
   )
   INSERT INTO #tResult(record_type,
	invoice_number,
	invoice_date,
	work_date,
	pono,
	cattype,
	tk1_val,
	tk2_val,
	tk3_val,
	tk4_val,
	tk5_val,
	tk6_val,
	tk7_val,
	tk8_val,
	tk9_val,
	tk10_val,
	tk1_val_fringe,
	fringe_code,
	social_security,
	formatted_social_security,
	masked_social_security,
	employee_name,
	earnings_units,
	rate,
	transaction_amount,
	overtime_amount,
	earnings_amount,
	check_number,
	check_date,
	employee_address1,
	employee_address2,
	employee_city,
	employee_state,
	employee_zip,
	fica,
	medicare,
	fui,
	sui,
	wc,
	handling_fee,
	phw,
	week_ending_date,
	check_week_ending_date)
   SELECT
   record_type,
	invoice_number,
	invoice_date,
	work_date,
	po_number,
	cattype,
	tk1_val,
	tk2_val,
	tk3_val,
	tk4_val,
	tk5_val,
	tk6_val,
	tk7_val,
	tk8_val,
	tk9_val,
	tk10_val,
	tk1_val_fringe,
	fringe_code,
	social_security,
	formatted_social_security,
	masked_social_security,
	employee_name,
 	(CASE WHEN is_standard_earnings_flag = 1 THEN ISNULL(earnings_units,0) ELSE 0 END) AS earnings_units,
 	(CASE WHEN is_standard_earnings_flag = 1 THEN rate ELSE 0 END) AS rate,
	ISNULL(transaction_amount,0) AS transaction_amount,
	ISNULL(overtime_amount,0) AS overtime_amount,
	ISNULL((CASE WHEN record_type = 'Earnings' THEN transaction_amount ELSE 0 END),0) AS earnings_amount,
	check_number,
	check_date,
	employee_address1,
	employee_address2,
	employee_city,
	employee_state,
	employee_zip,
	ISNULL(fica,0) AS fica,
	ISNULL(medicare,0) AS medicare,
	ISNULL(fui,0) AS fui,
	ISNULL(sui,0) AS sui,
	ISNULL(wc,0) AS wc,
	ISNULL(handling_fee,0) AS phw,
	ISNULL(phw,0) AS phw,
	week_ending_date,
	check_week_ending_date
   FROM #tWorking

   SELECT
   invoice_number,
	work_date,
	pono,
	cattype,
	tk1_val,
	tk2_val,
	tk3_val,
	tk4_val,
	tk5_val,
	tk6_val,
	tk7_val,
	tk8_val,
	tk9_val,
	tk10_val,
	social_security,
	formatted_social_security,
	masked_social_security,
	employee_name,
	SUM(earnings_units) AS earnings_units,
	rate,
	SUM(overtime_amount) AS overtime_amount,
	SUM(earnings_amount) AS earnings_amount,
	check_number,
	check_date,
	employee_address1,
	employee_address2,
	employee_city,
	employee_state,
	employee_zip,
	SUM(fica) AS fica,
	SUM(medicare) AS medicare,
	SUM(fui) AS fui,
	SUM(sui) AS sui,
	SUM(wc) AS wc,
	SUM(handling_fee) AS handling_fee,
	SUM(phw) AS phw,
	week_ending_date,
	check_week_ending_date
   INTO #tResultTemp FROM #tResult
   GROUP BY
   invoice_number,work_date,pono,cattype,tk1_val,tk2_val,tk3_val,tk4_val,
   tk5_val,tk6_val,tk7_val,tk8_val,tk9_val,tk10_val,social_security,formatted_social_security,
   masked_social_security,employee_name,rate,check_number,
   check_date,employee_address1,employee_address2,employee_city,employee_state,
   employee_zip,week_ending_date,check_week_ending_date

   SELECT
   #tResultTemp.invoice_number,
  #tResultTemp.week_ending_date,
  #tResultTemp.pono,
  #tResultTemp.cattype,
  #tResultTemp.tk1_val,
  #tResultTemp.formatted_social_security,
  #tResultTemp.employee_name,
  SUM(#tResultTemp.earnings_units) AS earnings_units,
  SUM(#tResultTemp.rate) AS rate,
  SUM(#tResultTemp.overtime_amount) AS overtime_amount,
  SUM(#tResultTemp.earnings_amount) AS earnings_amount,
  #tResultTemp.check_number,
  #tResultTemp.check_date,
  #tResultTemp.employee_address1,
  #tResultTemp.employee_address2,
  #tResultTemp.employee_city,
  #tResultTemp.employee_state,
  #tResultTemp.employee_zip,
  SUM(#tResultTemp.fica) AS fica,
  SUM(medicare) AS medicare,
  SUM(#tResultTemp.fui) AS fui,
  SUM(#tResultTemp.sui) AS sui,
  SUM(#tResultTemp.wc) AS wc,
  SUM(#tResultTemp.handling_fee) AS handling_fee,
  SUM(phw) AS phw,
  MAX(#tResultTemp.tk2_val) AS tk2_val,
  MAX(#tResultTemp.tk3_val) AS tk3_val,
  MAX(#tResultTemp.tk4_val) AS tk4_val,
  MAX(#tResultTemp.tk5_val) AS tk5_val,
  MAX(#tResultTemp.tk6_val) AS tk6_val,
  MAX(#tResultTemp.tk7_val) AS tk7_val,
  MAX(#tResultTemp.tk8_val) AS tk8_val,
  MAX(#tResultTemp.tk9_val) AS tk9_val,
  MAX(#tResultTemp.tk10_val) AS tk10_val
   INTO #tResultFinal FROM
   #tResultTemp
   GROUP BY #tResultTemp.invoice_number,#tResultTemp.week_ending_date,#tResultTemp.pono,
   #tResultTemp.cattype,#tResultTemp.tk1_val,#tResultTemp.formatted_social_security,
   #tResultTemp.employee_name,#tResultTemp.check_number,
   #tResultTemp.check_date,#tResultTemp.employee_address1,#tResultTemp.employee_address2,
   #tResultTemp.employee_city,#tResultTemp.employee_state,
   #tResultTemp.employee_zip,#tResultTemp.phw

   ORDER BY #tResultTemp.invoice_number,#tResultTemp.formatted_social_security,--#tResultTemp.work_date,
   #tResultTemp.cattype 
  
   INSERT #tExport(record_order, data_record)
   SELECT
   1 AS record_order,
   CONCAT(
	LEFT(ISNULL(#tResultFinal.invoice_number,'') + REPLICATE(' ',10),10),@P_Field_Delimiter,
	(CASE  WHEN  #tResultFinal.week_ending_date  IS  NULL  THEN  SPACE(8)  ELSE  FORMAT(#tResultFinal.week_ending_date,'MMddyyyy')  END),@P_Field_Delimiter,
	LEFT(ISNULL(#tResultFinal.pono,'') + REPLICATE(' ',10),10),@P_Field_Delimiter,
	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.cattype),'') + REPLICATE(' ',10),10),@P_Field_Delimiter,
 	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.tk1_val),'') + REPLICATE(' ',6),6),@P_Field_Delimiter,
	

	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.formatted_social_security),'') + REPLICATE(' ',11),11),@P_Field_Delimiter,
  	LEFT((CASE  WHEN  #tResultFinal.week_ending_date  IS  NULL  THEN  'WE0000-'  ELSE  CONCAT('WE',FORMAT(#tResultFinal.week_ending_date,'MMdd'),'-' ) END) + REPLICATE(' ',7),7),
	LEFT(ISNULL(#tResultFinal.employee_name,'') + REPLICATE(' ',18),18),@P_Field_Delimiter,
	LEFT('0' + REPLICATE(' ',6),6),@P_Field_Delimiter, 


	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.earnings_units),'') + REPLICATE(' ',6),6),@P_Field_Delimiter,
	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.rate),'') + REPLICATE(' ',9),9),@P_Field_Delimiter, 
	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.overtime_amount),'0') + REPLICATE(' ',9),9),@P_Field_Delimiter,
	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.earnings_amount),'0') + REPLICATE(' ',9),9),@P_Field_Delimiter,

	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.check_number),'') + REPLICATE(' ',10),10),@P_Field_Delimiter, 

	(CASE  WHEN  #tResultFinal.check_date  IS  NULL  THEN  SPACE(8)  ELSE  FORMAT(#tResultFinal.check_date,'MMddyyyy')  END),@P_Field_Delimiter,
	
	LEFT(ISNULL(#tResultFinal.employee_address1,'') + REPLICATE(' ',50),50),@P_Field_Delimiter, 
	LEFT(ISNULL(#tResultFinal.employee_address2,'') + REPLICATE(' ',50),50),@P_Field_Delimiter, 
	LEFT(ISNULL(#tResultFinal.employee_city,'') + REPLICATE(' ',50),50),@P_Field_Delimiter,
	LEFT(ISNULL(#tResultFinal.employee_state,'') + REPLICATE(' ',2),2),@P_Field_Delimiter, 
	LEFT(ISNULL(#tResultFinal.employee_zip,'') + REPLICATE(' ',16),16),@P_Field_Delimiter,

	SPACE(20),@P_Field_Delimiter,

	LEFT(CONVERT(VARCHAR,CAST(ISNULL(#tResultFinal.fica,'0')+ISNULL(#tResultFinal.medicare,'0')  AS  DECIMAL(18,2))) + REPLICATE(' ',10),10),@P_Field_Delimiter,

	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.fui),'0.00') + REPLICATE(' ',10),10),@P_Field_Delimiter, 
	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.sui),'0.00') + REPLICATE(' ',10),10),@P_Field_Delimiter, 
	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.wc),'0.00') + REPLICATE(' ',10),10),@P_Field_Delimiter,  
	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.handling_fee),'0.00') + REPLICATE(' ',10),10),@P_Field_Delimiter, 
		 
	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.phw),'0.00') + REPLICATE(' ',10),10),@P_Field_Delimiter, 
	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.phw),'0.00') + REPLICATE(' ',10),10),@P_Field_Delimiter, 
	LEFT(ISNULL(CONVERT(VARCHAR,#tResultFinal.phw),'0.00') + REPLICATE(' ',10),10),@P_Field_Delimiter, 


	LEFT(ISNULL(NULL,'0.00') + REPLICATE(' ',10),10),@P_Field_Delimiter,
	LEFT(ISNULL(NULL,'0.00') + REPLICATE(' ',10),10),@P_Field_Delimiter,
	
	
	SPACE(15),@P_Field_Delimiter,
	LEFT(ISNULL('E','') + REPLICATE(' ',1),1),@P_Field_Delimiter, 

	(CASE  WHEN  #tResultFinal.week_ending_date  IS  NULL  THEN  SPACE(8)  ELSE  FORMAT(#tResultFinal.week_ending_date,'MMddyyyy')  END),@P_Field_Delimiter,

	LEFT(ISNULL(#tResultFinal.tk1_val,'') + REPLICATE(' ',15),15),@P_Field_Delimiter, 
	LEFT(ISNULL(#tResultFinal.tk2_val,'') + REPLICATE(' ',15),15),@P_Field_Delimiter, 
	LEFT(ISNULL(#tResultFinal.tk3_val,'') + REPLICATE(' ',15),15),@P_Field_Delimiter, 
	LEFT(ISNULL(#tResultFinal.tk4_val,'') + REPLICATE(' ',15),15),@P_Field_Delimiter, 
	LEFT(ISNULL(#tResultFinal.tk5_val,'') + REPLICATE(' ',15),15),@P_Field_Delimiter, 
	LEFT(ISNULL(#tResultFinal.tk6_val,'') + REPLICATE(' ',6),6),@P_Field_Delimiter,   
	LEFT(ISNULL(#tResultFinal.tk7_val,'') + REPLICATE(' ',6),6),@P_Field_Delimiter,   
	LEFT(ISNULL(#tResultFinal.tk8_val,'') + REPLICATE(' ',6),6),@P_Field_Delimiter,   
	LEFT(ISNULL(#tResultFinal.tk9_val,'') + REPLICATE(' ',6),6),@P_Field_Delimiter,   
	LEFT(ISNULL(#tResultFinal.tk10_val,'') + REPLICATE(' ',10),10),@P_Field_Delimiter,
	'' ) 
   FROM #tResultFinal
   WHERE #tResultFinal.earnings_amount != 0
   ORDER BY #tResultFinal.invoice_number,#tResultFinal.formatted_social_security,#tResultFinal.week_ending_date, 
   #tResultFinal.cattype

   IF object_id('tempdb..#tResultFinal1') IS NOT NULL
      DROP TABLE   #tResultFinal1
   
   SELECT
   #tResult.invoice_number,
	#tResult.week_ending_date,
	#tResult.pono,
	#tResult.cattype,
	#tResult.formatted_social_security,
	#tResult.fringe_code,
	#tResult.employee_name,
	SUM(#tResult.transaction_amount) AS transaction_amount,
	#tResult.invoice_date,
	#tResult.tk1_val_fringe
   INTO #tResultFinal1 FROM #tResult
   WHERE #tResult.record_type IN('Billing','Fringe','BatchBilling')
   GROUP BY #tResult.invoice_number,#tResult.pono,#tResult.cattype,#tResult.tk1_val_fringe, 
   #tResult.formatted_social_security,#tResult.fringe_code,#tResult.employee_name, 
   #tResult.invoice_date,#tResult.week_ending_date,#tResult.check_week_ending_date
   ORDER BY #tResult.invoice_number,#tResult.formatted_social_security,#tResult.fringe_code, 
   #tResult.cattype--,#tResult.tk1_val,#tResult.work_date
   
   INSERT #tExport(record_order, data_record)
   SELECT
   2 AS record_order,
   CONCAT(
	LEFT(ISNULL(#tResultFinal1.invoice_number,'')+ REPLICATE(' ',10), 10),@P_Field_Delimiter,
	(CASE  WHEN  #tResultFinal1.week_ending_date  IS  NULL  THEN  SPACE(8)  ELSE  FORMAT(#tResultFinal1.week_ending_date,'MMddyyyy')  END),@P_Field_Delimiter,
	LEFT(ISNULL(#tResultFinal1.pono,'')+ REPLICATE(' ',10), 10),@P_Field_Delimiter,
	LEFT(ISNULL(#tResultFinal1.cattype,'')+REPLICATE(' ',10), 10),@P_Field_Delimiter,
	LEFT(ISNULL(MAX(#tResultFinal1.tk1_val_fringe),'') + REPLICATE(' ',6), 6),@P_Field_Delimiter,
	LEFT(ISNULL(#tResultFinal1.formatted_social_security,'') + REPLICATE(' ',11), 11),@P_Field_Delimiter,

	LEFT((CASE  WHEN  #tResultFinal1.week_ending_date  IS  NULL  THEN  'WE0000-'  ELSE  CONCAT('WE',FORMAT(#tResultFinal1.week_ending_date,'MMdd'),'-')  END) + REPLICATE(' ', 7), 7),
	CapsPay.RPAD(CONCAT(ISNULL(#tResultFinal1.fringe_code,''),' (',ISNULL(#tResultFinal1.employee_name,''),')'),18,' '),@P_Field_Delimiter,
	LEFT('0' + REPLICATE(' ', 6), 6),@P_Field_Delimiter,
	LEFT('0' + REPLICATE(' ', 6), 6),@P_Field_Delimiter,
	LEFT('0' + REPLICATE(' ', 9), 9),@P_Field_Delimiter,
	LEFT('0' + REPLICATE(' ', 9), 9),@P_Field_Delimiter,

	LEFT(ISNULL(CONVERT(VARCHAR,SUM(#tResultFinal1.transaction_amount)),'') + REPLICATE(' ', 9), 9),@P_Field_Delimiter,
	LEFT('0000000000' + REPLICATE(' ', 10), 10),@P_Field_Delimiter,
	
	(CASE  WHEN  #tResultFinal1.invoice_date  IS  NULL  THEN  SPACE(8)  ELSE  FORMAT(#tResultFinal1.invoice_date,'MMddyyyy')  END),@P_Field_Delimiter,
	LEFT(' ' + REPLICATE(' ',303),303),@P_Field_Delimiter,

	LEFT(ISNULL('F','') + REPLICATE(' ',1),1),@P_Field_Delimiter,

	(CASE  WHEN  #tResultFinal1.week_ending_date  IS  NULL  THEN  SPACE(8)  ELSE  FORMAT(#tResultFinal1.week_ending_date,'MMddyyyy')  END),@P_Field_Delimiter,
	LEFT(ISNULL(MAX(#tResultFinal1.tk1_val_fringe),'') + REPLICATE(' ', 15), 15),@P_Field_Delimiter,
	'' ) 
   FROM #tResultFinal1
   GROUP BY #tResultFinal1.invoice_number,#tResultFinal1.pono,#tResultFinal1.cattype, 
   #tResultFinal1.tk1_val_fringe,
   #tResultFinal1.formatted_social_security,#tResultFinal1.fringe_code, 
   #tResultFinal1.employee_name,#tResultFinal1.invoice_date, 
   #tResultFinal1.week_ending_date
   HAVING SUM(#tResultFinal1.transaction_amount)  != 0
   ORDER BY #tResultFinal1.invoice_number,#tResultFinal1.formatted_social_security,#tResultFinal1.fringe_code, 
   #tResultFinal1.cattype,#tResultFinal1.week_ending_date

   SELECT data_record FROM #tExport ORDER BY record_order,rec_id

   IF object_id('tempdb..#tResult') IS NOT NULL
      DROP TABLE   #tResult
   IF object_id('tempdb..#tResultFinal') IS NOT NULL
      DROP TABLE   #tResultFinal
   IF object_id('tempdb..#tResultTemp') IS NOT NULL
      DROP TABLE   #tResultTemp
   IF object_id('tempdb..#tExport') IS NOT NULL
      DROP TABLE   #tExport
	 IF object_id('tempdb..#tWorking') IS NOT NULL
      DROP TABLE   #tWorking

END
























GO
