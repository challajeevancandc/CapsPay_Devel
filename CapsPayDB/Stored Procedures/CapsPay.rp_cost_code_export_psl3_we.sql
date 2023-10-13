SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_psl3_we] 
(
													  @P_Invoice_Number_From VARCHAR(50),
                                                      @P_Invoice_Number_To   VARCHAR(50),
                                                      @P_Rpt_Format          VARCHAR(50),
                                                      @P_User_Id             BIGINT,
                                                      @P_Eor_Id              BIGINT
)
 AS
    SPROC:

BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      DECLARE @Swgv_Field_Delimiter VARCHAR(8000)
      DECLARE @Swgv_Rcount VARCHAR(8000)
	  DECLARE @P_Field_Delimiter VARCHAR(8000);
	  

	  DECLARE
		@Field_Delimiter               VARCHAR(256),
		@Str_Field_Delimiter_Fbeginend VARCHAR(256),
		@Str_Field_Delimiter_Fterm     VARCHAR(256),
		@Str_Field_Delimiter_Rterm     VARCHAR(256);

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tTrackingKeySet') IS NOT NULL
        DROP TABLE #tTrackingKeySet

      CREATE TABLE #tworking
        (
           recid                     BIGINT IDENTITY NOT NULL,
           ideor                     BIGINT,
           record_type               VARCHAR(50),
           idpay_card_gross          BIGINT,
           idpay_card_gross_related  BIGINT,
           idpay_card                BIGINT,
           idinvoice                 BIGINT,
           idtimecard_billing        BIGINT,
           idtimecard_header         BIGINT,
           idtimecard_day            BIGINT,
           idpay_sheet               BIGINT,
           idtc_fringe               BIGINT,
           idinvoice_group           BIGINT,
           idbatch                   BIGINT,
           idbatch_billing           BIGINT,
           ideor_employee            BIGINT,
           invoice_number            VARCHAR(255),
           idclient                  BIGINT,
           client_name               VARCHAR(100),
           client_cost_code_label    VARCHAR(50),
           project_name              VARCHAR(45),
           idproject                 VARCHAR(255),
           invoice_date              DATE,
           work_date                 DATE,
           original_work_date        DATE,
           idcost_code               BIGINT,
           idcost_group              BIGINT,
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
           check_date                DATE,
           check_week_ending_date    DATE,
           employee_address1         VARCHAR(100),
           employee_address2         VARCHAR(100),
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
		   tk1_name                  VARCHAR(20),
		   tk2_name                  VARCHAR(20),
		   tk3_name                  VARCHAR(20),
		   tk4_name                  VARCHAR(20),
		   tk5_name                  VARCHAR(20),
		   tk6_name                  VARCHAR(20),
		   tk7_name                  VARCHAR(20),
		   tk8_name                  VARCHAR(20),
		   tk9_name                  VARCHAR(20),
		   tk10_name                 VARCHAR(20),
		   pay_type_description		 VARCHAR(50),
		   is_separate_record        SMALLINT,
		   billing_rate              DECIMAL(20, 6),
           PRIMARY KEY(recid)
        )

      CREATE INDEX Idx_tworking_idpay_sheet
        ON #tworking (idpay_sheet)

      CREATE INDEX Idx_tworking_idpaycardgross
        ON #tworking (idpay_card_gross)

      CREATE INDEX Idx_tworking_recordtype
        ON #tworking (record_type, idpay_card_gross)

      CREATE INDEX Idx_tworking_idinvoicegroup
        ON #tworking (idinvoice_group)

      CREATE TABLE #tresult
        (
           record_type                 VARCHAR(50),
           invoice_number              VARCHAR(255),
           work_date                   DATE,
           tk1_val                     VARCHAR(20),
           tk1_val_fringe              VARCHAR(20),
           tk1                         VARCHAR(20),
           employee_name               VARCHAR(100),
           employee_number             VARCHAR(15),
           transaction_amount          DECIMAL(18, 2),
           check_date                  DATE,
           week_ending_date            DATE,
           check_date_thursday_of_week DATE,
           cvouchno                    VARCHAR(10),
           lcdigits                    VARCHAR(10),
           segment1                    VARCHAR(10),
           batch_description           VARCHAR(255),
           pcaccount                   VARCHAR(20),
           series                    VARCHAR(20),
           location                  VARCHAR(20),
           setcode                   VARCHAR(20),
		   Insurance                 VARCHAR(20),
		   ff1column                 VARCHAR(20),
           ff2column                 VARCHAR(20),
		   ff3column                 VARCHAR(20),
		   ff4column                 VARCHAR(20),
		   f1099					 VARCHAR(20),
		   tk1_name                  VARCHAR(20),
		   tk2_name                  VARCHAR(20),
		   tk3_name                  VARCHAR(20),
		   tk4_name                  VARCHAR(20),
		   tk5_name                  VARCHAR(20),
		   tk6_name                  VARCHAR(20),
		   tk7_name                  VARCHAR(20),
		   tk8_name                  VARCHAR(20),
		   tk9_name                  VARCHAR(20),
		   tk10_name                 VARCHAR(20),
		   pay_type_description		 VARCHAR(50),
           fringe_code               VARCHAR(100),
           overhead_type             VARCHAR(10),
           overhead_type_description VARCHAR(40),
		   billing_rate              DECIMAL(20, 6),
		   is_separate_record        SMALLINT
        )

      CREATE TABLE #tresultfinal
        (
           invoice_number       VARCHAR(255),
           employee_name        VARCHAR(100),
           transaction_amount   DECIMAL(18, 2),
           trans_amt_last_digit VARCHAR(1),
           psl_amount           VARCHAR(20),
           max_work_date        DATE,
           week_ending_date     DATE,
		   pcaccount            VARCHAR(20),
		   series               VARCHAR(20),
           location             VARCHAR(20),
           setcode              VARCHAR(20),
		   Insurance          VARCHAR(20),
		   ff1column          VARCHAR(20),
           ff2column          VARCHAR(20),
		   ff3column          VARCHAR(20),
		   ff4column          VARCHAR(20),
		   f1099              VARCHAR(20),
		   record_type		   VARCHAR(50),
		   tk1_name                  VARCHAR(20),
		   tk2_name                  VARCHAR(20),
		   tk3_name                  VARCHAR(20),
		   tk4_name                  VARCHAR(20),
		   tk5_name                  VARCHAR(20),
		   tk6_name                  VARCHAR(20),
		   tk7_name                  VARCHAR(20),
		   tk8_name                  VARCHAR(20),
		   tk9_name                  VARCHAR(20),
		   tk10_name                 VARCHAR(20),
		   pay_type_description		 VARCHAR(50),
		   is_separate_record        SMALLINT
        )

      CREATE TABLE #texport
        (
           rec_id       BIGINT IDENTITY NOT NULL,
           record_order INT,
           data_record  VARCHAR(1000),
           PRIMARY KEY(rec_id)
        )

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT data_record
            FROM   #texport
            ORDER  BY
              record_order,
              rec_id

            RETURN
        END

		/* output will be either CSV or tab delimited text */

   IF UPPER(@P_Rpt_Format) IN ('ABC', 'CSV', 'ABD')
	   BEGIN
		  SET @P_Field_Delimiter = ',';
		  SET @Str_Field_Delimiter_Fbeginend = '"';
		  SET @Str_Field_Delimiter_Fterm = '",';
		  SET @Str_Field_Delimiter_Rterm = '"';
	   END
   ELSE
	   BEGIN
		  SET @P_Field_Delimiter = CHAR(9)
		  SET @Field_Delimiter = 'CHAR(9)';
		  SET @Str_Field_Delimiter_Fbeginend = '';
		  SET @Str_Field_Delimiter_Fterm = '';
		  SET @Str_Field_Delimiter_Rterm = '';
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
        @P_Eor_Id;


		UPDATE #tworking SET overhead_type = LEFT(ISNULL(overhead_type_description, SPACE(10)), 10) WHERE LEN(RTRIM(ISNULL(overhead_type, ''))) = 0
		UPDATE #tworking SET overhead_type = 'EARNINGS' WHERE record_type = 'Earnings' AND  LEN(RTRIM(ISNULL(overhead_type, ''))) = 0
		UPDATE #tworking SET overhead_type = LEFT(ISNULL(fringe_code, SPACE(4)), 10) WHERE record_type = 'Fringe' AND LEN(RTRIM(ISNULL(overhead_type, ''))) = 0;
		UPDATE t
		SET t.pay_type_description = pt.Description
		FROM #tworking t
		JOIN capspay.Pr_Pay_Type pt
		on t.idpay_type = pt.Pay_Type_Id
		and t.idpay_type IS NOT NULL
		and record_type = 'EARNINGS';
		UPDATE #tworking SET is_separate_record = 0;
		UPDATE #tworking SET is_separate_record = 1 WHERE pay_type_description like '%COVID%' or pay_type_description like '%meal%pen%';
		UPDATE t 
		SET t.billing_rate = cf.rate
		FROM #tworking t
		JOIN 
		(
		SELECT cf.client_id, ft.fee_type_id, COALESCE(cf.Rate, ft.rate) rate
		FROM capspay.Cf_Fee_Type ft
		JOIN capspay.Cl_Client_Fee cf
		on ft.Fee_Type_Id = cf.Fee_Type_Id
		and ft.is_deleted = 0
		and cf.is_deleted = 0
		AND cf.Effective_Date=(SELECT MAX(fee.Effective_Date)
                              FROM CapsPay.Cl_Client_Fee fee
                                  JOIN CapsPay.Pr_Invoice_Group ig
                                      ON t.idinvoice_group = ig.Invoice_Group_Id
                                         AND ig.Is_Deleted = 0
                              WHERE fee.Client_Fee_Id = cf.Client_Fee_Id
                                    AND fee.Effective_Date <= ig.Pay_Date
                                    AND (CASE
                                             WHEN fee.Expiry_Date IS NOT NULL THEN
                                                 fee.Expiry_Date
                                             ELSE
                                                 DATEADD(DAY, 1, ig.Pay_Date)
                                         END
                                        ) > ig.Pay_Date
                                    AND fee.Is_Deleted = 0)
		) cf
		on t.idclient = cf.Client_Id
		and t.idfee_type = cf.Fee_Type_Id;





select ts.invoice_number, ts.client_id, ts.tracking_key_set_id, tk.Tk1_Name, tk.Tk2_Name, tk.Tk3_Name, tk.Tk4_Name, tk.Tk5_Name, tk.Tk6_Name, tk.Tk7_Name, tk.Tk8_Name, tk.Tk9_Name, tk.Tk10_Name
INTO #tTrackingKeySet
from
(
select invoice_number, client_id, coalesce(case when tksp = 0 then null else tksp end, tksc) as tracking_key_set_id
from
(
	select DISTINCT k.invoice_number, cli.client_id as client_id, tk.Tracking_Key_Set_Id tksc, tk.Set_Name as set_name_c, tk2.Tracking_Key_Set_Id tksp, tk2.Set_Name as set_name_p
	from #tworking k
	JOIN capspay.cl_client cli
	on  k.idclient = cli.client_id
	and cli.is_deleted = 0
	JOIN capspay.cl_project proj
	on proj.project_id = k.idproject
	AND proj.is_deleted = 0
	left join capspay.Su_Tracking_Key_Set tk
	on tk.Tracking_Key_Set_Id = COALESCE(cli.tracking_key_set_id, 0)
	and cli.is_deleted = 0
	and tk.is_deleted = 0
	left join capspay.Su_Tracking_Key_Set tk2
	on tk2.Tracking_Key_Set_Id = COALESCE(proj.tracking_key_set_id, 0)
	and proj.is_deleted = 0
	and tk2.is_deleted = 0
) tks
) ts
join capspay.Su_Tracking_Key_Set tk on ts.tracking_key_set_id = tk.Tracking_Key_Set_Id





	  update w
	  set w.tk1_name = tks.Tk1_Name,
	  w.tk2_name = tks.Tk2_Name,
	  w.tk3_name = tks.Tk3_Name,
	  w.tk4_name = tks.Tk4_Name,
	  w.tk5_name = tks.Tk5_Name,
	  w.tk6_name = tks.Tk6_Name,
	  w.tk7_name = tks.Tk7_Name,
	  w.tk8_name = tks.Tk8_Name,
	  w.tk9_name = tks.Tk9_Name,
	  w.tk10_name = tks.Tk10_Name
	  from #tworking w
	  join #tTrackingKeySet tks
	  on w.idclient = tks.client_id


/*
select * from #tworking
select * from #tresultfinal


select  tks.*
from
capspay.Su_Tracking_Key_Set tks
join
(
select invoice_number, client_id, coalesce(case when tksp = 0 then null else tksp end, tksc) as tracking_key_set_id
from
(
	select DISTINCT k.invoice_number, cli.client_id as client_id, tk.Tracking_Key_Set_Id tksc, tk.Set_Name as set_name_c, tk2.Tracking_Key_Set_Id tksp, tk2.Set_Name as set_name_p
	from #tworking k
	JOIN capspay.cl_client cli
	on  k.idclient = cli.client_id
	and cli.is_deleted = 0
	JOIN capspay.cl_project proj
	on proj.project_id = k.idproject
	AND proj.is_deleted = 0
	left join capspay.Su_Tracking_Key_Set tk
	on tk.Tracking_Key_Set_Id = COALESCE(cli.tracking_key_set_id, 0)
	and cli.is_deleted = 0
	and tk.is_deleted = 0
	left join capspay.Su_Tracking_Key_Set tk2
	on tk2.Tracking_Key_Set_Id = COALESCE(proj.tracking_key_set_id, 0)
	and proj.is_deleted = 0
	and tk2.is_deleted = 0
) tracking_key_set
) ts
on tks.tracking_key_set_id = ts.tracking_key_set_id
--	select * from capspay.su_tracking_key_set where tracking_key_set_id = 19

*/


      INSERT INTO #tresult
                  (record_type,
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
                   lcdigits,
                   segment1,
                   batch_description,
                   pcaccount,
				   series,
				   location,
				   setcode,
				   insurance,
                   ff1column,
				   ff2column,
				   ff3column,
				   ff4column,
				   f1099,
				 tk1_name,
				 tk2_name,
				 tk3_name,
				 tk4_name,
				 tk5_name,
				 tk6_name,
				 tk7_name,
				 tk8_name,
				 tk9_name,
				 tk10_name,
				 pay_type_description,
				 fringe_code,
			     overhead_type,
                 overhead_type_description,
				 billing_rate,
				 is_separate_record
				 )
      SELECT     record_type,
                 invoice_number,
                 work_date,
                 tk1_val,
                 tk1_val_fringe,
                 (CASE
                    WHEN record_type = 'earnings' THEN
                      tk1_val
                    ELSE
                      tk1_val_fringe
                  END) AS tk1,
                 CONCAT(format(week_ending_date, 'yyMMdd'), ' ', employee_last_name, ', ', employee_first_name) AS employee_name,
                 Eo_Eor_Employee_Master.ssn,
                 isnull(transaction_amount, 0) AS transaction_amount,
                 check_date,
                 week_ending_date,
                 (CASE
                    WHEN [CapsPay].weekday(check_date) IN(0, 1, 2) THEN
                      DATEADD(Day, (3 - [CapsPay].weekday(check_date)), check_date)
                    WHEN [CapsPay].weekday(check_date) IN(4, 5, 6) THEN
                      DATEADD(Day, (10 - [CapsPay].weekday(check_date)), check_date)
                    ELSE
                      check_date
                  END) AS check_date_thursday_of_week,
                 (CASE
                    WHEN isnull(Cl_Client.external_client_id, '') = '' THEN
                      '37'
                    ELSE
                      isnull(Cl_Client.external_client_id, '')
                  END) AS cvouchno,
                 NULL AS lcdigits,
                 (CASE
                    WHEN Eo_Eor_Employee_Master.ssn = '609686762' THEN
                      'MIG'
                    ELSE
                      '000'
                  END) AS segment1,
                 Pa_Batch.batch_description,
                 CASE WHEN tk1_name = 'ACCOUNT' THEN                  LEFT((CASE
                         WHEN record_type = 'earnings' THEN
                           tk1_val
                         ELSE
                           tk1_val_fringe
                       END), 14)
					  WHEN tk2_name = 'ACCOUNT' THEN                  LEFT((CASE
                         WHEN record_type = 'earnings' THEN
                           tk2_val
                         ELSE
                           tk1_val_fringe
                       END), 14)
					  WHEN tk3_name = 'ACCOUNT' THEN                  LEFT((CASE
                         WHEN record_type = 'earnings' THEN
                           tk3_val
                         ELSE
                           tk1_val_fringe
                       END), 14)
					  WHEN tk4_name = 'ACCOUNT' THEN                  LEFT((CASE
                         WHEN record_type = 'earnings' THEN
                           tk4_val
                         ELSE
                           tk1_val_fringe
                       END), 14)
					  WHEN tk5_name = 'ACCOUNT' THEN                  LEFT((CASE
                         WHEN record_type = 'earnings' THEN
                           tk5_val
                         ELSE
                           tk1_val_fringe
                       END), 14)
					  WHEN tk6_name = 'ACCOUNT' THEN                  LEFT((CASE
                         WHEN record_type = 'earnings' THEN
                           tk6_val
                         ELSE
                           tk1_val_fringe
                       END), 14)
					  WHEN tk7_name = 'ACCOUNT' THEN                  LEFT((CASE
                         WHEN record_type = 'earnings' THEN
                           tk7_val
                         ELSE
                           tk1_val_fringe
                       END), 14)
					  WHEN tk8_name = 'ACCOUNT' THEN                  LEFT((CASE
                         WHEN record_type = 'earnings' THEN
                           tk8_val
                         ELSE
                           tk1_val_fringe
                       END), 14)
					  WHEN tk9_name = 'ACCOUNT' THEN                  LEFT((CASE
                         WHEN record_type = 'earnings' THEN
                           tk9_val
                         ELSE
                           tk1_val_fringe
                       END), 14)
					  WHEN tk10_name = 'ACCOUNT' THEN                  LEFT((CASE
                         WHEN record_type = 'earnings' THEN
                           tk10_val
                         ELSE
                           tk1_val_fringe
                       END), 14)
					  ELSE '' END AS pcaccount,
                 CASE WHEN tk1_name = 'SERIES' THEN tk1_val
					  WHEN tk2_name = 'SERIES' THEN tk2_val
					  WHEN tk3_name = 'SERIES' THEN tk3_val
					  WHEN tk4_name = 'SERIES' THEN tk4_val
					  WHEN tk5_name = 'SERIES' THEN tk5_val
					  WHEN tk6_name = 'SERIES' THEN tk6_val
					  WHEN tk7_name = 'SERIES' THEN tk7_val
					  WHEN tk8_name = 'SERIES' THEN tk8_val
					  WHEN tk9_name = 'SERIES' THEN tk9_val
					  WHEN tk10_name = 'SERIES' THEN tk10_val
					  ELSE '' END AS series,
                 CASE WHEN tk1_name = 'LOCATION' THEN tk1_val
					  WHEN tk2_name = 'LOCATION' THEN tk2_val
					  WHEN tk3_name = 'LOCATION' THEN tk3_val
					  WHEN tk4_name = 'LOCATION' THEN tk4_val
					  WHEN tk5_name = 'LOCATION' THEN tk5_val
					  WHEN tk6_name = 'LOCATION' THEN tk6_val
					  WHEN tk7_name = 'LOCATION' THEN tk7_val
					  WHEN tk8_name = 'LOCATION' THEN tk8_val
					  WHEN tk9_name = 'LOCATION' THEN tk9_val
					  WHEN tk10_name = 'LOCATION' THEN tk10_val
					  ELSE '' END AS lcLocation,
                 CASE WHEN tk1_name = 'SET' THEN tk1_val
					  WHEN tk2_name = 'SET' THEN tk2_val
					  WHEN tk3_name = 'SET' THEN tk3_val
					  WHEN tk4_name = 'SET' THEN tk4_val
					  WHEN tk5_name = 'SET' THEN tk5_val
					  WHEN tk6_name = 'SET' THEN tk6_val
					  WHEN tk7_name = 'SET' THEN tk7_val
					  WHEN tk8_name = 'SET' THEN tk8_val
					  WHEN tk9_name = 'SET' THEN tk9_val
					  WHEN tk10_name = 'SET' THEN tk10_val
					  ELSE '' END AS setcode,
                 CASE WHEN tk1_name = 'INSURANCE' THEN tk1_val
				      WHEN tk2_name = 'INSURANCE' THEN tk2_val
					  WHEN tk3_name = 'INSURANCE' THEN tk3_val
					  WHEN tk4_name = 'INSURANCE' THEN tk4_val
					  WHEN tk5_name = 'INSURANCE' THEN tk5_val
					  WHEN tk6_name = 'INSURANCE' THEN tk6_val
					  WHEN tk7_name = 'INSURANCE' THEN tk7_val
					  WHEN tk8_name = 'INSURANCE' THEN tk8_val
					  WHEN tk9_name = 'INSURANCE' THEN tk9_val
					  WHEN tk10_name = 'INSURANCE' THEN tk10_val
					  ELSE '' END AS insurance,
                 CASE WHEN tk1_name = 'FF1' THEN tk1_val
					  WHEN tk2_name = 'FF1' THEN tk2_val
					  WHEN tk3_name = 'FF1' THEN tk3_val
					  WHEN tk4_name = 'FF1' THEN tk4_val
					  WHEN tk5_name = 'FF1' THEN tk5_val
					  WHEN tk6_name = 'FF1' THEN tk6_val
					  WHEN tk7_name = 'FF1' THEN tk7_val
					  WHEN tk8_name = 'FF1' THEN tk8_val
					  WHEN tk9_name = 'FF1' THEN tk9_val
					  WHEN tk10_name = 'FF1' THEN tk10_val
					  ELSE '' END AS ff1column,
                 CASE WHEN tK1_name = 'FF2' THEN tk1_val
					  WHEN tk2_name = 'FF2' THEN tk2_val
					  WHEN tk3_name = 'FF2' THEN tk3_val
					  WHEN tk4_name = 'FF2' THEN tk4_val
					  WHEN tk5_name = 'FF2' THEN tk5_val
					  WHEN tk6_name = 'FF2' THEN tk6_val
					  WHEN tk7_name = 'FF2' THEN tk7_val
					  WHEN tk8_name = 'FF2' THEN tk8_val
					  WHEN tk9_name = 'FF2' THEN tk9_val
					  WHEN tk10_name = 'FF2' THEN tk10_val
					  ELSE '' END AS  ff2column,
                 CASE WHEN tk1_name = 'FF3' THEN tk1_val
					  WHEN tk2_name = 'FF3' THEN tk2_val
					  WHEN tk3_name = 'FF3' THEN tk3_val
					  WHEN tk4_name = 'FF3' THEN tk4_val
					  WHEN tk5_name = 'FF3' THEN tk5_val
					  WHEN tk6_name = 'FF3' THEN tk6_val
					  WHEN tk7_name = 'FF3' THEN tk7_val
					  WHEN tk8_name = 'FF3' THEN tk8_val
					  WHEN tk9_name = 'FF3' THEN tk9_val
					  WHEN tk10_name = 'FF3' THEN tk10_val
					  ELSE '' END AS  ff3column,
                 CASE WHEN tk1_name = 'FF4' THEN tk1_val
					  WHEN tk2_name = 'FF4' THEN tk2_val
					  WHEN tk3_name = 'FF4' THEN tk3_val
					  WHEN tk4_name = 'FF4' THEN tk4_val
					  WHEN tk5_name = 'FF4' THEN tk5_val
					  WHEN tk6_name = 'FF4' THEN tk6_val
					  WHEN tk7_name = 'FF4' THEN tk7_val
					  WHEN tk8_name = 'FF4' THEN tk8_val
					  WHEN tk9_name = 'FF4' THEN tk9_val
					  WHEN tk10_name = 'FF4' THEN tk10_val
					  ELSE '' END AS  ff4column,
                 CASE WHEN tk1_name IN ('TAX', '1099') THEN tk1_val
					  WHEN tk2_name IN ('TAX', '1099') THEN tk2_val
					  WHEN tk3_name IN ('TAX', '1099') THEN tk3_val
					  WHEN tk4_name IN ('TAX', '1099') THEN tk4_val
					  WHEN tk5_name IN ('TAX', '1099') THEN tk5_val
					  WHEN tk6_name IN ('TAX', '1099') THEN tk6_val
					  WHEN tk7_name IN ('TAX', '1099') THEN tk7_val
					  WHEN tk8_name IN ('TAX', '1099') THEN tk8_val
					  WHEN tk9_name IN ('TAX', '1099') THEN tk9_val
					  WHEN tk10_name IN ('TAX', '1099') THEN tk10_val
					  ELSE '' END AS  f1099,
				 tk1_name,
				 tk2_name,
				 tk3_name,
				 tk4_name,
				 tk5_name,
				 tk6_name,
				 tk7_name,
				 tk8_name,
				 tk9_name,
				 tk10_name,
				 pay_type_description,
				 fringe_code,
			     overhead_type,
                 overhead_type_description,
				 billing_rate,
				 is_separate_record
      FROM       #tworking tWorking
      INNER JOIN Capspay.Pa_Batch ON Pa_Batch.batch_id = tWorking.idbatch
                             AND Pa_Batch.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client ON Cl_Client.client_id = tWorking.idclient
                              AND Cl_Client.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee ON Eo_Eor_Employee.eor_employee_id = tWorking.ideor_employee
                                    AND Eo_Eor_Employee.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
                                           AND Eo_Eor_Employee_Master.is_deleted = 0;

	  UPDATE r
	  SET ff1column = '9'
	  FROM #tresult r
	  WHERE ISNULL(ff1column, '') = ''
	  AND pay_type_description like '%meal%penal%';


	  UPDATE r
	  SET ff3column = 'C2'
	  FROM #tresult r
	  WHERE ISNULL(ff3column, '') = ''
	  AND pay_type_description like '%COVID%';


	  UPDATE r
	  SET ff2column = 'NQ'
	  FROM #tresult r
	  WHERE ISNULL(overhead_type, '') = 'HAND'
	  AND fringe_code not like '%pos%'
	  and r.billing_rate = 2.0;

-- select * from #tworking;
-- select * from #tresult;

      INSERT INTO #tresultfinal
                  (invoice_number,
                   employee_name,
                   transaction_amount,
                   trans_amt_last_digit,
                   psl_amount,
                   max_work_date,
                   week_ending_date,
				   pcaccount,
				   series,
                   location,
                   setcode,
				   Insurance,
				   ff1column,
                   ff2column,
				   ff3column,
				   ff4column,
				   f1099,
				   record_type,
				 tk1_name,
				 tk2_name,
				 tk3_name,
				 tk4_name,
				 tk5_name,
				 tk6_name,
				 tk7_name,
				 tk8_name,
				 tk9_name,
				 tk10_name,
				 is_separate_record)
      SELECT invoice_number,
             employee_name,
             SUM(transaction_amount) AS transaction_amount,
             NULL AS trans_amt_last_digit,
             NULL AS psl_amount,
             MAX(work_date) AS max_work_date,
             week_ending_date,
             pcaccount,
             series,
             location,
             setcode,
			 Insurance,
			 ff1column,
             ff2column,
			 ff3column,
			 ff4column,
			 f1099,
			 record_type,
				 tk1_name,
				 tk2_name,
				 tk3_name,
				 tk4_name,
				 tk5_name,
				 tk6_name,
				 tk7_name,
				 tk8_name,
				 tk9_name,
				 tk10_name,
				 is_separate_record
      FROM   #tresult
      WHERE  isnull(record_type, '') = 'earnings'
      GROUP  BY
	  record_type,
        invoice_number,
        employee_name,
        week_ending_date,
		pcaccount,
		series,
        location,
		setcode,
        insurance,
        ff1column,
        ff2column,
		ff3column,
		ff4column,
		f1099,
				 tk1_name,
				 tk2_name,
				 tk3_name,
				 tk4_name,
				 tk5_name,
				 tk6_name,
				 tk7_name,
				 tk8_name,
				 tk9_name,
				 tk10_name,
				 is_separate_record

      INSERT INTO #tresultfinal
                  (invoice_number,
                   employee_name,
                   transaction_amount,
                   trans_amt_last_digit,
                   psl_amount,
                   max_work_date,
                   week_ending_date,
				   pcaccount,
				   series,
                   location,
                   setcode,
				   insurance,
				   ff1column,
                   ff2column,
				   ff3column,
				   ff4column,
				   record_type,
				 tk1_name,
				 tk2_name,
				 tk3_name,
				 tk4_name,
				 tk5_name,
				 tk6_name,
				 tk7_name,
				 tk8_name,
				 tk9_name,
				 tk10_name,
				 is_separate_record)
      SELECT invoice_number,
             employee_name,
             SUM(transaction_amount) AS transaction_amount,
             NULL AS trans_amt_last_digit,
             NULL AS psl_amount,
             MAX(work_date) AS max_work_date,
             week_ending_date,
			 pcaccount,
			 series,
             location,
             setcode,
			 insurance,
             ff1column,
			 ff2column,
			 ff3column,
			 ff4column,
			 record_type,
				 tk1_name,
				 tk2_name,
				 tk3_name,
				 tk4_name,
				 tk5_name,
				 tk6_name,
				 tk7_name,
				 tk8_name,
				 tk9_name,
				 tk10_name,
				 is_separate_record
      FROM   #tresult
      WHERE  isnull(record_type, '') <> 'earnings'
      GROUP  BY
		record_type,
        invoice_number,
        employee_name,
        week_ending_date,
		pcaccount,
		series,
        location,
		setcode,
        insurance,
        ff1column,
        ff2column,
		ff3column,
		ff4column,
		f1099,
				 tk1_name,
				 tk2_name,
				 tk3_name,
				 tk4_name,
				 tk5_name,
				 tk6_name,
				 tk7_name,
				 tk8_name,
				 tk9_name,
				 tk10_name,
				 is_separate_record

/* clearing accounts */

      INSERT INTO #tresultfinal
                  (invoice_number,
                   employee_name,
                   transaction_amount,
                   trans_amt_last_digit,
                   psl_amount,
                   max_work_date,
                   week_ending_date,
				   pcaccount,
				   series,
                   location,
                   setcode,
				   Insurance,
				   ff1column,
                   ff2column,
				   ff3column,
				   ff4column,
				   f1099,
				   record_type,
				 tk1_name,
				 tk2_name,
				 tk3_name,
				 tk4_name,
				 tk5_name,
				 tk6_name,
				 tk7_name,
				 tk8_name,
				 tk9_name,
				 tk10_name,
				 is_separate_record)
      SELECT invoice_number,
             CONCAT('Clr', ' ', invoice_number, ' ', 'LABOR') as employee_name,
             -SUM(ISNULL(transaction_amount, 0)) AS transaction_amount,
             NULL AS trans_amt_last_digit,
             NULL AS psl_amount,
             MAX(work_date) AS max_work_date,
             MAX(week_ending_date) AS week_ending_date,
             'L407-0000' AS pcaccount,
             '0000' AS series,
			 '0000' AS location,
             '0000' AS setcode,
			 '' AS Insurance,
			 '' AS ff1column,
             'BS' AS ff2column,
			 ''  AS ff3column,
			 '' AS ff4column,
			 '' AS f1099,
			 'CLR_LABOR' AS record_type,
				 MAX(tk1_name),
				 MAX(tk2_name),
				 MAX(tk3_name),
				 MAX(tk4_name),
				 MAX(tk5_name),
				 MAX(tk6_name),
				 MAX(tk7_name),
				 MAX(tk8_name),
				 MAX(tk9_name),
				 MAX(tk10_name),
				 1
      FROM   #tresult
      WHERE  isnull(record_type, '') = 'earnings'
      GROUP  BY
        invoice_number
		
      INSERT INTO #tresultfinal
                  (invoice_number,
                   employee_name,
                   transaction_amount,
                   trans_amt_last_digit,
                   psl_amount,
                   max_work_date,
                   week_ending_date,
				   pcaccount,
				   series,
                   location,
                   setcode,
				   Insurance,
				   ff1column,
                   ff2column,
				   ff3column,
				   ff4column,
				   f1099,
				   record_type,
				 tk1_name,
				 tk2_name,
				 tk3_name,
				 tk4_name,
				 tk5_name,
				 tk6_name,
				 tk7_name,
				 tk8_name,
				 tk9_name,
				 tk10_name,
				 is_separate_record)
      SELECT invoice_number,
             CONCAT('Clr', ' ', invoice_number, ' ', 'FRINGE') as employee_name,
             -SUM(ISNULL(transaction_amount, 0)) AS transaction_amount,
             NULL AS trans_amt_last_digit,
             NULL AS psl_amount,
             MAX(work_date) AS max_work_date,
             MAX(week_ending_date) AS week_ending_date,
             'L408-0000' AS pcaccount,
             '0000' AS series,
			 '0000' AS location,
             '0000' AS setcode,
			 '' AS Insurance,
			 '' AS ff1column,
             'BS' AS ff2column,
			 ''  AS ff3column,
			 '' AS ff4column,
			 '' AS f1099,
			 'CLR_FRINGE' AS record_type,
				 MAX(tk1_name),
				 MAX(tk2_name),
				 MAX(tk3_name),
				 MAX(tk4_name),
				 MAX(tk5_name),
				 MAX(tk6_name),
				 MAX(tk7_name),
				 MAX(tk8_name),
				 MAX(tk9_name),
				 MAX(tk10_name),
				 1
      FROM   #tresult
      WHERE  isnull(record_type, '') != 'earnings'
      GROUP  BY
        invoice_number

      INSERT #texport
             (record_order,
              data_record)
      SELECT TOP(1) 1 AS record_order,
					CONCAT(@Str_Field_Delimiter_Fbeginend, 'ACCOUNT NUMBER', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'SERIES CODE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'LOCATION CODE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'SET CODE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, '1099 CODE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'INSURANCE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'FF1', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'FF2', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'FF3', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'FF4', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					-- @Str_Field_Delimiter_Fbeginend, 'MERCHANT', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'DESCRIPTION', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'AMOUNT', @Str_Field_Delimiter_Fbeginend);


      INSERT #texport
             (record_order,
              data_record)
	  SELECT 2,
					CONCAT(@Str_Field_Delimiter_Fbeginend, left(isnull(pcaccount, ''), 20), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(series, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(location, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(setcode, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(f1099, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(Insurance, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff1column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff2column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff3column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff4column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					-- @Str_Field_Delimiter_Fbeginend, '', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(employee_name, ''), 30), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, isnull(transaction_amount, 0), @Str_Field_Delimiter_Fbeginend)
		FROM #tresultfinal
		WHERE record_type NOT IN ('CLR_LABOR', 'CLR_FRINGE')

      INSERT #texport
             (record_order,
              data_record)
	  SELECT 3,
					CONCAT(@Str_Field_Delimiter_Fbeginend, left(isnull(pcaccount, ''), 20), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(series, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(location, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(setcode, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(f1099, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(Insurance, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff1column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff2column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff3column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff4column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					-- @Str_Field_Delimiter_Fbeginend, '', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(employee_name, ''), 30), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, isnull(transaction_amount, 0), @Str_Field_Delimiter_Fbeginend)
		FROM #tresultfinal
		WHERE record_type IN ('CLR_LABOR')

      INSERT #texport
             (record_order,
              data_record)
	  SELECT 4,
					CONCAT(@Str_Field_Delimiter_Fbeginend, left(isnull(pcaccount, ''), 20), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(series, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(location, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(setcode, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(f1099, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(Insurance, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff1column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff2column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff3column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff4column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					-- @Str_Field_Delimiter_Fbeginend, '', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(employee_name, ''), 30), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, isnull(transaction_amount, 0), @Str_Field_Delimiter_Fbeginend)
		FROM #tresultfinal
		WHERE record_type IN ('CLR_FRINGE')


      SELECT data_record
      FROM   #texport
      ORDER  BY
        record_order,
        rec_id

--		select * from #tworking
--		select * from #tresult
--		select * from #tresultfinal
      --Clearing temp table---
      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tTrackingKeySet') IS NOT NULL
        DROP TABLE #tTrackingKeySet
  --Clearing end---
END

GO
