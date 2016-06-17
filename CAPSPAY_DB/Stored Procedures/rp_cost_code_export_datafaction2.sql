SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE [CapsPay].[rp_cost_code_export_datafaction2]  @P_Invoice_Number_From VARCHAR(50),
															@P_Invoice_Number_To   VARCHAR(50),
															@P_Rpt_Format       VARCHAR(50),
															@P_User_Id       BIGINT,
															@P_Eor_Id          BIGINT
AS sproc:
BEGIN

/*
 



	EXEC [CapsPay].[rp_cost_code_export_datafaction2] @P_Invoice_Number_From = '1000482199',
	@P_Invoice_Number_To  = '1000482199',
	@P_Rpt_Format = 'TXT',
	@P_User_Id = 707,
	@P_Eor_Id = 1; 

	EXEC [CapsPay].[rp_cost_code_export_datafaction2] @P_Invoice_Number_From = '1000572428',
	@P_Invoice_Number_To  = '1000572428',
	@P_Rpt_Format = 'TXT',
	@P_User_Id = 707,
	@P_Eor_Id= 1; 

*/
-- --------------------------------------------------------------------------------

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


   DECLARE @SWGV_field_delimiter VARCHAR(20)
   DECLARE @SWGV_username VARCHAR(100)
   DECLARE @SWGV_earnings_record_count BIGINT;

   IF object_id('tempdb..#tResult') IS NOT NULL
      DROP TABLE   #tResult
   IF object_id('tempdb..#tResultClone') IS NOT NULL
      DROP TABLE   #tResultClone
   IF object_id('tempdb..#tResultFinal') IS NOT NULL
      DROP TABLE   #tResultFinal
   IF object_id('tempdb..#tExport') IS NOT NULL
      DROP TABLE   #tExport
   IF object_id('tempdb..#tWorking') IS NOT NULL
      DROP TABLE   #tWorking

   CREATE TABLE #tResult
   (
      record_type  VARCHAR(50),
      idpay_card_gross_related  BIGINT,
      po_number  VARCHAR(20),
      tk1_val  VARCHAR(15),
      tk1_val_fringe  VARCHAR(20),
      cost_code  VARCHAR(100),
      employee_name  VARCHAR(100),
      check_date  DATETIME,
      social_security  VARCHAR(15),
      formatted_social_security  VARCHAR(15),
      transaction_amount  DECIMAL(18,2) DEFAULT 0,
      check_number  INT,
      invoice_number  VARCHAR(255),
      idscheduleoccupation  BIGINT,
      hg_schedule_occupation_description  VARCHAR(255),
--	occupation VARCHAR(50),
      employee_address1  VARCHAR(40),
      employee_address2  VARCHAR(40),
      employee_city  VARCHAR(30),
      employee_state  VARCHAR(2),
      employee_zip  VARCHAR(10),
      fringe_code  VARCHAR(100)
   )

   CREATE TABLE #tExport
   (
      rec_id  BIGINT IDENTITY NOT NULL,
      record_order  INT,
      data_record  VARCHAR(1000),
      left_record  VARCHAR(1000),
	  middle_record  VARCHAR(1000),
	  right_record  VARCHAR(1000),
	  line_amount NUMERIC(16, 2)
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
                 tk1_val                   VARCHAR(15),
                 tk2_val                   VARCHAR(15),
                 tk3_val                   VARCHAR(15),
                 tk4_val                   VARCHAR(15),
                 tk5_val                   VARCHAR(15),
                 tk6_val                   VARCHAR(15),
                 tk7_val                   VARCHAR(15),
                 tk8_val                   VARCHAR(15),
                 tk9_val                   VARCHAR(15),
                 tk10_val                  VARCHAR(15),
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
                 employee_address1         VARCHAR(40),
                 employee_address2         VARCHAR(40),
                 employee_city             VARCHAR(30),
                 employee_state            VARCHAR(2),
                 employee_zip              VARCHAR(10),
                 week_ending_date          DATE,
                 tax_rebate                DECIMAL(18, 2),
                 fringe_code               VARCHAR(100),
                 is_standard_earnings_flag SMALLINT,
                 idoverhead_type           BIGINT,
                 overhead_type             VARCHAR(10),
                 overhead_type_description VARCHAR(40),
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
      SELECT   data_record FROM #tExport ORDER BY record_order,rec_id
      RETURN
   END


   IF UPPER(@P_Rpt_Format) = 'CSV'
      SET @SWGV_field_delimiter = '|';
   ELSE
      SET @SWGV_field_delimiter = '|';

   SELECT	@SWGV_username =  ISNULL(first_Name,'') + ' ' + ISNULL(last_name,'')
   FROM [CapsPay].sys_security_user WHERE Is_Deleted = 0 AND Security_User_Id = @P_User_Id; 
					
   EXECUTE [CapsPay].rp_stt_cost_code_export NULL,NULL,NULL,NULL,@P_Invoice_Number_From,@P_Invoice_Number_To,NULL,NULL,NULL,NULL,@P_Eor_Id
-- INSERT INTO tResult					
-- (
-- 	po_number,
-- 	cost_code,	
-- 	employee_name,
-- 	check_date,	
-- 	social_security,
-- 	transaction_amount,	
-- 	check_number,
-- 	invoice_number,
-- 	occupation,
-- 	employee_address1,
-- 	employee_address2,
-- 	employee_city,
-- 	employee_state,
-- 	employee_zip
-- )
-- SELECT
-- 	po_number,
-- 	cost_code,
-- 	employee_name,
-- 	check_date,
-- 	social_security,
-- 	SUM(transaction_amount) AS transaction_amount,	
-- 	check_number,
-- 	invoice_number,
-- 	occupation,
-- 	employee_address1,
-- 	employee_address2,
-- 	employee_city,
-- 	employee_state,
-- 	employee_zip	
-- FROM #tWorking
-- GROUP BY
-- 	po_number,
-- 	cost_code,
-- 	employee_name,
-- 	check_date,
-- 	social_security,
-- 	check_number,
-- 	invoice_number,
-- 	occupation,
-- 	employee_address1,
-- 	employee_address2,
-- 	employee_city,
-- 	employee_state,
-- 	employee_zip,
-- 	(CASE WHEN record_type = 'Earnings' THEN 'E' ELSE 'F' END)
-- ;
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
	idscheduleoccupation,
	hg_schedule_occupation_description,
--	occupation,
	employee_address1,
	employee_address2,
	employee_city,
	employee_state,
	employee_zip,
	fringe_code)
   SELECT
   #tWorking.record_type,
	#tWorking.idpay_card_gross_related,
	#tWorking.po_number,
	#tWorking.tk1_val,
	#tWorking.tk1_val_fringe,
	#tWorking.cost_code,
	#tWorking.employee_name,
	#tWorking.check_date,
	#tWorking.social_security,
	#tWorking.formatted_social_security,
	#tWorking.transaction_amount,
	#tWorking.check_number,
	#tWorking.invoice_number,
	#tWorking.idscheduleoccupation,
	hg_schedule_occupation.description AS hg_schedule_occupation_description,
--	occupation,
	#tWorking.employee_address1,
	#tWorking.employee_address2,
	#tWorking.employee_city,
	#tWorking.employee_state,
	#tWorking.employee_zip,
	#tWorking.fringe_code
   FROM #tWorking
   LEFT JOIN hg_schedule_occupation
   ON hg_schedule_occupation.Schedule_Occupation_Id = #tWorking.idscheduleoccupation

   SELECT
   idpay_card_gross_related,
	(CASE WHEN record_type = 'earnings' THEN ISNULL(CONVERT(VARCHAR,tk1_val),'') ELSE ISNULL(CONVERT(VARCHAR,tk1_val_fringe),'') END) AS tk1,
	po_number,
	employee_name,
	-- (CASE WHEN check_date IS NULL THEN SPACE(8) ELSE CONVERT(VARCHAR,check_date,100) END) AS check_date,
	check_date,
	social_security,
	formatted_social_security,
	transaction_amount,
	check_number,
	invoice_number,
	hg_schedule_occupation_description,
	employee_address1,
	employee_address2,
	employee_city,
	employee_state,
	employee_zip
   INTO #tResultFinal FROM #tResult

   SELECT * INTO #tResultClone FROM #tResult

-- If there are no earnings records, then it is a batch fee only billing and we must create a "dummy employee" earnings record using fringe record info
--
   SELECT @SWGV_earnings_record_count = COUNT(*) FROM #tResult WHERE record_type = 'Earnings';

   IF @SWGV_earnings_record_count < 1
      INSERT INTO #tResultFinal(idpay_card_gross_related,
		po_number,
		tk1,
		employee_name,
		check_date,
		social_security,
		formatted_social_security,
		transaction_amount,
		check_number,
		invoice_number,
		hg_schedule_occupation_description,
		employee_address1,
		employee_address2,
		employee_city,
		employee_state,
		employee_zip)
      SELECT
      NULL AS idpay_card_gross_related,
		po_number,
		'001' AS tk1,
		'EMPLOYEE, TEST' AS employee_name,
-- 		COALESCE( MAX(check_date)) AS check_date,
		(CASE WHEN check_date IS NULL THEN SPACE(8) ELSE CONVERT(VARCHAR,MAX(check_date),100) END),
		'000000000' AS social_security,
		'123-45-6789' AS formatted_social_security,
		0 AS transaction_amount,
		NULL AS check_number,
		invoice_number,
		NULL AS hg_schedule_occupation_description,
		'' AS employee_address1,
		'' AS employee_address2,
		'' AS employee_city,
		'' AS employee_state,
		'' AS employee_zip
      FROM #tResultClone
      WHERE ISNULL(CONVERT(VARCHAR,record_type),'') <> 'Earnings'
      GROUP BY
      po_number,invoice_number,check_date;
	

/* DEBUG code ***************************************************************************** 
   SELECT
    1 AS record_order,
	ISNULL(tk1,' ') AS tk1,
	ISNULL(po_number,'') AS po_number,
	ISNULL(employee_name,'') AS employee_name,
 	check_date,
	formatted_social_security,
	social_security,
	SUM(ISNULL(transaction_amount, 0)) AS transaction_amount,
	CONVERT(VARCHAR, SUM(ISNULL(transaction_amount, 0))) AS line_amount,
	SUBSTRING(CONVERT(VARCHAR, check_number) + SPACE(10), 1, 10) AS check_number,
	SUBSTRING(CONVERT(VARCHAR,invoice_number) + SPACE(10), 1, 10) AS invoice_number,
	SUBSTRING(hg_schedule_occupation_description + SPACE(30), 1, 30) AS hg_schedule_occupation_description,
	SUBSTRING(employee_address1 + SPACE(25), 1, 25) AS employee_address1,
	SUBSTRING(employee_address2 + SPACE(25), 1, 25) AS employee_address2,
	SUBSTRING(employee_city + SPACE(20), 1, 20) AS employee_city,
	SUBSTRING(employee_state + SPACE(2), 1, 2) AS employee_state,
	SUBSTRING(employee_zip + SPACE(5), 1, 5) AS employee_zip
   INTO #tResultAggregate
   FROM #tResultFinal
   GROUP BY tk1, po_number,
 	employee_name, check_date,
 	formatted_social_security,
	social_security,
 	check_number,
 	invoice_number,
 	hg_schedule_occupation_description,
 	employee_address1,
 	employee_address2,
 	employee_city,
 	employee_state,
 	employee_zip
   ORDER BY 
	invoice_number,
	social_security,
	-- idpay_card_gross_related,
	tk1;
***************************************************************************** */
   INSERT #tExport(record_order, data_record, line_amount)
   SELECT
   1 AS record_order,
	[CapsPay].RPAD(tk1,16,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(po_number, 10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD('',3,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD('',3,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD('',3,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD('',2,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD('',1,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,employee_name),''),45,' ')+@SWGV_field_delimiter+
 	CONVERT(VARCHAR,CONVERT(VARCHAR,check_date, 1))+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,formatted_social_security),''),11,' ')+@SWGV_field_delimiter+				
--	LPAD(IFNULL(SUM(transaction_amount),''),15,' '),@field_delimiter,			
	[CapsPay].LPAD(CONVERT(VARCHAR, ISNULL(transaction_amount, 0)), 15, ' ') + @SWGV_field_delimiter +			
--	RIGHT(REPLICATE(' ', 15) + LEFT(ISNULL(SUM(transaction_amount),'0'), 15), 15)+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,check_number),''),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,invoice_number),''),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,hg_schedule_occupation_description),''),30,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,employee_address1),''),25,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,employee_address2),''),25,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,employee_city),''),20,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,employee_state),''),2,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,employee_zip),''),5,' ')
	AS data_record,
	transaction_amount AS line_amount
   FROM #tResultFinal
   /*
   GROUP BY tk1, po_number,
 	employee_name, check_date,
 	formatted_social_security,
	social_security,
 	check_number,
 	invoice_number,
 	hg_schedule_occupation_description,
 	employee_address1,
 	employee_address2,
 	employee_city,
 	employee_state,
 	employee_zip,
	idpay_card_gross_related
	*/
   ORDER BY 
	invoice_number,
	social_security,
	idpay_card_gross_related,
	tk1;

		
   SELECT   data_record FROM #tExport ORDER BY record_order,rec_id;

-- ------------------------------
-- debug for testing
-- select * from #tResultAggregate;
-- drop table zzz_tResultAggregate
-- select * into zzz_tResultAggregate from #tResultAggregate;
-- select * into zzz_tExport from #tExport;
-- select * from #tResultFinal;
-- select * from zzz_tExport;
-- ------------------------------
/*
         IF EXISTS(SELECT *
                    FROM   dbo.sysobjects
                    WHERE  id = OBJECT_ID(N'zzz_tResultFinal')
                           AND objectproperty(id, N'ISUSERTABLE') = 1)
        BEGIN
			DROP TABLE zzz_tResultFinal;
		END; 

		SELECT * into zzz_tResultFinal FROM #tResultFinal;
	*/	
		/*
			select * from zzz_tResultFinal;

		*/

   IF object_id('tempdb..#tResult') IS NOT NULL
      DROP TABLE   #tResult
   IF object_id('tempdb..#tResultClone') IS NOT NULL
      DROP TABLE   #tResultClone
   IF object_id('tempdb..#tResultFinal') IS NOT NULL
      DROP TABLE   #tResultFinal
   IF object_id('tempdb..#tExport') IS NOT NULL
      DROP TABLE   #tExport
   IF object_id('tempdb..#tWorking') IS NOT NULL
      DROP TABLE   #tWorking


END


GO
GRANT EXECUTE ON  [CapsPay].[rp_cost_code_export_datafaction2] TO [db_executor]
GO
