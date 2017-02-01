SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[rp_mpiphp] @P_Office           VARCHAR(50),
                                   @P_Client_Id      VARCHAR(MAX),
                                   @P_Union_From       VARCHAR(50),
                                   @P_Contract_from    VARCHAR(50),
                                   @P_Project_Id     VARCHAR(MAX),
                                   @P_Job_From         VARCHAR(50),
                                   @P_Invoice_Num_From     BIGINT,
                                   @P_Invoice_Num_To       BIGINT,
                                   @P_Batch_Id_From       BIGINT,
                                   @P_Batch_Id_to         BIGINT,
                                   @P_Invoice_Date_From DATE,
                                   @P_Invoice_Date_To   DATE,
                                   @P_Check_Date_From   DATE,
                                   @P_Check_Date_to     DATE,
                                   @P_Transmission_Date VARCHAR(10),
                                   @P_Rpt_Fmt           VARCHAR(50),
                                   @P_User_Id           INT,
                                   @P_Eor              TINYINT
AS
  BEGIN

      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      --  ---------------------------------
      --  check parameters/variables
      --  ---------------------------------
      DECLARE @SWGV_field_delimiter VARCHAR(2)
      DECLARE @SWGV_pTransmissionDate VARCHAR(10)
      DECLARE @SWGV_Benefit_Group_Id BIGINT
      DECLARE @SWGV_benefit_group VARCHAR(50)
	  DECLARE @Sql NVARCHAR(Max);

      IF UPPER(@P_Rpt_Fmt) = 'CSV'
        SET @SWGV_field_delimiter = '|'
      ELSE
        SET @SWGV_field_delimiter = ''

      IF @P_Transmission_Date IS NULL
        SET @SWGV_pTransmissionDate = format(GETDATE(), 'MMddyyyy')
      ELSE
        SET @SWGV_pTransmissionDate = @P_Transmission_Date

      SET @SWGV_Benefit_Group_Id =0
      SET @SWGV_benefit_group = 'MPIPHP'
      SET @SWGV_Benefit_Group_Id = (SELECT Benefit_Group_Id
                                   FROM   [CapsPay].cc_benefit_group
                                   WHERE  benefit_group = 'MPIPHP')

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id

      IF OBJECT_ID('tempdb..#tmp_job_id') IS NOT NULL
        DROP TABLE #tmp_job_id

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id

      IF OBJECT_ID('tempdb..#fringe_data') IS NOT NULL
        DROP TABLE #fringe_data

      IF OBJECT_ID('tempdb..#tmpTCUnits') IS NOT NULL
        DROP TABLE #tmpTCUnits

      IF OBJECT_ID('tempdb..#ps_fringe_data') IS NOT NULL
        DROP TABLE #ps_fringe_data

      IF OBJECT_ID('tempdb..#mpi_data') IS NOT NULL
        DROP TABLE #mpi_data

      IF OBJECT_ID('tempdb..#mpi_export') IS NOT NULL
        DROP TABLE #mpi_export

      IF OBJECT_ID('tempdb..#qual_period') IS NOT NULL
        DROP TABLE #qual_period

      IF OBJECT_ID('tempdb..#mpip_keys') IS NOT NULL
        DROP TABLE #mpip_keys

      IF OBJECT_ID('tempdb..#mpip_keys_agg') IS NOT NULL
        DROP TABLE #mpip_keys_agg

      IF OBJECT_ID('tempdb..#t_pension_units') IS NOT NULL
        DROP TABLE #t_pension_units

      ----------------------------------------------------------------------------------------------------
	  CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql




      CREATE TABLE #tmp_union_local_id
        (
           union_local_id INT
        )

      SET @Sql='INSERT INTO #tmp_union_local_id Select '
               + REPLACE(@P_Union_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql
	  

      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        )

      SET @Sql='INSERT INTO #tmp_contract_id Select '
               + REPLACE(@P_Contract_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql


      CREATE TABLE #tmp_job_id
        (
           job_id INT
        )

      SET @Sql='INSERT INTO #tmp_job_id Select '
               + REPLACE(@P_Job_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql





      CREATE TABLE #mpi_data
        (
           invoice_num            VARCHAR(20) DEFAULT '' NOT NULL,
           contract_type          VARCHAR(100) DEFAULT '' NOT NULL,
           contract_name          VARCHAR(200) DEFAULT '' NOT NULL,
           mpiphp_employer_number VARCHAR(20) DEFAULT '' NOT NULL,
           corp_name              VARCHAR(45) DEFAULT NULL,
           mpiphp_client_number   VARCHAR(20) DEFAULT '' NOT NULL,
           Client_Name            VARCHAR(100) NOT NULL,
           mpiphp_production_id   VARCHAR(20) DEFAULT '' NOT NULL,
           Proj_Name              VARCHAR(100) NOT NULL,
           mpiphp_production_code VARCHAR(20) DEFAULT '' NOT NULL,
           SSN                    VARCHAR(10) NOT NULL,
           employee_name          VARCHAR(95) DEFAULT '' NOT NULL,
           address_1              VARCHAR(60) DEFAULT '' NOT NULL,
           address_2              VARCHAR(40) DEFAULT '' NOT NULL,
           city                   VARCHAR(30) DEFAULT '' NOT NULL,
           state                  VARCHAR(2) DEFAULT '' NOT NULL,
           zip                    VARCHAR(10) DEFAULT '' NOT NULL,
           country                VARCHAR(2) DEFAULT NULL,
           foreign_address        CHAR(1) DEFAULT '' NOT NULL,
           gender                 CHAR(1) DEFAULT NULL,
           birth_date             VARCHAR(10) DEFAULT NULL,
           weeks_worked           INT DEFAULT 0 NOT NULL,
           period_begin_date      VARCHAR(10) DEFAULT NULL,
           period_end_date        VARCHAR(10) DEFAULT NULL,
           qual_period            BIGINT,
           pay_rate               DECIMAL(20, 4) NOT NULL,
           iap_hours              DECIMAL(10, 2) DEFAULT NULL,
           iap_amount             DECIMAL(20, 2) DEFAULT NULL,
           union_code             VARCHAR(20) DEFAULT NULL,
           occ_code               VARCHAR(20) NOT NULL,
           sched                  VARCHAR(1) DEFAULT '' NOT NULL,
           rate_group             VARCHAR(10) DEFAULT '' NOT NULL,
           plan_code              VARCHAR(1) DEFAULT '' NOT NULL,
           ref_id                 VARCHAR(20) DEFAULT '' NOT NULL,
           fringe_rate            DECIMAL(13, 6) DEFAULT NULL,
           fringe_rate_group      VARCHAR(25) DEFAULT NULL,
           Pay_Sheet_Id            BIGINT DEFAULT NULL,
           effective_scale_rate   DECIMAL(20, 6) NULL,
           Timecard_Day_Id         BIGINT DEFAULT NULL,
           Pay_Card_Id             BIGINT DEFAULT NULL,
           is_negative_adjustment SMALLINT DEFAULT NULL,
           Schedule_Occupation_Id   BIGINT DEFAULT NULL,
           ---------------------------------------------
           union_id               VARCHAR (50),
           is_dga_vacation        SMALLINT,
           fringe_effective_date  DATE,
           occ_description        VARCHAR(150),
           fringe_description     VARCHAR(150),
           Timecard_Header_Id      BIGINT
        ---------------------------------------------
        )

      --  output table
      CREATE INDEX mpi_data_idx_Pay_Sheet_Id
        ON #mpi_data (Pay_Sheet_Id)

      CREATE INDEX mpi_data_idx_Schedule_Occupation_Id
        ON #mpi_data (Schedule_Occupation_Id)

      CREATE TABLE #mpi_export
        (
           ID           INT IDENTITY,
           record_order INT NOT NULL,
           mpi_record   VARCHAR(8000) DEFAULT '' NOT NULL
        )

      --	qualifying periods (move this to actual table (or formula) later)
      CREATE TABLE #qual_period
        (
           Table_Id       BIGINT IDENTITY,
           qp_start_date DATETIME,
           qp_end_date   DATETIME
        )

      CREATE INDEX SWI_qual_period
        ON #qual_period(Table_Id)

      -- 	set qualifying periods (published on MPI website)
      INSERT #qual_period
             (qp_start_date,
              qp_end_date)
      SELECT '2012-12-23',
             '2013-01-26 23:59:59.000'
      UNION
      SELECT '2013-01-27',
             '2013-02-23 23:59:59.000'
      UNION
      SELECT '2013-02-24',
             '2013-03-23 23:59:59.000'
      UNION
      SELECT '2013-03-24',
             '2013-04-23 23:59:59.000'
      UNION
      SELECT '2013-04-21',
             '2013-05-25 23:59:59.000'
      UNION
      SELECT '2013-05-26',
             '2013-06-22 23:59:59.000'
      UNION
      SELECT '2013-06-23',
             '2013-07-20 23:59:59.000'
      UNION
      SELECT '2013-07-21',
             '2013-08-24 23:59:59.000'
      UNION
      SELECT '2013-08-25',
             '2013-09-21 23:59:59.000'
      UNION
      SELECT '2013-09-22',
             '2013-10-26 23:59:59.000'
      UNION
      SELECT '2013-10-27',
             '2013-11-23 23:59:59.000'
      UNION
      SELECT '2013-11-24',
             '2013-12-21 23:59:59.000'
      UNION
      SELECT '2013-12-22',
             '2014-01-25 23:59:59.000'
      UNION
      SELECT '2014-01-26',
             '2014-02-22 23:59:59.000'
      UNION
      SELECT '2014-02-23',
             '2014-03-22 23:59:59.000'
      UNION
      SELECT '2014-03-23',
             '2014-04-19 23:59:59.000'
      UNION
      SELECT '2014-04-20',
             '2014-05-24 23:59:59.000'
      UNION
      SELECT '2014-05-25',
             '2014-06-21 23:59:59.000'
      UNION
      SELECT '2014-06-22',
             '2014-07-26 23:59:59.000'
      UNION
      SELECT '2014-07-27',
             '2014-08-23 23:59:59.000'
      UNION
      SELECT '2014-08-24',
             '2014-09-20 23:59:59.000'
      UNION
      SELECT '2014-09-21',
             '2014-10-25 23:59:59.000'
      UNION
      SELECT '2014-10-26',
             '2014-11-22 23:59:59.000'
      UNION
      SELECT '2014-11-23',
             '2014-12-20 23:59:59.000'
      UNION
      SELECT '2014-12-21',
             '2015-01-24 23:59:59.000'
      UNION
      SELECT '2015-01-25',
             '2015-02-21 23:59:59.000'
      UNION
      SELECT '2015-02-22',
             '2015-03-21 23:59:59.000'
      UNION
      SELECT '2015-03-22',
             '2015-04-25 23:59:59.000'
      UNION
      SELECT '2015-04-26',
             '2015-05-23 23:59:59.000'
      UNION
      SELECT '2015-05-24',
             '2015-06-20 23:59:59.000'
      UNION
      SELECT '2015-06-21',
             '2015-07-25 23:59:59.000'
      UNION
      SELECT '2015-07-26',
             '2015-08-22 23:59:59.000'
      UNION
      SELECT '2015-08-23',
             '2015-09-19 23:59:59.000'
      UNION
      SELECT '2015-09-20',
             '2015-10-24 23:59:59.000'
      UNION
      SELECT '2015-10-25',
             '2015-11-21 23:59:59.000'
      UNION
      SELECT '2015-11-22',
             '2016-12-31 23:59:59.000'

      SELECT isnull(#qual_period.Table_Id, 0) AS qual_period,
             MAX(inv.invoice_num) AS invoice_num,
             tcHeader.Pay_Sheet_Id,
             MAX(tcHeader.timecard_header_id) AS Pay_Card_Id,
             MAX(CONVERT(SMALLINT, ISNULL(tcha.is_negative_adjustment, 0))) AS is_negative_adjustment,
             billing.Timecard_Header_Id,
             proj.Proj_Name,
             MAX(unLocal.Union_Local_Id) AS Union_Local_Id,
             MAX(cont.Contract_Id) AS Contract_Id,
             COALESCE(MAX(billing.Schedule_Occupation_Id), MAX(tcDay.Schedule_Occupation_Id)) AS Schedule_Occupation_Id,
             COALESCE(unContBenefit.union_code, MAX(unLocal.Union_Local_Id)) AS union_code,
             MAX(ct.contract_type) AS contract_type,
             MAX(cont.contract_name) AS contract_name,
             unContBenefit.rate_group AS rate_group,
             unContBenefit.production_code,
             --    '' AS occ_code,
             isnull(CONVERT(VARCHAR, hgScheduleOcc.occ_code), '') AS occ_code,
             billing.fringe_rate,
             MAX(billing.calc_by) AS calc_by,
             MAX(billing.multiplier_code) AS multiplier_code,
             CASE
               WHEN MAX(tcDay.hourly_pay_rate) = 0 THEN
                 isnull(MAX(tcDay.pay_rate), 0)
               ELSE
                 MAX(tcDay.hourly_pay_rate)
             END AS pay_rate,
             CAST(0 AS DECIMAL(10, 2)) AS iap_hours,
             SUM(isnull(billing.fringe_amount, 0)) AS fringe_amount,
             billing.Fr_Fringe_Line_Id,
             frLine.Fr_Fringe_Rule_Id,
             billing.fringe_effective_date,
             SPACE(25) AS fringe_rate_group,
             frLine.pay_type_code,
             frType.Fr_Fringe_type_Id,
             CAST(0000000.00000 AS DECIMAL(10, 5)) AS effective_scale_rate,
             billing.Timecard_Day_Id,
             billing.fringe_effective_date AS group_effective_date,
             MAX(unLocal.union_id) AS union_id,
             iif(MAX(payType.Pay_Card_Id) IS NOT NULL, 1, 0) AS is_dga_vacation,
             MAX(COALESCE(hgScheduleOcc.description, '')) AS occ_description,
             MAX(frType.description) AS fringe_description
      INTO   #fringe_data
      FROM   [CapsPay].pr_invoice_group inv_grp
             INNER JOIN [CapsPay].pr_invoice inv
                     ON inv_grp.Invoice_group_Id = inv.Invoice_group_Id
                        AND inv.Is_Deleted = 0
             INNER JOIN [CapsPay].pa_batch batch
                     ON inv.Invoice_Id = batch.Invoice_Id
                        AND batch.Is_Deleted = 0
             --INNER JOIN [CapsPay].tc_timecard_header payCard
             --        ON batch.Batch_Id = payCard.Batch_Id
             --           AND payCard.Is_Deleted = 0
             INNER JOIN [CapsPay].tc_timecard_header tcHeader
                     ON batch.Batch_Id = tcHeader.Batch_Id
                        AND tcHeader.Is_Deleted = 0
		     LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha 
					 ON tcHeader.timecard_header_id = tcha.timecard_header_id
                        AND tcha.is_deleted = 0
             INNER JOIN [CapsPay].tc_timecard_day tcDay
                     ON tcHeader.Timecard_Header_Id = tcDay.Timecard_Header_Id
                        AND tcDay.Is_Deleted = 0
             INNER JOIN [CapsPay].ax_office office
                     ON batch.Office_Id = office.Office_Id
             --INNER JOIN [CapsPay].em_project_employee emp_proj
             --        ON payCard.Project_employee_Id = emp_proj.Project_employee_Id
             INNER JOIN [CapsPay].cl_project proj
                     ON batch.Project_Id = proj.Project_Id
             INNER JOIN [CapsPay].cl_client cli
                     ON proj.Client_Id = cli.Client_Id
             INNER JOIN [CapsPay].tc_fringe billing
                     ON tcHeader.Timecard_header_Id = billing.Timecard_header_Id
					 and tcDay.Timecard_Day_Id = billing.Timecard_Day_Id
                        AND billing.Is_Deleted = 0
             INNER JOIN [CapsPay].fr_fringe_line frLine
                     ON billing.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
             INNER JOIN [CapsPay].fr_fringe_type frType
                     ON frLine.Fr_Fringe_type_Id = frType.Fr_Fringe_type_Id
             INNER JOIN [CapsPay].hg_schedule_occupation hgScheduleOcc
                     ON COALESCE(billing.Schedule_Occupation_Id, tcDay.Schedule_Occupation_Id) = hgScheduleOcc.Schedule_Occupation_Id
             INNER JOIN [CapsPay].hg_schedule hgSchedule
                     ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
             INNER JOIN [CapsPay].hg_union_contract unCont
                     ON hgSchedule.Union_Contract_Id = unCont.Union_Contract_Id
             INNER JOIN [CapsPay].ax_union_local unLocal
                     ON unCont.Union_Local_Id = unLocal.Union_Local_Id
             INNER JOIN [CapsPay].hg_contract cont
                     ON unCont.Contract_Id = cont.Contract_Id
			 INNER JOIN [Capspay].Hg_Contract_Type ct 
					ON ct.contract_type_id = cont.contract_type_id
             INNER JOIN [CapsPay].hg_union_contract_benefit_group unContBenefit
                     ON unCont.Union_Contract_Id = unContBenefit.Union_Contract_Id
                        AND unContBenefit.Is_Deleted = 0
             INNER JOIN [CapsPay].cc_benefit_group BenefitGroup		   
                    ON unContBenefit.Benefit_Group_Id = BenefitGroup.Benefit_Group_Id
                       AND BenefitGroup.Is_Deleted = 0
             LEFT JOIN #qual_period
                    ON (tcDay.g_date >= #qual_period.qp_start_date
                        AND tcDay.g_date <= #qual_period.qp_end_date)
             LEFT JOIN (SELECT timecard_header_id,
                               MAX(hgScheduleOcc.description) AS occ_description
                        FROM   [CapsPay].tc_timecard_gross
						      INNER JOIN [capspay].hg_schedule_occupation hgScheduleOcc 
								ON tc_timecard_gross.Schedule_Occupation_id = hgScheduleOcc.Schedule_Occupation_id
							  INNER JOIN [capspay].hg_schedule hgSchedule ON hgScheduleOcc.Schedule_id = hgSchedule.Schedule_id
                        WHERE  tc_timecard_gross.Is_Deleted = 0
                        GROUP  BY
                         timecard_header_id) AS pcGross
                    ON tcHeader.timecard_header_id = pcGross.timecard_header_id
             LEFT JOIN (SELECT DISTINCT
                               timecard_header_id as Pay_Card_Id
                        FROM   [CapsPay].tc_timecard_gross pcGross
                               JOIN [CapsPay].pr_pay_type payType
                                 ON pcGross.Pay_Type_Id = payType.Pay_Type_Id
                        WHERE  payType.description = 'DGA VACATION'
                               AND payType.Is_Deleted = 0
                               AND payType.is_fringeable = 1) payType
                    ON pcGross.Timecard_Header_Id = payType.Pay_Card_Id
      WHERE  inv_grp.Is_Deleted = 0
             AND inv_grp.Eor_Id = @P_Eor
             AND inv_grp.is_sent_to_accounting = 1
             AND (@P_Invoice_Num_From IS NULL
                   OR (inv.invoice_num >= @P_Invoice_Num_From
                       AND inv.invoice_num <= @P_Invoice_Num_To))
             AND (@P_Batch_Id_From IS NULL
                   OR (batch.Batch_Id >= @P_Batch_Id_From
                       AND batch.Batch_Id <= @P_Batch_Id_to))
             AND (@P_Invoice_Date_From IS NULL
                   OR (inv_grp.pay_date >= @P_Invoice_Date_From
                       AND inv_grp.pay_date <= @P_Invoice_Date_To))
             AND (@P_Check_Date_From IS NULL
                   OR (inv_grp.pay_date >= @P_Check_Date_From
                       AND inv_grp.pay_date <= @P_Check_Date_to))
             AND (@P_Union_From IS NULL
                   OR (unLocal.Union_Local_Id IN (SELECT union_local_id
                                         FROM   #tmp_union_local_id)))
             AND (@P_Contract_from IS NULL
                   OR (cont.Contract_Id IN (SELECT contract_id
                                         FROM   #tmp_contract_id)))
                          AND (@P_Office IS NULL
			 OR (office.Office_Id = @P_Office))
             AND (@P_Client_Id IS NULL
                   OR (cli.client_id IN (SELECT client_id
                                         FROM   #tmp_client_id)))
             AND (@P_Project_Id IS NULL
                   OR (Proj.project_id IN (SELECT project_id
											FROM   #tmp_project_id)))
             AND (@P_Job_From IS NULL
                   OR (proj.job_number IN (SELECT job_id
                                         FROM   #tmp_job_id)))
		   AND BenefitGroup.Benefit_Group='MPIPHP'


      GROUP  BY
        tcHeader.Pay_Sheet_Id,
        proj.Proj_Name,
        billing.Timecard_Header_Id,
        isnull(#qual_period.Table_Id, 0),
        unLocal.Union_Local_Id,
        isnull(CONVERT(VARCHAR, hgScheduleOcc.occ_code), ''),
        unContBenefit.union_code,
        unContBenefit.rate_group,
        unContBenefit.production_code,
        billing.fringe_rate,
        tcHeader.timecard_header_id,
        billing.Fr_Fringe_Line_Id,
        frLine.Fr_Fringe_Rule_Id,
        billing.fringe_effective_date,
        frLine.pay_type_code,
        frType.Fr_Fringe_type_Id,
        billing.Timecard_Day_Id;

      SELECT DISTINCT
             inv.invoice_num,
             tcHeader.Pay_Sheet_Id,
             tcHeader.Timecard_Header_Id,
             tcDay.Schedule_Occupation_Id,
			isnull(#qual_period.Table_Id, 0) AS qual_period,
			#qual_period.qp_start_date,
			#qual_period.qp_end_date,
             tcHeader.timecard_header_id AS Pay_Card_Id,
             tcDay.Timecard_Day_Id,
             tcDay.g_date,
             SPACE(11) AS ssn,
             billing.Fr_Fringe_Line_Id,
             billing.multiplier_code,
             CAST(billing.fringe_rate AS DECIMAL(13, 6)) AS fringe_rate,
             CAST(SPACE(25) AS VARCHAR(25)) AS fringe_rate_group,
             CAST(billing.fringe_effective_date AS DATETIME) AS fringe_effective_date,
             CAST(billing.fringe_effective_date AS DATETIME) AS group_effective_date,
             CAST(0000000.00000 AS DECIMAL(20, 6)) AS effective_scale_rate,
             CAST(0000000.00000 AS DECIMAL(20, 6)) AS iap_hours,
             CAST(billing.fringe_amount AS DECIMAL(18, 2)) AS iap_amount
      INTO   #mpip_keys
      FROM   [CapsPay].pr_invoice_group inv_grp
             INNER JOIN [CapsPay].pr_invoice inv
                     ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                        AND inv.Is_Deleted = 0
             INNER JOIN [CapsPay].pa_batch batch
                     ON inv.Invoice_Id = batch.Invoice_Id
                        AND batch.Is_Deleted = 0
             INNER JOIN [CapsPay].tc_timecard_header tcHeader
                     ON batch.Batch_Id = tcHeader.Batch_Id
                        AND tcHeader.Is_Deleted = 0
             INNER JOIN [CapsPay].ax_office office
                     ON batch.Office_Id = office.Office_Id
             --INNER JOIN [CapsPay].em_project_employee emp_proj
             --        ON payCard.Project_Employee_Id = emp_proj.Project_Employee_Id
             INNER JOIN [CapsPay].cl_project proj
                     ON batch.Project_Id = proj.Project_Id
             INNER JOIN [CapsPay].cl_client cli
                     ON proj.Client_iD = cli.Client_iD
             --INNER JOIN [CapsPay].tc_timecard_header tcHeader
             --        ON payCard.Timecard_Header_Id = tcHeader.Timecard_Header_Id
             --           AND tcHeader.Is_Deleted = 0
             INNER JOIN [CapsPay].tc_timecard_day tcDay
					 ON tcHeader.Timecard_Header_Id = tcDay.Timecard_Header_Id
                        AND tcDay.Is_Deleted = 0
             INNER JOIN [CapsPay].tc_fringe billing
                     ON tcHeader.Timecard_Header_Id = billing.Timecard_Header_Id
					    and tcDay.Timecard_Day_Id = billing.Timecard_Day_Id
                        AND billing.Is_Deleted = 0
             INNER JOIN [CapsPay].fr_fringe_line frLine
                     ON billing.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
             INNER JOIN [CapsPay].fr_fringe_type frType
                     ON frLine.Fr_Fringe_type_Id = frType.Fr_Fringe_type_Id
             INNER JOIN [CapsPay].hg_schedule_occupation hgScheduleOcc
                     ON COALESCE(billing.Schedule_Occupation_Id, tcDay.Schedule_Occupation_Id) = hgScheduleOcc.Schedule_Occupation_Id
             INNER JOIN [CapsPay].hg_schedule hgSchedule
                     ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
             INNER JOIN [CapsPay].hg_union_contract unCont
                     ON hgSchedule.Union_Contract_Id = unCont.Union_Contract_Id
             INNER JOIN [CapsPay].ax_union_local unLocal
                     ON unCont.Union_Local_Id = unLocal.Union_Local_Id
             INNER JOIN [CapsPay].hg_contract cont
                     ON unCont.Contract_Id = cont.Contract_Id
			 INNER JOIN [Capspay].Hg_Contract_Type ct 
					ON ct.contract_type_id = cont.contract_type_id
             INNER JOIN [CapsPay].hg_union_contract_benefit_group unContBenefit
                     ON unCont.Union_Contract_Id = unContBenefit.Union_Contract_Id
                        AND unContBenefit.Is_Deleted = 0
             INNER JOIN [CapsPay].cc_benefit_group BenefitGroup
                    ON unContBenefit.Benefit_Group_Id = BenefitGroup.Benefit_Group_Id
                       AND BenefitGroup.Is_Deleted = 0
             LEFT JOIN #qual_period
                    ON (tcDay.g_date >= #qual_period.qp_start_date
                        AND tcDay.g_date <= #qual_period.qp_end_date)
             LEFT JOIN (SELECT timecard_header_id AS Pay_Card_Id,
                               MAX(hgScheduleOcc.description) AS occ_description
                        FROM   [CapsPay].tc_timecard_gross
						      INNER JOIN [capspay].hg_schedule_occupation hgScheduleOcc 
								ON tc_timecard_gross.Schedule_Occupation_id = hgScheduleOcc.Schedule_Occupation_id
							  INNER JOIN [capspay].hg_schedule hgSchedule ON hgScheduleOcc.Schedule_id = hgSchedule.Schedule_id
                        WHERE  tc_timecard_gross.Is_Deleted = 0
                        GROUP  BY
                         timecard_header_Id) AS pcGross
                    ON tcHeader.timecard_header_id = pcGross.Pay_Card_Id
             LEFT JOIN (SELECT DISTINCT
                               timecard_header_id as Pay_Card_Id
                        FROM   [CapsPay].tc_timecard_gross pcGross
                               JOIN [CapsPay].pr_pay_type payType
                                 ON pcGross.Pay_Type_Id = payType.Pay_Type_Id
                        WHERE  payType.description = 'DGA VACATION'
                               AND payType.Is_Deleted = 0
                               AND payType.is_fringeable = 1) payType
                    ON pcGross.Pay_Card_id = payType.Pay_Card_Id
      WHERE  inv_grp.Is_Deleted = 0
             AND inv_grp.Eor_Id = @P_Eor
             AND inv_grp.is_sent_to_accounting = 1
             AND (@P_Invoice_Num_From IS NULL
                   OR (inv.invoice_num >= @P_Invoice_Num_From
                       AND inv.invoice_num <= @P_Invoice_Num_To))
             AND (@P_Batch_Id_From IS NULL
                   OR (batch.Batch_Id >= @P_Batch_Id_From
                       AND batch.Batch_Id <= @P_Batch_Id_to))
             AND (@P_Invoice_Date_From IS NULL
                   OR (inv_grp.pay_date >= @P_Invoice_Date_From
                       AND inv_grp.pay_date <= @P_Invoice_Date_To))
             AND (@P_Check_Date_From IS NULL
                   OR (inv_grp.pay_date >= @P_Check_Date_From
                       AND inv_grp.pay_date <= @P_Check_Date_to))
             AND (@P_Union_From IS NULL
                   OR (unLocal.Union_Local_Id IN (SELECT union_local_id
                                         FROM   #tmp_union_local_id)))
             AND (@P_Contract_from IS NULL
                   OR (cont.contract_id IN (SELECT contract_id
                                           FROM   #tmp_contract_id)))
             AND (@P_Office IS NULL
			 OR (office.Office_Id = @P_Office))
             AND (@P_Client_Id IS NULL
                   OR (cli.client_id IN (SELECT client_id
                                         FROM   #tmp_client_id)))
             AND (@P_Project_Id IS NULL
                   OR (Proj.project_id IN (SELECT project_id
                                           FROM   #tmp_project_id)))
             AND (@P_Job_From IS NULL
                   OR (proj.job_number IN (SELECT job_id
                                         FROM   #tmp_job_id)))
		   AND BenefitGroup.Benefit_Group='MPIPHP'

      UPDATE #mpip_keys
      SET    #mpip_keys.ssn = ps.ssn
      FROM   #mpip_keys
             JOIN [CapsPay].ps_pay_sheet ps
               ON ps.Pay_Sheet_Id = #mpip_keys.Pay_Sheet_Id
                  AND ps.Is_Deleted = 0;

      UPDATE #fringe_data
      SET    #fringe_data.group_effective_date = tc_timecard_day.g_date
      FROM   #fringe_data
             JOIN [CapsPay].tc_timecard_day
               ON #fringe_data.Timecard_Day_Id = tc_timecard_day.Timecard_Day_Id
                  AND tc_timecard_day.Is_Deleted = 0;

      UPDATE #fringe_data
      SET    group_effective_date = CapsPay.fn_get_fringe_effective_date(Fr_Fringe_Line_Id, group_effective_date);

      UPDATE #fringe_data
      SET    effective_scale_rate = CASE
                                      WHEN multiplier_code != '1XNGHWG' THEN
                                        CASE
										  WHEN [CapsPay].[fn_get_scale_rate_by_Schedule_Occupation_Id](pcGross.Schedule_Occupation_Id, pcGross.work_start_date) = 0 THEN
                                            pcGross.G_Calc_Pay_Rate 
                                          ELSE
                                               [CapsPay].[fn_get_scale_rate_by_Schedule_Occupation_Id](pcGross.Schedule_Occupation_Id, pcGross.work_start_date)
                                        END
                                      ELSE
                                        CASE
                                          WHEN isnull(pcGross.benefit_hourly_scale_rate, 0) = 0 THEN
                                            -- pcGross.hourly_pay_rate
                                            pcGross.G_Calc_Pay_Rate
                                          ELSE
                                            pcGross.benefit_hourly_scale_rate
                                        END
                                    END
      FROM   #fringe_data fd
             JOIN [CapsPay].tc_timecard_gross pcGross
               ON fd.Timecard_Header_Id = pcGross.Timecard_Header_Id
                  AND fd.Timecard_Day_Id = pcGross.Timecard_Day_Id
                  AND pcGross.Schedule_Occupation_Id = fd.Schedule_Occupation_Id
                  AND pcGross.Is_Deleted = 0
			  INNER JOIN capspay.pr_pay_type pt ON pcGross.Pay_type_id = pt.Pay_type_id
      WHERE  pt.is_fringeable = 1;

      UPDATE #mpip_keys
      SET    #mpip_keys.group_effective_date = g_date;

      UPDATE #fringe_data
      SET    group_effective_date = CapsPay.fn_get_fringe_effective_date(Fr_Fringe_Line_Id, group_effective_date);

      UPDATE #mpip_keys
      SET    iap_hours = CASE
                           WHEN isnull(pcgross.G_pension_hours, 0) = 0 THEN
                             -- ROUND(pcgross.pay_units, 1)
								0
                           ELSE
                             ROUND(pcgross.G_pension_hours, 1)
                         END,
             [effective_scale_rate] = CASE
                                        WHEN multiplier_code != '1XNGHWG' THEN
                                          CASE
                                            WHEN [CapsPay].[fn_get_scale_rate_by_Schedule_Occupation_Id](pcGross.Schedule_Occupation_Id, pcGross.work_start_date)= 0 THEN
											    ROUND(pcGross.g_calc_pay_rate, 1)
                                            ELSE
                                                ROUND([CapsPay].[fn_get_scale_rate_by_Schedule_Occupation_Id](pcGross.Schedule_Occupation_Id, pcGross.work_start_date), 1)
                                          END
                                        ELSE
                                          CASE
                                            WHEN isnull(pcGross.benefit_hourly_scale_rate, 0) = 0 THEN
                                              ROUND(pcGross.hourly_pay_rate, 1)
                                            ELSE
                                              ROUND(pcGross.benefit_hourly_scale_rate, 1)
                                          END
                                      END
      FROM   #mpip_keys keys
             JOIN [CapsPay].tc_timecard_gross pcGross
               ON keys.Timecard_Header_Id = pcGross.Timecard_Header_Id
                  AND keys.Timecard_Day_Id = pcGross.Timecard_Day_Id
                  AND pcGross.Schedule_Occupation_Id = keys.Schedule_Occupation_Id
                  AND pcGross.Is_Deleted = 0
			join [CapsPay].pr_pay_type pt on pcGross.pay_type_id = pt.pay_type_id
				AND pt.is_fringeable = 1


      SELECT keys.ssn,
             keys.Timecard_Header_Id,
             keys.Timecard_Day_Id,
             keys.Schedule_Occupation_Id,
             SUM(CASE
                   WHEN isnull(pcgross.g_pension_hours, 0) = 0 THEN
                     -- ROUND(pcgross.pay_units, 1)
					 0
                   ELSE
                     ROUND(pcgross.g_pension_hours, 1)
                 END) AS iap_hours
      INTO   #iap_hours
      FROM   #mpip_keys keys
             JOIN [CapsPay].tc_timecard_gross pcGross
               ON keys.Timecard_Header_Id = pcGross.Timecard_Header_Id
                  AND keys.Timecard_Day_Id = pcGross.Timecard_Day_Id
                  AND pcGross.Schedule_Occupation_Id = keys.Schedule_Occupation_Id
                  AND pcGross.Is_Deleted = 0
				join [CapsPay].pr_pay_type pt on pcGross.pay_type_id = pt.pay_type_id
					AND pt.is_fringeable = 1

      GROUP  BY
        keys.ssn,
        keys.Timecard_Header_Id,
        keys.Timecard_Day_Id,
        keys.Schedule_Occupation_Id;

      UPDATE #mpip_keys
      SET    #mpip_keys.iap_hours = #iap_hours.iap_hours
      FROM   #mpip_keys
             JOIN #iap_hours
               ON #mpip_keys.Timecard_Header_Id = #iap_hours.Timecard_Header_Id
                  AND #mpip_keys.Schedule_Occupation_Id = #iap_hours.Schedule_Occupation_Id
                  AND #mpip_keys.Timecard_Day_Id = #iap_hours.Timecard_Day_Id;

      SELECT ps.payee,
             ps.ssn,
             ps.last_name,
             t2.Pay_Sheet_Id,
             t2.qual_period,
             t2.units,
             t2.effective_scale_rate,
             t2.Schedule_Occupation_Id,
             t2.fringe_effective_date
      INTO   #t_units
      FROM   (SELECT Pay_Sheet_Id,
                     qual_period,
                     SUM(isnull(units, 0)) units,
                     effective_scale_rate,
                     Schedule_Occupation_Id,
                     fringe_effective_date,
                     MIN(pay_rate) pay_rate_min,
                     MAX(pay_rate) pay_rate_max
              FROM   (SELECT fd.Pay_Sheet_Id,
                             fd.qual_period,
                             pcg.work_start_date,
                             pt.is_fringeable,
                             CASE
                               WHEN isnull(pcg.g_pension_hours, 0) = 0 THEN
                                 -- pcg.pay_units
								 0
                               ELSE
                                 pcg.g_pension_hours
                             END AS units,
                             fd.Schedule_Occupation_Id,
                             fd.effective_scale_rate,
                             fd.group_effective_date AS fringe_effective_date,
                             fd.pay_rate
                      FROM   #fringe_data fd
                             JOIN [CapsPay].tc_timecard_gross pcg
                               ON pcg.Timecard_Day_Id = fd.Timecard_Day_Id
                                  AND pcg.Is_Deleted = 0
							join [CapsPay].pr_pay_type pt on pcg.pay_type_id = pt.pay_type_id
								AND pt.is_fringeable = 1
				) t1
              WHERE  is_fringeable = 1
              GROUP  BY
               Pay_Sheet_Id,
               qual_period,
               effective_scale_rate,
               Schedule_Occupation_Id,
               fringe_effective_date --,	   pay_rate
             ) t2
             JOIN [CapsPay].ps_pay_sheet ps
               ON t2.Pay_Sheet_Id = ps.Pay_Sheet_Id
                  AND ps.Is_Deleted = 0
      ORDER  BY
        ps.last_name,
        ps.first_name,
        ps.payee;


      SELECT qual_period,
             invoice_num,
             Pay_Sheet_Id,
             Pay_Card_Id,
             is_negative_adjustment,
             Timecard_Header_Id,
             Proj_Name,
             Union_Local_Id,
             Contract_Id,
             Schedule_Occupation_Id,
             union_code,
             contract_type,
             contract_name,
             rate_group,
             production_code,
             occ_code,
             fringe_rate,
             calc_by,
             MAX(multiplier_code) AS multiplier_code,
             pay_rate,
             iap_hours,
             SUM(fringe_amount) fringe_amount,
             Fr_Fringe_Line_Id,
             Fr_Fringe_Rule_Id,
             fringe_effective_date,
             fringe_rate_group,
             pay_type_code,
             Fr_Fringe_type_Id,
             effective_scale_rate,
             MAX(Timecard_Day_Id) Timecard_Day_Id,
             group_effective_date,
             union_id,
             is_dga_vacation,
             occ_description,
             fringe_description
      INTO   #fringe_data2
      FROM   #fringe_data
      GROUP  BY
        qual_period,
        invoice_num,
        Pay_Sheet_Id,
        Pay_Card_Id,
        is_negative_adjustment,
        Timecard_Header_Id,
        Proj_Name,
        Union_Local_Id,
        Contract_Id,
        Schedule_Occupation_Id,
        union_code,
        contract_type,
        contract_name,
        rate_group,
        production_code,
        occ_code,
        fringe_rate,
        calc_by,
        --        multiplier_code,
        pay_rate,
        iap_hours,
        Fr_Fringe_Line_Id,
        Fr_Fringe_Rule_Id,
        fringe_effective_date,
        fringe_rate_group,
        pay_type_code,
        Fr_Fringe_type_Id,
        effective_scale_rate,
        group_effective_date,
        union_id,
        is_dga_vacation,
        occ_description,
        fringe_description

      TRUNCATE TABLE #fringe_data;

      INSERT INTO #fringe_data
      SELECT *
      FROM   #fringe_data2;

      -- ------------------------------------------------------
      -- 1.) get a list of all fringes used in this fringe rule
      IF OBJECT_ID('tempdb..#tmpFringes') IS NOT NULL
        DROP TABLE #tmpFringes

      SELECT DISTINCT
             fr.fringe_code,
             fr.fringe_description,
             fl.Fr_Fringe_Line_Id,
             f.Fr_Fringe_Rule_Id,
             -- 	fl.Fr_Fringe_Rule_Id, 
             fl.Fr_Fringe_type_Id,
             fl.pay_type_code,
             f.fringe_effective_date,
             -- fd.effective_date, 
             fd.expiry_date,
             fd.amount
      INTO   #tmpFringes
      FROM   #fringe_data f
             JOIN [CapsPay].fr_fringe_line fl
               ON f.Fr_Fringe_Line_Id = fl.Fr_Fringe_Line_Id
             JOIN [CapsPay].fr_fringe_line_detail fd
               ON fl.Fr_Fringe_Line_Id = fd.Fr_Fringe_Line_Id
                  AND fl.Is_Deleted = 0
                  AND fd.Is_Deleted = 0
                  AND f.fringe_effective_date = fd.effective_date
             JOIN [CapsPay].fr_fringe_rule fr
               ON fl.Fr_Fringe_Rule_Id = fr.Fr_Fringe_Rule_Id
                  AND fr.Is_Deleted = 0
                  AND fl.Is_Deleted = 0
                  AND fd.Is_Deleted = 0 -- WHERE fr.Fr_Fringe_Rule_Id = 339 -- 622
      ORDER  BY
        f.Fr_Fringe_Rule_Id,
        fl.pay_type_code,
        f.fringe_effective_date,
        fr.fringe_code,
        fr.fringe_description,
        fl.Fr_Fringe_Line_Id,
        fl.Fr_Fringe_type_Id,
        fd.expiry_date --,		fd.amount

      -- ----------------------------------------------------------
      -- ----------------------------------------------------------
      -- 2.) get a list of all fringes that are have multiple rates
      IF OBJECT_ID('tempdb..#tmpMultiFringeCodes') IS NOT NULL
        DROP TABLE #tmpMultiFringeCodes

      SELECT pay_type_code,
             Fr_Fringe_Rule_Id,
             COUNT(*) AS cnt
      INTO   #tmpMultiFringeCodes
      FROM   #tmpFringes
      GROUP  BY
        pay_type_code,
        Fr_Fringe_Rule_Id
      HAVING
        COUNT(*) > 1

      -- ----------------------------------------------------------
      -- ----------------------------------------------------------
      -- 3.) get rate groups
      IF OBJECT_ID('tempdb..#tmpRateGroup') IS NOT NULL
        DROP TABLE #tmpRateGroup

      SELECT #tmpFringes.*
      INTO   #tmpRateGroup
      FROM   #tmpFringes
             JOIN #tmpMultiFringeCodes
               ON #tmpFringes.pay_type_code = #tmpMultiFringeCodes.pay_type_code
                  AND #tmpFringes.Fr_Fringe_Rule_Id = #tmpMultiFringeCodes.Fr_Fringe_Rule_Id

      UPDATE #fringe_data
      SET    fringe_rate_group = CONVERT(VARCHAR(20), group_effective_date, 101)

      -- ----------------------------------------------------------
      -- ----------------------------------------------------------
      -- 4.) set rate groups based on pay card
      IF OBJECT_ID('tempdb..#tmpRateGroupByPayCard') IS NOT NULL
        DROP TABLE #tmpRateGroupByPayCard

      SELECT DISTINCT
             Pay_Card_Id,
             rate_group
      INTO   #tmpRateGroupByPayCard
      FROM   #fringe_data
      WHERE  fringe_rate_group IS NOT NULL

      UPDATE #fringe_data
      SET    fringe_rate_group = pc.rate_group
      FROM   #fringe_data f
             JOIN #tmpRateGroupByPayCard pc
               ON f.Pay_Card_Id = pc.Pay_Card_Id
      WHERE  f.fringe_rate_group IS NULL

      -- ----------------------------------------------------------
      -- ----------------------------------------------------------
      -- 5.) set rate groups any remaining null or empty rate group
      UPDATE #fringe_data
      SET    fringe_rate_group = fringe_rate
      WHERE  fringe_rate_group IS NULL

      UPDATE #fringe_data
      SET    rate_group = fringe_rate_group
      WHERE  rate_group IS NULL

      SELECT DISTINCT
             #fringe_data.Pay_Sheet_Id,
             #fringe_data.is_negative_adjustment,
             #fringe_data.Proj_Name,
             #fringe_data.qual_period,
             #fringe_data.rate_group,
             #fringe_data.union_code,
             #fringe_data.occ_code,
             frType.fringe_sub_type,
             SUM(isnull(billing.fringe_quantity, 0)) AS max_pension_hours,
             #fringe_data.fringe_rate,
             #fringe_data.fringe_rate_group,
             #fringe_data.effective_scale_rate,
             MAX(#fringe_data.Timecard_Day_Id) AS Timecard_Day_Id,
             billing.Schedule_Occupation_Id
      INTO   #tmpTCUnits
      FROM   #fringe_data
             INNER JOIN [CapsPay].tc_fringe billing
                     ON #fringe_data.Timecard_Header_Id = billing.Timecard_Header_Id
                        AND billing.Is_Deleted = 0
                        AND #fringe_data.Schedule_Occupation_Id = billing.Schedule_Occupation_Id
             INNER JOIN [CapsPay].fr_fringe_line frLine
                     ON billing.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
             INNER JOIN [CapsPay].fr_fringe_type frType
                     ON frLine.Fr_Fringe_type_Id = frType.Fr_Fringe_type_Id
             LEFT JOIN [CapsPay].su_lookup lu
                    ON lu.lookup_name = 'RATE_TYPE'
                       AND lu.value = billing.calc_by
      WHERE  isnull(lu.description, billing.calc_by) = 'Per Hour'
      GROUP  BY
        #fringe_data.Pay_Sheet_Id,
        #fringe_data.Proj_Name,
        #fringe_data.qual_period,
        #fringe_data.rate_group,
        #fringe_data.union_code,
        #fringe_data.occ_code,
        frType.fringe_sub_type,
        #fringe_data.fringe_rate,
        #fringe_data.fringe_rate_group,
        #fringe_data.effective_scale_rate,
        --	fringe_data.Timecard_Day_Id,
        billing.Schedule_Occupation_Id,
        #fringe_data.is_negative_adjustment

      SELECT #fringe_data.Pay_Sheet_Id,
             #fringe_data.is_negative_adjustment,
             #fringe_data.Proj_Name,
             #fringe_data.qual_period,
             #fringe_data.rate_group,
             #fringe_data.union_code,
             #fringe_data.occ_code,
             CASE
               WHEN #fringe_data.is_negative_adjustment = 0 THEN
                 MAX(isnull(max_hours.max_pension_hours, 0))
               ELSE
                 MIN(isnull(max_hours.max_pension_hours, 0))
             END AS max_pension_hours,
             SUM(CAST(isnull(fringe_amount, 0) AS DECIMAL(10, 2))) AS fringe_amount,
             #fringe_data.fringe_rate,
             #fringe_data.fringe_rate_group,
             #fringe_data.effective_scale_rate,
             MAX(#fringe_data.Timecard_Day_Id) AS Timecard_Day_Id,
             #fringe_data.Schedule_Occupation_Id,
			 #fringe_data.Timecard_Header_Id
      INTO   #ps_fringe_data
      FROM   #fringe_data
             LEFT JOIN(SELECT #tmpTCUnits.Pay_Sheet_Id,
                              #tmpTCUnits.is_negative_adjustment,
                              #tmpTCUnits.Proj_Name,
                              #tmpTCUnits.qual_period,
                              #tmpTCUnits.rate_group,
                              #tmpTCUnits.union_code,
                              #tmpTCUnits.occ_code,
                              MAX(max_pension_hours) AS max_pension_hours,
                              #tmpTCUnits.fringe_rate_group,
                              #tmpTCUnits.effective_scale_rate,
                              MAX(#tmpTCUnits.Timecard_Day_Id) AS Timecard_Day_Id
                       FROM   #tmpTCUnits
                       GROUP  BY
                        #tmpTCUnits.Pay_Sheet_Id,
                        #tmpTCUnits.Proj_Name,
                        #tmpTCUnits.qual_period,
                        #tmpTCUnits.rate_group,
                        #tmpTCUnits.union_code,
                        #tmpTCUnits.occ_code,
                        #tmpTCUnits.fringe_rate_group,
                        #tmpTCUnits.effective_scale_rate,
                        #tmpTCUnits.is_negative_adjustment
                      -- ,tmpTCUnits.Timecard_Day_Id
                      ) max_hours
                    ON #fringe_data.Pay_Sheet_Id = max_hours.Pay_Sheet_Id
                       AND #fringe_data.Proj_Name = max_hours.Proj_Name
                       AND #fringe_data.qual_period = max_hours.qual_period
                       AND (#fringe_data.rate_group = max_hours.rate_group)
                       AND #fringe_data.union_code = max_hours.union_code
                       AND #fringe_data.occ_code = max_hours.occ_code
                       AND #fringe_data.fringe_rate_group = max_hours.fringe_rate_group
                       AND #fringe_data.effective_scale_rate = max_hours.effective_scale_rate
                       AND #fringe_data.Timecard_Day_Id = max_hours.Timecard_Day_Id
                       AND #fringe_data.is_negative_adjustment = max_hours.is_negative_adjustment
      GROUP  BY
        #fringe_data.Pay_Sheet_Id,
        #fringe_data.Proj_Name,
        #fringe_data.qual_period,
        #fringe_data.rate_group,
        #fringe_data.union_code,
        #fringe_data.occ_code,
        #fringe_data.fringe_rate,
        #fringe_data.fringe_rate_group,
        #fringe_data.effective_scale_rate,
		#fringe_data.Timecard_Header_Id,
        --	fringe_data.Timecard_Day_Id,
        #fringe_data.Schedule_Occupation_Id,
        #fringe_data.is_negative_adjustment

      IF OBJECT_ID('tempdb..#ps_fringe_data2') IS NOT NULL
        DROP TABLE #ps_fringe_data2

      SELECT Pay_Sheet_Id,
             is_negative_adjustment,
             Proj_Name,
             qual_period,
             rate_group,
             union_code,
             occ_code,
             SUM(max_pension_hours) AS max_pension_hours,
             SUM(CAST(fringe_amount AS DECIMAL(10, 2))) AS fringe_amount,
             fringe_rate,
             fringe_rate_group,
             effective_scale_rate AS effective_scale_rate,
             Timecard_Day_Id AS Timecard_Day_Id,
             Schedule_Occupation_Id,
			 Timecard_Header_Id
      INTO   #ps_fringe_data2
      FROM   #ps_fringe_data
      GROUP  BY
        Pay_Sheet_Id,
        Proj_Name,
        qual_period,
        rate_group,
        union_code,
        occ_code,
        fringe_rate,
        fringe_rate_group,
        Schedule_Occupation_Id,
        is_negative_adjustment,
        Timecard_Day_Id,
        effective_scale_rate,
		Timecard_Header_Id

      --  ---------------------------------
      --  initial resultset
      --  ---------------------------------

      IF OBJECT_ID('tempdb..#mpi_detail_data') IS NOT NULL
        DROP TABLE #mpi_detail_data
	

      SELECT *
      INTO   #mpi_detail_data
      FROM   #mpi_data

      INSERT INTO #mpi_detail_data
                  (invoice_num,
                   contract_type,
                   contract_name,
                   mpiphp_employer_number,
                   corp_name,
                   mpiphp_client_number,
                   Client_Name,
                   mpiphp_production_id,
                   Proj_Name,
                   mpiphp_production_code,
                   SSN,
                   employee_name,
                   address_1,
                   address_2,
                   city,
                   state,
                   zip,
                   country,
                   foreign_address,
                   gender,
                   birth_date,
                   weeks_worked,
                   period_begin_date,
                   period_end_date,
                   qual_period,
                   pay_rate,
                   iap_hours,
                   iap_amount,
                   union_code,
                   occ_code,
                   sched,
                   rate_group,
                   plan_code,
                   ref_id,
                   fringe_rate,
                   fringe_rate_group,
                   Pay_Sheet_Id,
                   effective_scale_rate,
                   Timecard_Day_Id,
                   Pay_Card_Id,
                   is_negative_adjustment,
                   Schedule_Occupation_Id,
                   union_id,
                   is_dga_vacation,
                   fringe_effective_date,
                   occ_description,
                   fringe_description,
                   Timecard_Header_Id)
      SELECT DISTINCT
             #fringe_data.invoice_num,
             #fringe_data.contract_type,
             #fringe_data.contract_name,
             CASE
               WHEN isnull(CONVERT(VARCHAR, eor.employer_number), '') = '' THEN
                 ''
               ELSE
                 eor.employer_number
             END AS mpiphp_employer_number,
             eor.corp_name,
             CASE
               WHEN isnull(CONVERT(VARCHAR, cbg.benefit_grp_id), '') = '' THEN
                 ''
               ELSE
                 cbg.benefit_grp_id
             END AS mpiphp_client_number,
             cli.Client_Name,
             CASE
               WHEN isnull(CONVERT(VARCHAR, pbg.benefit_grp_id), '') = '' THEN
                 ''
               ELSE
                 pbg.benefit_grp_id
             END AS mpiphp_production_id,
             CASE
               WHEN pbg.Project_benefit_grp_id IS NULL THEN
                 ''
               ELSE
                 proj.Proj_Name
             END AS Proj_Name,
             CASE
               WHEN isnull(CONVERT(VARCHAR, #fringe_data.production_code), '') = '' THEN
                 ''
               ELSE
                 #fringe_data.production_code
             END AS mpiphp_production_code,
             isnull(CONVERT(VARCHAR, eem.SSN), '') AS SSN,
             (eem.Last_Name + ', ') + eem.First_Name + (isnull(' ' + eem.Middle_Initial, '')) AS employee_name,
             isnull(eor_emp_addr.addr_line_1, '') AS address_1,
             isnull(eor_emp_addr.addr_line_2, '') AS address_2,
             isnull(eor_emp_addr.city, '') AS city,
             isnull(eor_emp_addr.state, '') AS state,
             isnull(eor_emp_addr.zip, '') AS zip,
             CASE
               WHEN isnull(eor_emp_addr.country, 'US') != 'US' THEN
                 eor_emp_addr.country
               ELSE
                 ''
             END AS country,
             CASE
               WHEN isnull(eor_emp_addr.country, 'US') != 'US' THEN
                 'F'
               ELSE
                 ''
             END AS foreign_address,
             CASE
               WHEN isnull(CONVERT(VARCHAR, eem.gender), '') = '' THEN
                 'U'
               ELSE
                 eem.gender
             END AS gender,
             isnull(format(eem.birth_date, 'MMddyyyy'), '') AS birth_date,
             1 AS weeks_worked,
             isnull(format(pcGross.work_start_date, 'MMddyyyy'), '') AS period_begin_date,
             isnull(format(pcGross.work_end_date, 'MMddyyyy'), '') AS period_end_date,
             #fringe_data.qual_period,
             pcGross.g_calc_pay_rate AS pay_rate,
             0.00
             + isnull(ps_fringe_data.max_pension_hours, (pcGross.g_pension_hours)) AS iap_hours,
             isnull(ps_fringe_data.fringe_amount, 0) AS iap_amount,
             isnull(CONVERT(VARCHAR, #fringe_data.union_code), '') AS union_code,
             isnull(CONVERT(VARCHAR, #fringe_data.occ_code), '') AS occ_code,
             --    '00  ' AS occ_code,
             '2' AS sched,
             isnull(#fringe_data.rate_group, '  ') AS rate_group,
             '1' AS plan_code,
             payCard.Batch_Id AS ref_id,
             #fringe_data.fringe_rate,
             #fringe_data.fringe_rate_group,
             sheet.Pay_Sheet_Id,
             CASE
               WHEN #fringe_data.multiplier_code != '1XNGHWG' THEN
					round([CapsPay].[fn_get_scale_rate_by_Schedule_Occupation_Id](pcGross.Schedule_Occupation_Id, pcGross.work_start_date), 4)
               ELSE
                 -- pcGross.calc_rate
                 CASE
                   WHEN isnull(pcGross.benefit_hourly_scale_rate, 0) = 0 THEN
                     round(pcGross.G_calc_pay_rate, 4)
                   ELSE
                     round(pcGross.benefit_hourly_scale_rate, 4)
                 END
             END
             -- fn_get_scale_rate_by_Schedule_Occupation_Id(pcGross.Schedule_Occupation_Id, pcGross.work_start_date) 
             AS effective_scale_rate,
             #fringe_data.Timecard_Day_Id,
             #fringe_data.Pay_Card_Id,
             #fringe_data.is_negative_adjustment,
             #fringe_data.Schedule_Occupation_Id,
             ----------------------------------------
             #fringe_data.union_id,
             #fringe_data.is_dga_vacation,
             #fringe_data.group_effective_date,
             #fringe_data.occ_description,
             #fringe_data.fringe_description,
             payCard.Timecard_Header_Id
      ----------------------------------------
      FROM   #fringe_data
             INNER JOIN [CapsPay].tc_timecard_header payCard
                     ON #fringe_data.Pay_Card_Id = payCard.timecard_header_Id
                        AND payCard.Is_Deleted = 0
             INNER JOIN [CapsPay].tc_timecard_gross pcGross
                     ON payCard.Timecard_Header_Id = pcGross.Timecard_Header_Id
                        AND pcGross.Schedule_Occupation_Id = #fringe_data.Schedule_Occupation_Id
                        AND pcGross.Is_Deleted = 0
			join [CapsPay].pr_pay_type pt on pcGross.pay_type_id = pt.pay_type_id
				AND pt.is_fringeable = 1
             INNER JOIN [CapsPay].ps_pay_sheet sheet
                     ON #fringe_data.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                        AND sheet.Is_Deleted = 0
             INNER JOIN #ps_fringe_data2 ps_fringe_data
                     ON sheet.Pay_Sheet_Id = ps_fringe_data.Pay_Sheet_Id
                        AND #fringe_data.Proj_Name = ps_fringe_data.Proj_Name
                        AND #fringe_data.qual_period = ps_fringe_data.qual_period
                        AND #fringe_data.rate_group = ps_fringe_data.rate_group
                        AND #fringe_data.union_code = ps_fringe_data.union_code
                        AND #fringe_data.occ_code = ps_fringe_data.occ_code
                        AND #fringe_data.fringe_rate_group = ps_fringe_data.fringe_rate_group
                        AND #fringe_data.effective_scale_rate = ps_fringe_data.effective_scale_rate
                        AND #fringe_data.Schedule_Occupation_Id = ps_fringe_data.Schedule_Occupation_Id
                        AND #fringe_data.is_negative_adjustment = ps_fringe_data.is_negative_adjustment
                        AND #fringe_data.Timecard_Day_Id = ps_fringe_data.Timecard_Day_Id
             INNER JOIN [CapsPay].pa_batch batch
                     ON payCard.Batch_Id = batch.Batch_Id
                        AND batch.Is_Deleted = 0
             INNER JOIN [CapsPay].ax_office office
                     ON batch.Office_Id = office.Office_Id
             INNER JOIN [CapsPay].cl_project proj
                     ON batch.Project_Id = proj.Project_Id
             INNER JOIN [CapsPay].cl_client cli
                     ON proj.Client_Id = cli.Client_Id
             LEFT JOIN [CapsPay].cl_client_benefit_grp cbg
                    ON cli.Client_Id = cbg.Client_Id
                       AND cbg.Benefit_Group_Id = @SWGV_Benefit_Group_Id
                       AND cbg.Is_Deleted = 0
             LEFT JOIN [CapsPay].cl_project_benefit_grp pbg
                    ON proj.Project_Id = pbg.Project_Id
                       AND pbg.Benefit_Group_Id = @SWGV_Benefit_Group_Id
                       AND pbg.Is_Deleted = 0
             INNER JOIN [CapsPay].eo_eor_employee eor_emp
                     ON payCard.Eor_employee_id = eor_emp.Eor_employee_id
			 INNER JOIN [CapsPay].eo_eor_employee_master eem
					ON eor_emp.eor_employee_master_id = eem.eor_employee_master_id
             INNER JOIN [CapsPay].aa_eor eor
                     ON eor_emp.Eor_Id = eor.Eor_Id
             LEFT JOIN [CapsPay].eo_eor_employee_address eor_emp_addr
                    ON sheet.Eor_employee_address_res_id = eor_emp_addr.Eor_employee_address_id

      INSERT INTO #mpi_data
                  (invoice_num,
                   contract_type,
                   contract_name,
                   mpiphp_employer_number,
                   corp_name,
                   mpiphp_client_number,
                   Client_Name,
                   mpiphp_production_id,
                   Proj_Name,
                   mpiphp_production_code,
                   SSN,
                   employee_name,
                   address_1,
                   address_2,
                   city,
                   state,
                   zip,
                   country,
                   foreign_address,
                   gender,
                   birth_date,
                   weeks_worked,
                   period_begin_date,
                   period_end_date,
                   qual_period,
                   pay_rate,
                   iap_hours,
                   iap_amount,
                   union_code,
                   occ_code,
                   sched,
                   rate_group,
                   plan_code,
                   ref_id,
                   fringe_rate,
                   fringe_rate_group,
                   Pay_Sheet_Id,
                   effective_scale_rate,
                   Pay_Card_Id,
                   Schedule_Occupation_Id,
                   union_id,
                   is_dga_vacation,
                   fringe_effective_date,
                   occ_description,
                   fringe_description,
                   Timecard_Header_Id)
      SELECT MAX(invoice_num) AS invoice_num,
             MAX(contract_type) AS contract_type,
             MAX(contract_name) AS contract_name,
             MAX(mpiphp_employer_number),
             MAX(corp_name) AS corp_name,
             MAX(mpiphp_client_number) AS mpiphp_client_number,
             MAX(Client_Name) AS Client_Name,
             MAX(mpiphp_production_id) AS mpiphp_production_id,
             Proj_Name,
             MAX(mpiphp_production_code) AS mpiphp_production_code,
             MAX(SSN) AS SSN,
             MAX(employee_name) AS employee_name,
             MAX(address_1) AS address_1,
             MAX(address_2) AS address_2,
             MAX(city) AS city,
             MAX(state) AS state,
             MAX(zip) AS zip,
             MAX(country) AS country,
             MAX(foreign_address) AS foreign_address,
             MAX(gender) AS gender,
             MAX(birth_date) AS birth_date,
             MAX(weeks_worked) AS weeks_worked,
             MIN(period_begin_date) AS period_begin_date,
             MAX(period_end_date) AS period_end_date,
             qual_period,
             MAX(pay_rate) AS pay_rate,
             MAX(iap_hours) iap_hours,
             MAX(iap_amount) iap_amount,
             union_code,
             occ_code,
             MAX(sched) AS sched,
             rate_group,
             MAX(plan_code) AS plan_code,
             MAX(ref_id) AS ref_id,
             fringe_rate,
             fringe_rate_group,
             Pay_Sheet_Id,
             effective_scale_rate,
             MAX(Pay_Card_Id) AS Pay_Card_Id,
             Schedule_Occupation_Id,
             union_id,
             is_dga_vacation,
             fringe_effective_date,
             occ_description,
             fringe_description,
             Timecard_Header_Id
      FROM   #mpi_detail_data
      GROUP  BY
        Pay_Sheet_Id,
        Proj_Name,
        qual_period,
        rate_group,
        union_code,
        occ_code,
        fringe_rate,
        fringe_rate_group,
        effective_scale_rate,
        Schedule_Occupation_Id,
        is_negative_adjustment,
        union_id,
        is_dga_vacation,
        fringe_effective_date,
        occ_description,
        fringe_description,
        Timecard_Header_Id


      SELECT #mpi_data.Pay_Sheet_Id,
             COUNT(*) AS num
      INTO   #t_dupes
      FROM   #mpi_data
             JOIN (SELECT Pay_Sheet_Id
                   FROM   #mpi_data
                   WHERE  iap_hours = 0) t_zero_hours
               ON #mpi_data.Pay_Sheet_Id = t_zero_hours.Pay_Sheet_Id
      GROUP  BY
        #mpi_data.Pay_Sheet_Id
      HAVING
        COUNT(*) > 1;


      SELECT mpi.qual_period,
             mpi.Pay_Sheet_Id,
             tch.Timecard_Header_Id,
             mpi.ssn,
             pcg.work_start_date,
             mpi.period_begin_date,
             mpi.period_end_date,
             mpi.Schedule_Occupation_Id,
             mpi.iap_amount,
             fringe_rate,
             fringe_rate_group,
             effective_scale_rate,
             fringe_effective_date,
             pcg.g_hours as pay_units,
             pcg.actual_work_hours,
             pcg.g_pension_hours as pension_hours
      INTO   #mpi_data_pcg
      FROM   #mpi_data mpi
             JOIN [CapsPay].ps_pay_sheet ps
               ON mpi.Pay_Sheet_Id = ps.Pay_Sheet_Id
                  AND ps.Is_Deleted = 0
             JOIN [CapsPay].tc_timecard_header tch
               ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                  AND tch.Is_Deleted = 0
                  AND mpi.Timecard_Header_Id = tch.Timecard_Header_Id
             --JOIN [CapsPay].pc_pay_card pc
             --  ON tch.Timecard_Header_Id = pc.Timecard_Header_Id
             --     AND pc.Is_Deleted = 0
             JOIN [CapsPay].tc_timecard_gross pcg
               ON tch.Timecard_Header_Id = pcg.Timecard_Header_Id
                  AND pcg.Is_Deleted = 0
                  AND pcg.Schedule_Occupation_Id = mpi.Schedule_Occupation_Id
			join [CapsPay].pr_pay_type pt on pcg.pay_type_id = pt.pay_type_id
				AND pt.is_fringeable = 1



      SELECT qual_period,
             Pay_Sheet_Id,
             Timecard_Header_Id,
             ssn,
             period_begin_date,
             period_end_date,
             Schedule_Occupation_Id,
             fringe_rate,
             fringe_rate_group,
             effective_scale_rate,
             fringe_effective_date,
             SUM(CASE
                   WHEN isnull(pension_hours, 0) = 0 THEN
                     COALESCE(pay_units, actual_work_hours, 0)
                   ELSE
                     pension_hours
                 END) AS hours_worked
      INTO   #mpi_data_pcg_agg
      FROM   #mpi_data_pcg
      GROUP  BY
        qual_period,
        Pay_Sheet_Id,
        Timecard_Header_Id,
        ssn,
        period_begin_date,
        period_end_date,
        Schedule_Occupation_Id,
        fringe_rate,
        fringe_rate_group,
        effective_scale_rate,
        fringe_effective_date;


      SELECT pcg.qual_period,
             pcg.Pay_Sheet_Id,
             pcg.ssn,
             pcg.work_start_date,
             pcg.period_begin_date,
             pcg.period_end_date,-- mpi.Schedule_Occupation_Id,
             pcg.effective_scale_rate,
             pcg.fringe_rate_group,
             pcg.fringe_effective_date AS fringe_effective_rate_mpi,
             -- pcg.Timecard_Day_Id,
             -- pcg.Schedule_Occupation_Id,
             tf.*
      INTO   #mpi_data_fringe
      FROM   (SELECT DISTINCT
                     mpi.qual_period,
                     mpi.Pay_Sheet_Id,
                     mpi.ssn,
                     mpi.effective_scale_rate,
                     mpi.fringe_effective_date,
                     mpi.fringe_rate_group,
                     pcg.work_start_date,
                     mpi.period_begin_date,
                     mpi.period_end_date,-- mpi.Schedule_Occupation_Id,
                     pcg.Timecard_Header_Id,
                     pcg.Timecard_Day_Id,
                     pcg.Schedule_Occupation_Id
              FROM   #mpi_data mpi
                     JOIN [CapsPay].ps_pay_sheet ps
                       ON mpi.Pay_Sheet_Id = ps.Pay_Sheet_Id
                          AND ps.Is_Deleted = 0
                     JOIN [CapsPay].tc_timecard_header tch
                       ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                          AND tch.Timecard_Header_Id = mpi.Timecard_Header_Id
                          AND tch.Is_Deleted = 0
                     --JOIN [CapsPay].pc_pay_card pc
                     --  ON tch.Timecard_Header_Id = pc.Timecard_Header_Id
                     --     AND pc.Timecard_Header_Id = mpi.Timecard_Header_Id
                     --     AND pc.Is_Deleted = 0
                     JOIN [CapsPay].tc_timecard_gross pcg
                       ON tch.Timecard_Header_Id = pcg.Timecard_Header_Id
                          AND pcg.Timecard_Header_Id = mpi.Timecard_Header_Id
                          AND pcg.Is_Deleted = 0
                          AND pcg.Schedule_Occupation_Id = mpi.Schedule_Occupation_Id
					join [CapsPay].pr_pay_type pt on pcg.pay_type_id = pt.pay_type_id
				  		AND pt.is_fringeable = 1
						) pcg
             JOIN [CapsPay].tc_fringe tf
               ON pcg.Timecard_Day_Id = tf.Timecard_Day_Id
                  AND tf.Is_Deleted = 0
                  AND pcg.Schedule_Occupation_Id = tf.Schedule_Occupation_Id
                  AND tf.Timecard_Header_Id = pcg.Timecard_Header_Id
             JOIN [CapsPay].fr_fringe_line fl
               ON tf.Fr_Fringe_Line_Id = fl.Fr_Fringe_Line_Id
             JOIN (SELECT Fr_Fringe_type_Id
                   FROM   [CapsPay].fr_fringe_type
                   WHERE  fringe_sub_type LIKE '%IAP%') ft
               ON fl.Fr_Fringe_type_Id = ft.Fr_Fringe_type_Id;


      SELECT qual_period,
             Pay_Sheet_Id,
             Timecard_Header_Id,
             ssn,
             period_begin_date,
             period_end_date,
             Schedule_Occupation_Id,
             fringe_rate,
             fringe_rate_group,
             effective_scale_rate,
             fringe_effective_date,
             SUM(fringe_amount) iap_amount
      INTO   #mpi_data_fringe_agg
      FROM   #mpi_data_fringe
      GROUP  BY
        qual_period,
        Pay_Sheet_Id,
        Timecard_Header_Id,
        ssn,
        period_begin_date,
        period_end_date,
        Schedule_Occupation_Id,
        fringe_rate,
        fringe_rate_group,
        effective_scale_rate,
        fringe_effective_date;

      UPDATE #mpi_data
      SET    #mpi_data.iap_hours = pc.hours_worked
      FROM   #mpi_data m
             JOIN #mpi_data_pcg_agg pc
               ON m.qual_period = pc.qual_period
                  AND m.Pay_Sheet_Id = pc.Pay_Sheet_Id
                  AND m.Timecard_Header_Id = pc.Timecard_Header_Id
                  AND m.ssn = pc.ssn
                  AND m.period_begin_date = pc.period_begin_date
                  AND m.period_end_date = pc.period_end_date
                  AND m.Schedule_Occupation_Id = pc.Schedule_Occupation_Id
                  AND m.fringe_rate = pc.fringe_rate
                  AND m.fringe_rate_group = pc.fringe_rate_group
                  AND m.effective_scale_rate = pc.effective_scale_rate;

      UPDATE #mpi_data
      SET    #mpi_data.iap_amount = fd.iap_amount
      FROM   #mpi_data m
             JOIN #mpi_data_fringe_agg fd
               ON m.qual_period = fd.qual_period
                  AND m.Pay_Sheet_Id = fd.Pay_Sheet_Id
                  AND m.Timecard_Header_Id = fd.Timecard_Header_Id
                  AND m.ssn = fd.ssn
                  AND m.period_begin_date = fd.period_begin_date
                  AND m.period_end_date = fd.period_end_date
                  AND m.Schedule_Occupation_Id = fd.Schedule_Occupation_Id
                  AND m.fringe_rate = fd.fringe_rate
                  AND m.fringe_rate_group = fd.fringe_rate_group
                  AND m.effective_scale_rate = fd.effective_scale_rate;

      SELECT
			qual_period,
			invoice_num,
             Pay_Sheet_Id,
			 Timecard_Header_Id,
             ssn,
             Schedule_Occupation_Id,
             effective_scale_rate,
             SUM(ISNULL(iap_hours, 0)) AS iap_hours,
             SUM(ISNULL(iap_amount, 0)) iap_amount
      INTO   #mpip_keys_agg
      FROM   #mpip_keys
      GROUP  BY
	    qual_period,
        ssn,
        invoice_num,
        Pay_Sheet_Id,
        Schedule_Occupation_Id,
        effective_scale_rate,
		Timecard_Header_Id
      ORDER  BY
        ssn;


	update #mpi_data set iap_hours = 0;
	
	IF OBJECT_ID('tempdb..mpip_keys_agg') IS NOT NULL
		drop table tempdb..mpip_keys_agg;

	-- select * into tempdb..mpip_keys_agg from #mpip_keys_agg;

	IF OBJECT_ID('tempdb..mpip_keys') IS NOT NULL
		drop table tempdb..mpip_keys;

	-- select * into tempdb..mpip_keys from #mpip_keys;

	IF OBJECT_ID('tempdb..mpi_data') IS NOT NULL
			drop table tempdb..mpi_data;

	-- select * into tempdb..mpi_data from #mpi_data;

	IF OBJECT_ID('tempdb..iap_hours') IS NOT NULL
			drop table tempdb..iap_hours;

	-- select * into tempdb..iap_hours from #iap_hours;


	SELECT keys.Timecard_Header_Id, 
		pcg.Schedule_Occupation_Id, 
		td.g_date,
		pcg.work_start_date,
		CASE WHEN ISNULL(pcg.g_pension_hours, 0) = 0 THEN ROUND(COALESCE(pcg.g_hours, pcg.actual_work_hours, 0), 1) ELSE ROUND(pcg.g_pension_hours, 1) END AS pension_units
	INTO #t_pension_units
	FROM (SELECT DISTINCT Timecard_Header_Id FROM #mpip_keys) keys
	JOIN [CapsPay].tc_timecard_header pc ON keys.Timecard_Header_Id = pc.Timecard_Header_Id
		AND pc.Is_Deleted = 0
	JOIN [CapsPay].tc_timecard_gross pcg on keys.Timecard_Header_Id = pcg.Timecard_Header_Id
		AND pcg.Is_Deleted = 0
		-- AND pcg.Pay_Card_Id = pc.Pay_Card_Id
		AND pcg.g_pension_hours != 0
	JOIN [CapsPay].tc_timecard_day td on pcg.Timecard_Day_Id = td.Timecard_Day_Id
		AND td.Is_Deleted = 0
	JOIN [CapsPay].pr_pay_type pt ON pcg.Pay_Type_Id = pt.Pay_Type_Id
		AND pt.Is_Deleted = 0
		AND pt.is_fringeable = 1

	IF OBJECT_ID('tempdb..t_pension_units') IS NOT NULL
			drop table tempdb..t_pension_units;
	-- select * into tempdb..t_pension_units from #t_pension_units;

      UPDATE #mpi_data
      SET    #mpi_data.iap_amount = #mpip_keys_agg.iap_amount,
             #mpi_data.iap_hours = #mpip_keys_agg.iap_hours
      FROM   #mpi_data
             JOIN #mpip_keys_agg
               ON #mpi_data.SSN = #mpip_keys_agg.ssn
                  AND #mpi_data.Schedule_Occupation_Id = #mpip_keys_agg.Schedule_Occupation_Id
                  AND #mpi_data.invoice_num = #mpip_keys_agg.invoice_num
                  AND #mpi_data.Pay_Sheet_Id = #mpip_keys_agg.Pay_Sheet_Id
				  AND #mpi_data.Timecard_Header_Id = #mpip_keys_agg.Timecard_Header_Id
--                  AND #mpi_data.effective_scale_rate = #mpip_keys_agg.effective_scale_rate
				  AND #mpi_data.qual_period = #mpip_keys_agg.qual_period;



      UPDATE #mpi_data
      SET    contract_name = REPLACE(REPLACE(REPLACE(contract_name, ',', ''), ',', ''), 'Æ', ''''),
             corp_name = REPLACE(REPLACE(REPLACE(corp_name, ',', ''), ',', ''), 'Æ', ''''),
             Client_Name = REPLACE(REPLACE(REPLACE(Client_Name, ',', ''), ',', ''), 'Æ', ''''),
             Proj_Name = REPLACE(REPLACE(REPLACE(Proj_Name, ',', ''), ',', ''), 'Æ', ''''),
             address_1 = REPLACE(REPLACE(REPLACE(address_1, ',', ''), ',', ''), 'Æ', ''''),
             address_2 = REPLACE(REPLACE(REPLACE(address_2, ',', ''), ',', ''), 'Æ', ''''),
             city = REPLACE(REPLACE(REPLACE(city, ',', ''), ',', ''), 'Æ', '''')


	IF OBJECT_ID('tempdb..mpi_data') IS NOT NULL
			drop table tempdb..mpi_data;
	-- select * into tempdb..mpi_data from #mpi_data;

			 SELECT DISTINCT timecard_header_id INTO #mpip_keys2 FROM #mpi_data;
	
  		     SELECT tcHeader.timecard_header_id, sum(fringe_amount) fringe_amount
			 -- INTO tempdb..iap_amount
			 INTO #iap_amount2
			 FROM #mpip_keys2
			 INNER join [CapsPay].tc_timecard_header tcHeader
				on tcHeader.timecard_header_id = #mpip_keys2.timecard_header_id
				AND tcHeader.is_deleted = 0
			 INNER JOIN [CapsPay].tc_timecard_day tcDay
					on tcHeader.timecard_header_id = tcDay.timecard_header_id
						and tcDay.Is_Deleted = 0
    --                    AND tcHeader.Is_Deleted = 0
             INNER JOIN [CapsPay].tc_fringe billing
                     ON tcHeader.Timecard_header_Id = billing.Timecard_header_Id
					 and tcDay.Timecard_Day_Id = billing.Timecard_Day_Id
                        AND billing.Is_Deleted = 0
             INNER JOIN [CapsPay].fr_fringe_line frLine
                     ON billing.Fr_Fringe_Line_Id = frLine.Fr_Fringe_Line_Id
             INNER JOIN [CapsPay].fr_fringe_type frType
                     ON frLine.Fr_Fringe_type_Id = frType.Fr_Fringe_type_Id
             INNER JOIN [CapsPay].hg_schedule_occupation hgScheduleOcc
                     ON COALESCE(billing.Schedule_Occupation_Id, tcDay.Schedule_Occupation_Id) = hgScheduleOcc.Schedule_Occupation_Id
             INNER JOIN [CapsPay].hg_schedule hgSchedule
                     ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
             INNER JOIN [CapsPay].hg_union_contract unCont
                     ON hgSchedule.Union_Contract_Id = unCont.Union_Contract_Id
             INNER JOIN [CapsPay].ax_union_local unLocal
                     ON unCont.Union_Local_Id = unLocal.Union_Local_Id
             INNER JOIN [CapsPay].hg_contract cont
                     ON unCont.Contract_Id = cont.Contract_Id
			 INNER JOIN [Capspay].Hg_Contract_Type ct 
					ON ct.contract_type_id = cont.contract_type_id
             INNER JOIN [CapsPay].hg_union_contract_benefit_group unContBenefit
                     ON unCont.Union_Contract_Id = unContBenefit.Union_Contract_Id
                        AND unContBenefit.Is_Deleted = 0
             INNER JOIN [CapsPay].cc_benefit_group BenefitGroup
                    ON unContBenefit.Benefit_Group_Id = BenefitGroup.Benefit_Group_Id
                       AND BenefitGroup.Is_Deleted = 0
				   WHERE BenefitGroup.Benefit_Group='MPIPHP'
			group by tcHeader.timecard_header_id


  		     SELECT tcHeader.timecard_header_id, sum([G_Pension_Hours]) pension_hours
			 -- INTO tempdb..iap_hours
			 INTO #iap_hours2
			 FROM #mpip_keys2
			 INNER join [CapsPay].tc_timecard_header tcHeader
				on tcHeader.timecard_header_id = #mpip_keys2.timecard_header_id
				AND tcHeader.is_deleted = 0
			 INNER JOIN [CapsPay].tc_timecard_gross tcg
					on tcHeader.timecard_header_id = tcg.timecard_header_id
						and tcg.Is_Deleted = 0
                        AND tcHeader.Is_Deleted = 0
			WHERE tcg.is_pensionable = 1
			group by tcHeader.timecard_header_id

			UPDATE #mpi_data
			SET iap_hours = #iap_hours2.pension_hours
			FROM #mpi_data JOIN #iap_hours2 
				on #mpi_data.timecard_header_id = #iap_hours2.timecard_header_id;

			UPDATE #mpi_data
			SET iap_amount = #iap_amount2.fringe_amount
			FROM #mpi_data JOIN #iap_amount2
				on #mpi_data.timecard_header_id = #iap_amount2.timecard_header_id;


	SELECT DISTINCT
             mpiphp_client_number, Client_Name, mpiphp_employer_number,
             mpiphp_production_id, Proj_Name, mpiphp_production_code,
             SSN,  employee_name, corp_name, address_1, address_2,
             city, state, zip, country, 
             foreign_address, gender, birth_date, 
             weeks_worked, period_begin_date, period_end_date,
			 effective_scale_rate , 
			 Iap_hours, iap_amount, union_code, 
			 MIN(rate_group) AS rate_group, 
             plan_code, ref_id ,
			invoice_num,
			union_id,
			contract_type,
			contract_name
	INTO #mpi_data_2
	FROM #mpi_data
	GROUP BY
             mpiphp_client_number, Client_Name, mpiphp_employer_number,
             mpiphp_production_id, Proj_Name, mpiphp_production_code,
             SSN,  employee_name, corp_name, address_1, address_2,
             city, state, zip, country, 
             foreign_address, gender, birth_date, 
             weeks_worked, period_begin_date, period_end_date,
			 effective_scale_rate , effective_scale_rate,
			 Iap_hours, iap_amount, union_code, 
             plan_code, ref_id,
			invoice_num,
			union_id,
			contract_type,
			contract_name





      --  ---------------------------------
      --  output table
      --  ---------------------------------
      --  header record
      INSERT #mpi_export
             (record_order,
              mpi_record)
      SELECT TOP(1) 1 AS record_order,
                    CAST('H ' AS VARCHAR(8000))
                    + @SWGV_field_delimiter
                    + CAST(CAST('02' AS VARCHAR(8000))+@SWGV_field_delimiter+ CapsPay.rpad(mpi.mpiphp_employer_number, 6, ' ')+@SWGV_field_delimiter+ CapsPay.rpad(mpi.corp_name, 30, ' ')+@SWGV_field_delimiter
                    +
                    @SWGV_pTransmissionDate+@SWGV_field_delimiter+ CapsPay.rpad('', 50, ' ') AS VARCHAR(8000))
      FROM   #mpi_data_2 mpi

      --  detail record
      --  for CSV add column headings
      IF UPPER(@P_Rpt_Fmt) = 'CSV'
        INSERT #mpi_export
               (record_order,
                mpi_record)
        SELECT 2 AS record_order,
               concat('Record Type', @SWGV_field_delimiter, 'Employer/Client Number', @SWGV_field_delimiter, 'Employer/Client Name', @SWGV_field_delimiter, 'Payroll Code', @SWGV_field_delimiter,
               'Production Title ID', @SWGV_field_delimiter, 'Production Title Name', @SWGV_field_delimiter, 'Production Code', @SWGV_field_delimiter, 'SSN', @SWGV_field_delimiter,
               'Participant Name (parts)',
               @SWGV_field_delimiter,
               -- 9,10,11
               'Participant Name (full)', @SWGV_field_delimiter, 'Address 1', @SWGV_field_delimiter, 'Address 2', @SWGV_field_delimiter, 'Care of', @SWGV_field_delimiter, 'City', @SWGV_field_delimiter
               ,
               'State',
               @SWGV_field_delimiter, 'Zip', @SWGV_field_delimiter, 'Country', @SWGV_field_delimiter, 'Domestic/Foreign', @SWGV_field_delimiter, 'Gender', @SWGV_field_delimiter, 'Birth Date',
               @SWGV_field_delimiter,
               'Weeks Worked', @SWGV_field_delimiter, 'Pay Period Begin', @SWGV_field_delimiter, 'Pay Period End', @SWGV_field_delimiter, 'Scale Wage Rate', @SWGV_field_delimiter, 'Hours',
               @SWGV_field_delimiter,
               'IAP Dollars', @SWGV_field_delimiter, 'Union Code', @SWGV_field_delimiter, 'Occupation Code', @SWGV_field_delimiter, 'Schedule', @SWGV_field_delimiter, 'Rate Group',
               @SWGV_field_delimiter
               ,
               'Rate Group Extension', @SWGV_field_delimiter, 'Code', @SWGV_field_delimiter, 'Employee Ientifier', @SWGV_field_delimiter, 'Filler') AS mpi_record

      -- filler: rate group ext
      INSERT #mpi_export
             (record_order,
              mpi_record)
      SELECT 2 AS record_order,
             concat('D ', @SWGV_field_delimiter, CapsPay.rpad(mpi.mpiphp_client_number, 6, ' '), @SWGV_field_delimiter, CapsPay.rpad(mpi.Client_Name, 30, ' '), @SWGV_field_delimiter, '  ',
             @SWGV_field_delimiter
             ,
             -- filler: payroll code
             CapsPay.rpad(mpi.mpiphp_production_id, 8, ' '), @SWGV_field_delimiter, CapsPay.rpad(mpi.Proj_Name, 70, ' '), @SWGV_field_delimiter, CapsPay.rpad(mpi.mpiphp_production_code, 2, ' '),
             @SWGV_field_delimiter,
             CapsPay.rpad(mpi.SSN, 10, ' '), @SWGV_field_delimiter, CapsPay.rpad('', 64, ' '), @SWGV_field_delimiter, -- filler for Emp Name: Last, Generation, First (fields 9,10,11)
             CapsPay.rpad(mpi.employee_name, 64, ' '), @SWGV_field_delimiter, CapsPay.rpad(mpi.address_1, 60, ' '), @SWGV_field_delimiter, CapsPay.rpad(mpi.address_2, 60, ' '), @SWGV_field_delimiter,
             CapsPay.rpad('', 60, ' '),
             @SWGV_field_delimiter, -- filler: in care of
             CapsPay.rpad(mpi.city, 30, ' '), @SWGV_field_delimiter, CapsPay.rpad(mpi.state, 2, ' '), @SWGV_field_delimiter, CapsPay.rpad(mpi.zip, 10, ' '), @SWGV_field_delimiter, CapsPay.rpad(mpi.country, 30, ' '),
             @SWGV_field_delimiter, -- field 19
             CapsPay.rpad(mpi.foreign_address, 2, ' '), @SWGV_field_delimiter, CapsPay.rpad(mpi.gender, 2, ' '), @SWGV_field_delimiter, CapsPay.rpad(mpi.birth_date, 8, ' '), @SWGV_field_delimiter,
             CapsPay.rpad(mpi.weeks_worked, 2, ' '), @SWGV_field_delimiter, CapsPay.rpad(mpi.period_begin_date, 8, ' '), @SWGV_field_delimiter, CapsPay.rpad(mpi.period_end_date, 8, ' '), @SWGV_field_delimiter,
             --    RPAD(CAST(mpi.pay_rate AS CHAR),10,' '),@field_delimiter,
             CapsPay.rpad(CASE
                        WHEN mpi.effective_scale_rate = 0 THEN
                          ''
                        ELSE
                          CONVERT(VARCHAR, mpi.effective_scale_rate)
                      END, 10, ' '), @SWGV_field_delimiter, CapsPay.rpad(CAST(ROUND(mpi.iap_hours, 1) AS CHAR), 10, ' '), @SWGV_field_delimiter, CapsPay.rpad(CAST(mpi.iap_amount AS CHAR), 10, ' '),
             @SWGV_field_delimiter,
             CapsPay.rpad(mpi.union_code, 2, ' '), @SWGV_field_delimiter, CapsPay.rpad('00  ', 4, ' '), @SWGV_field_delimiter,
             CapsPay.rpad('2 ', 2, ' '), @SWGV_field_delimiter, CapsPay.rpad(mpi.rate_group, 4, ' '), @SWGV_field_delimiter, CapsPay.rpad('', 8, ' '), @SWGV_field_delimiter, -- filler: rate group ext
             CapsPay.rpad(mpi.plan_code, 2, ' '), @SWGV_field_delimiter, CapsPay.rpad(CAST(mpi.ref_id AS CHAR), 18, ' '), @SWGV_field_delimiter, CapsPay.rpad('', 88, ' '), @SWGV_field_delimiter)
      FROM   #mpi_data_2 mpi
      ORDER  BY
        rate_group,
        invoice_num,
        union_id,
        contract_type,
        contract_name,
        ssn,
        period_begin_date

      --  trailer record
      INSERT #mpi_export
             (record_order,
              mpi_record)
      SELECT 3 AS record_order,
             concat('T ', @SWGV_field_delimiter, CapsPay.rpad(CAST(COUNT(*) AS CHAR), 20, ' '), @SWGV_field_delimiter, CapsPay.rpad(CAST(SUM(iap_amount) AS CHAR), 14, ' '), @SWGV_field_delimiter,
             CapsPay.rpad(CAST(SUM(iap_hours) AS CHAR), 14, ' '), @SWGV_field_delimiter, CapsPay.rpad('', 48, ' '))
      FROM   #mpi_data_2 mpi

      --  for CSV, remove the header and footer records  
      IF UPPER(@P_Rpt_Fmt) = 'CSV'
        DELETE FROM #mpi_export
        WHERE  record_order != 2

      --  replace any commas with space, then replace any '|' with comma (for CSV)
      IF UPPER(@P_Rpt_Fmt) = 'CSV'
        SELECT REPLACE((REPLACE(mpi_record, ',', ' ')), '|', ',') AS mpi_record
        FROM   #mpi_export
      ELSE
        SELECT mpi_record
        FROM   #mpi_export
        ORDER  BY
          ID --record_order

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#fringe_data2') IS NOT NULL
        DROP TABLE #fringe_data2

      IF OBJECT_ID('tempdb..#fringe_data') IS NOT NULL
        DROP TABLE #fringe_data

      IF OBJECT_ID('tempdb..#tmpTCUnits') IS NOT NULL
        DROP TABLE #tmpTCUnits

      IF OBJECT_ID('tempdb..#ps_fringe_data') IS NOT NULL
        DROP TABLE #ps_fringe_data

      IF OBJECT_ID('tempdb..#mpi_data') IS NOT NULL
        DROP TABLE #mpi_data

      IF OBJECT_ID('tempdb..#mpi_data') IS NOT NULL
        DROP TABLE #mpi_data_2

      IF OBJECT_ID('tempdb..#mpi_export') IS NOT NULL
        DROP TABLE #mpi_export

      IF OBJECT_ID('tempdb..#qual_period') IS NOT NULL
        DROP TABLE #qual_period

      IF OBJECT_ID('tempdb..#t_units') IS NOT NULL
        DROP TABLE #t_units

      IF OBJECT_ID('tempdb..#mpip_keys') IS NOT NULL
        DROP TABLE #mpip_keys

      IF OBJECT_ID('tempdb..#mpip_keys_agg') IS NOT NULL
        DROP TABLE #mpip_keys_agg

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id

      IF OBJECT_ID('tempdb..#tmp_job_id') IS NOT NULL
        DROP TABLE #tmp_job_id

  ----------------------------------------------------------------------------------------------------
  END 
