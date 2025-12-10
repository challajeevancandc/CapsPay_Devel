SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

Create PROCEDURE [CapsPay].[rp_mpiphp_2022]
(
									  @P_Office            VARCHAR(50),
                                      @P_Client_Id         VARCHAR(2000),
                                      @P_Union_From        VARCHAR(50),
                                      @P_Contract_From     VARCHAR(50),
                                      @P_Project_Id        VARCHAR(2000),
                                      @P_Job_From          VARCHAR(50),
                                      @P_Invoice_Num_From  BIGINT,
                                      @P_Invoice_Num_To    BIGINT,
                                      @P_Batch_Id_From     BIGINT,
                                      @P_Batch_Id_To       BIGINT,
                                      @P_Invoice_Date_From DATE,
                                      @P_Invoice_Date_To   DATE,
                                      @P_Check_Date_From   DATE,
                                      @P_Check_Date_To     DATE,
                                      @P_Transmission_Date VARCHAR(10),
                                      @P_Rpt_Fmt           VARCHAR(50),
                                      @P_User_Id           INT,
                                      @P_Eor               TINYINT
)
 AS
    BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
	  /*
DECLARE @RC int
DECLARE @P_Office varchar(50)
DECLARE @P_Client_Id varchar(max)
DECLARE @P_Union_From varchar(50)
DECLARE @P_Contract_From varchar(50)
DECLARE @P_Project_Id varchar(max)
DECLARE @P_Job_From varchar(50)
DECLARE @P_Invoice_Num_From bigint
DECLARE @P_Invoice_Num_To bigint
DECLARE @P_Batch_Id_From bigint
DECLARE @P_Batch_Id_To bigint
DECLARE @P_Invoice_Date_From date='2022-03-20' -- 2022-03-20
DECLARE @P_Invoice_Date_To date='2022-03-26' -- 2022-03-26   unicode
DECLARE @P_Check_Date_From date
DECLARE @P_Check_Date_To date
DECLARE @P_Transmission_Date varchar(10)
DECLARE @P_Rpt_Fmt varchar(50)='CSV'
DECLARE @P_User_Id int=707
DECLARE @P_Eor tinyint=1

EXECUTE @RC = capspay.rp_mpiphp_2022
   @P_Office
  ,@P_Client_Id
  ,@P_Union_From
  ,@P_Contract_From
  ,@P_Project_Id
  ,@P_Job_From
  ,@P_Invoice_Num_From
  ,@P_Invoice_Num_To
  ,@P_Batch_Id_From
  ,@P_Batch_Id_To
  ,@P_Invoice_Date_From
  ,@P_Invoice_Date_To
  ,@P_Check_Date_From
  ,@P_Check_Date_To
  ,@P_Transmission_Date
  ,@P_Rpt_Fmt
  ,@P_User_Id
  ,@P_Eor
GO

*/


	  

      --  ---------------------------------
      --  check parameters/variables
      --  ---------------------------------
      DECLARE @Swgv_Field_Delimiter VARCHAR(4);
	  DECLARE @Swgv_Record_Start_End VARCHAR(2);
      DECLARE @Swgv_Ptransmissiondate VARCHAR(10);
	  DECLARE @Swgv_External_Sequence_Number VARCHAR(20);
      DECLARE @Swgv_Benefit_Group_Id BIGINT;
      DECLARE @Swgv_Benefit_Group VARCHAR(50);
      DECLARE @Sql NVARCHAR(4000);
	  DECLARE @Assert BIT = 1;

	  SET @Swgv_External_Sequence_Number = FORMAT(GETDATE(), 'yyyyddMM-hhmmsssfffff')
	  --select (FORMAT(GETDATE(), 'yyyyddMM-HHmmssfffff'))


	  IF @Assert = 1 PRINT CONCAT('Step #A : ', FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

      IF UPPER(@P_Rpt_Fmt) = 'CSV'
	  BEGIN
        SET @Swgv_Field_Delimiter = '","';
		SET @Swgv_Record_Start_End = '"';
		PRINT @Swgv_Field_Delimiter;
	  END
      ELSE
	  BEGIN
        SET @Swgv_Field_Delimiter = '';
		SET @Swgv_Record_Start_End = '';
	  END

      IF @P_Transmission_Date IS NULL
        SET @Swgv_Ptransmissiondate = format(GETDATE(), 'MMddyyyy');
      ELSE
        SET @Swgv_Ptransmissiondate = @P_Transmission_Date;

      SET @Swgv_Benefit_Group_Id = 0;
      SET @Swgv_Benefit_Group = 'MPIPHP';
      SET @Swgv_Benefit_Group_Id = (SELECT benefit_group_id
                                    FROM   [CapsPay].Cc_Benefit_Group
                                    WHERE  benefit_group = 'MPIPHP');

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id;

      IF OBJECT_ID('tempdb..#tmp_job_id') IS NOT NULL
        DROP TABLE #tmp_job_id;

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id;

      IF OBJECT_ID('tempdb..#fringe_data') IS NOT NULL
        DROP TABLE #fringe_data;

      IF OBJECT_ID('tempdb..#tmpTCUnits') IS NOT NULL
        DROP TABLE #tmptcunits;

      IF OBJECT_ID('tempdb..#ps_fringe_data') IS NOT NULL
        DROP TABLE #ps_fringe_data;

      IF OBJECT_ID('tempdb..#mpi_data') IS NOT NULL
        DROP TABLE #mpi_data;

      IF OBJECT_ID('tempdb..#mpi_export') IS NOT NULL
        DROP TABLE #mpi_export;

      IF OBJECT_ID('tempdb..#qual_period') IS NOT NULL
        DROP TABLE #qual_period;

      IF OBJECT_ID('tempdb..#mpip_keys') IS NOT NULL
        DROP TABLE #mpip_keys;

      IF OBJECT_ID('tempdb..#mpip_keys_agg') IS NOT NULL
        DROP TABLE #mpip_keys_agg;

      IF OBJECT_ID('tempdb..#t_pension_units') IS NOT NULL
        DROP TABLE #t_pension_units;

      IF OBJECT_ID('tempdb..#scale_v_start') IS NOT NULL
        DROP TABLE #scale_v_start;

      IF OBJECT_ID('tempdb..#scale_v_end') IS NOT NULL
        DROP TABLE #scale_v_end;

      IF OBJECT_ID('tempdb..#sched_occ_scale_rate') IS NOT NULL
        DROP TABLE #sched_occ_scale_rate;

      IF OBJECT_ID('tempdb..#bgf') IS NOT NULL
        DROP TABLE #bgf;

      IF OBJECT_ID('tempdb..#tcf_bg') IS NOT NULL
        DROP TABLE #tcf_bg;

      IF OBJECT_ID('tempdb..#iap_hours') IS NOT NULL
        DROP TABLE #iap_hours;

      IF OBJECT_ID('tempdb..#t_units') IS NOT NULL
        DROP TABLE #t_units;

      IF OBJECT_ID('tempdb..#fringe_data2') IS NOT NULL
        DROP TABLE #fringe_data2;

      IF OBJECT_ID('tempdb..#t_dupes') IS NOT NULL
        DROP TABLE #t_dupes;

      IF OBJECT_ID('tempdb..#mpi_data_pcg') IS NOT NULL
        DROP TABLE #mpi_data_pcg;

      IF OBJECT_ID('tempdb..#mpi_data_pcg_agg') IS NOT NULL
        DROP TABLE #mpi_data_pcg_agg;

      IF OBJECT_ID('tempdb..#mpi_data_fringe') IS NOT NULL
        DROP TABLE #mpi_data_fringe;

      IF OBJECT_ID('tempdb..#mpi_data_fringe_agg') IS NOT NULL
        DROP TABLE #mpi_data_fringe_agg;

      IF OBJECT_ID('tempdb..#mpip_keys2') IS NOT NULL
        DROP TABLE #mpip_keys2;

      IF OBJECT_ID('tempdb..#iap_amount2') IS NOT NULL
        DROP TABLE #iap_amount2;

      IF OBJECT_ID('tempdb..#iap_hours2') IS NOT NULL
        DROP TABLE #iap_hours2;

      IF OBJECT_ID('tempdb..#iap_fringe_hours2') IS NOT NULL
        DROP TABLE #iap_fringe_hours2;

      IF OBJECT_ID('tempdb..#mpi_data_2') IS NOT NULL
        DROP TABLE #mpi_data_2;

      IF OBJECT_ID('tempdb..#mpi_data_2') IS NOT NULL
        DROP TABLE #mpi_data_2;

      IF OBJECT_ID('tempdb..#tmp_fringe_effective_scale_rate') IS NOT NULL
        DROP TABLE #tmp_fringe_effective_scale_rate

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_project_id Select '
                 + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_union_local_id
        (
           union_local_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_union_local_id Select '
                 + REPLACE(@P_Union_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_contract_id Select '
                 + REPLACE(@P_Contract_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      CREATE TABLE #tmp_job_id
        (
           job_id varchar(50)
        );

      SET @Sql = 'INSERT INTO #tmp_job_id Select '
                 + REPLACE(@P_Job_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      -- invoice number to
      IF (@P_Invoice_Num_To IS NULL
           OR @P_Invoice_Num_To = 0)
         AND @P_Invoice_Num_From IS NOT NULL
        SET @P_Invoice_Num_To = @P_Invoice_Num_From;

      -- batch number to
      IF (@P_Batch_Id_To IS NULL
           OR @P_Batch_Id_To = 0)
         AND @P_Batch_Id_From IS NOT NULL
        SET @P_Batch_Id_To = @P_Batch_Id_From;

      CREATE TABLE #mpi_data
        (
           invoice_num            VARCHAR(20) DEFAULT '' NOT NULL,
           contract_type          VARCHAR(100) DEFAULT '' NOT NULL,
           contract_name          VARCHAR(200) DEFAULT '' NOT NULL,
           mpiphp_employer_number VARCHAR(20) DEFAULT '' NOT NULL,
           corp_name              VARCHAR(45) DEFAULT NULL,
           mpiphp_client_number   VARCHAR(20) DEFAULT '' NOT NULL,
           client_name            VARCHAR(100) NOT NULL,
           mpiphp_production_id   VARCHAR(20) DEFAULT '' NOT NULL,
           proj_name              VARCHAR(100) NOT NULL,
           mpiphp_production_code VARCHAR(20) DEFAULT '' NOT NULL,
           ssn                    VARCHAR(10) NOT NULL,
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
           iap_hours              DECIMAL(13, 4) DEFAULT NULL,
           iap_amount             DECIMAL(20, 2) DEFAULT NULL,
           union_code             VARCHAR(20) DEFAULT NULL,
           occ_code               VARCHAR(20) NOT NULL,
           sched                  VARCHAR(1) DEFAULT '' NOT NULL,
           rate_group             VARCHAR(10) DEFAULT '' NOT NULL,
           plan_code              VARCHAR(1) DEFAULT '' NOT NULL,
           ref_id                 VARCHAR(20) DEFAULT '' NOT NULL,
           fringe_rate            DECIMAL(13, 6) DEFAULT NULL,
           fringe_rate_group      VARCHAR(25) DEFAULT NULL,
           pay_sheet_id           BIGINT DEFAULT NULL,
           effective_scale_rate   DECIMAL(20, 6) NULL,
           timecard_day_id        BIGINT DEFAULT NULL,
           pay_card_id            BIGINT DEFAULT NULL,
           is_negative_adjustment SMALLINT DEFAULT NULL,
           schedule_occupation_id BIGINT DEFAULT NULL,
           ---------------------------------------------
           union_id               VARCHAR(50),
           is_dga_vacation        SMALLINT,
           fringe_effective_date  DATE,
           occ_description        VARCHAR(150),
           fringe_description     VARCHAR(150),
           timecard_header_id     BIGINT
        ---------------------------------------------
        );

      --  output table
      CREATE INDEX Mpi_data_idx_pay_sheet_id
        ON #mpi_data (pay_sheet_id);

      CREATE INDEX Mpi_data_idx_schedule_occupation_id
        ON #mpi_data (schedule_occupation_id);

      CREATE TABLE #mpi_export
        (
           id           INT IDENTITY,
           record_order INT NOT NULL,
           mpi_record   VARCHAR(8000) DEFAULT '' NOT NULL
        );

      --	qualifying periods (move this to actual table (or formula) later)
      CREATE TABLE #qual_period
        (
           table_id      BIGINT IDENTITY,
           qp_start_date DATETIME,
           qp_end_date   DATETIME
        );

      CREATE INDEX Swi_qual_period
        ON #qual_period(table_id);

        DROP TABLE IF EXISTS #fringe_data;
CREATE TABLE #fringe_data
    (
        [Qual_period]            INT,
        [Invoice_num]            BIGINT,
        [Pay_Sheet_Id]           BIGINT,
        [Pay_card_id]            BIGINT,
        [Is_negative_adjustment] INT,
        [Timecard_Header_Id]     BIGINT,
        [Proj_Name]              VARCHAR(45),
        [Union_local_id]         NUMERIC,
        [Contract_id]            INT,
        [Schedule_occupation_id] INT,
        [Union_code]             VARCHAR(100),
        [Contract_type]          VARCHAR(100),
        [Contract_name]          VARCHAR(500),
        [Rate_group]             VARCHAR(100),
        [Production_Code]        VARCHAR(20),
        [Occ_code]               VARCHAR(100),
        [Fringe_Rate]            DECIMAL(20, 6),
        [Calc_by]                VARCHAR(20),
        [Multiplier_code]        VARCHAR(50),
        [Pay_rate]               DECIMAL(20, 6),
        [Iap_hours]              DECIMAL(20, 6),
        [Fringe_amount]          DECIMAL(20, 6),
        [Fr_Fringe_Line_Id]      INT,
        [Fr_Fringe_Rule_Id]      INT,
        [Fringe_Effective_Date]  DATE,
        [Fringe_rate_group]      VARCHAR(50),
        [Pay_Type_Code]          VARCHAR(50),
        [Fr_Fringe_Type_Id]      SMALLINT      NOT NULL,
        [Effective_scale_rate]   DECIMAL(20, 6),
        [Timecard_Day_Id]        BIGINT,
        [Group_effective_date]   DATE,
        [Union_id]               VARCHAR(20),
        [Is_dga_vacation]        INT,
        [Occ_description]        VARCHAR(500),
        [Fringe_description]     VARCHAR(500),
        [Bg_effective_date]      DATE
    );

      -- 	set qualifying periods (published on MPI website)
      INSERT #qual_period
             (qp_start_date,
              qp_end_date)
      SELECT '2012-12-23',
             '2013-01-26 23:59:59.000'
      UNION ALL
      SELECT '2013-01-27',
             '2013-02-23 23:59:59.000'
      UNION ALL
      SELECT '2013-02-24',
             '2013-03-23 23:59:59.000'
      UNION ALL
      SELECT '2013-03-24',
             '2013-04-23 23:59:59.000'
      UNION ALL
      SELECT '2013-04-21',
             '2013-05-25 23:59:59.000'
      UNION ALL
      SELECT '2013-05-26',
             '2013-06-22 23:59:59.000'
      UNION ALL
      SELECT '2013-06-23',
             '2013-07-20 23:59:59.000'
      UNION ALL
      SELECT '2013-07-21',
             '2013-08-24 23:59:59.000'
      UNION ALL
      SELECT '2013-08-25',
             '2013-09-21 23:59:59.000'
      UNION ALL
      SELECT '2013-09-22',
             '2013-10-26 23:59:59.000'
      UNION ALL
      SELECT '2013-10-27',
             '2013-11-23 23:59:59.000'
      UNION ALL
      SELECT '2013-11-24',
             '2013-12-21 23:59:59.000'
      UNION ALL
      SELECT '2013-12-22',
             '2014-01-25 23:59:59.000'
      UNION ALL
      SELECT '2014-01-26',
             '2014-02-22 23:59:59.000'
      UNION ALL
      SELECT '2014-02-23',
             '2014-03-22 23:59:59.000'
      UNION ALL
      SELECT '2014-03-23',
             '2014-04-19 23:59:59.000'
      UNION ALL
      SELECT '2014-04-20',
             '2014-05-24 23:59:59.000'
      UNION ALL
      SELECT '2014-05-25',
             '2014-06-21 23:59:59.000'
      UNION ALL
      SELECT '2014-06-22',
             '2014-07-26 23:59:59.000'
      UNION ALL
      SELECT '2014-07-27',
             '2014-08-23 23:59:59.000'
      UNION ALL
      SELECT '2014-08-24',
             '2014-09-20 23:59:59.000'
      UNION ALL
      SELECT '2014-09-21',
             '2014-10-25 23:59:59.000'
      UNION ALL
      SELECT '2014-10-26',
             '2014-11-22 23:59:59.000'
      UNION ALL
      SELECT '2014-11-23',
             '2014-12-20 23:59:59.000'
      UNION ALL
      SELECT '2014-12-21',
             '2015-01-24 23:59:59.000'
      UNION ALL
      SELECT '2015-01-25',
             '2015-02-21 23:59:59.000'
      UNION ALL
      SELECT '2015-02-22',
             '2015-03-21 23:59:59.000'
      UNION ALL
      SELECT '2015-03-22',
             '2015-04-25 23:59:59.000'
      UNION ALL
      SELECT '2015-04-26',
             '2015-05-23 23:59:59.000'
      UNION ALL
      SELECT '2015-05-24',
             '2015-06-20 23:59:59.000'
      UNION ALL
      SELECT '2015-06-21',
             '2015-07-25 23:59:59.000'
      UNION ALL
      SELECT '2015-07-26',
             '2015-08-22 23:59:59.000'
      UNION ALL
      SELECT '2015-08-23',
             '2015-09-19 23:59:59.000'
      UNION ALL
      SELECT '2015-09-20',
             '2015-10-24 23:59:59.000'
      UNION ALL
      SELECT '2015-10-25',
             '2015-11-21 23:59:59.000'
      UNION ALL
      SELECT '2015-11-22',
             '2016-12-31 23:59:59.000'
      UNION ALL
      SELECT '2017-12-24',
             '2018-01-20 23:59:59.000'
      UNION ALL
      SELECT '2018-01-21',
             '2018-02-17 23:59:59.000'
      UNION ALL
      SELECT '2018-02-18',
             '2018-03-24 23:59:59.000'
      UNION ALL
      SELECT '2018-03-25',
             '2018-04-21 23:59:59.000'
      UNION ALL
      SELECT '2018-04-22',
             '2018-05-26 23:59:59.000'
      UNION ALL
      SELECT '2018-05-27',
             '2018-06-23 23:59:59.000'
      UNION ALL
      SELECT '2018-06-24',
             '2018-07-21 23:59:59.000'
      UNION ALL
      SELECT '2018-07-22',
             '2018-08-25 23:59:59.000'
      UNION ALL
      SELECT '2018-08-26',
             '2018-09-22 23:59:59.000'
      UNION ALL
      SELECT '2018-09-23',
             '2018-10-20 23:59:59.000'
      UNION ALL
      SELECT '2018-10-21',
             '2018-11-24 23:59:59.000'
      UNION ALL
      SELECT '2018-11-25',
             '2018-12-22 23:59:59.000'
      UNION ALL
      SELECT '2018-12-23',
             '2019-01-26 23:59:59.000'
      UNION ALL
      SELECT '2019-01-27',
             '2019-02-23 23:59:59.000'
      UNION ALL
      SELECT '2019-02-24',
             '2019-03-23 23:59:59.000'
      UNION ALL
      SELECT '2019-03-24',
             '2019-04-20 23:59:59.000'
      UNION ALL
      SELECT '2019-04-21',
             '2019-05-25 23:59:59.000'
      UNION ALL
      SELECT '2019-05-26',
             '2019-06-22 23:59:59.000'
      UNION ALL
      SELECT '2019-06-23',
             '2019-07-20 23:59:59.000'
      UNION ALL
      SELECT '2019-07-21',
             '2019-08-24 23:59:59.000'
      UNION ALL
      SELECT '2019-08-25',
             '2019-09-21 23:59:59.000'
      UNION ALL
      SELECT '2019-09-22',
             '2019-10-26 23:59:59.000'
      UNION ALL
      SELECT '2019-10-27',
             '2019-11-23 23:59:59.000'
      UNION ALL
      SELECT '2019-11-24',
             '2019-12-21 23:59:59.000'
      UNION ALL
      SELECT '2019-12-22',
             '2020-01-25 23:59:59.000'
      UNION ALL
      SELECT '2020-01-26',
             '2020-02-22 23:59:59.000'
      UNION ALL
      SELECT '2020-02-23',
             '2020-03-21 23:59:59.000'
      UNION ALL
      SELECT '2020-03-22',
             '2020-04-25 23:59:59.000'
      UNION ALL
      SELECT '2020-04-26',
             '2020-05-23 23:59:59.000'
      UNION ALL
      SELECT '2020-05-24',
             '2020-06-20 23:59:59.000'
      UNION ALL
      SELECT '2020-06-21',
             '2020-07-25 23:59:59.000'
      UNION ALL
      SELECT '2020-07-26',
             '2020-08-22 23:59:59.000'
      UNION ALL
      SELECT '2020-08-23',
             '2020-09-19 23:59:59.000'
      UNION ALL
      SELECT '2020-09-20',
             '2020-10-24 23:59:59.000'
      UNION ALL
      SELECT '2020-10-25',
             '2020-11-21 23:59:59.000'
      UNION ALL
      SELECT '2020-11-22',
             '2020-12-26 23:59:59.000'
	  UNION ALL
      SELECT '2020-12-27',
             '2021-01-23 23:59:59.000'
	  UNION ALL
      SELECT '2021-01-24',
             '2021-02-20 23:59:59.000'
	  UNION ALL
      SELECT '2021-02-21',
             '2021-03-20 23:59:59.000'
	  UNION ALL
      SELECT '2021-03-21',
             '2021-04-24 23:59:59.000'
	  UNION ALL
      SELECT '2021-04-25',
             '2021-05-22 23:59:59.000'
	  UNION ALL
      SELECT '2021-05-23',
             '2021-06-19 23:59:59.000'
	  UNION ALL
      SELECT '2021-06-20',
             '2021-07-24 23:59:59.000'
	  UNION ALL
      SELECT '2021-07-25',
             '2021-08-21 23:59:59.000'
	  UNION ALL
      SELECT '2021-08-22',
             '2021-09-25 23:59:59.000'
	  UNION ALL
      SELECT '2021-09-26',
             '2021-10-23 23:59:59.000'
	  UNION ALL
      SELECT '2021-10-24',
             '2021-11-20 23:59:59.000'
	  UNION ALL
      SELECT '2021-11-21',
             '2021-12-25 23:59:59.000'
	  UNION ALL
      SELECT '2021-12-26',
             '2022-01-22 23:59:59.000'
	  UNION ALL
      SELECT '2022-01-23',
             '2022-02-19 23:59:59.000'
	  UNION ALL
      SELECT '2022-02-20',
             '2022-03-26 23:59:59.000'
	  UNION ALL
      SELECT '2022-03-27',
             '2022-04-23 23:59:59.000'
	  UNION ALL
      SELECT '2022-04-24',
             '2022-05-21 23:59:59.000'
	  UNION ALL
      SELECT '2022-05-22',
             '2022-06-25 23:59:59.000'
	  UNION ALL
      SELECT '2022-06-26',
             '2022-07-23 23:59:59.000'
	  UNION ALL
      SELECT '2022-07-24',
             '2022-08-20 23:59:59.000'
	  UNION ALL
      SELECT '2022-08-21',
             '2022-09-24 23:59:59.000'
	  UNION ALL
      SELECT '2022-09-25',
             '2022-10-22 23:59:59.000'
	  UNION ALL
      SELECT '2022-10-23',
             '2022-11-19 23:59:59.000'
	  UNION ALL
      SELECT '2022-11-20',
             '2022-12-24 23:59:59.000'

	  IF @Assert = 1 PRINT CONCAT('Step #B : ', FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

    
	 INSERT INTO #fringe_data
    (
        Qual_period,
        Invoice_num,
        Pay_Sheet_Id,
        Pay_card_id,
        Is_negative_adjustment,
        Timecard_Header_Id,
        Proj_Name,
        Union_local_id,
        Contract_id,
        Schedule_occupation_id,
        Union_code,
        Contract_type,
        Contract_name,
        Rate_group,
        Production_Code,
        Occ_code,
        Fringe_Rate,
        Calc_by,
        Multiplier_code,
        Pay_rate,
        Iap_hours,
        Fringe_amount,
        Fr_Fringe_Line_Id,
        Fr_Fringe_Rule_Id,
        Fringe_Effective_Date,
        Fringe_rate_group,
        Pay_Type_Code,
        Fr_Fringe_Type_Id,
        Effective_scale_rate,
        Timecard_Day_Id,
        Group_effective_date,
        Union_id,
        Is_dga_vacation,
        Occ_description,
        Fringe_description,
        Bg_effective_date
    )
      SELECT     isnull(#qual_Period.table_id, 0) AS Qual_period,
                 MAX(inv.invoice_num) AS Invoice_num,
                 tcHeader.pay_sheet_id,
                 MAX(tcHeader.timecard_header_id) AS Pay_card_id,
                 MAX(CONVERT(SMALLINT, isnull(tcha.is_negative_adjustment, 0))) AS Is_negative_adjustment,
                 billing.timecard_header_id,
                 proj.proj_name,
                 MAX(unLocal.union_local_id) AS Union_local_id,
                 MAX(cont.contract_id) AS Contract_id,
                 COALESCE(MAX(billing.schedule_occupation_id), MAX(tcDay.schedule_occupation_id)) AS Schedule_occupation_id,
                 --COALESCE(Uncontbenefit.union_code, MAX(Unlocal.union_local_id)) AS Union_code,
                 NULL AS Union_code,
                 MAX(ct.contract_type) AS Contract_type,
                 MAX(cont.contract_name) AS Contract_name,
                 --Uncontbenefit.rate_group AS Rate_group,
                 NULL AS Rate_group,
                 Uncontbenefit.production_code,
                 -- NULL production_code,
                 --    '' AS occ_code,
                 isnull(CONVERT(VARCHAR, hgScheduleOcc.occ_code), '') AS Occ_code,
                 billing.fringe_rate,
                 MAX(billing.calc_by) AS Calc_by,
                 MAX(billing.multiplier_code) AS Multiplier_code,
                 CASE
                   WHEN MAX(tcDay.hourly_pay_rate) = 0 THEN
                     isnull(MAX(tcDay.pay_rate), 0)
                   ELSE
                     MAX(tcDay.hourly_pay_rate)
                 END AS Pay_rate,
                 CAST(0 AS DECIMAL(13, 4)) AS Iap_hours,
                 SUM(iif(frType.fringe_sub_type LIKE '%IAP%', isnull(billing.fringe_amount, 0), 0)) AS Fringe_amount,
                 billing.fr_fringe_line_id,
                 frLine.fr_fringe_rule_id,
                 billing.fringe_effective_date,
                 SPACE(25) AS Fringe_rate_group,
                 frLine.pay_type_code,
                 frType.fr_fringe_type_id,
                 CAST(0000000.00000 AS DECIMAL(10, 5)) AS Effective_scale_rate,
                 billing.timecard_day_id,
                 billing.fringe_effective_date AS Group_effective_date,
                 MAX(unLocal.union_id) AS Union_id,
                 iif((frLine.is_incl_vacation = 1
                      AND frLine.is_incl_holiday = 0
                      AND frLine.is_incl_gross = 0), 1, 0) AS Is_dga_vacation,
                 MAX(COALESCE(hgScheduleOcc.description, '')) AS Occ_description,
                 MAX(frType.description) AS Fringe_description,
                 MAX(unContBenefit.effective_date) Bg_effective_date
     -- INTO       #fringe_data
      FROM       [CapsPay].Pr_Invoice_Group inv_grp
      INNER JOIN [CapsPay].Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                             AND inv.is_deleted = 0
      INNER JOIN [CapsPay].Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                             AND batch.is_deleted = 0
      --INNER JOIN [CapsPay].tc_timecard_header payCard
      --        ON batch.Batch_Id = payCard.Batch_Id
      --           AND payCard.Is_Deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON batch.batch_id = tcHeader.batch_id
                                                          AND tcHeader.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Day tcDay ON tcHeader.timecard_header_id = tcDay.timecard_header_id
                                                    AND tcDay.is_deleted = 0
      INNER JOIN [CapsPay].Ax_Office office ON batch.office_id = office.office_id
      --INNER JOIN [CapsPay].em_project_employee emp_proj
      --        ON payCard.Project_employee_Id = emp_proj.Project_employee_Id
      INNER JOIN [CapsPay].Cl_Project proj ON batch.project_id = proj.project_id
                                              AND (@P_Project_Id IS NULL
                                                    OR proj.project_id IN (@P_Project_Id))
      INNER JOIN [CapsPay].Cl_Client cli ON proj.client_id = cli.client_id
                                            AND (@P_Client_Id IS NULL
                                                  OR cli.client_id IN (@P_Client_Id))
      INNER JOIN [CapsPay].Tc_Fringe billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                AND tcDay.timecard_day_id = billing.timecard_day_id
                                                AND billing.is_deleted = 0
      INNER JOIN [CapsPay].Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id AND frLine.Is_Info_Only=0
      INNER JOIN [CapsPay].Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      INNER JOIN [CapsPay].Hg_Schedule_Occupation hgScheduleOcc ON COALESCE(billing.schedule_occupation_id, tcDay.schedule_occupation_id) = hgScheduleOcc.schedule_occupation_id
      INNER JOIN [CapsPay].Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN [CapsPay].Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Hg_Contract cont ON unCont.contract_id = cont.contract_id
      INNER JOIN [CapsPay].Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      INNER JOIN [CapsPay].Hg_Union_Contract_Benefit_Group unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
                                                                            AND unContBenefit.is_deleted = 0
                                                                            AND unContBenefit.effective_date <= tcDay.g_date
      INNER JOIN [CapsPay].Cc_Benefit_Group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
                                                            AND BenefitGroup.is_deleted = 0
      LEFT JOIN  #qual_period ON (tcDay.g_date >= #qual_Period.qp_start_date
                                  AND tcDay.g_date <= #qual_Period.qp_end_date)
      WHERE      inv_grp.is_deleted = 0
                 AND inv_grp.eor_id = @P_Eor
                 AND inv_grp.is_sent_to_accounting = 1
                 AND (@P_Invoice_Num_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Num_From
                           AND inv.invoice_num <= @P_Invoice_Num_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (batch.batch_id >= @P_Batch_Id_From
                           AND batch.batch_id <= @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (inv_grp.pay_date >= @P_Invoice_Date_From
                           AND inv_grp.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (inv_grp.pay_date >= @P_Check_Date_From
                           AND inv_grp.pay_date <= @P_Check_Date_To))
                 AND (@P_Union_From IS NULL
                       OR (unLocal.union_local_id IN (SELECT union_local_id
                                                      FROM   #tmp_union_local_id)))
                 AND (@P_Contract_From IS NULL
                       OR (cont.contract_id IN (SELECT contract_id
                                                FROM   #tmp_contract_id)))
                 AND (@P_Office IS NULL
                       OR (office.office_id = @P_Office))
                 AND (@P_Client_Id IS NULL
                       OR (cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Job_From IS NULL
                       OR (proj.job_number IN (SELECT job_id
                                               FROM   #tmp_job_id)))
                 AND BenefitGroup.benefit_group = 'MPIPHP'
      GROUP      BY
        tcHeader.pay_sheet_id,
        proj.proj_name,
        billing.timecard_header_id,
        isnull(#qual_Period.table_id, 0),
        unLocal.union_local_id,
        isnull(CONVERT(VARCHAR, hgScheduleOcc.occ_code), ''),
        --Uncontbenefit.union_code,
        --Uncontbenefit.rate_group,
        Uncontbenefit.production_code,
        billing.fringe_rate,
        tcHeader.timecard_header_id,
        billing.fr_fringe_line_id,
        frLine.fr_fringe_rule_id,
        billing.fringe_effective_date,
        frLine.pay_type_code,
        frType.fr_fringe_type_id,
        billing.timecard_day_id,
        iif((frLine.is_incl_vacation = 1
             AND frLine.is_incl_holiday = 0
             AND frLine.is_incl_gross = 0), 1, 0)
--     OPTION (USE HINT('DISABLE_PARAMETER_SNIFFING'));
	  IF @Assert = 1 PRINT CONCAT('Step #C : ', FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));
	CREATE INDEX Ix_#fringe_data_timecard_header_id
        ON #fringe_data(timecard_header_id);
	  
	  CREATE INDEX Ix_#fringe_data
        ON #fringe_data(pay_sheet_id, proj_name, qual_period, rate_group, union_code, occ_code, fringe_rate_group, effective_scale_rate, schedule_occupation_id, is_negative_adjustment, timecard_day_id
      )
        Include(Invoice_num, Contract_type, Contract_name, Production_code, Fringe_rate, Pay_card_id, Union_id, Is_dga_vacation, Group_effective_date, Occ_description, Fringe_description);


      --UPDATE #fringe_data
      --SET    union_code = Uncontbenefit.union_code,
      --       rate_group = Uncontbenefit.rate_group,
      --       production_code = Uncontbenefit.production_code
      --FROM   #fringe_data f
      --       JOIN Capspay.Hg_Union_Contract uncont ON uncont.contract_id = f.contract_id
      --                                                AND uncont.union_local_id = f.union_local_id
      --                                                AND uncont.is_deleted = 0
      --       JOIN Capspay.Hg_Union_Contract_Benefit_Group Uncontbenefit ON Uncontbenefit.union_contract_id = uncont.union_contract_id
      --                                                                     AND Uncontbenefit.effective_date = f.bg_effective_date;

	  
      ;WITH cte AS (SELECT   f.union_code, Uncontbenefit.union_code AS new_union_code,
             f.rate_group , Uncontbenefit.rate_group AS new_rate_group,
             f.production_code,  Uncontbenefit.production_code AS new_production_code
      FROM   #fringe_data f
             JOIN Capspay.Hg_Union_Contract uncont ON uncont.contract_id = f.contract_id
                                                      AND uncont.union_local_id = f.union_local_id
                                                      AND uncont.is_deleted = 0
             JOIN Capspay.Hg_Union_Contract_Benefit_Group Uncontbenefit ON Uncontbenefit.union_contract_id = uncont.union_contract_id
                                                                           AND Uncontbenefit.effective_date = f.bg_effective_date
																		   )
	UPDATE cte SET union_code = new_union_code,
             rate_group = new_rate_group,
             production_code = new_production_code


      SELECT     frd.schedule_occupation_id,
                 MAX(scale_rate.effective_date) AS V_start_date
      INTO       #scale_v_start
      FROM       #fringe_data frd
      INNER JOIN CapsPay.tc_timecard_gross tcg ON frd.timecard_header_id = tcg.timecard_header_id
                                                  AND frd.timecard_day_id = tcg.timecard_day_id
                                                  AND frd.schedule_occupation_id = tcg.schedule_occupation_id
      LEFT JOIN  Capspay.Hg_Scale_Rate scale_rate ON scale_rate.schedule_occupation_id = tcg.schedule_occupation_id
                                                     AND scale_rate.is_deleted = 0
      WHERE      tcg.is_deleted = 0
                 AND scale_rate.effective_date <= tcg.work_start_date
      GROUP      BY
        frd.schedule_occupation_id;

      SELECT     frd.schedule_occupation_id,
                 MIN(scale_rate.effective_date) AS V_end_date
      INTO       #scale_v_end
      FROM       #fringe_data frd
      INNER JOIN CapsPay.tc_timecard_gross tcg ON frd.timecard_header_id = tcg.timecard_header_id
                                                  AND frd.timecard_day_id = tcg.timecard_day_id
                                                  AND frd.schedule_occupation_id = tcg.schedule_occupation_id
      LEFT JOIN  Capspay.Hg_Scale_Rate scale_rate ON scale_rate.schedule_occupation_id = tcg.schedule_occupation_id
                                                     AND scale_rate.is_deleted = 0
      WHERE      tcg.is_deleted = 0
                 AND scale_rate.effective_date > tcg.work_start_date
      GROUP      BY
        frd.schedule_occupation_id;

      SELECT     frd.schedule_occupation_id,
                 MAX((CASE
                        WHEN scale_rate.benefit_hourly_scale_rate IS NULL
                              OR scale_rate.benefit_hourly_scale_rate = 0 THEN
                          iif(isnull(scale_rate.hourly_scale_rate, 0) > 0, isnull(scale_rate.hourly_scale_rate, 0), tcg.g_calc_pay_rate)
                        ELSE
                          scale_rate.benefit_hourly_scale_rate
                      END)) AS Benefit_hourly_scale_rate
      INTO       #sched_occ_scale_rate
      FROM       #fringe_data frd
      INNER JOIN CapsPay.tc_timecard_gross tcg ON frd.timecard_header_id = tcg.timecard_header_id
                                                  AND frd.timecard_day_id = tcg.timecard_day_id
                                                  AND frd.schedule_occupation_id = tcg.schedule_occupation_id
      LEFT JOIN  Capspay.Hg_Scale_Rate scale_rate ON scale_rate.schedule_occupation_id = tcg.schedule_occupation_id
                                                     AND scale_rate.is_deleted = 0
      LEFT JOIN  #scale_v_start AS Scale_v_start ON Scale_v_start.schedule_occupation_id = frd.schedule_occupation_id
      LEFT JOIN  #scale_v_end AS Scale_v_end ON Scale_v_end.schedule_occupation_id = frd.schedule_occupation_id
      WHERE      tcg.is_deleted = 0
                 AND ((scale_rate.effective_date = Scale_v_start.v_start_date
                       AND Scale_v_end.v_end_date IS NULL)
                       OR (scale_rate.effective_date BETWEEN Scale_v_start.v_start_date AND Scale_v_end.v_end_date
                           AND Scale_v_end.v_end_date IS NOT NULL))
      GROUP      BY
        frd.schedule_occupation_id
--	OPTION (USE HINT('DISABLE_PARAMETER_SNIFFING'));
		  IF @Assert = 1 PRINT CONCAT('Step #D : ', FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

      --CREATE INDEX Ix_#fringe_data_timecard_header_id
      --  ON #fringe_data(timecard_header_id);

      SELECT     billing.tc_fringe_id,
                 unCont.union_contract_id,
                 MAX(unContBenefit.effective_date) AS Bg_effective_date
      INTO       #bgf
      FROM       (SELECT DISTINCT
                         timecard_header_id
                  FROM   #fringe_data) f
      INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON tcHeader.timecard_header_id = f.timecard_header_id
                                                          AND tcHeader.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Day tcDay ON tcHeader.timecard_header_id = tcDay.timecard_header_id
                                                    AND tcDay.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Fringe billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                AND tcDay.timecard_day_id = billing.timecard_day_id
                                                AND billing.is_deleted = 0
      INNER JOIN [CapsPay].Hg_Schedule_Occupation hgScheduleOcc ON COALESCE(billing.schedule_occupation_id, tcDay.schedule_occupation_id) = hgScheduleOcc.schedule_occupation_id
      INNER JOIN [CapsPay].Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN [CapsPay].Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      INNER JOIN [CapsPay].Hg_Union_Contract_Benefit_Group unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
                                                                            AND unContBenefit.is_deleted = 0
                                                                            AND unContBenefit.effective_date <= tcDay.g_date
      GROUP      BY
        billing.tc_fringe_id,
        unCont.union_contract_id
--		OPTION (USE HINT('DISABLE_PARAMETER_SNIFFING'));

      CREATE INDEX Ix_#bgf
        ON #bgf(tc_fringe_id, union_contract_id, bg_effective_date);

      SELECT     DISTINCT
                 #bgf.tc_fringe_id,
                 unContBenefit.union_contract_benefit_group_id
      INTO       #tcf_bg
      FROM       #bgf
      INNER JOIN [CapsPay].Hg_Union_Contract_Benefit_Group unContBenefit ON #bgf.union_contract_id = unContBenefit.union_contract_id
                                                                            AND unContBenefit.is_deleted = 0
                                                                            AND unContBenefit.effective_date = #bgf.bg_effective_date;
	  IF @Assert = 1 PRINT CONCAT('Step #E : ', FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));
      CREATE INDEX Ix_#tcf_bg
        ON #tcf_bg(tc_fringe_id, union_contract_benefit_group_id);

      SELECT     DISTINCT
                 Inv.invoice_num,
                 Tcheader.pay_sheet_id,
                 Tcheader.timecard_header_id,
                 Tcday.schedule_occupation_id,
                 isnull(#qual_Period.table_id, 0) AS Qual_period,
                 #qual_Period.qp_start_date,
                 #qual_Period.qp_end_date,
                 Tcheader.timecard_header_id AS Pay_card_id,
                 Tcday.timecard_day_id,
                 Tcday.g_date,
                 SPACE(11) AS Ssn,
                 Billing.fr_fringe_line_id,
                 Billing.multiplier_code,
                 CAST(Billing.fringe_rate AS DECIMAL(13, 6)) AS Fringe_rate,
                 CAST(SPACE(25) AS VARCHAR(25)) AS Fringe_rate_group,
                 CAST(Billing.fringe_effective_date AS DATETIME) AS Fringe_effective_date,
                 CAST(Billing.fringe_effective_date AS DATETIME) AS Group_effective_date,
                 CAST(0000000.00000 AS DECIMAL(20, 6)) AS Effective_scale_rate,
                 CAST(0000000.00000 AS DECIMAL(13, 4)) AS Iap_hours,
                 CAST(iif(Frtype.fringe_sub_type LIKE '%IAP%', isnull(Billing.fringe_amount, 0), 0) AS DECIMAL(18, 2)) AS Iap_amount
      INTO       #mpip_keys
      FROM       [CapsPay].Pr_Invoice_Group Inv_grp
      INNER JOIN [CapsPay].Pr_Invoice Inv ON Inv_grp.invoice_group_id = Inv.invoice_group_id
                                             AND Inv.is_deleted = 0
      INNER JOIN [CapsPay].Pa_Batch Batch ON Inv.invoice_id = Batch.invoice_id
                                             AND Batch.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header Tcheader ON Batch.batch_id = Tcheader.batch_id
                                                          AND Tcheader.is_deleted = 0
      INNER JOIN [CapsPay].Ax_Office Office ON Batch.office_id = Office.office_id
      INNER JOIN [CapsPay].Cl_Project Proj ON Batch.project_id = Proj.project_id
                                              AND (@P_Project_Id IS NULL
                                                    OR Proj.project_id IN (@P_Project_Id))
      INNER JOIN [CapsPay].Cl_Client Cli ON Proj.client_id = Cli.client_id
                                            AND (@P_Client_Id IS NULL
                                                  OR Cli.client_id IN (@P_Client_Id))
      INNER JOIN [CapsPay].Tc_Timecard_Day Tcday ON Tcheader.timecard_header_id = Tcday.timecard_header_id
                                                    AND Tcday.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Fringe Billing ON Tcheader.timecard_header_id = Billing.timecard_header_id
                                                AND Tcday.timecard_day_id = Billing.timecard_day_id
                                                AND Billing.is_deleted = 0
      INNER JOIN [CapsPay].Fr_Fringe_Line Frline ON Billing.fr_fringe_line_id = Frline.fr_fringe_line_id
      INNER JOIN [CapsPay].Fr_Fringe_Type Frtype ON Frline.fr_fringe_type_id = Frtype.fr_fringe_type_id
      INNER JOIN [CapsPay].Hg_Schedule_Occupation Hgscheduleocc ON COALESCE(Billing.schedule_occupation_id, Tcday.schedule_occupation_id) = Hgscheduleocc.schedule_occupation_id
      INNER JOIN [CapsPay].Hg_Schedule Hgschedule ON Hgscheduleocc.schedule_id = Hgschedule.schedule_id
      INNER JOIN [CapsPay].Hg_Union_Contract Uncont ON Hgschedule.union_contract_id = Uncont.union_contract_id
      INNER JOIN [CapsPay].Ax_Union_Local Unlocal ON Uncont.union_local_id = Unlocal.union_local_id
      INNER JOIN [CapsPay].Hg_Contract Cont ON Uncont.contract_id = Cont.contract_id
      INNER JOIN [CapsPay].Hg_Contract_Type Ct ON Ct.contract_type_id = Cont.contract_type_id
      INNER JOIN #tcf_bg ON #tcf_Bg.tc_fringe_id = Billing.tc_fringe_id
      INNER JOIN [CapsPay].Hg_Union_Contract_Benefit_Group Uncontbenefit ON Uncontbenefit.union_contract_benefit_group_id = #tcf_Bg.union_contract_benefit_group_id
                                                                            AND Uncontbenefit.is_deleted = 0
      INNER JOIN [CapsPay].Cc_Benefit_Group Benefitgroup ON Uncontbenefit.benefit_group_id = Benefitgroup.benefit_group_id
                                                            AND Benefitgroup.is_deleted = 0
      LEFT JOIN  #qual_period ON (Tcday.g_date >= #qual_Period.qp_start_date
                                  AND Tcday.g_date <= #qual_Period.qp_end_date)
      WHERE      Inv_grp.is_deleted = 0
                 AND Inv_grp.eor_id = @P_Eor
                 AND Inv_grp.is_sent_to_accounting = 1
                 AND (@P_Invoice_Num_From IS NULL
                       OR (Inv.invoice_num >= @P_Invoice_Num_From
                           AND Inv.invoice_num <= @P_Invoice_Num_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (Batch.batch_id >= @P_Batch_Id_From
                           AND Batch.batch_id <= @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Inv_grp.pay_date >= @P_Invoice_Date_From
                           AND Inv_grp.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Inv_grp.pay_date >= @P_Check_Date_From
                           AND Inv_grp.pay_date <= @P_Check_Date_To))
                 AND (@P_Union_From IS NULL
                       OR (Unlocal.union_local_id IN (SELECT union_local_id
                                                      FROM   #tmp_union_local_id)))
                 AND (@P_Contract_From IS NULL
                       OR (Cont.contract_id IN (SELECT contract_id
                                                FROM   #tmp_contract_id)))
                 AND (@P_Office IS NULL
                       OR (Office.office_id = @P_Office))
                 AND (@P_Client_Id IS NULL
                       OR (Cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Job_From IS NULL
                       OR (Proj.job_number IN (SELECT job_id
                                               FROM   #tmp_job_id)))
                 AND Benefitgroup.benefit_group = 'MPIPHP'
--		OPTION (USE HINT('DISABLE_PARAMETER_SNIFFING'));
	  IF @Assert = 1 PRINT CONCAT('Step #F : ', FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));


   ;WITH cte AS (SELECT #mpip_keys.ssn AS k_ssn,
						   ps.ssn AS ps_ssn FROM #mpip_keys
             JOIN [CapsPay].Ps_Pay_Sheet ps ON ps.pay_sheet_id = #mpip_Keys.pay_sheet_id
                                               AND ps.is_deleted = 0)
	 UPDATE cte  SET    k_ssn = ps_ssn

 
      ;WITH cte AS (SELECT #fringe_data.group_effective_date AS ged,
					Tc_Timecard_Day.g_date AS g_date	    
	  FROM   #fringe_data
             JOIN [CapsPay].Tc_Timecard_Day ON #fringe_Data.timecard_day_id = Tc_Timecard_Day.timecard_day_id
                                               AND Tc_Timecard_Day.is_deleted = 0)
	  UPDATE cte  SET ged = g_date

    
	   ;WITH cte AS (SELECT group_effective_date , Capspay.fn_get_fringe_effective_date(fr_fringe_line_id, group_effective_date) AS ed
	 FROM #fringe_data)
	 UPDATE cte SET group_effective_date= ed
     
	  SELECT     fd.timecard_header_id,
                 fd.timecard_day_id,
                 fd.schedule_occupation_id,
                 MAX(CASE
                       WHEN multiplier_code != '1XNGHWG' THEN
                         CASE
                           WHEN isnull(sosr.benefit_hourly_scale_rate, 0) = 0 THEN
                             pcGross.g_calc_pay_rate
                           ELSE
                             isnull(sosr.benefit_hourly_scale_rate, 0)
                         END
                       ELSE
                         CASE
                           WHEN isnull(pcGross.benefit_hourly_scale_rate, 0) = 0 THEN
                             -- pcGross.hourly_pay_rate
                             pcGross.g_calc_pay_rate
                           ELSE
                             pcGross.benefit_hourly_scale_rate
                         END
                     END) AS effective_scale_rate
      INTO       #tmp_fringe_effective_scale_rate
      FROM       #fringe_data fd
      JOIN       Capspay.Tc_Timecard_Gross pcGross ON fd.timecard_header_id = pcGross.timecard_header_id
                                                        AND fd.timecard_day_id = pcGross.timecard_day_id
                                                        AND pcGross.schedule_occupation_id = fd.schedule_occupation_id
                                                        AND pcGross.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type pt ON pcGross.pay_type_id = pt.pay_type_id
      LEFT JOIN  #sched_occ_scale_rate sosr ON sosr.schedule_occupation_id = fd.schedule_occupation_id
      WHERE      pt.is_fringeable = 1
      GROUP      BY
        fd.timecard_header_id,
        fd.timecard_day_id,
        fd.schedule_occupation_id;

	  IF @Assert = 1 PRINT CONCAT('Step #G : ', FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

;WITH cte AS (select  fd.effective_scale_rate , pcGross.effective_scale_rate AS new_effective_scale_rate
      FROM   #fringe_data fd
             JOIN #tmp_fringe_effective_scale_rate pcGross ON fd.timecard_header_id = pcGross.timecard_header_id
                                                              AND fd.timecard_day_id = pcGross.timecard_day_id
                                                           AND pcGross.schedule_occupation_id = fd.schedule_occupation_id)
UPDATE cte SET effective_scale_rate= new_effective_scale_rate

UPDATE #mpip_keys
SET    #mpip_keys.group_effective_date = g_date;



	 ;WITH cte AS (SELECT group_effective_date , Capspay.fn_get_fringe_effective_date(fr_fringe_line_id, group_effective_date) AS ed
	 FROM #fringe_data)
	 UPDATE cte SET group_effective_date= ed

      ;WITH cte AS (SELECT iap_hours ,pcGross.g_pension_hours
      FROM   #mpip_keys keys
             JOIN Capspay.Tc_Timecard_Gross pcGross ON keys.timecard_header_id = pcGross.timecard_header_id
                                                         AND keys.timecard_day_id = pcGross.timecard_day_id
                                                         AND pcGross.schedule_occupation_id = keys.schedule_occupation_id
                                                         AND pcGross.is_deleted = 0
             JOIN [CapsPay].Pr_Pay_Type pt ON pcGross.pay_type_id = pt.pay_type_id
                                              AND pt.is_fringeable = 1)
		UPDATE cte SET  iap_hours = CASE
                           WHEN isnull(cte.g_pension_hours, 0) = 0 THEN
                             -- ROUND(pcgross.pay_units, 1)
                             0
                           ELSE
							  isnull(cte.g_pension_hours, 0)
                             -- ROUND(cte.g_pension_hours, 1)
                         END
	  IF @Assert = 1 PRINT CONCAT('Step #H : ', FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

;WITH cte AS(SELECT keys.effective_scale_rate, pcGross.effective_scale_rate AS new_effective_scale_rate
      FROM   #mpip_keys keys
             JOIN #tmp_fringe_effective_scale_rate pcGross ON keys.timecard_header_id = pcGross.timecard_header_id
                                                              AND keys.timecard_day_id = pcGross.timecard_day_id
                                                              AND pcGross.schedule_occupation_id = keys.schedule_occupation_id)
	UPDATE cte SET effective_scale_rate=cte.new_effective_scale_rate

		  IF @Assert = 1 PRINT CONCAT('Step #I : ', FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

      SELECT keys.ssn,
             keys.timecard_header_id,
             keys.timecard_day_id,
             keys.schedule_occupation_id,
             SUM(CASE
                   WHEN isnull(pcGross.g_pension_hours, 0) = 0 THEN
                     -- ROUND(pcgross.pay_units, 1)
                     0
                   ELSE
					    ISNULL(pcGross.g_pension_hours, 0)
                     -- ROUND(pcGross.g_pension_hours, 1)
                 END) AS Iap_hours
      INTO   #iap_hours
      FROM   #mpip_keys keys
      JOIN   Capspay.Tc_Timecard_Gross pcGross ON keys.timecard_header_id = pcGross.timecard_header_id
                                                    AND keys.timecard_day_id = pcGross.timecard_day_id
                                                    AND pcGross.schedule_occupation_id = keys.schedule_occupation_id
                                                    AND pcGross.is_deleted = 0
      JOIN   [CapsPay].Pr_Pay_Type pt ON pcGross.pay_type_id = pt.pay_type_id
                                         AND pt.is_fringeable = 1
      GROUP  BY
        keys.ssn,
        keys.timecard_header_id,
        keys.timecard_day_id,
        keys.schedule_occupation_id;
	  IF @Assert = 1 PRINT CONCAT('Step #J : ', FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));
 ;WITH cte AS (SELECT #mpip_keys.iap_hours , #iap_Hours.iap_hours AS new_iap_hours
      FROM   #mpip_keys
             JOIN #iap_hours ON #mpip_Keys.timecard_header_id = #iap_Hours.timecard_header_id
                                AND #mpip_Keys.schedule_occupation_id = #iap_Hours.schedule_occupation_id
                                AND #mpip_Keys.timecard_day_id = #iap_Hours.timecard_day_id)
	UPDATE cte SET cte.Iap_hours=cte.new_iap_hours


 	  IF @Assert = 1 PRINT CONCAT('Step #K : ', FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

	  ;WITH cte AS (SELECT pay_sheet_id,
                     qual_period,
                     SUM(isnull(units, 0)) Units,
                     effective_scale_rate,
                     schedule_occupation_id,
                     fringe_effective_date,
                     MIN(pay_rate) Pay_rate_min,
                     MAX(pay_rate) Pay_rate_max
              FROM   (SELECT fd.pay_sheet_id,
                             fd.qual_period,
                             pcg.work_start_date,
                             pt.is_fringeable,
                             CASE
                               WHEN isnull(pcg.g_pension_hours, 0) = 0 THEN
                                 -- pcg.pay_units
                                 0
                               ELSE
                                 pcg.g_pension_hours
                             END AS Units,
                             fd.schedule_occupation_id,
                             fd.effective_scale_rate,
                             fd.group_effective_date AS Fringe_effective_date,
                             fd.pay_rate
                      FROM   #fringe_data fd
                      JOIN   Capspay.Tc_Timecard_Gross pcg ON pcg.timecard_day_id = fd.timecard_day_id
                                                                AND pcg.is_deleted = 0
                      JOIN   [CapsPay].Pr_Pay_Type pt ON pcg.pay_type_id = pt.pay_type_id
                                                         AND pt.is_fringeable = 1) t1
              WHERE  is_fringeable = 1
              GROUP  BY
               pay_sheet_id,
               qual_period,
               effective_scale_rate,
               schedule_occupation_id,
               fringe_effective_date --,	   pay_rate
             )
			 	  SELECT ps.payee,
             ps.ssn,
             ps.last_name,
             t2.pay_sheet_id,
             t2.qual_period,
             t2.units,
             t2.effective_scale_rate,
             t2.schedule_occupation_id,
             t2.fringe_effective_date
      INTO   #t_units FROM cte  t2
      JOIN   [CapsPay].Ps_Pay_Sheet ps ON t2.pay_sheet_id = ps.pay_sheet_id
                                          AND ps.is_deleted = 0
      ORDER  BY
        ps.last_name,
        ps.first_name,
        ps.payee;



      SELECT qual_period,
             invoice_num,
             pay_sheet_id,
             pay_card_id,
             is_negative_adjustment,
             timecard_header_id,
             proj_name,
             union_local_id,
             contract_id,
             schedule_occupation_id,
             union_code,
             contract_type,
             contract_name,
             rate_group,
             production_code,
             occ_code,
             fringe_rate,
             calc_by,
             MAX(multiplier_code) AS Multiplier_code,
             pay_rate,
             iap_hours,
             SUM(fringe_amount) Fringe_amount,
             fr_fringe_line_id,
             fr_fringe_rule_id,
             fringe_effective_date,
             fringe_rate_group,
             pay_type_code,
             fr_fringe_type_id,
             effective_scale_rate,
             MAX(timecard_day_id) Timecard_day_id,
             group_effective_date,
             union_id,
             is_dga_vacation,
             occ_description,
             fringe_description,
             bg_effective_date
      INTO   #fringe_data2
      FROM   #fringe_data
      GROUP  BY
        qual_period,
        invoice_num,
        pay_sheet_id,
        pay_card_id,
        is_negative_adjustment,
        timecard_header_id,
        proj_name,
        union_local_id,
        contract_id,
        schedule_occupation_id,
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
        fr_fringe_line_id,
        fr_fringe_rule_id,
        fringe_effective_date,
        fringe_rate_group,
        pay_type_code,
        fr_fringe_type_id,
        effective_scale_rate,
        group_effective_date,
        union_id,
        is_dga_vacation,
        occ_description,
        fringe_description,
        bg_effective_date
--		OPTION (USE HINT('DISABLE_PARAMETER_SNIFFING'));

      TRUNCATE TABLE #fringe_data;

      INSERT INTO #fringe_data
      SELECT *
      FROM   #fringe_data2;

      -- ------------------------------------------------------
      -- 1.) get a list of all fringes used in this fringe rule
      IF OBJECT_ID('tempdb..#tmpFringes') IS NOT NULL
        DROP TABLE #tmpfringes;

      SELECT DISTINCT
             fr.fringe_code,
             fr.fringe_description,
             fl.fr_fringe_line_id,
             f.fr_fringe_rule_id,
             -- 	fl.Fr_Fringe_Rule_Id, 
             fl.fr_fringe_type_id,
             fl.pay_type_code,
             f.fringe_effective_date,
             -- fd.effective_date, 
             fd.expiry_date,
             fd.amount
      INTO   #tmpfringes
      FROM   #fringe_data f
      JOIN   [CapsPay].Fr_Fringe_Line fl ON f.fr_fringe_line_id = fl.fr_fringe_line_id
      JOIN   [CapsPay].Fr_Fringe_Line_Detail fd ON fl.fr_fringe_line_id = fd.fr_fringe_line_id
                                                   --AND fl.is_deleted = 0
                                                   AND fd.is_deleted = 0
                                                   AND f.fringe_effective_date = fd.effective_date
      JOIN   [CapsPay].Fr_Fringe_Rule fr ON fl.fr_fringe_rule_id = fr.fr_fringe_rule_id
                                            AND fr.is_deleted = 0
                                            AND fl.is_deleted = 0
                                            AND fd.is_deleted = 0 -- WHERE fr.Fr_Fringe_Rule_Id = 339 -- 622
      ORDER  BY
        f.fr_fringe_rule_id,
        fl.pay_type_code,
        f.fringe_effective_date,
        fr.fringe_code,
        fr.fringe_description,
        fl.fr_fringe_line_id,
        fl.fr_fringe_type_id,
        fd.expiry_date --,		fd.amount
--		OPTION (USE HINT('DISABLE_PARAMETER_SNIFFING'));

      -- ----------------------------------------------------------
      -- ----------------------------------------------------------
      -- 2.) get a list of all fringes that are have multiple rates
      IF OBJECT_ID('tempdb..#tmpMultiFringeCodes') IS NOT NULL
        DROP TABLE #tmpmultifringecodes;

      SELECT pay_type_code,
             fr_fringe_rule_id,
             COUNT(*) AS Cnt
      INTO   #tmpmultifringecodes
      FROM   #tmpfringes
      GROUP  BY
        pay_type_code,
        fr_fringe_rule_id
      HAVING
        COUNT(*) > 1;

      -- ----------------------------------------------------------
      -- ----------------------------------------------------------
      -- 3.) get rate groups
      IF OBJECT_ID('tempdb..#tmpRateGroup') IS NOT NULL
        DROP TABLE #tmprategroup;

      SELECT #tmpfringes.*
      INTO   #tmprategroup
      FROM   #tmpfringes
      JOIN   #tmpmultifringecodes ON #tmpfringes.pay_type_code = #tmpmultifringecodes.pay_type_code
                                     AND #tmpfringes.fr_fringe_rule_id = #tmpmultifringecodes.fr_fringe_rule_id;

      UPDATE #fringe_data
      SET    fringe_rate_group = CONVERT(VARCHAR(20), group_effective_date, 101);

      -- ----------------------------------------------------------
      -- ----------------------------------------------------------
      -- 4.) set rate groups based on pay card
      IF OBJECT_ID('tempdb..#tmpRateGroupByPayCard') IS NOT NULL
        DROP TABLE #tmprategroupbypaycard;

      SELECT DISTINCT
             pay_card_id,
             rate_group
      INTO   #tmprategroupbypaycard
      FROM   #fringe_data
      WHERE  fringe_rate_group IS NOT NULL;

      UPDATE #fringe_data
      SET    fringe_rate_group = pc.rate_group
      FROM   #fringe_data f
             JOIN #tmprategroupbypaycard pc ON f.pay_card_id = pc.pay_card_id
      WHERE  f.fringe_rate_group IS NULL;

      -- ----------------------------------------------------------
      -- ----------------------------------------------------------
      -- 5.) set rate groups any remaining null or empty rate group
      UPDATE #fringe_data
      SET    fringe_rate_group = fringe_rate
      WHERE  fringe_rate_group IS NULL;

      UPDATE #fringe_data
      SET    rate_group = fringe_rate_group
      WHERE  rate_group IS NULL;

      SELECT     DISTINCT
                 #fringe_Data.pay_sheet_id,
                 #fringe_Data.is_negative_adjustment,
                 #fringe_Data.proj_name,
                 #fringe_Data.qual_period,
                 #fringe_Data.rate_group,
                 #fringe_Data.union_code,
                 #fringe_Data.occ_code,
                 frType.fringe_sub_type,
                 SUM(isnull(billing.fringe_quantity, 0)) AS Max_pension_hours,
                 #fringe_Data.fringe_rate,
                 #fringe_Data.fringe_rate_group,
                 #fringe_Data.effective_scale_rate,
                 MAX(#fringe_Data.timecard_day_id) AS Timecard_day_id,
                 billing.schedule_occupation_id
      INTO       #tmptcunits
      FROM       #fringe_data
      INNER JOIN [CapsPay].Tc_Fringe billing ON #fringe_Data.timecard_header_id = billing.timecard_header_id
                                                AND billing.is_deleted = 0
                                                AND #fringe_Data.schedule_occupation_id = billing.schedule_occupation_id
      INNER JOIN [CapsPay].Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
      INNER JOIN [CapsPay].Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      LEFT JOIN  [CapsPay].Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                           AND lu.value = billing.calc_by
      WHERE      isnull(lu.description, billing.calc_by) = 'Per Hour'
      GROUP      BY
        #fringe_Data.pay_sheet_id,
        #fringe_Data.proj_name,
        #fringe_Data.qual_period,
        #fringe_Data.rate_group,
        #fringe_Data.union_code,
        #fringe_Data.occ_code,
        frType.fringe_sub_type,
        #fringe_Data.fringe_rate,
        #fringe_Data.fringe_rate_group,
        #fringe_Data.effective_scale_rate,
        --	fringe_data.Timecard_Day_Id,
        billing.schedule_occupation_id,
        #fringe_Data.is_negative_adjustment
--		OPTION (USE HINT('DISABLE_PARAMETER_SNIFFING'));


SELECT #tmptcunits.pay_sheet_id,
                        #tmptcunits.is_negative_adjustment,
                        #tmptcunits.proj_name,
                        #tmptcunits.qual_period,
                        #tmptcunits.rate_group,
                        #tmptcunits.union_code,
                        #tmptcunits.occ_code,
                        MAX(max_pension_hours) AS Max_pension_hours,
                        #tmptcunits.fringe_rate_group,
                        #tmptcunits.effective_scale_rate,
                        MAX(#tmptcunits.timecard_day_id) AS Timecard_day_id
                INTO #temp FROM   #tmptcunits
                 GROUP  BY
                  #tmptcunits.pay_sheet_id,
                  #tmptcunits.proj_name,
                  #tmptcunits.qual_period,
                  #tmptcunits.rate_group,
                  #tmptcunits.union_code,
                  #tmptcunits.occ_code,
                  #tmptcunits.fringe_rate_group,
                  #tmptcunits.effective_scale_rate,
                  #tmptcunits.is_negative_adjustment

      SELECT    #fringe_Data.pay_sheet_id,
                #fringe_Data.is_negative_adjustment,
                #fringe_Data.proj_name,
                #fringe_Data.qual_period,
                #fringe_Data.rate_group,
                #fringe_Data.union_code,
                #fringe_Data.occ_code,
                CASE
                  WHEN #fringe_Data.is_negative_adjustment = 0 THEN
                    MAX(isnull(max_hours.max_pension_hours, 0))
                  ELSE
                    MIN(isnull(max_hours.max_pension_hours, 0))
                END AS Max_pension_hours,
                SUM(CAST(isnull(fringe_amount, 0) AS DECIMAL(10, 2))) AS Fringe_amount,
                #fringe_Data.fringe_rate,
                #fringe_Data.fringe_rate_group,
                #fringe_Data.effective_scale_rate,
                MAX(#fringe_Data.timecard_day_id) AS Timecard_day_id,
                #fringe_Data.schedule_occupation_id,
                #fringe_Data.timecard_header_id
      INTO      #ps_fringe_data
      FROM      #fringe_data
      LEFT JOIN #temp max_hours ON #fringe_Data.pay_sheet_id = max_hours.pay_sheet_id
                               AND #fringe_Data.proj_name = max_hours.proj_name
                               AND #fringe_Data.qual_period = max_hours.qual_period
                               AND (#fringe_Data.rate_group = max_hours.rate_group)
                               AND #fringe_Data.union_code = max_hours.union_code
                               AND #fringe_Data.occ_code = max_hours.occ_code
                               AND #fringe_Data.fringe_rate_group = max_hours.fringe_rate_group
                               AND #fringe_Data.effective_scale_rate = max_hours.effective_scale_rate
                               AND #fringe_Data.timecard_day_id = max_hours.timecard_day_id
                               AND #fringe_Data.is_negative_adjustment = max_hours.is_negative_adjustment
      GROUP     BY
        #fringe_Data.pay_sheet_id,
        #fringe_Data.proj_name,
        #fringe_Data.qual_period,
        #fringe_Data.rate_group,
        #fringe_Data.union_code,
        #fringe_Data.occ_code,
        #fringe_Data.fringe_rate,
        #fringe_Data.fringe_rate_group,
        #fringe_Data.effective_scale_rate,
        #fringe_Data.timecard_header_id,
        --	fringe_data.Timecard_Day_Id,
        #fringe_Data.schedule_occupation_id,
        #fringe_Data.is_negative_adjustment;

      IF OBJECT_ID('tempdb..#ps_fringe_data2') IS NOT NULL
        DROP TABLE #ps_fringe_data2;

      SELECT pay_sheet_id,
             is_negative_adjustment,
             proj_name,
             qual_period,
             rate_group,
             union_code,
             occ_code,
             SUM(max_pension_hours) AS Max_pension_hours,
             SUM(CAST(fringe_amount AS DECIMAL(10, 2))) AS Fringe_amount,
             fringe_rate,
             fringe_rate_group,
             effective_scale_rate AS Effective_scale_rate,
             timecard_day_id AS Timecard_day_id,
             schedule_occupation_id,
             timecard_header_id
      INTO   #ps_fringe_data2
      FROM   #ps_fringe_data
      GROUP  BY
        pay_sheet_id,
        proj_name,
        qual_period,
        rate_group,
        union_code,
        occ_code,
        fringe_rate,
        fringe_rate_group,
        schedule_occupation_id,
        is_negative_adjustment,
        timecard_day_id,
        effective_scale_rate,
        timecard_header_id;

      --  ---------------------------------
      --  initial resultset
      --  ---------------------------------
      IF OBJECT_ID('tempdb..#mpi_detail_data') IS NOT NULL
        DROP TABLE #mpi_detail_data;

      --SELECT *
      --INTO   #mpi_detail_data
      --FROM   #mpi_data;

      CREATE INDEX Ix_#ps_fringe_data2
        ON #ps_fringe_data2(pay_sheet_id, proj_name, qual_period, rate_group, union_code, occ_code, fringe_rate_group, effective_scale_rate, schedule_occupation_id, is_negative_adjustment,
      timecard_day_id)
        Include(Max_pension_hours, Fringe_amount);

	  SELECT     DISTINCT
                 #fringe_Data.invoice_num,
                 #fringe_Data.contract_type,
                 #fringe_Data.contract_name,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, eor.employer_number), '') = '' THEN
                     ''
                   ELSE
                     RIGHT(CONCAT('00000000000000000000', RTRIM(LTRIM(eor.employer_number))), 6)
                 END AS Mpiphp_employer_number,
                 eor.corp_name,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, cbg.benefit_grp_id), '') = '' THEN
                     ''
                   ELSE
                     cbg.benefit_grp_id
                 END AS Mpiphp_client_number,
                 cli.client_name,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, pbg.benefit_grp_id), '') = '' THEN
                     ''
                   ELSE
                     pbg.benefit_grp_id
                 END AS Mpiphp_production_id,
                 CASE
                   WHEN pbg.project_benefit_grp_id IS NULL THEN
                     ''
                   ELSE
                     proj.proj_name
                 END AS Proj_name,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, #fringe_Data.production_code), '') = '' THEN
                     ''
                   ELSE
                     #fringe_Data.production_code
                 END AS Mpiphp_production_code,
                 isnull(CONVERT(VARCHAR, eem.ssn), '') AS Ssn,
                 (eem.last_name + ', ') + eem.first_name + (isnull(' ' + eem.middle_initial, '')) AS Employee_name,
                 isnull(eor_emp_addr.addr_line_1, '') AS Address_1,
                 isnull(eor_emp_addr.addr_line_2, '') AS Address_2,
                 isnull(eor_emp_addr.city, '') AS City,
                 isnull(eor_emp_addr.state, '') AS State,
                 isnull(eor_emp_addr.zip, '') AS Zip,
                 CASE
                   WHEN isnull(eor_emp_addr.country, 'US') != 'US' THEN
                     eor_emp_addr.country
                   ELSE
                     ''
                 END AS Country,
                 CASE
                   WHEN isnull(eor_emp_addr.country, 'US') != 'US' THEN
                     'F'
                   ELSE
                     ''
                 END AS Foreign_address,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, eem.gender), '') in ('N', '') THEN  --CPY-956
                     'U'
                   ELSE
                     eem.gender
                 END AS Gender,
                 isnull(format(eem.birth_date, 'MMddyyyy'), '') AS Birth_date,
                 1 AS Weeks_worked,
                 isnull(pcGross.work_start_date, '') AS Period_begin_date,
                 isnull(pcGross.work_end_date, '') AS Period_end_date,
                 #fringe_Data.qual_period,
                 pcGross.g_calc_pay_rate AS Pay_rate,
                 0.00
                 + isnull(ps_fringe_data.max_pension_hours, ( pcGross.g_pension_hours )) AS Iap_hours,
                 isnull(ps_fringe_data.fringe_amount, 0) AS Iap_amount,
                 isnull(CONVERT(VARCHAR, #fringe_Data.union_code), '') AS Union_code,
                 isnull(CONVERT(VARCHAR, #fringe_Data.occ_code), '') AS Occ_code,
                 --    '00  ' AS occ_code,
                 '2' AS Sched,
                 isnull(#fringe_Data.rate_group, '  ') AS Rate_group,
                 '1' AS Plan_code,
                 payCard.batch_id AS Ref_id,
                 NULL AS fringe_rate,
                 #fringe_Data.fringe_rate_group,
                 sheet.pay_sheet_id,
                 #fringe_Data.effective_scale_rate -- fn_get_scale_rate_by_Schedule_Occupation_Id(pcGross.Schedule_Occupation_Id, pcGross.work_start_date) 
                 AS Effective_scale_rate,
                 #fringe_Data.timecard_day_id,
                 #fringe_Data.pay_card_id,
                 #fringe_Data.is_negative_adjustment,
                 #fringe_Data.schedule_occupation_id,
                 ----------------------------------------
                 #fringe_Data.union_id,
                 #fringe_Data.is_dga_vacation,
                 #fringe_Data.group_effective_date AS fringe_effective_date,
                 #fringe_Data.occ_description,
                 NULL AS fringe_description,
                 payCard.timecard_header_id INTO #mpi_detail_data
      ----------------------------------------
      FROM       #fringe_data
      INNER JOIN [CapsPay].Tc_Timecard_Header payCard ON #fringe_Data.pay_card_id = payCard.timecard_header_id
                                                         AND payCard.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross pcGross ON payCard.timecard_header_id = pcGross.timecard_header_id
                                                        AND pcGross.schedule_occupation_id = #fringe_Data.schedule_occupation_id
                                                        AND pcGross.is_deleted = 0
      JOIN       [CapsPay].Pr_Pay_Type pt ON pcGross.pay_type_id = pt.pay_type_id
                                             AND pt.is_fringeable = 1
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON #fringe_Data.pay_sheet_id = sheet.pay_sheet_id
                                                 AND sheet.is_deleted = 0
      INNER JOIN #ps_fringe_data2 ps_fringe_data ON sheet.pay_sheet_id = ps_fringe_data.pay_sheet_id
                                                    AND #fringe_Data.proj_name = ps_fringe_data.proj_name
                                                    AND #fringe_Data.qual_period = ps_fringe_data.qual_period
                                                    AND #fringe_Data.rate_group = ps_fringe_data.rate_group
                                                    AND #fringe_Data.union_code = ps_fringe_data.union_code
                                                    AND #fringe_Data.occ_code = ps_fringe_data.occ_code
                                                    AND #fringe_Data.fringe_rate_group = ps_fringe_data.fringe_rate_group
                                                    AND #fringe_Data.effective_scale_rate = ps_fringe_data.effective_scale_rate
                                                    AND #fringe_Data.schedule_occupation_id = ps_fringe_data.schedule_occupation_id
                                                    AND #fringe_Data.is_negative_adjustment = ps_fringe_data.is_negative_adjustment
                                                    AND #fringe_Data.timecard_day_id = ps_fringe_data.timecard_day_id
      INNER JOIN [CapsPay].Pa_Batch batch ON payCard.batch_id = batch.batch_id
                                             AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Ax_Office office ON batch.office_id = office.office_id
      INNER JOIN [CapsPay].Cl_Project proj ON batch.project_id = proj.project_id
      INNER JOIN [CapsPay].Cl_Client cli ON proj.client_id = cli.client_id
      LEFT JOIN  [CapsPay].Cl_Client_Benefit_Grp cbg ON cli.client_id = cbg.client_id
                                                        AND cbg.benefit_group_id = @Swgv_Benefit_Group_Id
                                                        AND cbg.is_deleted = 0
      LEFT JOIN  [CapsPay].Cl_Project_Benefit_Grp pbg ON proj.project_id = pbg.project_id
                                                         AND pbg.benefit_group_id = @Swgv_Benefit_Group_Id
                                                         AND pbg.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp ON payCard.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master eem ON eor_emp.eor_employee_master_id = eem.eor_employee_master_id
      INNER JOIN [CapsPay].Aa_Eor eor ON eor_emp.eor_id = eor.eor_id
      LEFT JOIN  [CapsPay].Eo_Eor_Employee_Address eor_emp_addr ON sheet.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
      LEFT JOIN  #sched_occ_scale_rate sosr ON sosr.schedule_occupation_id = #fringe_Data.schedule_occupation_id
--		OPTION (USE HINT('DISABLE_PARAMETER_SNIFFING'));

      INSERT INTO #mpi_data
                  (invoice_num,
                   contract_type,
                   contract_name,
                   mpiphp_employer_number,
                   corp_name,
                   mpiphp_client_number,
                   client_name,
                   mpiphp_production_id,
                   proj_name,
                   mpiphp_production_code,
                   ssn,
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
                   pay_sheet_id,
                   effective_scale_rate,
                   pay_card_id,
                   schedule_occupation_id,
                   union_id,
                   is_dga_vacation,
                   fringe_effective_date,
                   occ_description,
                   fringe_description,
                   timecard_header_id)
      SELECT MAX(invoice_num) AS Invoice_num,
             MAX(contract_type) AS Contract_type,
             MAX(contract_name) AS Contract_name,
             MAX(mpiphp_employer_number),
             MAX(corp_name) AS Corp_name,
             MAX(mpiphp_client_number) AS Mpiphp_client_number,
             MAX(client_name) AS Client_name,
             MAX(mpiphp_production_id) AS Mpiphp_production_id,
             proj_name,
             MAX(mpiphp_production_code) AS Mpiphp_production_code,
             MAX(ssn) AS Ssn,
             MAX(employee_name) AS Employee_name,
             MAX(address_1) AS Address_1,
             MAX(address_2) AS Address_2,
             MAX(city) AS City,
             MAX(state) AS State,
             MAX(zip) AS Zip,
             MAX(country) AS Country,
             MAX(foreign_address) AS Foreign_address,
             MAX(gender) AS Gender,
             MAX(birth_date) AS Birth_date,
             MAX(weeks_worked) AS Weeks_worked,
             MIN(period_begin_date) AS Period_begin_date,
             MAX(period_end_date) AS Period_end_date,
             qual_period,
             MAX(pay_rate) AS Pay_rate,
             MAX(iap_hours) Iap_hours,
             MAX(iap_amount) Iap_amount,
             union_code,
             occ_code,
             MAX(sched) AS Sched,
             rate_group,
             MAX(plan_code) AS Plan_code,
             MAX(ref_id) AS Ref_id,
             fringe_rate,
             MAX(fringe_rate_group) AS fringe_rate_group,
             pay_sheet_id,
             MAX(effective_scale_rate),
             MAX(pay_card_id) AS Pay_card_id,
             schedule_occupation_id,
             union_id,
             is_dga_vacation,
             MAX(fringe_effective_date) AS fringe_effective_date,
             occ_description,
             fringe_description,
             timecard_header_id
      FROM   #mpi_detail_data
      GROUP  BY
        pay_sheet_id,
        proj_name,
        qual_period,
        rate_group,
        union_code,
        occ_code,
        fringe_rate,
        --fringe_rate_group,
        schedule_occupation_id,
        is_negative_adjustment,
        union_id,
        is_dga_vacation,
        --fringe_effective_date,
        occ_description,
        fringe_description,
        timecard_header_id;


-- CREATE INDEX Mpi_data_idx_pay_sheet_id
-- ON #mpi_data (pay_sheet_id);

-- CREATE INDEX Mpi_data_idx_schedule_occupation_id
-- ON #mpi_data (schedule_occupation_id);


      SELECT #mpi_Data.pay_sheet_id,
             COUNT(*) AS Num
      INTO   #t_dupes
      FROM   #mpi_data
      JOIN   (SELECT pay_sheet_id
              FROM   #mpi_data
              WHERE  iap_hours = 0) t_zero_hours ON #mpi_Data.pay_sheet_id = t_zero_hours.pay_sheet_id
      GROUP  BY
        #mpi_Data.pay_sheet_id
      HAVING
        COUNT(*) > 1;

      SELECT mpi.qual_period,
             mpi.pay_sheet_id,
             tch.timecard_header_id,
             mpi.ssn,
             pcg.work_start_date,
             mpi.period_begin_date,
             mpi.period_end_date,
             mpi.schedule_occupation_id,
             mpi.iap_amount,
			 mpi.iap_hours,
             fringe_rate,
             fringe_rate_group,
             effective_scale_rate,
             fringe_effective_date,
             pcg.g_hours AS Pay_units,
             pcg.actual_work_hours,
             pcg.g_pension_hours AS Pension_hours
      INTO   #mpi_data_pcg
      FROM   #mpi_data mpi
      JOIN   [CapsPay].Ps_Pay_Sheet ps ON mpi.pay_sheet_id = ps.pay_sheet_id
                                          AND ps.is_deleted = 0
      JOIN   [CapsPay].Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                 AND tch.is_deleted = 0
                                                 AND mpi.timecard_header_id = tch.timecard_header_id
      JOIN   Capspay.vw_Tc_Timecard_Gross pcg ON tch.timecard_header_id = pcg.timecard_header_id
                                                AND pcg.is_deleted = 0
                                                AND pcg.schedule_occupation_id = mpi.schedule_occupation_id
      JOIN   [CapsPay].Pr_Pay_Type pt ON pcg.pay_type_id = pt.pay_type_id
                                         AND pt.is_fringeable = 1;

      SELECT qual_period,
             pay_sheet_id,
             timecard_header_id,
             ssn,
             period_begin_date,
             period_end_date,
             schedule_occupation_id,
             fringe_rate,
             fringe_rate_group,
             effective_scale_rate,
             fringe_effective_date,
             SUM(CASE
                   WHEN isnull(pension_hours, 0) = 0 THEN
                     COALESCE(pay_units, actual_work_hours, 0)
                   ELSE
                     pension_hours
                 END) AS Hours_worked
      INTO   #mpi_data_pcg_agg
      FROM   #mpi_data_pcg
      GROUP  BY
        qual_period,
        pay_sheet_id,
        timecard_header_id,
        ssn,
        period_begin_date,
        period_end_date,
        schedule_occupation_id,
        fringe_rate,
        fringe_rate_group,
        effective_scale_rate,
        fringe_effective_date;

 SELECT fr_fringe_type_id INTO #Fr_Fringe_Type
              FROM   [CapsPay].Fr_Fringe_Type
              WHERE  fringe_sub_type LIKE '%IAP%'
	  ;WITH cte AS (SELECT DISTINCT
                     mpi.qual_period,
                     mpi.pay_sheet_id,
                     mpi.ssn,
                     mpi.effective_scale_rate,
                     mpi.fringe_effective_date,
                     mpi.fringe_rate_group,
                     pcg.work_start_date,
                     mpi.period_begin_date,
                     mpi.period_end_date,
                     pcg.timecard_header_id,
                     pcg.timecard_day_id,
                     pcg.schedule_occupation_id
              FROM   #mpi_data mpi
              JOIN   [CapsPay].Ps_Pay_Sheet ps ON mpi.pay_sheet_id = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
              JOIN   [CapsPay].Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.timecard_header_id = mpi.timecard_header_id
                                                         AND tch.is_deleted = 0
              JOIN   Capspay.vw_Tc_Timecard_Gross pcg ON tch.timecard_header_id = pcg.timecard_header_id
                                                        AND pcg.timecard_header_id = mpi.timecard_header_id
                                                        AND pcg.is_deleted = 0
                                                        AND pcg.schedule_occupation_id = mpi.schedule_occupation_id
              JOIN   [CapsPay].Pr_Pay_Type pt ON pcg.pay_type_id = pt.pay_type_id
                                                 AND pt.is_fringeable = 1) 
												 
		      SELECT pcg.qual_period,
             pcg.pay_sheet_id,
             pcg.ssn,
             pcg.work_start_date,
             pcg.period_begin_date,
             pcg.period_end_date,
             pcg.effective_scale_rate,
             pcg.fringe_rate_group,
             pcg.fringe_effective_date AS Fringe_effective_rate_mpi,
             tf.*
      INTO   #mpi_data_fringe
      FROM  cte pcg
      JOIN   [CapsPay].Tc_Fringe tf ON pcg.timecard_day_id = tf.timecard_day_id
                                       AND tf.is_deleted = 0
                                       AND pcg.schedule_occupation_id = tf.schedule_occupation_id
                                       AND tf.timecard_header_id = pcg.timecard_header_id
      JOIN   [CapsPay].Fr_Fringe_Line fl ON tf.fr_fringe_line_id = fl.fr_fringe_line_id
      JOIN   #Fr_Fringe_Type ft ON fl.fr_fringe_type_id = ft.fr_fringe_type_id;

      SELECT qual_period,
             pay_sheet_id,
             timecard_header_id,
             ssn,
             period_begin_date,
             period_end_date,
             schedule_occupation_id,
             fringe_rate,
             fringe_rate_group,
             effective_scale_rate,
             fringe_effective_date,
             SUM(fringe_amount) Iap_amount,
			 SUM(Fringe_Quantity) Iap_hours
      INTO   #mpi_data_fringe_agg
      FROM   #mpi_data_fringe
      GROUP  BY
        qual_period,
        pay_sheet_id,
        timecard_header_id,
        ssn,
        period_begin_date,
        period_end_date,
        schedule_occupation_id,
        fringe_rate,
        fringe_rate_group,
        effective_scale_rate,
        fringe_effective_date;

     
;WITH cte AS(select  m.iap_hours , pc.hours_worked
      FROM   #mpi_data m
             JOIN #mpi_data_pcg_agg pc ON m.qual_period = pc.qual_period
                                          AND m.pay_sheet_id = pc.pay_sheet_id
                                          AND m.timecard_header_id = pc.timecard_header_id
                                          AND m.ssn = pc.ssn
                                          AND m.period_begin_date = pc.period_begin_date
                                          AND m.period_end_date = pc.period_end_date
                                          AND m.schedule_occupation_id = pc.schedule_occupation_id
                                          --AND M.fringe_rate = Pc.fringe_rate
                                          AND m.fringe_rate_group = pc.fringe_rate_group
                                          AND m.effective_scale_rate = pc.effective_scale_rate)
		UPDATE cte SET iap_hours=hours_worked


  
;WITH cte AS(select m.iap_amount , fd.iap_amount AS new_iap_amount
      FROM   #mpi_data m
             JOIN #mpi_data_fringe_agg fd ON m.qual_period = fd.qual_period
                                             AND m.pay_sheet_id = fd.pay_sheet_id
                                             AND m.timecard_header_id = fd.timecard_header_id
                                             AND m.ssn = fd.ssn
                                             AND m.period_begin_date = fd.period_begin_date
                                             AND m.period_end_date = fd.period_end_date
                                             AND m.schedule_occupation_id = fd.schedule_occupation_id
                                             --AND M.fringe_rate = Fd.fringe_rate
                                             AND m.fringe_rate_group = fd.fringe_rate_group
                                             AND m.effective_scale_rate = fd.effective_scale_rate)
			UPDATE cte SET cte.iap_amount=cte.new_iap_amount

      SELECT qual_period,
             invoice_num,
             pay_sheet_id,
             timecard_header_id,
             ssn,
             schedule_occupation_id,
             effective_scale_rate,
             SUM(isnull(iap_hours, 0)) AS Iap_hours,
             SUM(isnull(iap_amount, 0)) Iap_amount
      INTO   #mpip_keys_agg
      FROM   #mpip_keys
      GROUP  BY
        qual_period,
        ssn,
        invoice_num,
        pay_sheet_id,
        schedule_occupation_id,
        effective_scale_rate,
        timecard_header_id
      ORDER  BY
        ssn;

      UPDATE #mpi_data
      SET    iap_hours = 0;

      IF OBJECT_ID('tempdb..mpip_keys_agg') IS NOT NULL
        DROP TABLE Tempdb..Mpip_Keys_Agg;

      IF OBJECT_ID('tempdb..mpip_keys') IS NOT NULL
        DROP TABLE Tempdb..Mpip_Keys;

      IF OBJECT_ID('tempdb..mpi_data') IS NOT NULL
        DROP TABLE Tempdb..Mpi_Data;

      IF OBJECT_ID('tempdb..iap_hours') IS NOT NULL
        DROP TABLE Tempdb..Iap_Hours;

      SELECT keys.timecard_header_id,
             pcg.schedule_occupation_id,
             td.g_date,
             pcg.work_start_date,
             CASE
               WHEN isnull(pcg.g_pension_hours, 0) = 0 THEN
                 pcg.g_hours
				 -- ROUND(COALESCE(pcg.g_hours, pcg.actual_work_hours, 0), 1)
               ELSE
                 pcg.g_pension_hours
				 -- ROUND(pcg.g_pension_hours, 4)
             END AS Pension_units
      INTO   #t_pension_units
      FROM   (SELECT DISTINCT
                     timecard_header_id
              FROM   #mpip_keys) keys
      JOIN   [CapsPay].Tc_Timecard_Header pc ON keys.timecard_header_id = pc.timecard_header_id
                                                AND pc.is_deleted = 0
      JOIN   Capspay.Tc_Timecard_Gross pcg ON keys.timecard_header_id = pcg.timecard_header_id
                                                AND pcg.is_deleted = 0
                                                -- AND pcg.Pay_Card_Id = pc.Pay_Card_Id
                                                AND pcg.g_pension_hours != 0
      JOIN   [CapsPay].Tc_Timecard_Day td ON pcg.timecard_day_id = td.timecard_day_id
                                             AND td.is_deleted = 0
      JOIN   [CapsPay].Pr_Pay_Type pt ON pcg.pay_type_id = pt.pay_type_id
                                         AND pt.is_deleted = 0
                                         AND pt.is_fringeable = 1;

      IF OBJECT_ID('tempdb..t_pension_units') IS NOT NULL
        DROP TABLE Tempdb..T_Pension_Units;

      UPDATE #mpi_data
      SET    #mpi_data.iap_amount = #mpip_Keys_Agg.iap_amount,
             #mpi_data.iap_hours = #mpip_Keys_Agg.iap_hours
      FROM   #mpi_data
             JOIN #mpip_keys_agg ON #mpi_Data.ssn = #mpip_Keys_Agg.ssn
                                    AND #mpi_Data.schedule_occupation_id = #mpip_Keys_Agg.schedule_occupation_id
                                    AND #mpi_Data.invoice_num = #mpip_Keys_Agg.invoice_num
                                    AND #mpi_Data.pay_sheet_id = #mpip_Keys_Agg.pay_sheet_id
                                    AND #mpi_Data.timecard_header_id = #mpip_Keys_Agg.timecard_header_id
                                    --                  AND #mpi_data.effective_scale_rate = #mpip_keys_agg.effective_scale_rate
                                    AND #mpi_Data.qual_period = #mpip_Keys_Agg.qual_period;

	  UPDATE #mpi_data
      SET    contract_name = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(contract_name, ',', ''), ',', ''), 'Æ', ''''), '“', ''), '”', ''),
             corp_name = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(corp_name, ',', ''), ',', ''), 'Æ', ''''), '“', ''), '”', ''),
             client_name = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(client_name, ',', ''), ',', ''), 'Æ', ''''), '“', ''), '”', ''),
             proj_name = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(proj_name, ',', ''), ',', ''), 'Æ', ''''), '“', ''), '”', ''),
             address_1 = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(address_1, ',', ''), ',', ''), 'Æ', ''''), '“', ''), '”', ''),
             address_2 = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(address_2, ',', ''), ',', ''), 'Æ', ''''), '“', ''), '”', ''),
             city = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(city, ',', ''), ',', ''), 'Æ', ''''), '“', ''), '”', '');


      IF OBJECT_ID('tempdb..mpi_data') IS NOT NULL
        DROP TABLE Tempdb..Mpi_Data;

      CREATE TABLE #mpip_keys2
        (
           timecard_header_id BIGINT PRIMARY KEY CLUSTERED
        );

      INSERT INTO #mpip_keys2
      SELECT DISTINCT
             timecard_header_id
      FROM   #mpi_data;


      SELECT     billing.timecard_header_id,
                 billing.schedule_occupation_id,
                 --frType.description AS fringe_description,
                 SUM(iif(frType.fringe_sub_type LIKE '%IAP%', isnull(billing.fringe_amount, 0), 0)) Fringe_amount,
				 SUM(iif(frType.fringe_sub_type LIKE '%IAP%', isnull(billing.fringe_quantity, 0), 0)) Fringe_quantity
      INTO       #iap_amount2
      FROM       #mpip_keys2
      INNER JOIN [CapsPay].Tc_Fringe billing ON #mpip_Keys2.timecard_header_id = billing.timecard_header_id
                                                AND billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = billing.fr_fringe_line_id
                                               --AND frl.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frType.fr_fringe_type_id = frl.fr_fringe_type_id
                                                  AND frType.is_deleted = 0
      INNER JOIN [CapsPay].Hg_Schedule_Occupation hgScheduleOcc ON billing.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
                                                                   AND hgScheduleOcc.is_deleted = 0
      INNER JOIN [CapsPay].Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
                                                     AND hgSchedule.is_deleted = 0
      INNER JOIN [CapsPay].Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
                                                       AND unCont.is_deleted = 0
      INNER JOIN #tcf_bg ON #tcf_Bg.tc_fringe_id = billing.tc_fringe_id
      INNER JOIN [CapsPay].Hg_Union_Contract_Benefit_Group unContBenefit ON unContBenefit.union_contract_benefit_group_id = #tcf_Bg.union_contract_benefit_group_id
                                                                            AND unContBenefit.is_deleted = 0
      INNER JOIN [CapsPay].Cc_Benefit_Group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
                                                            AND BenefitGroup.is_deleted = 0
      WHERE      BenefitGroup.benefit_group = 'MPIPHP'
      GROUP      BY
        billing.timecard_header_id,
        billing.schedule_occupation_id;

      --,frType.description
      SELECT     tcHeader.timecard_header_id,
                 tcg.schedule_occupation_id,
				 ROUND(SUM(ISNULL([g_pension_hours], 0)), 1) AS Pension_hours
                 -- SUM([g_pension_hours]) Pension_hours
      INTO       #iap_hours2
      FROM       #mpip_keys2
      INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON tcHeader.timecard_header_id = #mpip_Keys2.timecard_header_id
                                                          AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON tcHeader.timecard_header_id = tcg.timecard_header_id
                                                    AND tcg.is_deleted = 0
                                                    AND tcHeader.is_deleted = 0
      WHERE      tcg.is_pensionable = 1
      GROUP      BY
        tcHeader.timecard_header_id,
        tcg.schedule_occupation_id;

      SELECT     tch.timecard_header_id,
                 tcf.schedule_occupation_id,
                 frl.fr_fringe_line_id,
                 --fr_type.description AS fringe_description,
                 ROUND(SUM(iif(isnull(lkp.description, tcf.calc_by) = 'Per Hour', isnull(tcf.fringe_quantity, 0), NULL)), 1) AS Pension_hours
				 -- SUM(iif(isnull(lkp.description, tcf.calc_by) = 'Per Hour', tcf.fringe_quantity, NULL)) AS Pension_hours
      INTO       #iap_fringe_hours2
      FROM       #mpip_keys2
      JOIN       Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = #mpip_Keys2.timecard_header_id
      JOIN       Capspay.Tc_Fringe tcf ON tcf.timecard_header_id = tch.timecard_header_id
                                          AND tcf.is_deleted = 0
      JOIN       Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                               --AND frl.is_deleted = 0
      JOIN       Capspay.Fr_Fringe_Type fr_type ON fr_type.fr_fringe_type_id = frl.fr_fringe_type_id
                                                   AND fr_type.is_deleted = 0
      LEFT JOIN  Capspay.Su_Lookup lkp ON lkp.value = tcf.calc_by
                                          AND lkp.lookup_name = 'RATE_TYPE'
                                          AND lkp.is_deleted = 0
      JOIN       #bgf ON #bgf.tc_fringe_id = tcf.tc_fringe_id
      INNER JOIN [CapsPay].Hg_Union_Contract_Benefit_Group unContBenefit ON #bgf.union_contract_id = unContBenefit.union_contract_id
                                                                            AND unContBenefit.is_deleted = 0
                                                                            AND unContBenefit.effective_date = #bgf.bg_effective_date
      INNER JOIN [CapsPay].Cc_Benefit_Group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
                                                            AND BenefitGroup.is_deleted = 0
      WHERE      (frl.is_pay_to_employee = 0)
                 AND (fr_type.is_holiday = 0
                      AND fr_type.is_vacation = 0)
                 AND BenefitGroup.benefit_group = 'MPIPHP'
                 AND tch.is_deleted = 0
      GROUP      BY
        tch.timecard_header_id,
        tcf.schedule_occupation_id,
        frl.fr_fringe_line_id;

      --,fr_type.description
      UPDATE #mpi_data
      SET    iap_hours = #iap_Hours2.pension_hours
      FROM   #mpi_data
             JOIN #iap_hours2 ON #mpi_Data.timecard_header_id = #iap_Hours2.timecard_header_id
                                 AND #iap_Hours2.schedule_occupation_id = #mpi_Data.schedule_occupation_id;

      UPDATE #mpi_data
      SET    iap_hours = #iap_Fringe_Hours2.pension_hours
      FROM   #mpi_data
             JOIN #iap_fringe_hours2 ON #mpi_Data.timecard_header_id = #iap_Fringe_Hours2.timecard_header_id
                                        AND #iap_Fringe_Hours2.schedule_occupation_id = #mpi_Data.schedule_occupation_id
      WHERE  #iap_Fringe_Hours2.pension_hours IS NOT NULL AND ISNULL(#mpi_data.iap_hours, 0) = 0;

      UPDATE #mpi_data
      SET    iap_amount = #iap_Amount2.fringe_amount
      FROM   #mpi_data
             JOIN #iap_amount2 ON #mpi_Data.timecard_header_id = #iap_Amount2.timecard_header_id
                                  AND #iap_Amount2.schedule_occupation_id = #mpi_Data.schedule_occupation_id;

  
	  ;WITH cte AS (SELECT mpiphp_client_number,
                     client_name,
                     mpiphp_employer_number,
                     mpiphp_production_id,
                     proj_name,
                     mpiphp_production_code,
                     ssn,
                     employee_name,
                     corp_name,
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
                     ISNULL(format(CONVERT(DATE,period_begin_date), 'MMddyyyy'), '') AS period_begin_date,
                     ISNULL(format(CONVERT(DATE,period_end_date), 'MMddyyyy'), '') AS period_end_date,
                     effective_scale_rate,
                     iap_hours AS iap_hours,
                     iap_amount AS iap_amount,
                     union_code,
                     MIN(rate_group) AS Rate_group,
                     plan_code,
                     occ_code,
                     ref_id,
                     invoice_num,
                     union_id,
                     contract_type,
                     contract_name
              FROM   #mpi_data
              GROUP  BY
               mpiphp_client_number,
               client_name,
               mpiphp_employer_number,
               mpiphp_production_id,
               proj_name,
               mpiphp_production_code,
               ssn,
               employee_name,
               corp_name,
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
               ISNULL(format(CONVERT(DATE,period_begin_date), 'MMddyyyy'), ''),
               ISNULL(format(CONVERT(DATE,period_end_date), 'MMddyyyy'), ''),
               effective_scale_rate,
               effective_scale_rate,
               iap_hours,
               iap_amount,
               union_code,
               plan_code,
               occ_code,
               ref_id,
               invoice_num,
               union_id,
               contract_type,
               contract_name)       SELECT mpiphp_client_number,
             client_name,
             mpiphp_employer_number,
             mpiphp_production_id,
             proj_name,
             mpiphp_production_code,
             ssn,
             employee_name,
             corp_name,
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
             period_begin_date AS period_begin_date,
             period_end_date AS period_end_date,
             effective_scale_rate,
			 CAST(ROUND(SUM(ISNULL(iap_hours, 0)), 1) AS decimal(18,1)) AS iap_hours,
             SUM(iap_amount) AS iap_amount,
             union_code,
             rate_group,
             plan_code,
             ref_id,
             invoice_num,
             union_id,
             contract_type,
             contract_name
      INTO   #mpi_data_2
      FROM cte a
      GROUP  BY
        mpiphp_client_number,
        client_name,
        mpiphp_employer_number,
        mpiphp_production_id,
        proj_name,
        mpiphp_production_code,
        ssn,
        employee_name,
        corp_name,
        address_1,
        address_2,
        rate_group,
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
        effective_scale_rate,
        effective_scale_rate,
        union_code,
        plan_code,
        occ_code,
        ref_id,
        invoice_num,
        union_id,
        contract_type,
        contract_name;


	alter table #mpi_data_2 ADD first_name  varchar(50), last_name varchar(50), generation varchar(10);

	update m
	set m.last_name = eem.last_name,
	m.first_name = eem.first_name,
	m.generation = '',
	--m.mpiphp_production_code = CASE LEN(RTRIM(LTRIM(ISNULL(m.mpiphp_production_code,''))))  WHEN 0 THEN '97' ELSE m.mpiphp_production_code END
	m.mpiphp_production_code = CASE LEN(RTRIM(LTRIM(ISNULL(m.mpiphp_production_code,''))))  WHEN 0 THEN '' ELSE m.mpiphp_production_code END
	from #mpi_data_2 m
	join capspay.Eo_Eor_Employee_Master eem
	on m.ssn = eem.SSN
	and eem.is_deleted = 0

      --  ---------------------------------
      --  output table
      --  ---------------------------------
      --  header record


     INSERT #mpi_export
             (record_order,
              mpi_record)
      SELECT TOP ( 1 ) 2 AS Record_order,
                       CONCAT(@Swgv_Record_Start_End, 'H ', @Swgv_Field_Delimiter,
                       '02', @Swgv_Field_Delimiter ,
					   Capspay.rpad(mpi.mpiphp_employer_number, 6, ' ') , @Swgv_Field_Delimiter,
					   Capspay.rpad(mpi.corp_name, 30, ' ') , @Swgv_Field_Delimiter ,
                       LEFT(@Swgv_Ptransmissiondate, 8) , @Swgv_Field_Delimiter ,
					   @Swgv_External_Sequence_Number , @Swgv_Field_Delimiter ,
					   Capspay.rpad('', 30, ' '), @Swgv_Record_Start_End)
      FROM   #mpi_data_2 mpi;

      --  detail record
      --  for CSV add column headings
      IF UPPER(@P_Rpt_Fmt) = 'CSV'
        INSERT #mpi_export
               (record_order,
                mpi_record)
        SELECT 1 AS Record_order,
               concat(@Swgv_Record_Start_End, 'Record Type', @Swgv_Field_Delimiter, 
			   'Employer/Client Number', @Swgv_Field_Delimiter, 
			   'Employer/Client Name', @Swgv_Field_Delimiter, 
			   'Payroll Code', @Swgv_Field_Delimiter,
               'Production Title ID', @Swgv_Field_Delimiter, 
			   'Production Title Name', @Swgv_Field_Delimiter, 
			   'Production Code', @Swgv_Field_Delimiter, 
			   'SSN', @Swgv_Field_Delimiter,
               'Participant Name (last)', @Swgv_Field_Delimiter,
			   'Participant Name (generation)', @Swgv_Field_Delimiter,
			   'Participant Name (first)', @Swgv_Field_Delimiter,
               -- 9,10,11
               'Participant Name (full)', @Swgv_Field_Delimiter, 
			   'Address 1', @Swgv_Field_Delimiter, 
			   'Address 2', @Swgv_Field_Delimiter, 
			   'Care of', @Swgv_Field_Delimiter, 
			   'City', @Swgv_Field_Delimiter,
               'State', @Swgv_Field_Delimiter, 
			   'Zip', @Swgv_Field_Delimiter, 
			   'Country', @Swgv_Field_Delimiter, 
			   'Domestic/Foreign', @Swgv_Field_Delimiter, 
			   'Gender', @Swgv_Field_Delimiter, 
			   'Birth Date', @Swgv_Field_Delimiter,
               'Weeks Worked', @Swgv_Field_Delimiter, 
			   'Pay Period Begin', @Swgv_Field_Delimiter, 
			   'Pay Period End', @Swgv_Field_Delimiter, 
			   'Scale Wage Rate', @Swgv_Field_Delimiter, 
			   'Hours', @Swgv_Field_Delimiter,
               'IAP Dollars', @Swgv_Field_Delimiter, 
			   'Union Code', @Swgv_Field_Delimiter, 
			   'Occupation Code', @Swgv_Field_Delimiter, 
			   'Schedule', @Swgv_Field_Delimiter, 
			   'Rate Group', @Swgv_Field_Delimiter,
               'Rate Group Extension', @Swgv_Field_Delimiter, 
			   'Code', @Swgv_Field_Delimiter, 
			   'Employee Identifier', @Swgv_Field_Delimiter, 
			   'MPIPHP Production Code', @Swgv_Field_Delimiter, 
			   'Filler', @Swgv_Record_Start_End) AS Mpi_record;

      -- filler: rate group ext
      INSERT #mpi_export
             (record_order,
              mpi_record)
      SELECT 3 AS Record_order,
             concat(@Swgv_Record_Start_End, 'D ', @Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.mpiphp_client_number, 6, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.client_name, 30, ' '), @Swgv_Field_Delimiter, 
--			 '  ',  @Swgv_Field_Delimiter,
             -- filler: payroll code
			 SPACE(2), @Swgv_Field_Delimiter, 
             Capspay.rpad(mpi.mpiphp_production_id, 8, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.proj_name, 70, ' '), @Swgv_Field_Delimiter, 
			 -- Capspay.rpad(mpi.mpiphp_production_code, 2, ' '),
			 SPACE(2), @Swgv_Field_Delimiter, 
             Capspay.rpad(mpi.ssn, 10, ' '), @Swgv_Field_Delimiter, 
			 --Capspay.rpad('', 64, ' '), @Swgv_Field_Delimiter,
             -- filler for Emp Name: Last, Generation, First (fields 9,10,11)
			 Capspay.rpad(mpi.last_name, 30, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.generation, 4, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.first_name, 30, ' '), @Swgv_Field_Delimiter, 
             Capspay.rpad(mpi.employee_name, 64, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.address_1, 60, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.address_2, 60, ' '), @Swgv_Field_Delimiter,
             Capspay.rpad('', 60, ' '), @Swgv_Field_Delimiter, -- filler: in care of
             Capspay.rpad(mpi.city, 30, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.state, 2, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.zip, 10, ' '), @Swgv_Field_Delimiter,
             Capspay.rpad(mpi.country, 30, ' '), @Swgv_Field_Delimiter, -- field 19
             Capspay.rpad(mpi.foreign_address, 2, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.gender, 2, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.birth_date, 8, ' '), @Swgv_Field_Delimiter,
             Capspay.rpad(mpi.weeks_worked, 2, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.period_begin_date, 8, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.period_end_date, 8, ' '),  @Swgv_Field_Delimiter,
             --    RPAD(CAST(mpi.pay_rate AS CHAR),10,' '),@field_delimiter,
             Capspay.rpad(CASE
                            WHEN mpi.effective_scale_rate = 0 THEN
                              ''
                            ELSE
                              CONVERT(VARCHAR, mpi.effective_scale_rate)
                          END, 10, ' '), @Swgv_Field_Delimiter, 
			 -- Capspay.rpad(CAST(ROUND(mpi.iap_hours, 2) AS CHAR), 10, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(CAST(mpi.iap_hours AS CHAR), 10, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(CAST(mpi.iap_amount AS CHAR), 10, ' '),@Swgv_Field_Delimiter, 
			 Capspay.rpad(mpi.union_code, 2, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad('00  ', 4, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad('2 ', 2, ' '), @Swgv_Field_Delimiter,
             Capspay.rpad(mpi.rate_group, 4, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad('', 8, ' '), @Swgv_Field_Delimiter, -- filler: rate group ext
             Capspay.rpad(isnull(mpi.plan_code, ''), 2, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(CAST(mpi.ref_id AS CHAR), 18, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(CAST(mpi.mpiphp_production_code AS CHAR), 5, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad('', 83, ' '), @Swgv_Record_Start_End)
      FROM   #mpi_data_2 mpi
      ORDER  BY
        rate_group,
        invoice_num,
        union_id,
        contract_type,
        contract_name,
        ssn,
        period_begin_date;

      --  trailer record
      INSERT #mpi_export
             (record_order,
              mpi_record)
      SELECT 4 AS Record_order,
             concat(@Swgv_Record_Start_End, 'T ', @Swgv_Field_Delimiter, 
			 Capspay.rpad(CAST(COUNT(*) AS CHAR), 20, ' '), @Swgv_Field_Delimiter, 
			 Capspay.rpad(CAST(SUM(iap_amount) AS CHAR), 14, ' '), @Swgv_Field_Delimiter,
             -- Capspay.rpad(CAST(SUM(iap_hours) AS CHAR), 14, ' '), @Swgv_Record_Start_End, 
			 SUBSTRING(CONCAT(FORMAT(SUM(ISNULL(iap_hours, 0)), '###########.##'), SPACE(14)), 1, 14), 
			 SPACE(48) --, CHAR(13), CHAR(10)
			 )
      FROM   #mpi_data_2 mpi
      --  for CSV, remove the header and footer records  
--      IF UPPER(@P_Rpt_Fmt) = 'CSV'
--        DELETE FROM #mpi_export
--        WHERE  record_order != 3;

      --  replace any commas with space, then replace any '|' with comma (for CSV)
  --    IF UPPER(@P_Rpt_Fmt) = 'CSV'
--        SELECT REPLACE((REPLACE(mpi_record, ',', ' ')), '|', ',') AS Mpi_record
--        FROM   #mpi_export;
--      ELSE
        SELECT mpi_record
        FROM   #mpi_export
        ORDER  BY
          record_order, id; --record_order
      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id;

      IF OBJECT_ID('tempdb..#tmp_job_id') IS NOT NULL
        DROP TABLE #tmp_job_id;

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id;

      IF OBJECT_ID('tempdb..#fringe_data') IS NOT NULL
        DROP TABLE #fringe_data;

      IF OBJECT_ID('tempdb..#tmpTCUnits') IS NOT NULL
        DROP TABLE #tmptcunits;

      IF OBJECT_ID('tempdb..#ps_fringe_data') IS NOT NULL
        DROP TABLE #ps_fringe_data;

      IF OBJECT_ID('tempdb..#mpi_data') IS NOT NULL
        DROP TABLE #mpi_data;

      IF OBJECT_ID('tempdb..#mpi_export') IS NOT NULL
        DROP TABLE #mpi_export;

      IF OBJECT_ID('tempdb..#qual_period') IS NOT NULL
        DROP TABLE #qual_period;

      IF OBJECT_ID('tempdb..#mpip_keys') IS NOT NULL
        DROP TABLE #mpip_keys;

      IF OBJECT_ID('tempdb..#mpip_keys_agg') IS NOT NULL
        DROP TABLE #mpip_keys_agg;

      IF OBJECT_ID('tempdb..#t_pension_units') IS NOT NULL
        DROP TABLE #t_pension_units;

      IF OBJECT_ID('tempdb..#scale_v_start') IS NOT NULL
        DROP TABLE #scale_v_start;

      IF OBJECT_ID('tempdb..#scale_v_end') IS NOT NULL
        DROP TABLE #scale_v_end;

      IF OBJECT_ID('tempdb..#sched_occ_scale_rate') IS NOT NULL
        DROP TABLE #sched_occ_scale_rate;

      IF OBJECT_ID('tempdb..#bgf') IS NOT NULL
        DROP TABLE #bgf;

      IF OBJECT_ID('tempdb..#tcf_bg') IS NOT NULL
        DROP TABLE #tcf_bg;

      IF OBJECT_ID('tempdb..#iap_hours') IS NOT NULL
        DROP TABLE #iap_hours;

      IF OBJECT_ID('tempdb..#t_units') IS NOT NULL
        DROP TABLE #t_units;

      IF OBJECT_ID('tempdb..#fringe_data2') IS NOT NULL
        DROP TABLE #fringe_data2;

      IF OBJECT_ID('tempdb..#t_dupes') IS NOT NULL
        DROP TABLE #t_dupes;

      IF OBJECT_ID('tempdb..#mpi_data_pcg') IS NOT NULL
        DROP TABLE #mpi_data_pcg;

      IF OBJECT_ID('tempdb..#mpi_data_pcg_agg') IS NOT NULL
        DROP TABLE #mpi_data_pcg_agg;

      IF OBJECT_ID('tempdb..#mpi_data_fringe') IS NOT NULL
        DROP TABLE #mpi_data_fringe;

      IF OBJECT_ID('tempdb..#mpi_data_fringe_agg') IS NOT NULL
        DROP TABLE #mpi_data_fringe_agg;

      IF OBJECT_ID('tempdb..#mpip_keys2') IS NOT NULL
        DROP TABLE #mpip_keys2;

      IF OBJECT_ID('tempdb..#iap_amount2') IS NOT NULL
        DROP TABLE #iap_amount2;

      IF OBJECT_ID('tempdb..#iap_hours2') IS NOT NULL
        DROP TABLE #iap_hours2;

      IF OBJECT_ID('tempdb..#iap_fringe_hours2') IS NOT NULL
        DROP TABLE #iap_fringe_hours2;

      IF OBJECT_ID('tempdb..#mpi_data_2') IS NOT NULL
        DROP TABLE #mpi_data_2;

      IF OBJECT_ID('tempdb..#mpi_data_2') IS NOT NULL
        DROP TABLE #mpi_data_2;

      IF OBJECT_ID('tempdb..#tmp_fringe_effective_scale_rate') IS NOT NULL
        DROP TABLE #tmp_fringe_effective_scale_rate
  ----------------------------------------------------------------------------------------------------
 END; 
