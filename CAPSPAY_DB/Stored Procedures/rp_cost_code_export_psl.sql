
/****** Object:  StoredProcedure [dbo].[rp_cost_code_export_psl]    Script Date: 7/7/2016 2:04:54 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO



CREATE  PROCEDURE CapsPay.[rp_cost_code_export_psl] @pInvoice_from VARCHAR(50),
	@P_Invoice_To VARCHAR(50),
	@P_RptFmt VARCHAR(50),
	@P_User_Id BIGINT,
	@P_Eor BIGINT 
AS sproc:
BEGIN
SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
-- This procedure was converted on Wed Feb 18 16:36:36 2015 using Ispirer SQLWays 6.0 Build 2631 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).
 
-- --------------------------------------------------------------------------------
-- Target DB:   CAPS_PAYROLL
--
-- Description: For Cost Code Export PSL
--
-- Params:     
--
-- Test:        call rp_cost_code_export_psl (pInvoice_from, pInvoice_to, pRptFmt, pUserId, peor)
--		        CALL rp_cost_code_export_psl ('1000242399', '1000242399', NULL, NULL, '1')	
--
-- History:     12/16/2013 - Jack Gaw - Created SP
--
-- --------------------------------------------------------------------------------
   DECLARE @Field_Delimiter VARCHAR(8000)
   DECLARE @Rcount VARCHAR(8000)

   IF object_id('tempdb..#tResult') IS NOT NULL
      DROP TABLE   #tResult
   IF object_id('tempdb..#tResultFinal') IS NOT NULL
      DROP TABLE   #tResultFinal
   IF object_id('tempdb..#tExport') IS NOT NULL
      DROP TABLE   #tExport
   IF object_id('tempdb..#tWorking') IS NOT NULL
      DROP TABLE   #tWorking
	
   CREATE TABLE #tResult
   (
      record_type  VARCHAR(50),
      invoice_number  VARCHAR(255),
      work_date  DATE,
      tk1_val  VARCHAR(15),
      tk1_val_fringe  VARCHAR(20),
      tk1  VARCHAR(20),
      employee_name  VARCHAR(100),
      employee_number  VARCHAR(15),
      transaction_amount  DECIMAL(18,2),
      check_date  DATE,
      week_ending_date  DATE,
      check_date_thursday_of_week	  DATE,
      cvouchno  VARCHAR(10),
      lcLocation  VARCHAR(10),
      lcdigits  VARCHAR(10),
      segment1  VARCHAR(10),
      batch_description  VARCHAR(255),
      lcSeries  VARCHAR(10),
      setcode  VARCHAR(10),
      pcaccount  VARCHAR(10),
      lcFF2Column  VARCHAR(10)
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
   CREATE TABLE #tResultFinal
   (
      invoice_number  VARCHAR(255),
      pcaccount  VARCHAR(10),
      employee_name  VARCHAR(100),
      transaction_amount  DECIMAL(18,2),
      trans_amt_last_digit  VARCHAR(1),
      psl_amount  VARCHAR(20),
      max_work_date  DATE,
      week_ending_date  DATE,
      lcLocation  VARCHAR(10),
      lcSeries  VARCHAR(10),
      setcode  VARCHAR(10),
      lcFF2Column  VARCHAR(10)
   )
	
   CREATE TABLE #tExport
   (
      rec_id  BIGINT IDENTITY NOT NULL,
      record_order  INT,
      data_record  VARCHAR(1000),
      PRIMARY KEY(rec_id)
   )
	
-- We need this here because when running report, crystal does a database verify
-- with all NULL parameters and it takes a long time if this code isn't here
   IF @P_Eor IS NULL
   BEGIN
      SELECT   data_record FROM #tExport ORDER BY record_order,rec_id
      RETURN
   END


	
   IF UPPER(@P_RptFmt) = 'CSV'
      SET @Field_Delimiter = '' 
ELSE
   SET @Field_Delimiter = '' 

	
					
   EXECUTE CapsPay.rp_stt_cost_code_export NULL,NULL,NULL,NULL,@pInvoice_from,@P_Invoice_To,NULL,NULL,NULL,NULL,@P_Eor

   INSERT INTO #tResult(record_type,
	invoice_number,
	work_date,
	tk1_val,
	tk1_val_fringe,
	tk1,
	employee_name,
	employee_number,
	transaction_amount,
 	check_date,
 	week_ending_date,
	check_date_thursday_of_week,
	cvouchno,
	lcLocation,
	lcdigits,
	segment1,
	batch_description,
	lcSeries,
	setcode,
	pcaccount,
	lcFF2Column)
   SELECT
   record_type,
	invoice_number,
	work_date,
	tk1_val,
	tk1_val_fringe,
	(CASE WHEN record_type = 'earnings' THEN tk1_val ELSE tk1_val_fringe END) AS tk1,
	employee_first_name+ ' '+employee_last_name AS employee_name,
	eo_mast.ssn AS employee_number,
 	ISNULL(transaction_amount,0) AS transaction_amount,
 	check_date,
 	week_ending_date,
	(CASE WHEN CapsPay.WEEKDAY(check_date) IN(0,1,2) THEN DATEADD(DAY,(3 -CapsPay.WEEKDAY(check_date)),check_date)
   WHEN CapsPay.WEEKDAY(check_date) IN(4,5,6) THEN DATEADD(DAY,(10 -CapsPay.WEEKDAY(check_date)),check_date)
   ELSE check_date
   END) AS check_date_thursday_of_week,
	(CASE WHEN ISNULL(CONVERT(VARCHAR,clc.external_client_id),'') = '' THEN '37' ELSE ISNULL(CONVERT(VARCHAR,clc.external_client_id),'') END) AS cvouchno,
	'    ' AS lcLocation,
	NULL AS lcdigits,
	(CASE WHEN eo_mast.ssn = '609686762' THEN 'MIG' ELSE '000' END) AS segment1,
	batch.Batch_Description,
	
	CapsPay.fn_get_psl_episode(batch.Batch_Description) AS lcSeries,

	SUBSTRING((CASE WHEN record_type = 'earnings' THEN tk1_val ELSE tk1_val_fringe END),10,3) 
	--'' 
	AS setcode,
	(CASE WHEN record_type = 'earnings' THEN tk1_val ELSE tk1_val_fringe END) AS pcaccount,
	'    ' AS lcFF2Column
   FROM #tWorking
   INNER JOIN CapsPay.Pa_Batch batch
   ON batch.Batch_Id = #tWorking.idBatch
   LEFT JOIN CapsPay.Cl_Client clc
   ON clc.Client_Id = #tWorking.idClient
   LEFT JOIN CapsPay.Eo_Eor_Employee eor
   ON eor.Eor_Employee_Id = #tWorking.idEor_employee
   LEFT JOIN CapsPay.Eo_Eor_Employee_Master eo_mast
   on eor.Eor_Employee_Master_Id = eo_mast.Eor_Employee_Master_Id
   -- select tk1_val_fringe from #tWorking
  
   UPDATE #tResult
   SET setcode = CapsPay.fn_split_string(tk1,' ',2) --CASE WHEN tk1 IS NOT NULL THEN dbo.fn_split_string(tk1,' ',2) ELSE tk1 END
   WHERE CHARINDEX(LTRIM(RTRIM(tk1)),' ') > 0

   -- select setcode from #tResult

   UPDATE #tResult
   SET pcaccount = CapsPay.fn_split_string(tk1,' ',1)
   WHERE CHARINDEX(LTRIM(RTRIM(tk1)),' ') > 0
		
   UPDATE #tResult
   SET lcFF2Column = CapsPay.fn_split_string(tk1,' ',3)
   WHERE CHARINDEX(LTRIM(RTRIM(tk1)),' ') > 0
		
   INSERT INTO #tResultFinal(invoice_number,
	pcaccount,
	employee_name,
	transaction_amount,
	trans_amt_last_digit,
	psl_amount,
	max_work_date,
	week_ending_date,
	lcLocation,
	lcSeries,
	setcode,
	lcFF2Column)
   SELECT
   invoice_number,
	pcaccount,
	employee_name,
	SUM(transaction_amount) AS transaction_amount,
	NULL AS trans_amt_last_digit,
	NULL AS psl_amount,
	MAX(work_date) AS max_work_date,
	week_ending_date,
	lcLocation,
	lcSeries,
	setcode,
	lcFF2Column
   FROM #tResult
   WHERE ISNULL((record_type),'') = 'earnings'
   GROUP BY
   invoice_number,pcaccount,employee_name,week_ending_date,lcLocation,lcSeries,
   setcode,lcFF2Column
	
   INSERT INTO #tResultFinal(invoice_number,
	pcaccount,
	employee_name,
	transaction_amount,
	trans_amt_last_digit,
	psl_amount,
	max_work_date,
	week_ending_date,
	lcLocation,
	lcSeries,
	setcode,
	lcFF2Column)
   SELECT
   invoice_number,
	pcaccount,
	employee_name,
	SUM(transaction_amount) AS transaction_amount,
	NULL AS trans_amt_last_digit,
	NULL AS psl_amount,
	MAX(work_date) AS max_work_date,
	week_ending_date,
	lcLocation,
	lcSeries,
	setcode,
	lcFF2Column
   FROM #tResult
   WHERE ISNULL(CONVERT(VARCHAR,record_type),'') <> 'earnings'
   GROUP BY
   invoice_number,pcaccount,employee_name,week_ending_date,lcLocation,lcSeries,
   setcode,lcFF2Column

-- UPDATE tResultFinal
-- SET transaction_amount = transaction_amount * -1
-- ;	
   UPDATE #tResultFinal
   SET trans_amt_last_digit = RIGHT(transaction_amount,1)

   UPDATE #tResultFinal
   SET trans_amt_last_digit =(CASE trans_amt_last_digit
   WHEN '0' THEN '@'
   WHEN '1' THEN 'A'
   WHEN '2' THEN 'B'
   WHEN '3' THEN 'C'
   WHEN '4' THEN 'D'
   WHEN '5' THEN 'E'
   WHEN '6' THEN 'F'
   WHEN '7' THEN 'G'
   WHEN '8' THEN 'H'
   WHEN '9' THEN 'I'
   ELSE trans_amt_last_digit
   END)
   WHERE transaction_amount < 0

   UPDATE #tResultFinal
   SET psl_amount =(REPLACE(ABS(ROUND(transaction_amount,2)),'.',''))

   UPDATE #tResultFinal
   SET psl_amount = LEFT(psl_amount,LEN(psl_amount) -1)+ trans_amt_last_digit

   SET @Rcount = CAST((SELECT COUNT(*)+2 FROM #tResultFinal) AS VARCHAR(MAX))
   INSERT #tExport(record_order, data_record)
   SELECT
   TOP(1) 1 AS record_order,CONCAT(
	'JE', @Field_Delimiter,
	RIGHT(REPLICATE('0', 5) + LEFT(@Rcount, 5), 5), @Field_Delimiter,
	CapsPay.RPAD('',5,' '), @Field_Delimiter,
	(CASE  WHEN  max_work_date  IS  NULL  THEN  ''  ELSE FORMAT(max_work_date,'MMddyy')  END), @Field_Delimiter,
	CapsPay.RPAD('',54,' '), @Field_Delimiter) 
   FROM #tResultFinal


   INSERT #tExport(record_order, data_record)
   SELECT
   TOP(1) 2 AS record_order,CONCAT(
	'G', @Field_Delimiter+CapsPay.RPAD('',9,' '), @Field_Delimiter,
	(CASE  WHEN  max_work_date  IS  NULL  THEN  ''  ELSE  FORMAT(max_work_date,'MMddyy')  END), @Field_Delimiter,
	'Payroll Invoice', @Field_Delimiter,
	CapsPay.RPAD(ISNULL(CONVERT(VARCHAR,invoice_number),''),10,' '), @Field_Delimiter,
	' ', @Field_Delimiter,
	'00010000' , @Field_Delimiter,
	CapsPay.RPAD('',22,' '), @Field_Delimiter) 
   FROM #tResultFinal


   INSERT #tExport(record_order, data_record)
   SELECT
   3 AS record_order,CONCAT(
	'E', @Field_Delimiter,CapsPay.RPAD(ISNULL(CONVERT(VARCHAR,lcLocation),''),4,' '), @Field_Delimiter,
	CapsPay.RPAD(pcaccount,10,' '), @Field_Delimiter,
	CapsPay.RPAD(lcSeries,4,' '), @Field_Delimiter,
	(CASE  WHEN  RTRIM(LTRIM(setcode)) = ''  THEN  ' '  ELSE  '-'  END), @Field_Delimiter,
	CapsPay.RPAD(setcode,4,' '), @Field_Delimiter,
	CapsPay.RPAD(employee_name,25,' '), @Field_Delimiter,
	RIGHT(REPLICATE('0', 10) + LEFT(psl_amount, 10), 10), @Field_Delimiter,
	CapsPay.RPAD('',4,' '), @Field_Delimiter,
	CapsPay.RPAD(lcFF2Column,4,' '), @Field_Delimiter,
	CapsPay.RPAD('',4,' '), @Field_Delimiter,
	CapsPay.RPAD('',3,' '), @Field_Delimiter,
	'')  
   FROM #tResultFinal
   ORDER BY employee_name,pcaccount

   SELECT data_record FROM #tExport ORDER BY record_order,rec_id

   IF object_id('tempdb..#tResult') IS NOT NULL
      DROP TABLE   #tResult
   IF object_id('tempdb..#tResultFinal') IS NOT NULL
      DROP TABLE   #tResultFinal
   IF object_id('tempdb..#tExport') IS NOT NULL
      DROP TABLE   #tExport
   IF object_id('tempdb..#tWorking') IS NOT NULL
      DROP TABLE   #tWorking
	
END





















