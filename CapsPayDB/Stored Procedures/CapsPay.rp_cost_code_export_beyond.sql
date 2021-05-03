SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_beyond] 
	@P_Invoice_From VARCHAR(50),
	@P_Invoice_To VARCHAR(50),
	@P_Rpt_Fmt VARCHAR(50),
	@P_User_Id BIGINT,
	@P_Eor BIGINT
AS sproc:
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

/*
Test Case
SELECT invoice_num, batch_id FROM capspay.pa_batch ba join capspay.pr_invoice inv on ba.invoice_id = inv.invoice_id where batch_id = 710627
select invoice_num from capspay.pr_invoice where invoice_id = 490469
-- was 1000767970
-- prod: 1000774046
DECLARE @RC int
DECLARE @P_Invoice_From varchar(50) = '1000780772'
DECLARE @P_Invoice_To VARCHAR(50) = '1000780772'
DECLARE @P_Rpt_Fmt varchar(50) = 'ABD'
DECLARE @P_User_Id bigint = 707
DECLARE @P_Eor bigint = 1


EXECUTE @RC = [CapsPay].[rp_cost_code_export_beyond] 
   @P_Invoice_From
  ,@P_Invoice_To
  ,@P_Rpt_Fmt
  ,@P_User_Id
  ,@P_Eor

*/

-- --------------------------------------------------------------------------------
   DECLARE @P_Field_Delimiter VARCHAR(8000);
   DECLARE @Username VARCHAR(8000);
   DECLARE @Project_Name VARCHAR(45);
   DECLARE @Check_Date DATE;
	DECLARE
	@Field_Delimiter               VARCHAR(256),
	@Str_Field_Delimiter_Fbeginend VARCHAR(256),
	@Str_Field_Delimiter_Fterm     VARCHAR(256),
	@Str_Field_Delimiter_Rterm     VARCHAR(256);

   IF object_id('tempdb..#tResult') IS NOT NULL
      DROP TABLE   #tResult
   IF object_id('tempdb..#tResultFinal1') IS NOT NULL
      DROP TABLE   #tResultFinal1
   IF object_id('tempdb..#tResultFinal2') IS NOT NULL
      DROP TABLE   #tResultFinal2
   IF object_id('tempdb..#tResultFinal') IS NOT NULL
      DROP TABLE   #tResultFinal
   IF object_id('tempdb..#tResultTemp') IS NOT NULL
      DROP TABLE   #tResultTemp
   IF object_id('tempdb..#tExport') IS NOT NULL
      DROP TABLE   #tExport
   IF object_id('tempdb..#tExport1') IS NOT NULL
      DROP TABLE   #tExport1
   IF object_id('tempdb..#tExport2') IS NOT NULL
      DROP TABLE   #tExport2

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
      check_week_ending_date  DATE,
	  client_name VARCHAR(100),
	  project_name VARCHAR(45)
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
	tk1_val VARCHAR(20),
	tk2_val VARCHAR(20),
	tk3_val VARCHAR(20),
	tk4_val VARCHAR(20),
	tk5_val VARCHAR(20),
	tk6_val VARCHAR(20),
	tk7_val VARCHAR(20),
	tk8_val VARCHAR(20),
	tk9_val VARCHAR(20),
	tk10_val VARCHAR(20),	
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


   IF UPPER(@P_Rpt_Fmt) IN ('ABC', 'CSV', 'TXT', 'ABD')
	   BEGIN
		  SET @P_Field_Delimiter = ',';
		  SET @Str_Field_Delimiter_Fbeginend = '"';
		  SET @Str_Field_Delimiter_Fterm = '",';
		  SET @Str_Field_Delimiter_Rterm = '"';
	   END
   ELSE
	   BEGIN
		  SET @P_Field_Delimiter = CHAR(9)
		  SET @Str_Field_Delimiter_Fbeginend = '';
		  SET @Str_Field_Delimiter_Fterm = '';
		  SET @Str_Field_Delimiter_Rterm = '';
	   END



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

   CREATE TABLE #tExport2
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
	check_week_ending_date,
	client_name,
	project_name)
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
	check_week_ending_date,
	client_name, 
	project_name
   FROM #tWorking

   SELECT
   invoice_number,
	min(work_date) as work_date,
	min(pono) as pono,
	min(cattype) as cattype,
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
	MIN(rate) as rate,
	SUM(earnings_units) AS earnings_units,
	SUM(overtime_amount) AS overtime_amount,
	SUM(earnings_amount) AS earnings_amount,
	SUM(transaction_amount) AS transaction_amount,
	MAX(check_number) AS check_number,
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
	min(week_ending_date) as week_ending_date,
	min(check_week_ending_date) as check_week_ending_date,
	client_name,
	project_name
   INTO #tResultTemp FROM #tResult
   WHERE #tResult.record_type = 'EARNINGS'
   GROUP BY
   invoice_number,tk1_val,tk2_val,tk3_val,tk4_val,
   tk5_val,tk6_val,tk7_val,tk8_val,tk9_val,tk10_val,social_security,formatted_social_security,
   masked_social_security,employee_name,
   check_date,employee_address1,employee_address2,employee_city,employee_state,
   employee_zip,client_name, project_name;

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
  SUM(#tResultTemp.transaction_amount) AS transaction_amount,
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
  #tResultTemp.tk2_val,
  #tResultTemp.tk3_val,
  #tResultTemp.tk4_val,
  #tResultTemp.tk5_val,
  #tResultTemp.tk6_val,
  #tResultTemp.tk7_val,
  #tResultTemp.tk8_val,
  #tResultTemp.tk9_val,
  #tResultTemp.tk10_val,
  client_name,
  project_name
   INTO #tResultFinal FROM
   #tResultTemp
   GROUP BY #tResultTemp.invoice_number,#tResultTemp.week_ending_date,#tResultTemp.pono,
   #tResultTemp.cattype,#tResultTemp.tk1_val,#tResultTemp.tk2_val,#tResultTemp.tk3_val,
   #tResultTemp.tk4_val,#tResultTemp.tk5_val,#tResultTemp.tk6_val,#tResultTemp.tk7_val,
   #tResultTemp.tk8_val,#tResultTemp.tk9_val,#tResultTemp.tk10_val,
   #tResultTemp.formatted_social_security,#tResultTemp.employee_name,#tResultTemp.check_number,
   #tResultTemp.check_date,#tResultTemp.employee_address1,#tResultTemp.employee_address2,
   #tResultTemp.employee_city,#tResultTemp.employee_state,
   #tResultTemp.employee_zip,#tResultTemp.phw, #tResultTemp.client_name,#tResultTemp.project_name
   ORDER BY #tResultTemp.invoice_number,#tResultTemp.formatted_social_security,--#tResultTemp.work_date,
   #tResultTemp.cattype 
  /* 2018.06.18 */
  /* 
	 tk1_val = WIP CODE
	 tk2_val = L5 CODE
	 tk3_val = SHOW NUMBER
*/

  SELECT TOP 1 @Project_Name = Project_Name, @Check_Date = Check_Date FROM #tResultFinal;
  IF @P_Rpt_Fmt = 'XLSX'
  BEGIN
   INSERT #tExport2(record_order, data_record)
   SELECT 0, '';

   INSERT #tExport2(record_order, data_record)
   SELECT 1, CONCAT(@Str_Field_Delimiter_Fbeginend, 'PRODUCTION NAME: ', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, @Project_Name, @Str_Field_Delimiter_Fbeginend);

   INSERT #tExport2(record_order, data_record)
   SELECT 2, CONCAT(@Str_Field_Delimiter_Fbeginend, 'CHECK DATE: ', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, @Check_Date, @Str_Field_Delimiter_Fbeginend);

   INSERT #tExport2(record_order, data_record)
   SELECT 3, CONCAT(@Str_Field_Delimiter_Fbeginend,'INVOICE NUMBER: ', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, @P_Invoice_From, @Str_Field_Delimiter_Fbeginend);

   INSERT #tExport2(record_order, data_record)
   SELECT 4, '';

   INSERT #tExport2(record_order, data_record)
   SELECT 5, '';

   INSERT #tExport2(record_order, data_record)
   SELECT 6, '';

   INSERT #tExport2(record_order, data_record)
   SELECT 7, '';

   INSERT #tExport2(record_order, data_record)
   SELECT 8, CONCAT(@Str_Field_Delimiter_Fbeginend, 'WIP CODE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, 'DOLLAR AMOUNT', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, 'EMPLOYEE NAME', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, 'L5 CODE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, 'SHOW NUMBER',  @Str_Field_Delimiter_Fbeginend);

   INSERT #tExport2(record_order, data_record)
   SELECT
   10 AS record_order,
   CONCAT(
 	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal.tk1_val),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal.transaction_amount),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal.employee_name),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal.tk2_val),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal.tk3_val),''), @Str_Field_Delimiter_Fbeginend) 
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
	#tResult.tk1_val_fringe,
	#tResult.tk1_val,
	#tResult.tk2_val,
	#tResult.tk3_val,
	#tResult.tk4_val,
	#tResult.tk5_val,
	#tResult.tk6_val,
	#tResult.tk7_val,
	#tResult.tk8_val,
	#tResult.tk9_val,
	#tResult.tk10_val
   INTO #tResultFinal2 FROM #tResult
   WHERE #tResult.record_type IN('Billing','Fringe','BatchBilling')
   GROUP BY #tResult.invoice_number,#tResult.pono,#tResult.cattype,#tResult.tk1_val_fringe, 
   #tResult.formatted_social_security,#tResult.fringe_code,#tResult.employee_name, 
   #tResult.invoice_date,#tResult.week_ending_date,#tResult.check_week_ending_date,
	#tResult.tk1_val, #tResult.tk2_val, #tResult.tk3_val, #tResult.tk4_val, #tResult.tk5_val,
	#tResult.tk6_val, #tResult.tk7_val, #tResult.tk8_val, #tResult.tk9_val, #tResult.tk10_val
   ORDER BY #tResult.invoice_number,#tResult.formatted_social_security,#tResult.fringe_code, 
   #tResult.cattype--,#tResult.tk1_val,#tResult.work_date
   
   UPDATE #tResultFinal2 SET tk1_val = 'PD1903', tk1_val_fringe = 'PD1903', tk2_val = 'Z9999';


   /* 2018.06.18 */
   INSERT #tExport2(record_order, data_record)
   SELECT
   20 AS record_order,
   CONCAT(
 	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal2.tk1_val),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,SUM(ISNULL(#tResultFinal2.transaction_amount, 0))),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,'PAYROLL FRINGES'),''),  @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal2.tk2_val),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal2.tk3_val),''), @Str_Field_Delimiter_Fbeginend) 
   FROM #tResultFinal2
   GROUP BY #tResultFinal2.tk1_val, #tResultFinal2.tk2_val, #tResultFinal2.tk3_val,
	#tResultFinal2.tk4_val, #tResultFinal2.tk5_val, #tResultFinal2.tk6_val,
	#tResultFinal2.tk7_val,	#tResultFinal2.tk8_val, #tResultFinal2.tk9_val,
	#tResultFinal2.tk10_val
   HAVING SUM(ISNULL(#tResultFinal2.transaction_amount, 0))  != 0
   ORDER BY #tResultFinal2.tk1_val, #tResultFinal2.tk2_val, #tResultFinal2.tk3_val,
	#tResultFinal2.tk4_val, #tResultFinal2.tk5_val, #tResultFinal2.tk6_val,
	#tResultFinal2.tk7_val,	#tResultFinal2.tk8_val, #tResultFinal2.tk9_val,
	#tResultFinal2.tk10_val;


   INSERT #tExport2(record_order, data_record)
   SELECT 30, '';

   /* 2018.06.18 */
   SELECT data_record FROM #tExport2 ORDER BY record_order,rec_id
  END
  ELSE
  BEGIN
   INSERT #tExport(record_order, data_record)
   SELECT 0, '';

   INSERT #tExport(record_order, data_record)
   SELECT 1, CONCAT(@Str_Field_Delimiter_Fbeginend, 'PRODUCTION NAME: ', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, @Project_Name, @Str_Field_Delimiter_Fbeginend);

   INSERT #tExport(record_order, data_record)
   SELECT 2, CONCAT(@Str_Field_Delimiter_Fbeginend, 'CHECK DATE: ', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, @Check_Date, @Str_Field_Delimiter_Fbeginend);

   INSERT #tExport(record_order, data_record)
   SELECT 3, CONCAT(@Str_Field_Delimiter_Fbeginend,'INVOICE NUMBER: ', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, @P_Invoice_From, @Str_Field_Delimiter_Fbeginend);

   INSERT #tExport(record_order, data_record)
   SELECT 4, '';

   INSERT #tExport(record_order, data_record)
   SELECT 5, '';

   INSERT #tExport(record_order, data_record)
   SELECT 6, '';

   INSERT #tExport(record_order, data_record)
   SELECT 7, '';

   INSERT #tExport(record_order, data_record)
   SELECT 8, CONCAT(@Str_Field_Delimiter_Fbeginend, 'WIP CODE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, 'DOLLAR AMOUNT', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, 'EMPLOYEE NAME', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, 'L5 CODE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, @Str_Field_Delimiter_Fbeginend, 'SHOW NUMBER',  @Str_Field_Delimiter_Fbeginend);

   INSERT #tExport(record_order, data_record)
   SELECT
   10 AS record_order,
   CONCAT(
 	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal.tk1_val),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal.transaction_amount),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal.employee_name),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal.tk2_val),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal.tk3_val),''), @Str_Field_Delimiter_Fbeginend) 
   FROM #tResultFinal
   WHERE #tResultFinal.earnings_amount != 0
   ORDER BY #tResultFinal.invoice_number,#tResultFinal.formatted_social_security,#tResultFinal.week_ending_date, 
   #tResultFinal.cattype

 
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
	#tResult.tk1_val_fringe,
	#tResult.tk1_val,
	#tResult.tk2_val,
	#tResult.tk3_val,
	#tResult.tk4_val,
	#tResult.tk5_val,
	#tResult.tk6_val,
	#tResult.tk7_val,
	#tResult.tk8_val,
	#tResult.tk9_val,
	#tResult.tk10_val
   INTO #tResultFinal1 FROM #tResult
   WHERE #tResult.record_type IN('Billing','Fringe','BatchBilling')
   GROUP BY #tResult.invoice_number,#tResult.pono,#tResult.cattype,#tResult.tk1_val_fringe, 
   #tResult.formatted_social_security,#tResult.fringe_code,#tResult.employee_name, 
   #tResult.invoice_date,#tResult.week_ending_date,#tResult.check_week_ending_date,
	#tResult.tk1_val, #tResult.tk2_val, #tResult.tk3_val, #tResult.tk4_val, #tResult.tk5_val,
	#tResult.tk6_val, #tResult.tk7_val, #tResult.tk8_val, #tResult.tk9_val, #tResult.tk10_val
   ORDER BY #tResult.invoice_number,#tResult.formatted_social_security,#tResult.fringe_code, 
   #tResult.cattype--,#tResult.tk1_val,#tResult.work_date
   
   UPDATE #tResultFinal1 SET tk1_val = 'PD1903', tk1_val_fringe = 'PD1903', tk2_val = 'Z9999';


   /* 2018.06.18 */
   INSERT #tExport(record_order, data_record)
   SELECT
   20 AS record_order,
   CONCAT(
 	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal1.tk1_val),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,SUM(ISNULL(#tResultFinal1.transaction_amount, 0))),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,'PAYROLL FRINGES'),''),  @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal1.tk2_val),''), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter,
	@Str_Field_Delimiter_Fbeginend, ISNULL(CONVERT(VARCHAR,#tResultFinal1.tk3_val),''), @Str_Field_Delimiter_Fbeginend) 
   FROM #tResultFinal1
   GROUP BY #tResultFinal1.tk1_val, #tResultFinal1.tk2_val, #tResultFinal1.tk3_val,
	#tResultFinal1.tk4_val, #tResultFinal1.tk5_val, #tResultFinal1.tk6_val,
	#tResultFinal1.tk7_val,	#tResultFinal1.tk8_val, #tResultFinal1.tk9_val,
	#tResultFinal1.tk10_val
   HAVING SUM(ISNULL(#tResultFinal1.transaction_amount, 0))  != 0
   ORDER BY #tResultFinal1.tk1_val, #tResultFinal1.tk2_val, #tResultFinal1.tk3_val,
	#tResultFinal1.tk4_val, #tResultFinal1.tk5_val, #tResultFinal1.tk6_val,
	#tResultFinal1.tk7_val,	#tResultFinal1.tk8_val, #tResultFinal1.tk9_val,
	#tResultFinal1.tk10_val;


   INSERT #tExport(record_order, data_record)
   SELECT 30, '';

   /* 2018.06.18 */
   SELECT data_record FROM #tExport ORDER BY record_order,rec_id
END

   IF object_id('tempdb..#tResult') IS NOT NULL
      DROP TABLE   #tResult
   IF object_id('tempdb..#tResultFinal') IS NOT NULL
      DROP TABLE   #tResultFinal
   IF object_id('tempdb..#tResultFinal1') IS NOT NULL
      DROP TABLE   #tResultFinal1
   IF object_id('tempdb..#tResultFinal2') IS NOT NULL
      DROP TABLE   #tResultFinal2
   IF object_id('tempdb..#tResultTemp') IS NOT NULL
      DROP TABLE   #tResultTemp
   IF object_id('tempdb..#tExport') IS NOT NULL
      DROP TABLE   #tExport
	 IF object_id('tempdb..#tWorking') IS NOT NULL
      DROP TABLE   #tWorking
END
GO
