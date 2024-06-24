SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[rp_cost_code_excel_data] @P_Office            VARCHAR(50),
                                       @P_Client_Id       VARCHAR(50),
                                       @P_Project_Id      VARCHAR(50),
                                       @P_Invoice_Group_From VARCHAR(50),
                                       @P_Invoice_Group_To   VARCHAR(50),
                                       @P_Invoice_From      VARCHAR(50),
                                       @P_Invoice_To        VARCHAR(50),
                                       @P_CP_Job_From        VARCHAR(50),
                                       @P_CP_Job_to          VARCHAR(50),
                                       @P_Batch_From        VARCHAR(50),
                                       @P_Batch_To          VARCHAR(50),
                                       @P_Work_State         VARCHAR(50),
                                       @P_Res_State          VARCHAR(50),
                                       @P_Invoice_Date_From  VARCHAR(50),
                                       @P_Invoice_Date_To    VARCHAR(50),
                                       @P_Work_Date_From     VARCHAR(50),
                                       @P_Work_Date_To       VARCHAR(50),
                                       @P_Aggregate_By       VARCHAR(50),
                                       @P_Print_Params       VARCHAR(1),
                                       @P_Eor_Id               VARCHAR(50),
                                       @P_User_Id            VARCHAR(50),
                                       @P_Report_Type        VARCHAR(1)
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAYROLL
      --
      -- Description: Returns cost codes
      --
      -- Params:     
      --
  /* 
  
  
  EXEC [rp_cost_code1] 
  	@P_Office = NULL, --  VARCHAR(50),
  	@P_Client_Id  = NULL , --  VARCHAR(50),
  	@P_Client_Id  = NULL, --  VARCHAR(50),
  	@P_Project_Id  = NULL, --  VARCHAR(50),
  	@P_Project_Id  = NULL, --  VARCHAR(50),
  	@P_Invoice_Group_From  = NULL, --  VARCHAR(50),
  	@P_Invoice_Group_To  = NULL, --  VARCHAR(50),
  	@P_Invoice_From  = NULL, --  VARCHAR(50),
  	@P_Invoice_To  = NULL, --  VARCHAR(50),
      @P_CP_Job_From  = NULL, --  VARCHAR(50),
      @P_CP_Job_to  = NULL, --  VARCHAR(50),
  	@P_Batch_From  = 370725, --  VARCHAR(50),
  	@P_Batch_To  = 370725, --  VARCHAR(50),
  	@P_Work_State  = NULL, --  VARCHAR(50),
  	@P_Res_State  = NULL, --  VARCHAR(50),
  	@P_Invoice_Date_From  = NULL, -- '2015-0-01', --  VARCHAR(50),
  	@P_Invoice_Date_To  = NULL, -- '2015-01-31', --  VARCHAR(50),
  	@P_Work_Date_From  = NULL, --  VARCHAR(50),
  	@P_Work_Date_To  = NULL, --  VARCHAR(50),
  	@P_Aggregate_By  = NULL, --  VARCHAR(50),
  	@P_Print_Params  = 1, --  VARCHAR(1),    
  	@P_Eor_Id  = '1', --  VARCHAR(50),
  	@P_User_Id  = '707', --  VARCHAR(50),
  	@P_Report_Type  = '0' --  VARCHAR(1) 
  
  EXEC [rp_cost_code1] 
  	@P_Office = NULL, --  VARCHAR(50),
  	@P_Client_Id  = '@RADICAL.MEDIA LLC' , --  VARCHAR(50),
  	@P_Client_Id  = '@RADICAL.MEDIA LLC', --  VARCHAR(50),
  	@P_Project_Id  = NULL, --  VARCHAR(50),
  	@P_Project_Id  = NULL, --  VARCHAR(50),
  	@P_Invoice_Group_From  = NULL, --  VARCHAR(50),
  	@P_Invoice_Group_To  = NULL, --  VARCHAR(50),
  	@P_Invoice_From  = NULL, --  VARCHAR(50),
  	@P_Invoice_To  = NULL, --  VARCHAR(50),
      @P_CP_Job_From  = NULL, --  VARCHAR(50),
      @P_CP_Job_to  = NULL, --  VARCHAR(50),
  	@P_Batch_From  = NULL, --  VARCHAR(50),
  	@P_Batch_To  = NULL, --  VARCHAR(50),
  	@P_Work_State  = NULL, --  VARCHAR(50),
  	@P_Res_State  = NULL, --  VARCHAR(50),
  	@P_Invoice_Date_From  = NULL, -- '2015-01-01', --  VARCHAR(50),
  	@P_Invoice_Date_To  = NULL, -- '2015-01-31', --  VARCHAR(50),
  	@P_Work_Date_From  = NULL, --  VARCHAR(50),
  	@P_Work_Date_To  = NULL, --  VARCHAR(50),
  	@P_Aggregate_By  = NULL, --  VARCHAR(50),
  	@P_Print_Params  = 1, --  VARCHAR(1),    
  	@P_Eor_Id  = '1', --  VARCHAR(50),
  	@P_User_Id  = '707', --  VARCHAR(50),
  	@P_Report_Type  = null --  VARCHAR(1) 
  
  
  
  
  */
      --
      -- History:     12/26/2011 - Jack Gaw - Created SP
      --				6/11/12 - Jack Gaw - Modify Cost Code Category Descriptions
      --				8/7/12 - Jack Gaw - Fixed sql that was producing duplicate records.
      --				8/9/12 - Jack Gaw - Major code change to take into account cost code for fringes and taxes
      --				9/14/12 - Jack Gaw - Add TK1 to TK10 and include TK subtotal section at the end of report.
      --				10/3/12 - Jack Gaw - Fix bugs related to cost code and optimize employee address join
      --				10/10/12 - Jack Gaw - Additional changes made to cost code report
      --				11/1/12 - Jack Gaw - Use coalese to join to su_tracking_key_set
      --				11/12/12 - Jack Gaw - Occupation will pull cc_cost_group_detail.description
      --				11/28/12 - Jack Gaw - Fix Work State parameter bug
      --				3/4/13 - Jack Gaw - Fix ax_union_local join to get union_id
      --				4/18/13 - Jack Gaw - Add batch billilng to cost code report
      --				4/19/13 - Jack Gaw - Add substitute eor_name for missing logo graphics in report
      --				5/23/13 - Jack Gaw - Issue-- 935; Add fringe vacation and holiday
      --				6/18/13 - Jack Gaw - Add code to optimize crystal database verify and running of reports
      --				9/13/13 - Jack Gaw - Use version 2 shared stored procedures
      --				9/20/13 - Jack Gaw - Ticket -- 1976 Exclude (fr_fringe_line.pay_to_employee = 1) fringe records
      --				9/24/13 - Jack Gaw - Change @P_Eor_Id to peor
      --				9/30/13 - Jack Gaw - Issue -- 1763 - COALESCE(cl_client.idcost_group, cl_project.idcost_group) AS idcost_group
      --				10/3/13 - Jack Gaw - Issue -- 2022 - Mask Social Security Number
      --				10/4/13 - Jack Gaw - Issue -- 2026 - billing amounts with cc_overhead_type of 'OTHER' will report in Other2 column instead of Heandling fee column in report
      --				10/16/13 - Jack Gaw - Issue -- 2059 - Use ax_union_local.union_id instead of ax_union_local.description for "Union Name"
      --				10/17/13 - Jack Gaw - Ticket -- 2066 - Vacation and Holiday amount is doubling up.  Only report vacation and holiday from
      --											tc_fringe where fr_fringe_line.pay_to_employee = 1.  Don't use amount from pc_pay_card_gross.
      --				12/6/2013 - Manus - --2122 - add ability to run by CPJN
      --				12/9/2013 - Manus - --2234 - treat PH&W batch fees as PH&W instead of fees
      --				12/13/2013 - Manus - --2145 - changes to pay buckets for 'Other Pay'
      --				12/17/13 - Manus - --2066: fix for Vac and Hol pay and added some indexed temp tables		
      --				12/24/13 - Jack Gaw - -- 2151 - Hours under wages should come from pensionable units for payment type 940 
      -- 				12/26/13 - Jack Gaw - Ticket -- 2154 - Use Production Company for Client Name if it's available
      --				12/30/13 - Manus - --2144 added is_holiday_accrued flag
      --				1/2/2014 - Jack Gaw - Must join cc_cost_code.acct_type = cc_cost_group.acct_type to prevent cartesian product
      --				1/31/2014 - Jack Gaw - Ticket -- 2401 - pAggregateby Job not working correctly.
      --				2/3/2014 - Manus - update to Ticket -- 2401 - change agg from job_number to Proj_Name
      --				3/6/2013 - Manus - ignore work dates on negative pay cards
      --				8/12/2014 - Manus - --3254 - performance of CC report when aggregated by Job
      --				4/30/2015 - Dwayne - ticket #4703 - adjustments to keep results from overflowing column widths
      -- --------------------------------------------------------------------------------
      -- SET pInvoiceGroup_from = '30';
      -- SET pInvoiceGroup_to = '30';
      -- DROP TEMPORARY TABLE IF EXISTS tFilter_eo_eor_employee_address;
      DECLARE @Swgv_Paramstr VARCHAR(500)
      DECLARE @Swgv_Username VARCHAR(50)
      DECLARE @Swgv_Logopath VARCHAR(200)
      DECLARE @Swgv_Eor_Name VARCHAR(50)

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tWorkingClone') IS NOT NULL
        DROP TABLE #tworkingclone

      IF OBJECT_ID('tempdb..#tWorkingEarnings') IS NOT NULL
        DROP TABLE #tworkingearnings

      IF OBJECT_ID('tempdb..#tWorkingEarningsClone') IS NOT NULL
        DROP TABLE #tworkingearningsclone

      IF OBJECT_ID('tempdb..#tmpIDs') IS NOT NULL
        DROP TABLE #tmpids

      IF OBJECT_ID('tempdb..#cost_code_list') IS NOT NULL
        DROP TABLE #cost_code_list

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_earnings2') IS NOT NULL
        DROP TABLE #stt_earnings2

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_billings2') IS NOT NULL
        DROP TABLE #stt_billings2

      IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
        DROP TABLE #stt_batch_billings

      IF OBJECT_ID('tempdb..#stt_batch_billings2') IS NOT NULL
        DROP TABLE #stt_batch_billings2

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#stt_fringes2') IS NOT NULL
        DROP TABLE #stt_fringes2

      IF @P_Report_Type IS NULL
        SET @P_Report_Type = '0';

      SET @Swgv_Paramstr =''

      IF @P_Office IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Office: ', @P_Office, ';    ')

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Client: ', @P_Client_Id)

            --IF @P_Client_Id IS NOT NULL
            --   AND @P_Client_Id != @P_Client_Id
            --  SET @Swgv_Paramstr = concat(@Swgv_Paramstr, @P_Client_Id, ';   ')
            --ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr =concat(@Swgv_Paramstr, 'Project: ', @P_Project_Id)

            --IF @P_Project_Id IS NOT NULL
            --   AND @P_Project_Id != @P_Project_Id
            --  SET @Swgv_Paramstr =concat(@Swgv_Paramstr, @P_Project_Id, ';    ')
            --ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')
        END

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr =concat(@Swgv_Paramstr, 'Invoice Group: ', @P_Invoice_Group_From)

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @Swgv_Paramstr =concat(@Swgv_Paramstr, ' to ', @P_Invoice_Group_To, ';    ')
            ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice Number: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')
        END

      IF @P_CP_Job_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Client Production Job: ', @P_CP_Job_From)

            IF @P_CP_Job_to IS NOT NULL
               AND @P_CP_Job_to != @P_CP_Job_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_CP_Job_to, ';    ')
            ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Batch: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')
        END

      IF @P_Work_State IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Work State: ', @P_Work_State, ';    ')

      IF @P_Res_State IS NOT NULL
        SET @Swgv_Paramstr =concat(@Swgv_Paramstr, 'Resident State: ', @P_Res_State, ';    ')

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Work Date: ', format(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ')
        END

      IF @P_Aggregate_By IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      SET @Swgv_Username =(SELECT concat(isnull(first_name, ''), ' ', isnull(last_name, ''))
                           FROM   [CapsPay].Sys_Security_User
                           WHERE  Is_Deleted = 0
                                  AND security_user_id = @P_User_Id)
      SET @Swgv_Logopath =(SELECT logo_path
                           FROM   [CapsPay].Aa_Eor
                           WHERE  Is_Deleted = 0
                                  AND eor_id = @P_Eor_Id)
      SET @Swgv_Eor_Name =(SELECT isnull(corp_name, '')
                           FROM   [CapsPay].Aa_Eor
                           WHERE  Is_Deleted = 0
                                  AND eor_id = @P_Eor_Id)

      CREATE TABLE #tworking
        (
           record_type               VARCHAR(50),
           aggregateby               VARCHAR(100),
           idpay_card_gross          BIGINT,
           idpay_card                BIGINT,
           is_negative_adjustment    SMALLINT,
           idinvoice                 BIGINT,
           idtimecard_billing        BIGINT,
           idtimecard_header         BIGINT,
           idtimecard_day            BIGINT,
           idpay_sheet               BIGINT,
           idtc_fringe               BIGINT,
           idinvoice_group           BIGINT,
           idbatch                   VARCHAR(255),
           idbatch_group             VARCHAR(255),
           invoice_number            VARCHAR(255),
           idclient                  BIGINT,
           client_name               VARCHAR(100),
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
           project_name              VARCHAR(45),
           idproject                 VARCHAR(255),
           job_number                VARCHAR(20),
           invoice_date              DATE,
           work_date                 DATE,
           work_state                VARCHAR(20),
           min_aggregateby_work_date DATE,
           max_aggregateby_work_date DATE,
           work_date_first           DATE,
           work_date_last            DATE,
           cost_code                 VARCHAR(500),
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
           idscheduleoccupation      VARCHAR(20),
           occupation                VARCHAR(128),
           idunionlocal              BIGINT,
           union_name                VARCHAR(50),
           is_corp                   SMALLINT,
           ideor_employee            BIGINT,
           employee_name             VARCHAR(100),
           social_security           VARCHAR(15),
           regular_unit              DECIMAL(18, 2) DEFAULT 0,
           regular_amount            DECIMAL(18, 2) DEFAULT 0,
           overtime_unit             DECIMAL(18, 2) DEFAULT 0,
           overtime_amount           DECIMAL(18, 2) DEFAULT 0,
           other_unit                DECIMAL(18, 2) DEFAULT 0,
           other_amount              DECIMAL(18, 2) DEFAULT 0,
           reimbursable_unit         DECIMAL(18, 2) DEFAULT 0,
           reimbursable_amount       DECIMAL(18, 2) DEFAULT 0,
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
           is_holiday_accrued        SMALLINT DEFAULT 0,
           other2                    DECIMAL(18, 2) DEFAULT 0,
           handling_fee              DECIMAL(18, 2) DEFAULT 0,
           ccattype                  VARCHAR(10),
           ccatdesc                  VARCHAR(40),
           cpono                     VARCHAR(20),
           ccustprdno                VARCHAR(20),
           cprddesc                  VARCHAR(40),
           ccostdesc                 VARCHAR(40),
           cempyco                   VARCHAR(40),
           cfedid                    VARCHAR(11),
           process_center_name       VARCHAR(50),
           pc_addr_line_1            VARCHAR(50),
           pc_addr_line_2            VARCHAR(50),
           pc_addr_city              VARCHAR(50),
           pc_addr_state             VARCHAR(50),
           pc_addr_zip               VARCHAR(50),
           pc_country                VARCHAR(50),
           pc_phone                  VARCHAR(50)
        )

      CREATE INDEX Tworking_idx1
        ON #tworking(ideor_employee, aggregateby)

      --CREATE TABLE #tResult
      --  (
      --     caggregate            VARCHAR(100),
      --     batch_number          VARCHAR(255),
      --     invoice_number        VARCHAR(255),
      --     client_name           VARCHAR(100),
      --     TK1_name              VARCHAR(15),
      --     TK2_name              VARCHAR(15),
      --     TK3_name              VARCHAR(15),
      --     TK4_name              VARCHAR(15),
      --     TK5_name              VARCHAR(15),
      --     TK6_name              VARCHAR(15),
      --     TK7_name              VARCHAR(15),
      --     TK8_name              VARCHAR(15),
      --     TK9_name              VARCHAR(15),
      --     TK10_name             VARCHAR(15),
      --     project_name          VARCHAR(45),
      --     job_number            VARCHAR(255),
      --     invoice_date          DATE,
      --     --	work_date DATE,
      --     min_invoice_work_date DATE,
      --     max_invoice_work_date DATE,
      --     work_date_first       DATE,
      --     work_date_last        DATE,
      --     cost_code             VARCHAR(100),
      --     tk1_val               VARCHAR(15),
      --     tk2_val               VARCHAR(15),
      --     tk3_val               VARCHAR(15),
      --     tk4_val               VARCHAR(15),
      --     tk5_val               VARCHAR(15),
      --     tk6_val               VARCHAR(15),
      --     tk7_val               VARCHAR(15),
      --     tk8_val               VARCHAR(15),
      --     tk9_val               VARCHAR(15),
      --     tk10_val              VARCHAR(15),
      --     occupation            VARCHAR(50),
      --     union_name            VARCHAR(50),
      --     is_corp               SMALLINT,
      --     ideor_employee        BIGINT,
      --     employee_name         VARCHAR(100),
      --     social_security       VARCHAR(15),
      --     regular_unit          DECIMAL(18, 2) DEFAULT 0,
      --     regular_amount        DECIMAL(18, 2) DEFAULT 0,
      --     overtime_unit         DECIMAL(18, 2) DEFAULT 0,
      --     overtime_amount       DECIMAL(18, 2) DEFAULT 0,
      --     other_unit            DECIMAL(18, 2) DEFAULT 0,
      --     other_amount          DECIMAL(18, 2) DEFAULT 0,
      --     reimbursable_unit     DECIMAL(18, 2) DEFAULT 0,
      --     reimbursable_amount   DECIMAL(18, 2) DEFAULT 0,
      --     fica                  DECIMAL(18, 2) DEFAULT 0,
      --     medicare              DECIMAL(18, 2) DEFAULT 0,
      --     fui                   DECIMAL(18, 2) DEFAULT 0,
      --     sui                   DECIMAL(18, 2) DEFAULT 0,
      --     wc                    DECIMAL(18, 2) DEFAULT 0,
      --     other                 DECIMAL(18, 2) DEFAULT 0,
      --     phw                   DECIMAL(18, 2) DEFAULT 0,
      --     vacation              DECIMAL(18, 2) DEFAULT 0,
      --     vacation_paid         DECIMAL(18, 2) DEFAULT 0,
      --     holiday               DECIMAL(18, 2) DEFAULT 0,
      --     holiday_paid          DECIMAL(18, 2) DEFAULT 0,
      --     is_holiday_accrued    SMALLINT DEFAULT 0,
      --     other2                DECIMAL(18, 2) DEFAULT 0,
      --     handling_fee          DECIMAL(18, 2) DEFAULT 0,
      --     TotalWagesHours       DECIMAL(18, 2) DEFAULT 0,
      --     TotalWagesDollars     DECIMAL(18, 2) DEFAULT 0,
      --     TotalWagesHours2      DECIMAL(18, 2) DEFAULT 0,
      --     TotalWagesDollars2    DECIMAL(18, 2) DEFAULT 0,
      --     FringeTotal           DECIMAL(18, 2) DEFAULT 0,
      --     FringeTotal2          DECIMAL(18, 2) DEFAULT 0,
      --     LineTotal             DECIMAL(18, 2) DEFAULT 0,
      --     eff_rate_numerator    FLOAT DEFAULT 0,
      --     eff_rate_denominator  FLOAT DEFAULT 0,
      --     lbilldedu             SMALLINT,
      --     ccattype              VARCHAR(10),
      --     ccatdesc              VARCHAR(40),
      --     cpono                 VARCHAR(20),
      --     ccustprdno            VARCHAR(20),
      --     cprddesc              VARCHAR(40),
      --     ccostdesc             VARCHAR(40),
      --     cempyco               VARCHAR(40),
      --     cfedid                VARCHAR(11),
      --     logo_path             VARCHAR(200),
      --     eor_name              VARCHAR(50),
      --     user_name             VARCHAR(50),
      --     process_center_name   VARCHAR(50),
      --     pc_addr_line_1        VARCHAR(50),
      --     pc_addr_line_2        VARCHAR(50),
      --     pc_addr_city          VARCHAR(50),
      --     pc_addr_state         VARCHAR(50),
      --     pc_addr_zip           VARCHAR(50),
      --     pc_country            VARCHAR(50),
      --     pc_phone              VARCHAR(50),
      --     parameters            VARCHAR(500)
      --  )
      CREATE TABLE #stt_billings
        (
           idtimecard_billing          BIGINT,
           idtimecard_header           BIGINT,
           idpay_sheet                 BIGINT,
           pay_sheet_pay_date          DATE,
           idinvoice_group             BIGINT,
           idpay_card                  BIGINT,
           idbatch                     BIGINT,
           idinvoice                   BIGINT,
           invoice_num                 VARCHAR(10),
           invoice_date                DATE,
           tk1_val                     VARCHAR(20),
           tk2_val                     VARCHAR(20),
           tk3_val                     VARCHAR(20),
           tk4_val                     VARCHAR(20),
           tk5_val                     VARCHAR(20),
           tk6_val                     VARCHAR(20),
           tk7_val                     VARCHAR(20),
           tk8_val                     VARCHAR(20),
           tk9_val                     VARCHAR(20),
           tk10_val                    VARCHAR(20),
           tk1_val_fringe              VARCHAR(20),
           occ_code                    VARCHAR(20),
           occ_description             VARCHAR(128),
           idfee_type                  BIGINT,
           fee_type                    VARCHAR(50),
           fee_description             VARCHAR(40),
           idoverhead_type             BIGINT,
           idtax_type                  BIGINT,
           tax_type                    VARCHAR(50),
           tax_type_overhead_type      VARCHAR(10),
           tax_type_mastertax_code     VARCHAR(30),
           tax_type_description        VARCHAR(255),
           tax_type_state              VARCHAR(2),
           tax_type_is_employer        SMALLINT,
           tax_type_is_fed             SMALLINT,
           tax_type_is_state           SMALLINT,
           tax_type_is_local           SMALLINT,
           idwc_code                   BIGINT,
           iddeduction_type            BIGINT,
           deduction_type              VARCHAR(20),
           deduction_type_description  VARCHAR(50),
           work_date                   DATE,
           work_state                  VARCHAR(20),
           line_type                   CHAR(1),
           billing_description         VARCHAR(50),
           amount                      DECIMAL(18, 2),
           fee_amount                  DECIMAL(18, 2),
           tax_amount                  DECIMAL(18, 2),
           wc_amount                   DECIMAL(18, 2),
           deduction_amount            DECIMAL(18, 2),
           er_fica                     DECIMAL(18, 2),
           er_medicare                 DECIMAL(18, 2),
           ee_fica                     DECIMAL(18, 2),
           ee_medicare                 DECIMAL(18, 2),
           er_futa                     DECIMAL(18, 2),
           er_suta                     DECIMAL(18, 2),
           ee_futa                     DECIMAL(18, 2),
           ee_suta                     DECIMAL(18, 2),
           idunionlocal                BIGINT,
           union_id                    VARCHAR(20),
           union_description           VARCHAR(255),
           idcontract                  BIGINT,
           contract_name               VARCHAR(128),
           contract_description        VARCHAR(255),
           contract_type               VARCHAR(20),
           idproject_employee          BIGINT,
           ideor_employee              BIGINT,
           pay_card_is_corp            SMALLINT,
           eor_employee_last_name      VARCHAR(45),
           eor_employee_first_name     VARCHAR(45),
           eor_employee_middle_initial VARCHAR(2),
           eor_employee_ssn            VARCHAR(10),
           eor_loan_out_corp_name      VARCHAR(45),
           eor_loan_out_corp_fed_id    VARCHAR(11),
           am_employee_num             VARCHAR(15),
           ideor                       BIGINT,
           eor_corp_code               VARCHAR(8),
           eor_corp_name               VARCHAR(45),
           idoffice                    BIGINT,
           process_center_name         VARCHAR(45),
           office_process_center_name  VARCHAR(45),
           office_addr_line_1          VARCHAR(45),
           office_addr_line_2          VARCHAR(45),
           office_addr_city            VARCHAR(45),
           office_addr_state           VARCHAR(15),
           office_addr_zip             VARCHAR(10),
           office_addr_country         VARCHAR(25),
           office_phone                VARCHAR(20),
           idclient                    BIGINT,
           client_name                 VARCHAR(100),
           idproject                   BIGINT,
           proj_name                   VARCHAR(45),
           job_number                  VARCHAR(20),
           idclient_prod_job_num       BIGINT,
           is_checks_printed           SMALLINT,
           is_sent_to_accounting       SMALLINT
        )

      CREATE TABLE #stt_fringes
        (
           idtc_fringe                 BIGINT,
           idfr_fringe_line            BIGINT,
           idfr_fringe_type            BIGINT,
           idtimecard_header           BIGINT,
           idtimecard_day              BIGINT,
           idpay_sheet                 BIGINT,
           idinvoice_group             BIGINT,
           idpay_card                  BIGINT,
           idbatch                     BIGINT,
           idinvoice                   BIGINT,
           batch_type                  VARCHAR(15),
           invoice_num                 VARCHAR(10),
           invoice_date                DATE,
           tk1_val                     VARCHAR(20),
           tk2_val                     VARCHAR(20),
           tk3_val                     VARCHAR(20),
           tk4_val                     VARCHAR(20),
           tk5_val                     VARCHAR(20),
           tk6_val                     VARCHAR(20),
           tk7_val                     VARCHAR(20),
           tk8_val                     VARCHAR(20),
           tk9_val                     VARCHAR(20),
           tk10_val                    VARCHAR(20),
           tk1_val_fringe              VARCHAR(20),
           idscheduleoccupation        BIGINT,
           occ_code                    VARCHAR(20),
           occ_description             VARCHAR(128),
           fringe_type                 VARCHAR(50),
           fringe_sub_type             VARCHAR(50),
           fringe_type_is_vacation     SMALLINT,
           fringe_type_is_holiday      SMALLINT,
           fringe_type_is_pension      SMALLINT,
           fringe_type_is_welfare      SMALLINT,
           fringe_type_is_annuity      SMALLINT,
           fringe_type_is_401k         SMALLINT,
           fringe_type_description     VARCHAR(200),
           fringe_quantity             DECIMAL(13, 4),
           fringe_rate                 DECIMAL(13, 6),
           fringe_multiplier_code      VARCHAR(20),
           fringe_amount               DECIMAL(13, 2),
           idunionlocal                BIGINT,
           union_id                    VARCHAR(20),
           union_description           VARCHAR(255),
           idcontract                  BIGINT,
           contract_name               VARCHAR(128),
           contract_description        VARCHAR(255),
           contract_type               VARCHAR(20),
           idproject_employee          BIGINT,
           ideor_employee              BIGINT,
           pay_card_is_corp            SMALLINT,
           eor_employee_last_name      VARCHAR(45),
           eor_employee_first_name     VARCHAR(45),
           eor_employee_middle_initial VARCHAR(2),
           eor_employee_ssn            VARCHAR(10),
           eor_loan_out_corp_name      VARCHAR(45),
           eor_loan_out_corp_fed_id    VARCHAR(11),
           am_employee_num             VARCHAR(15),
           ideor                       BIGINT,
           eor_corp_code               VARCHAR(8),
           eor_corp_name               VARCHAR(45),
           idoffice                    BIGINT,
           process_center_name         VARCHAR(45),
           office_process_center_name  VARCHAR(45),
           office_addr_line_1          VARCHAR(45),
           office_addr_line_2          VARCHAR(45),
           office_addr_city            VARCHAR(45),
           office_addr_state           VARCHAR(15),
           office_addr_zip             VARCHAR(10),
           office_addr_country         VARCHAR(25),
           office_phone                VARCHAR(20),
           idclient                    BIGINT,
           client_name                 VARCHAR(100),
           idproject                   BIGINT,
           proj_name                   VARCHAR(45),
           job_number                  VARCHAR(20),
           idclient_prod_job_num       BIGINT,
           is_checks_printed           SMALLINT,
           is_sent_to_accounting       SMALLINT,
           fringe_line_pay_to_employee SMALLINT,
           idfr_fringe_rule            BIGINT,
           pay_type_code               VARCHAR(15),
           effective_date              DATETIME,
           rate_group                  VARCHAR(25),
           idcost_group                BIGINT,
           idcat_type2                 BIGINT,
           work_state                  VARCHAR(20),
           work_date                   DATE
        )

      CREATE INDEX Ix_stt_fringes_idpay_sheet
        ON #stt_fringes(idpay_sheet)

      CREATE INDEX Ix_stt_fringes_idtimecard_header
        ON #stt_fringes(idtimecard_header)

      CREATE INDEX Ix_stt_fringes_idtc_fringe
        ON #stt_fringes(idtc_fringe)

      CREATE INDEX Ix_stt_fringes_idfr_fringe_line
        ON #stt_fringes(idfr_fringe_line)

      CREATE INDEX Ix_stt_fringes_tk1_val
        ON #stt_fringes(tk1_val)

      CREATE INDEX Ix_stt_fringes_tk1_val_fringe
        ON #stt_fringes(tk1_val_fringe)

      CREATE INDEX Ix_stt_fringes_idpay_card
        ON #stt_fringes(idpay_card)

      CREATE TABLE #stt_batch_billings
        (
           idbatch_billing            BIGINT,
           idinvoice_group            BIGINT,
           idbatch                    BIGINT,
           idinvoice                  BIGINT,
           invoice_num                VARCHAR(10),
           invoice_date               DATE,
           tk1_val                    VARCHAR(20),
           tk2_val                    VARCHAR(20),
           tk3_val                    VARCHAR(20),
           tk4_val                    VARCHAR(20),
           tk5_val                    VARCHAR(20),
           tk6_val                    VARCHAR(20),
           tk7_val                    VARCHAR(20),
           tk8_val                    VARCHAR(20),
           tk9_val                    VARCHAR(20),
           tk10_val                   VARCHAR(20),
           idfee_type                 BIGINT,
           fee_type                   VARCHAR(50),
           fee_description            VARCHAR(40),
           idoverhead_type            BIGINT,
           work_date                  DATE,
           billing_description        VARCHAR(50),
           amount                     DECIMAL(18, 2),
           ideor                      BIGINT,
           eor_corp_code              VARCHAR(8),
           eor_corp_name              VARCHAR(45),
           idoffice                   BIGINT,
           process_center_name        VARCHAR(45),
           office_process_center_name VARCHAR(45),
           office_addr_line_1         VARCHAR(45),
           office_addr_line_2         VARCHAR(45),
           office_addr_city           VARCHAR(45),
           office_addr_state          VARCHAR(15),
           office_addr_zip            VARCHAR(10),
           office_addr_country        VARCHAR(25),
           office_phone               VARCHAR(20),
           idclient                   BIGINT,
           client_name                VARCHAR(100),
           idproject                  BIGINT,
           proj_name                  VARCHAR(45),
           job_number                 VARCHAR(20),
           idclient_prod_job_num      BIGINT,
           is_checks_printed          SMALLINT,
           is_sent_to_accounting      SMALLINT
        )

      CREATE TABLE #tmpids
        (
           idpay_card        BIGINT,
           idtimecard_header BIGINT
        )

      CREATE INDEX Tmpids_idx1
        ON #tmpids(idpay_card)

      CREATE INDEX Tmpids_idx2
        ON #tmpids(idtimecard_header)

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      /*IF peor IS NULL THEN
          SELECT
      		caggregate,
      		batch_number,
      		invoice_number,
      		client_name,
      		TK1_name,
      		TK2_name,
      		TK3_name,
      		TK4_name,
      		TK5_name,
      		TK6_name,
      		TK7_name,
      		TK8_name,
      		TK9_name,
      		TK10_name,
      		project_name,
      		job_number,
      		invoice_date,
      		min_invoice_work_date,
      		max_invoice_work_date,
      		work_date_first,
      		work_date_last,
      		cost_code,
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
      		occupation,
      		union_name,
      		is_corp,
      		ideor_employee,
      		employee_name,
      		social_security,
      		regular_unit,
      		regular_amount,
      		overtime_unit,
      		overtime_amount,
      		other_unit,
      		other_amount,
      		reimbursable_unit,
      		reimbursable_amount,
      		fica,
      		medicare,
      		fui,
      		sui,
      		wc,
      		other,
      		phw,
      		vacation,
      		vacation_paid,
      		holiday,
      		holiday_paid,
      		is_holiday_accrued,
      		other2,
      		handling_fee,
      		TotalWagesHours,
      		TotalWagesDollars,
      		TotalWagesHours2,
      		TotalWagesDollars2,
      		FringeTotal,
      		FringeTotal2,
      		LineTotal,
      		eff_rate_numerator,
      		eff_rate_denominator,
      		lbilldedu,
      		ccattype,
      		ccatdesc,
      		cpono,
      		ccustprdno,
      		cprddesc,
      		ccostdesc,
      		cempyco,
      		cfedid,
      		logo_path,
      		eor_name,
      		user_name,
      		process_center_name,
      		pc_addr_line_1,
      		pc_addr_line_2,
      		pc_addr_city,
      		pc_addr_state,
      		pc_addr_zip,
      		pc_country,
      		pc_phone,
      		parameters
      	FROM tResult;
        LEAVE sproc;
      END IF
      ;
      */
      CREATE TABLE #stt_earnings
        (
           idpay_card_gross             BIGINT,
           idpay_card                   BIGINT,
           is_negative_adjustment       SMALLINT,
           idbatch                      BIGINT,
           idinvoice                    BIGINT,
           batch_type                   VARCHAR(15),
           invoice_num                  VARCHAR(10),
           invoice_date                 DATE,
           idinvoice_group              BIGINT,
           idtimecard_header            BIGINT,
           idtimecard_day               BIGINT,
           idpay_sheet                  BIGINT,
           pay_sheet_pay_date           DATE,
           tk1_val                      VARCHAR(20),
           tk2_val                      VARCHAR(20),
           tk3_val                      VARCHAR(20),
           tk4_val                      VARCHAR(20),
           tk5_val                      VARCHAR(20),
           tk6_val                      VARCHAR(20),
           tk7_val                      VARCHAR(20),
           tk8_val                      VARCHAR(20),
           tk9_val                      VARCHAR(20),
           tk10_val                     VARCHAR(20),
           pay_multiplier               INT,
           calc_rate                    DECIMAL(20, 6),
           hourly_scale_rate            DECIMAL(20, 6),
           pay_units                    DECIMAL(9, 2),
           pay_amount                   DECIMAL(20,6),
           regular_hours                DECIMAL(16, 2),
           regular_earnings             DECIMAL(16, 2),
           overtime_hours               DECIMAL(16, 2),
           overtime_earnings            DECIMAL(16, 2),
           vacation_hours               DECIMAL(16, 2),
           vacation_earnings            DECIMAL(16, 2),
           holiday_hours                DECIMAL(16, 2),
           holiday_earnings             DECIMAL(16, 2),
           pension_hours                DECIMAL(9, 2),
           invoice_group_pay_date       DATE,
           work_start_date              DATE,
           work_end_date                DATE,
           work_state                   VARCHAR(20),
           idscheduleoccupation         BIGINT,
           occ_code                     VARCHAR(20),
           occ_description              VARCHAR(128),
           idpay_type                   BIGINT,
           pay_type                     VARCHAR(20),
           pay_type_description         VARCHAR(40),
           pay_type_scale               DECIMAL(16, 4),
           pay_type_is_taxable          SMALLINT,
           pay_type_is_fringeable       SMALLINT,
           pay_type_is_regular_pay      SMALLINT,
           pay_type_is_overtime_pay     SMALLINT,
           pay_type_is_vacation         SMALLINT,
           pay_type_is_holiday          SMALLINT,
           pay_type_is_expense          SMALLINT,
		   pay_type_is_other_pay        SMALLINT,
           pay_type_is_session          SMALLINT,
           idunionlocal                 BIGINT,
           union_id                     VARCHAR(20),
           union_description            VARCHAR(255),
           idcontract                   BIGINT,
           contract_name                VARCHAR(128),
           contract_description         VARCHAR(255),
           contract_type                VARCHAR(20),
           idproject_employee           BIGINT,
           ideor_employee               BIGINT,
           eor_employee_last_name       VARCHAR(45),
           eor_employee_first_name      VARCHAR(45),
           eor_employee_middle_initial  VARCHAR(2),
           eor_employee_ssn             VARCHAR(10),
           eor_loan_out_corp_name       VARCHAR(45),
           eor_loan_out_corp_fed_id     VARCHAR(11),
           am_employee_num              VARCHAR(15),
           pay_card_is_corp             SMALLINT,
           ideor                        BIGINT,
           eor_corp_code                VARCHAR(8),
           eor_corp_name                VARCHAR(45),
           idoffice                     BIGINT,
           idoffice_invoice             BIGINT,
           office_process_center_name   VARCHAR(45),
           office_addr_line_1           VARCHAR(45),
           office_addr_line_2           VARCHAR(45),
           office_addr_city             VARCHAR(45),
           office_addr_state            VARCHAR(15),
           office_addr_zip              VARCHAR(10),
           office_addr_country          VARCHAR(25),
           office_phone                 VARCHAR(20),
           idclient                     BIGINT,
           client_name                  VARCHAR(100),
           idcost_group                 BIGINT,
           idproject                    BIGINT,
           proj_name                    VARCHAR(45),
           job_number                   VARCHAR(20),
           idclient_prod_job_num        BIGINT,
           client_prod_job_num          VARCHAR(15),
           client_prod_job_description  VARCHAR(60),
           idsignatory                  BIGINT,
           signatory_number             VARCHAR(10),
           signatory_name               VARCHAR(50),
           is_fringeable                SMALLINT,
           is_checks_printed            SMALLINT,
           is_sent_to_accounting        SMALLINT,
           invoice_group_finalized_date DATETIME,
		   idtimecard_gross			    BIGINT
        )

      CREATE INDEX Ix_stt_earnings_idpay_card
        ON #stt_earnings (idpay_card)

      CREATE INDEX Ix_stt_earnings_idpay_sheet
        ON #stt_earnings(idpay_sheet)

      CREATE INDEX Ix_stt_earnings_idx1
        ON #stt_earnings(ideor, idcost_group)

      EXECUTE [CapsPay].rp_stt_earnings_v2
        @P_Eor_Id,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        @P_Invoice_From,
        @P_Invoice_To,
		NULL,
		NULL,
        @P_Batch_From,
        @P_Batch_To,
		NULL,
		NULL,
        @P_Office,
		@P_Office,
        @P_Client_Id,
        @P_Project_Id,
        NULL,    -- union_local_id
        NULL,
        NULL,    -- union_id
        NULL,
        NULL,	-- contract_id
        NULL,
        NULL,	-- contract_Name
        NULL,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
		null,
		null,
        @P_Work_Date_From,
        @P_Work_Date_To,
        @P_Work_State,
        @P_Work_State,
		0

      EXECUTE [CapsPay].rp_stt_billings_v2
        @P_Eor_Id,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,
        NULL,
        @P_Invoice_From,
        @P_Invoice_To,
        @P_Batch_From,
        @P_Batch_To,
        NULL,
        NULL,
        @P_Office,
        @P_Office,
        @P_Client_Id,
        @P_Project_Id,
        NULL,	-- union_local_id
        NULL,
        NULL,	-- union_id
        NULL,
        NULL,	-- contract_id
        NULL,
        NULL,	-- contract name
        NULL,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        NULL,
        NULL

      EXECUTE [CapsPay].rp_stt_fringes_v2
        @P_Eor_Id,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,
        NULL,
        @P_Invoice_From,
        @P_Invoice_To,
        @P_Batch_From,
        @P_Batch_To,
        NULL,
        NULL,
        @P_Office,
        @P_Office,
        @P_Client_Id,
        @P_Project_Id,
        NULL,	-- union_local_id
        NULL,
        NULL,	-- union_id
        NULL,
        NULL,	-- contract id
        NULL,
        NULL,	-- contract_name
        NULL,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        NULL,
        NULL

      EXECUTE [CapsPay].rp_stt_batch_billings_v2
        @P_Eor_Id,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,
        NULL,
        @P_Invoice_From,
        @P_Invoice_To,
        @P_Batch_From,
        @P_Batch_To,
        NULL,
        NULL,
        @P_Office,
        @P_Office,
        @P_Client_Id,
		@P_Client_Id,
		null, -- client_name
		null, 
        @P_Project_Id,
		@P_Project_Id,
		NULL,	-- project_name
		NULL,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To

      --
      --	ids for CC subquery
      --
      IF OBJECT_ID('tempdb..#stt_earnings2') IS NOT NULL
        DROP TABLE #stt_earnings2

      SELECT DISTINCT
             ideor,
             idcost_group,
             COALESCE(tk1_val, '') AS tk1_val
      INTO   #stt_earnings2
      FROM   #stt_earnings

      IF OBJECT_ID('tempdb..#stt_billings2') IS NOT NULL
        DROP TABLE #stt_billings2

      SELECT     DISTINCT
                 b.ideor,
                 cl.cost_group_id as idCost_group,
                 COALESCE(tk1_val, '') AS tk1_val
      INTO       #stt_billings2
      FROM       #stt_billings b
      INNER JOIN [CapsPay].Cl_Client cl ON b.idclient = cl.client_id

      IF OBJECT_ID('tempdb..#stt_fringes2') IS NOT NULL
        DROP TABLE #stt_fringes2

      SELECT     DISTINCT
                 b.ideor,
                 cl.cost_group_id AS idcost_group,
                 COALESCE(tk1_val, '') AS tk1_val
      INTO       #stt_fringes2
      FROM       #stt_fringes b
      INNER JOIN [CapsPay].Cl_Client cl ON b.idclient = cl.client_id

      IF OBJECT_ID('tempdb..#stt_batch_billings2') IS NOT NULL
        DROP TABLE #stt_batch_billings2

      SELECT     DISTINCT
                 b.ideor,
                 cl.cost_group_id AS idcost_group,
                 COALESCE(tk1_val, '') AS tk1_val
      INTO       #stt_batch_billings2
      FROM       #stt_batch_billings b
      INNER JOIN [CapsPay].Cl_Client cl ON b.idclient = cl.client_id

      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   is_negative_adjustment,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   invoice_number,
                   idclient,
                   client_name,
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
                   project_name,
                   idproject,
                   job_number,
                   invoice_date,
                   work_date,
                   work_state,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   cost_code,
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
                   idscheduleoccupation,
                   occupation,
                   idunionlocal,
                   union_name,
                   is_corp,
                   ideor_employee,
                   employee_name,
                   social_security,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   other_tax,
                   phw,
                   vacation,
                   vacation_paid,
                   holiday,
                   holiday_paid,
                   other2,
                   handling_fee,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone)
      SELECT    'Earnings' AS record_type,
                (CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, e.invoice_num)
                   WHEN @P_Aggregate_By = 'Job' THEN
                     e.proj_name
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     CONVERT(VARCHAR, e.ideor_employee)
                   ELSE
                     CONVERT(VARCHAR, e.invoice_num)
                 END) AS aggregateby,
                e.idpay_card_gross,
                e.idpay_card,
                e.is_negative_adjustment,
                e.idinvoice,
                NULL AS idtimecard_billing,
                e.idtimecard_header AS idtimecard_header,
                e.idtimecard_day AS idtimecard_day,
                e.idpay_sheet AS idpay_sheet,
                NULL AS idtc_fringe,
                e.idinvoice_group,
                e.idbatch,
                e.invoice_num AS invoice_number,
                e.idclient,
                e.client_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk1_name IS NULL
                         OR Su_Tracking_Key_Set.tk1_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk1_name
                 END) AS TK1_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk2_name IS NULL
                         OR Su_Tracking_Key_Set.tk2_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk2_name
                 END) AS TK2_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk3_name IS NULL
                         OR Su_Tracking_Key_Set.tk3_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk3_name
                 END) AS TK3_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk4_name IS NULL
                         OR Su_Tracking_Key_Set.tk4_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk4_name
                 END) AS TK4_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk5_name IS NULL
                         OR Su_Tracking_Key_Set.tk5_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk5_name
                 END) AS TK5_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk6_name IS NULL
                         OR Su_Tracking_Key_Set.tk6_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk6_name
                 END) AS TK6_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk7_name IS NULL
                         OR Su_Tracking_Key_Set.tk7_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk7_name
                 END) AS TK7_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk8_name IS NULL
                         OR Su_Tracking_Key_Set.tk8_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk8_name
                 END) AS TK8_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk9_name IS NULL
                         OR Su_Tracking_Key_Set.tk9_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk9_name
                 END) AS TK9_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk10_name IS NULL
                         OR Su_Tracking_Key_Set.tk10_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk10_name
                 END) AS TK10_name,
                e.proj_name AS project_name,
                e.idproject,
                e.job_number,
                e.invoice_date,
                e.work_start_date AS work_date,
                e.work_state AS work_state,
                NULL AS min_aggregateby_work_date,
                NULL AS max_aggregateby_work_date,
                NULL AS work_date_first,
                NULL AS work_date_last,
                (CASE
                   WHEN isnull(e.tk1_val, '') = '' THEN
                     ''
                   ELSE
                     e.tk1_val
                 END) + (CASE
                           WHEN isnull(e.tk2_val, '') = '' THEN
                             ''
                           ELSE
                             '|' + e.tk2_val
                         END) + (CASE
                                   WHEN isnull((e.tk3_val), '') = '' THEN
                                     ''
                                   ELSE
                                     '|' + e.tk3_val
                                 END) + (CASE
                                           WHEN isnull(e.tk4_val, '') = '' THEN
                                             ''
                                           ELSE
                                             '|' + e.tk4_val
                                         END) + (CASE
                                                   WHEN isnull(e.tk5_val, '') = '' THEN
                                                     ''
                                                   ELSE
                                                     '|' + e.tk5_val
                                                 END) + (CASE
                                                           WHEN isnull(e.tk6_val, '') = '' THEN
                                                             ''
                                                           ELSE
                                                             '|' + e.tk6_val
                                                         END) + (CASE
                                                                   WHEN isnull(e.tk7_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     '|' + e.tk7_val
                                                                 END) + (CASE
                                                                           WHEN isnull(e.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             '|' + e.tk8_val
                                                                         END) + (CASE
                                                                                   WHEN isnull(e.tk9_val, '') = '' THEN
                                                                                     ''
                                                                                   ELSE
                                                                                     '|' + e.tk9_val
                                                                                 END) + (CASE
                                                                                           WHEN isnull(e.tk10_val, '') = '' THEN
                                                                                             ''
                                                                                           ELSE
                                                                                             '|' + e.tk10_val
                                                                                         END) AS cost_code,
                isnull(e.tk1_val, '') AS tk1_val,
                isnull(e.tk2_val, '') AS tk2_val,
                isnull(e.tk3_val, '') AS tk3_val,
                isnull(e.tk4_val, '') AS tk4_val,
                isnull(e.tk5_val, '') AS tk5_val,
                isnull(e.tk6_val, '') AS tk6_val,
                isnull(e.tk7_val, '') AS tk7_val,
                isnull(e.tk8_val, '') AS tk8_val,
                isnull(e.tk9_val, '') AS tk9_val,
                isnull(e.tk10_val, '') AS tk10_val,
                e.idscheduleoccupation,
                --	e.occ_description AS occupation,
                cc.cost_group_detail_description AS occupation,
                e.idunionlocal,
                --	e.union_description AS union_name,
                e.union_id AS union_name,
                e.pay_card_is_corp AS is_corp,
                e.ideor_employee AS ideor_employee,
                concat(e.eor_employee_last_name, ', ', e.eor_employee_first_name, ' ', e.eor_employee_middle_initial) AS employee_name,
                -- 	(CASE WHEN LENGTH(e.eor_employee_ssn)=9
                -- 		THEN CONCAT(LEFT(e.eor_employee_ssn,3),'-',SUBSTRING(e.eor_employee_ssn,4,2),'-',RIGHT(e.eor_employee_ssn,4))
                -- 		ELSE e.eor_employee_ssn END) AS social_security,
                (CASE
                   WHEN LEN(e.eor_employee_ssn) = 9 THEN
                     concat('xxx-xx-', RIGHT(e.eor_employee_ssn, 4))
                   ELSE
                     e.eor_employee_ssn
                 END) AS social_security,
                --	Manus: changes for 'Other Pay' (is_session)
                --	regular pay should also be a catch-all (not other, expense or OT)		
                --	(CASE WHEN 1 NOT IN (e.pay_type_is_session, e.pay_type_is_overtime_pay, e.pay_type_is_expense) AND ISNULL(e.pay_type_is_vacation,0) <> 1 AND ISNULL(e.pay_type_is_holiday,0) <> 1 THEN e.pay_units ELSE 0 END) AS regular_unit,
                (CASE
                   WHEN 1 NOT IN(e.pay_type_is_session, e.pay_type_is_overtime_pay, e.pay_type_is_expense)
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     (CASE
                        WHEN e.pay_type = '940' THEN
                          e.pension_hours
                        ELSE
                          e.pay_units
                      END)
                   ELSE
                     0
                 END) AS regular_unit,
                (CASE
                   WHEN 1 NOT IN(e.pay_type_is_session, e.pay_type_is_overtime_pay, e.pay_type_is_expense)
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS regular_amount,
                (CASE
                   WHEN e.pay_type_is_session = 0
                        AND e.pay_type_is_overtime_pay = 1
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS overtime_unit,
                (CASE
                   WHEN e.pay_type_is_session = 0
                        AND e.pay_type_is_overtime_pay = 1
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS overtime_amount,
                (CASE
                   WHEN e.pay_type_is_session = 1
                        AND e.pay_type_is_expense = 0 THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS other_unit,
                (CASE
                   WHEN e.pay_type_is_session = 1
                        AND e.pay_type_is_expense = 0 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS other_unit,
                (CASE
                   WHEN e.pay_type_is_expense = 1 THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS reimbursable_unit,
                --(CASE WHEN e.pay_type_is_session = 0 AND e.pay_type_is_expense = 1 THEN e.pay_units ELSE 0 END) AS reimbursable_unit,
                (CASE
                   WHEN e.pay_type_is_expense = 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS reimbursable_amount,
                --(CASE WHEN e.pay_type_is_session = 0 AND e.pay_type_is_expense = 1 THEN e.pay_amount ELSE 0 END) AS reimbursable_amount,
                /*
                	(CASE WHEN e.pay_type_is_regular_pay = 1 AND ISNULL(e.pay_type_is_vacation,0) <> 1 AND ISNULL(e.pay_type_is_holiday,0) <> 1 THEN e.pay_units ELSE 0 END) AS regular_unit,
                	(CASE WHEN e.pay_type_is_regular_pay = 1 AND ISNULL(e.pay_type_is_vacation,0) <> 1 AND ISNULL(e.pay_type_is_holiday,0) <> 1 THEN e.pay_amount ELSE 0 END) AS regular_amount,	
                	(CASE WHEN e.pay_type_is_overtime_pay = 1 AND ISNULL(e.pay_type_is_vacation,0) <> 1 AND ISNULL(e.pay_type_is_holiday,0) <> 1 THEN e.pay_units ELSE 0 END) AS overtime_unit,
                	(CASE WHEN e.pay_type_is_overtime_pay = 1 AND ISNULL(e.pay_type_is_vacation,0) <> 1 AND ISNULL(e.pay_type_is_holiday,0) <> 1 THEN e.pay_amount ELSE 0 END) AS overtime_amount,	
                	(CASE WHEN 1 NOT IN (e.pay_type_is_regular_pay, e.pay_type_is_overtime_pay, e.pay_type_is_vacation, e.pay_type_is_holiday, e.pay_type_is_expense) THEN e.pay_units ELSE 0 END) AS other_unit,
                	(CASE WHEN 1 NOT IN (e.pay_type_is_regular_pay, e.pay_type_is_overtime_pay, e.pay_type_is_vacation, e.pay_type_is_holiday, e.pay_type_is_expense) THEN e.pay_amount ELSE 0 END) AS other_unit,
                	(CASE WHEN e.pay_type_is_expense = 1 THEN e.pay_units ELSE 0 END) AS reimbursable_unit,
                	(CASE WHEN e.pay_type_is_expense = 1 THEN e.pay_amount ELSE 0 END) AS reimbursable_amount,
                */
                NULL AS fica,
                NULL AS medicare,
                NULL AS fui,
                NULL AS sui,
                NULL AS wc,
                NULL AS other_tax,
                NULL AS phw,
                (CASE
                   WHEN e.pay_type_is_vacation = 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS vacation,
                --	NULL AS vacation,
                NULL AS vacation_paid,
                (CASE
                   WHEN e.pay_type_is_holiday = 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS holiday,
                --	NULL AS holiday,
                NULL AS holiday_paid,
                NULL AS other2,
                NULL AS handling_fee,
                isnull((cc.cat_type), '') AS ccattype,
                cc.cat_type_description AS ccatdesc,
                -- 	ISNULL(cc_cat_type.cat_type,'') AS ccattype,	
                -- 	cc_cat_type.description AS ccatdesc,	
                e.job_number AS cpono,
                isnull((Cl_Client_Prod_Job_Num.prod_job_num), '') AS ccustprdno,
                isnull((Cl_Client_Prod_Job_Num.description), '') AS cprddesc,
                --	cc.cost_code_description AS ccostdesc,
                cc.cost_group_detail_description AS ccostdesc,
                -- 	cc_cost_group_detail.description AS ccostdesc,
                e.eor_loan_out_corp_name AS cempyco,
                e.eor_loan_out_corp_fed_id AS cfedid,
                e.office_process_center_name AS process_center_name,
                e.office_addr_line_1 AS pc_addr_line_1,
                e.office_addr_line_2 AS pc_addr_line_2,
                e.office_addr_city AS pc_addr_city,
                e.office_addr_state AS pc_addr_state,
                e.office_addr_zip AS pc_addr_zip,
                e.office_addr_country AS pc_country,
                e.office_phone AS pc_phone
      FROM      #stt_earnings e
      LEFT JOIN [CapsPay].Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = e.idpay_sheet
                                AND Ps_Pay_Sheet.Is_Deleted = 0
      LEFT JOIN [CapsPay].Eo_Eor_Employee_Address ON Eo_Eor_Employee_Address.eor_employee_address_id = Ps_Pay_Sheet.eor_employee_address_res_id
                                           AND Eo_Eor_Employee_Address.Is_Deleted = 0
      LEFT JOIN [CapsPay].Cl_Client ON Cl_Client.client_id = e.idclient
                             AND Cl_Client.Is_Deleted = 0
      LEFT JOIN [CapsPay].Cl_Project ON Cl_Project.project_id = e.idproject
                              AND Cl_Project.Is_Deleted = 0
      LEFT JOIN(SELECT     Cc_Cost_Code.eor_id ,
                           Cc_Cost_Code.cost_code_id,
                           Cc_Cost_Code.tk1_val,
                           Cc_Cost_Code.tk2_val,
                           Cc_Cost_Code.tk3_val,
                           Cc_Cost_Code.tk4_val,
                           Cc_Cost_Code.tk5_val,
                           Cc_Cost_Code.tk6_val,
                           Cc_Cost_Code.tk7_val,
                           Cc_Cost_Code.tk8_val,
                           Cc_Cost_Code.tk9_val,
                           Cc_Cost_Code.tk10_val,
                           Cc_Cost_Code.acct_type AS cost_code_acct_type,
                           Cc_Cost_Code.description AS cost_code_description,
                           Cc_Cost_Group_Detail.description AS cost_group_detail_description,
                           Cc_Cost_Group.cost_group_id,
                           Cc_Cost_Group.cost_group,
                           Cc_Cost_Group.description AS cost_group_description,
                           Cc_Cat_Type.cat_type_id,
                           Cc_Cat_Type.cat_type,
                           Cc_Cat_Type.description AS cat_type_description
                FROM       #stt_earnings2
                INNER JOIN [CapsPay].Cc_Cost_Group ON #stt_Earnings2.idcost_group = Cc_Cost_Group.cost_group_id
                                            AND #stt_Earnings2.ideor = Cc_Cost_Group.eor_id
                INNER JOIN [CapsPay].Cc_Cost_Group_Detail ON Cc_Cost_Group_Detail.cost_group_id = Cc_Cost_Group.cost_group_id
                                                   AND Cc_Cost_Group_Detail.Is_Deleted = 0
                                                   AND Cc_Cost_Group.Is_Deleted = 0
                INNER JOIN [CapsPay].Cc_Cost_Code ON Cc_Cost_Code.cost_code_id = Cc_Cost_Group_Detail.cost_code_id
                                           AND Cc_Cost_Code.eor_id = Cc_Cost_Group.eor_id
                                           AND Cc_Cost_Code.Is_Deleted = 0
                                           AND isnull((Cc_Cost_Code.tk1_val), '') = #stt_Earnings2.tk1_val
                                           AND Cc_Cost_Code.acct_type = Cc_Cost_Group.acct_type
                INNER JOIN [CapsPay].Cc_Cat_Type ON Cc_Cat_Type.cat_type_id = Cc_Cost_Group_Detail.cat_type_id
                                          AND Cc_Cat_Type.eor_id = Cc_Cost_Group.eor_id
                                          AND Cc_Cat_Type.Is_Deleted = 0
                WHERE      (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                             OR @P_Eor_Id = Cc_Cost_Group.eor_id)) cc ON cc.eor_id = e.ideor
                                                                    AND cc.cost_group_id = COALESCE(Cl_Client.cost_group_id, Cl_Project.cost_group_id)
                                                                    AND isnull((cc.tk1_val), '') = isnull((e.tk1_val), '')
      LEFT JOIN [CapsPay].Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = e.idclient_prod_job_num
                                          AND Cl_Client_Prod_Job_Num.Is_Deleted = 0
      LEFT JOIN [CapsPay].Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(Cl_Project.tracking_key_set_id, Cl_Client.tracking_key_set_id)
                                       AND Su_Tracking_Key_Set.Is_Deleted = 0
      WHERE     (@P_Res_State IS NULL
                  OR @P_Res_State = Eo_Eor_Employee_Address.state)
                AND (@P_CP_Job_From IS NULL
                      OR (Cl_Client_Prod_Job_Num.prod_job_num >= @P_CP_Job_From
                          AND Cl_Client_Prod_Job_Num.prod_job_num <= @P_CP_Job_to))

      --	   SELECT * FROM #tWorking
      /*	
       	(ISNULL(peor,'') = '' OR peor = e.ideor)
       	AND (ISNULL(pInvoiceDate_from,'') = '' OR pInvoiceDate_from <= e.invoice_date)
       	AND (ISNULL(pInvoiceDate_to,'') = '' OR pInvoiceDate_to >= e.invoice_date)
      	AND (ISNULL(pWorkState,'') = '' OR pWorkState = e.work_state)
      	AND (ISNULL(pResState,'') = '' OR pResState = eo_eor_employee_address.state)
      	AND (ISNULL(pWorkDate_from,'') = '' OR pWorkDate_from <= e.work_start_date)
      	AND (ISNULL(pWorkDate_to,'') = '' OR pWorkDate_to >= e.work_start_date)	
       	AND (ISNULL(pCPJob_from,'') = '' OR pCPJob_from <= cl_client_prod_job_num.prod_job_num)
       	AND (ISNULL(pCPJob_to,'') = '' OR pCPJob_to >= cl_client_prod_job_num.prod_job_num)
      ;
      */
      SELECT TOP 0 *
      INTO   #tworkingearnings
      FROM   #tworking

      SELECT TOP 0 *
      INTO   #tworkingearningsclone
      FROM   #tworking

      INSERT INTO #tworkingearnings
      SELECT *
      FROM   #tworking

      INSERT INTO #tworkingearningsclone
      SELECT *
      FROM   #tworking

      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   invoice_number,
                   idclient,
                   client_name,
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
                   project_name,
                   idproject,
                   job_number,
                   invoice_date,
                   work_date,
                   work_state,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   cost_code,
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
                   idscheduleoccupation,
                   occupation,
                   idunionlocal,
                   union_name,
                   is_corp,
                   ideor_employee,
                   employee_name,
                   social_security,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   other_tax,
                   phw,
                   vacation,
                   vacation_paid,
                   holiday,
                   holiday_paid,
                   other2,
                   handling_fee,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone)
      SELECT     'Billing' AS record_type,
                 (CASE
                    WHEN @P_Aggregate_By = 'Invoice' THEN
                      CONVERT(VARCHAR, b.invoice_num)
                    WHEN @P_Aggregate_By = 'Job' THEN
                      b.proj_name
                    WHEN @P_Aggregate_By = 'Employee' THEN
                      CONVERT(VARCHAR, b.ideor_employee)
                    ELSE
                      CONVERT(VARCHAR, b.invoice_num)
                  END) AS aggregateby,
                 NULL AS idpay_card_gross,
                 b.idpay_card AS idpay_card,
                 b.idinvoice,
                 b.idtimecard_billing,
                 b.idtimecard_header,
                 NULL AS idtimecard_day,
                 b.idpay_sheet,
                 NULL AS idtc_fringe,
                 b.idinvoice_group,
                 b.idbatch,
                 b.invoice_num AS invoice_number,
                 b.idclient,
                 b.client_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk1_name IS NULL
                          OR Su_Tracking_Key_Set.tk1_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk1_name
                  END) AS TK1_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk2_name IS NULL
                          OR Su_Tracking_Key_Set.tk2_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk2_name
                  END) AS TK2_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk3_name IS NULL
                          OR Su_Tracking_Key_Set.tk3_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk3_name
                  END) AS TK3_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk4_name IS NULL
                          OR Su_Tracking_Key_Set.tk4_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk4_name
                  END) AS TK4_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk5_name IS NULL
                          OR Su_Tracking_Key_Set.tk5_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk5_name
                  END) AS TK5_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk6_name IS NULL
                          OR Su_Tracking_Key_Set.tk6_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk6_name
                  END) AS TK6_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk7_name IS NULL
                          OR Su_Tracking_Key_Set.tk7_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk7_name
                  END) AS TK7_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk8_name IS NULL
                          OR Su_Tracking_Key_Set.tk8_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk8_name
                  END) AS TK8_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk9_name IS NULL
                          OR Su_Tracking_Key_Set.tk9_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk9_name
                  END) AS TK9_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk10_name IS NULL
                          OR Su_Tracking_Key_Set.tk10_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk10_name
                  END) AS TK10_name,
                 b.proj_name AS project_name,
                 b.idproject,
                 b.job_number,
                 b.invoice_date,
                 b.work_date AS work_date,
                 b.work_state AS work_state,
                 NULL AS min_aggregateby_work_date,
                 NULL AS max_aggregateby_work_date,
                 NULL AS work_date_first,
                 NULL AS work_date_last,
                 (CASE
                    WHEN isnull((b.tk1_val), '') = '' THEN
                      ''
                    ELSE
                      b.tk1_val
                  END) + (CASE
                            WHEN isnull((b.tk2_val), '') = '' THEN
                              ''
                            ELSE
                              '|' + b.tk2_val
                          END) + (CASE
                                    WHEN isnull((b.tk3_val), '') = '' THEN
                                      ''
                                    ELSE
                                      '|' + b.tk3_val
                                  END) + (CASE
                                            WHEN isnull((b.tk4_val), '') = '' THEN
                                              ''
                                            ELSE
                                              '|' + b.tk4_val
                                          END) + (CASE
                                                    WHEN isnull((b.tk5_val), '') = '' THEN
                                                      ''
                                                    ELSE
                                                      '|' + b.tk5_val
                                                  END) + (CASE
                                                            WHEN isnull((b.tk6_val), '') = '' THEN
                                                              ''
                                                            ELSE
                                                              '|' + b.tk6_val
                                                          END) + (CASE
                                                                    WHEN isnull((b.tk7_val), '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      '|' + b.tk7_val
                                                                  END) + (CASE
                                                                            WHEN isnull((b.tk8_val), '') = '' THEN
                                                                              ''
                                                                            ELSE
                                                                              '|' + b.tk8_val
                                                                          END) + (CASE
                                                                                    WHEN isnull((b.tk9_val), '') = '' THEN
                                                                                      ''
                                                                                    ELSE
                                                                                      '|' + b.tk9_val
                                                                                  END) + (CASE
                                                                                            WHEN isnull((b.tk10_val), '') = '' THEN
                                                                                              ''
                                                                                            ELSE
                                                                                              '|' + b.tk10_val
                                                                                          END) AS cost_code,
                 isnull((b.tk1_val), '') AS tk1_val,
                 isnull((b.tk2_val), '') AS tk2_val,
                 isnull((b.tk3_val), '') AS tk3_val,
                 isnull((b.tk4_val), '') AS tk4_val,
                 isnull((b.tk5_val), '') AS tk5_val,
                 isnull((b.tk6_val), '') AS tk6_val,
                 isnull((b.tk7_val), '') AS tk7_val,
                 isnull((b.tk8_val), '') AS tk8_val,
                 isnull((b.tk9_val), '') AS tk9_val,
                 isnull((b.tk10_val), '') AS tk10_val,
                 --	b.occ_description AS occupation,
                 Hg_Schedule_Occupation.schedule_occupation_id as idscheduleoccupation,
                 --	hg_schedule_occupation.description AS occupation,
                 cc.cost_group_detail_description AS occupation,
                 --	b.union_description AS union_name,
                 Ax_Union_Local.union_local_id as idunionlocal,
                 --	ax_union_local.description AS union_name,
                 Ax_Union_Local.union_id AS union_name,
                 b.pay_card_is_corp AS is_corp,
                 b.ideor_employee AS ideor_employee,
                 b.eor_employee_last_name + ', '
                 + b.eor_employee_first_name + ' '
                 + b.eor_employee_middle_initial AS employee_name,
                 -- 	(CASE WHEN LENGTH(b.eor_employee_ssn)=9
                 -- 		THEN CONCAT(LEFT(b.eor_employee_ssn,3),'-',SUBSTRING(b.eor_employee_ssn,4,2),'-',RIGHT(b.eor_employee_ssn,4))
                 -- 		ELSE b.eor_employee_ssn END) AS social_security,
                 (CASE
                    WHEN LEN(b.eor_employee_ssn) = 9 THEN
                      'xxx-xx-' + RIGHT(b.eor_employee_ssn, 4)
                    ELSE
                      b.eor_employee_ssn
                  END) AS social_security,
                 NULL AS regular_unit,
                 NULL AS regular_amount,
                 NULL AS overtime_unit,
                 NULL AS overtime_amount,
                 NULL AS other_unit,
                 NULL AS other_unit,
                 NULL AS reimbursable_unit,
                 NULL AS reimbursable_amount,
                 b.er_fica AS fica,
                 b.er_medicare AS medicare,
                 b.er_futa AS fui,
                 b.er_suta AS sui,
                 b.wc_amount AS wc,
                 ((CASE
                     WHEN tax_type_is_employer = 1 THEN
                       b.tax_amount
                     ELSE
                       0
                   END) - b.er_fica - b.er_medicare - b.er_futa - b.er_suta) AS other_tax,
                 NULL AS phw,
                 NULL AS vacation,
                 NULL AS vacation_paid,
                 NULL AS holiday,
                 NULL AS holiday_paid,
                 --	(CASE WHEN b.line_type NOT IN ('T','W','F') THEN b.amount ELSE 0 END) AS other2,
                 (CASE
                    WHEN b.line_type NOT IN('T', 'W', 'F') THEN
                      b.amount
                    ELSE
                      0
                  END) + (CASE
                            WHEN Cc_Overhead_Type.overhead_type = 'other' THEN
                              b.fee_amount
                            ELSE
                              0
                          END) AS other2,
                 --	b.fee_amount AS handling_fee,
                 (CASE
                    WHEN Cc_Overhead_Type.overhead_type = 'other' THEN
                      0
                    ELSE
                      b.fee_amount
                  END) AS handling_fee,
                 isnull((cc.cat_type), '') AS ccattype,
                 cc.cat_type_description AS ccatdesc,
                 -- 	ISNULL(cc_cat_type.cat_type,'') AS ccattype,	
                 -- 	cc_cat_type.description AS ccatdesc,
                 b.job_number AS cpono,
                 isnull((Cl_Client_Prod_Job_Num.prod_job_num), '') AS ccustprdno,
                 isnull((Cl_Client_Prod_Job_Num.description), '') AS cprddesc,
                 --	cc.cost_code_description AS ccostdesc,
                 cc.cost_group_detail_description AS ccostdesc,
                 -- 	cc_cost_group_detail.description AS ccostdesc,
                 b.eor_loan_out_corp_name AS cempyco,
                 b.eor_loan_out_corp_fed_id AS cfedid,
                 b.office_process_center_name AS process_center_name,
                 b.office_addr_line_1 AS pc_addr_line_1,
                 b.office_addr_line_2 AS pc_addr_line_2,
                 b.office_addr_city AS pc_addr_city,
                 b.office_addr_state AS pc_addr_state,
                 b.office_addr_zip AS pc_addr_zip,
                 b.office_addr_country AS pc_country,
                 b.office_phone AS pc_phone
      FROM       #stt_billings b
      INNER JOIN [CapsPay].Tc_Timecard_Header ON Tc_Timecard_Header.timecard_header_id = b.idtimecard_header
                                       AND Tc_Timecard_Header.Is_Deleted = 0
      /*
         LEFT JOIN (SELECT idtimecard_header,
                           work_date,
                           MAX(idpay_card_gross) AS idpay_card_gross
                    FROM   #tworkingearnings
                    GROUP  BY
                     idtimecard_header,
                     work_date) tWorkingEarnings_filter ON tWorkingEarnings_filter.idtimecard_header = b.idtimecard_header
                                                           AND tWorkingEarnings_filter.work_date = b.work_date
         LEFT JOIN  #tworkingearningsclone ON #tworkingearningsclone.idpay_card_gross = tWorkingEarnings_filter.idpay_card_gross
      */
      JOIN       [CapsPay].Tc_Timecard_Billing_tax tcb ON b.idtimecard_billing = tcb.timecard_billing_tax_id
                                            AND tcb.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = b.idpay_sheet
                                 AND Ps_Pay_Sheet.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Eo_Eor_Employee_Address ON Eo_Eor_Employee_Address.eor_employee_address_id = Ps_Pay_Sheet.eor_employee_address_res_id
                                            AND Eo_Eor_Employee_Address.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cl_Client ON Cl_Client.client_id = b.idclient
                              AND Cl_Client.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cl_Project ON Cl_Project.project_id = b.idproject
                               AND Cl_Project.Is_Deleted = 0
      LEFT JOIN  (SELECT     Cc_Cost_Code.eor_id,
                             Cc_Cost_Code.cost_code_id,
                             Cc_Cost_Code.tk1_val,
                             Cc_Cost_Code.tk2_val,
                             Cc_Cost_Code.tk3_val,
                             Cc_Cost_Code.tk4_val,
                             Cc_Cost_Code.tk5_val,
                             Cc_Cost_Code.tk6_val,
                             Cc_Cost_Code.tk7_val,
                             Cc_Cost_Code.tk8_val,
                             Cc_Cost_Code.tk9_val,
                             Cc_Cost_Code.tk10_val,
                             Cc_Cost_Code.acct_type AS cost_code_acct_type,
                             Cc_Cost_Code.description AS cost_code_description,
                             Cc_Cost_Group_Detail.description AS cost_group_detail_description,
                             Cc_Cost_Group.cost_group_id,
                             Cc_Cost_Group.cost_group,
                             Cc_Cost_Group.description AS cost_group_description,
                             Cc_Cat_Type.cat_type_id,
                             Cc_Cat_Type.cat_type,
                             Cc_Cat_Type.description AS cat_type_description
                  FROM       #stt_billings2
                  INNER JOIN [CapsPay].Cc_Cost_Group ON #stt_Billings2.idcost_group = Cc_Cost_Group.cost_group_id
                                              AND #stt_Billings2.ideor = Cc_Cost_Group.eor_id
                  INNER JOIN [CapsPay].Cc_Cost_Group_Detail ON Cc_Cost_Group_Detail.cost_group_id = Cc_Cost_Group.cost_group_id
                                                     AND Cc_Cost_Group_Detail.Is_Deleted = 0
                                                     AND Cc_Cost_Group.Is_Deleted = 0
                  INNER JOIN [CapsPay].Cc_Cost_Code ON Cc_Cost_Code.cost_code_id = Cc_Cost_Group_Detail.cost_code_id
                                             AND Cc_Cost_Code.eor_id = Cc_Cost_Group.eor_id
                                             AND isnull((Cc_Cost_Code.tk1_val), '') = #stt_Billings2.tk1_val
                                             AND Cc_Cost_Code.Is_Deleted = 0
                                             AND Cc_Cost_Code.acct_type = Cc_Cost_Group.acct_type
                  INNER JOIN [CapsPay].Cc_Cat_Type ON Cc_Cat_Type.cat_type_id = Cc_Cost_Group_Detail.cat_type_id
                                            AND Cc_Cat_Type.eor_id = Cc_Cost_Group.eor_id
                                            AND Cc_Cat_Type.Is_Deleted = 0
                  WHERE      (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                               OR @P_Eor_Id = Cc_Cost_Group.eor_id)) cc ON cc.eor_id = b.ideor
                                                                      AND cc.cost_group_id = COALESCE(Cl_Client.cost_group_id, Cl_Project.cost_group_id)
                                                                      AND isnull((cc.tk1_val), '') = isnull((b.tk1_val), '')
      LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = b.idclient_prod_job_num
                                           AND Cl_Client_Prod_Job_Num.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(Cl_Project.tracking_key_set_id, Cl_Client.tracking_key_set_id)
                                        AND Su_Tracking_Key_Set.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Ax_Union_Local ON Ax_Union_Local.union_local_id = Tc_Timecard_Header.union_local_id
                                   AND Ax_Union_Local.Is_Deleted = 0
      -- LEFT JOIN  Hg_schedule_occupation ON Hg_schedule_occupation.idscheduleoccupation = #tworkingearningsclone.idscheduleoccupation
      LEFT JOIN  [CapsPay].Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = tcb.schedule_occupation_id
                                           AND Hg_Schedule_Occupation.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = b.idfee_type
                                AND Cf_Fee_Type.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cc_Overhead_Type ON Cc_Overhead_Type.overhead_type_id = Cf_Fee_Type.overhead_type_id
                                     AND Cc_Overhead_Type.Is_Deleted = 0
      WHERE      (@P_Work_State IS NULL
                   OR @P_Work_State = b.work_state)
                 AND (@P_Res_State IS NULL
                       OR @P_Res_State = Eo_Eor_Employee_Address.state)
                 AND (@P_CP_Job_From IS NULL
                       OR (Cl_Client_Prod_Job_Num.prod_job_num >= @P_CP_Job_From
                           AND Cl_Client_Prod_Job_Num.prod_job_num <= @P_CP_Job_to))






      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   invoice_number,
                   idclient,
                   client_name,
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
                   project_name,
                   idproject,
                   job_number,
                   invoice_date,
                   work_date,
                   work_state,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   cost_code,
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
                   idscheduleoccupation,
                   occupation,
                   idunionlocal,
                   union_name,
                   is_corp,
                   ideor_employee,
                   employee_name,
                   social_security,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   other_tax,
                   phw,
                   vacation,
                   vacation_paid,
                   holiday,
                   holiday_paid,
                   other2,
                   handling_fee,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone)
      SELECT     'Billing' AS record_type,
                 (CASE
                    WHEN @P_Aggregate_By = 'Invoice' THEN
                      CONVERT(VARCHAR, b.invoice_num)
                    WHEN @P_Aggregate_By = 'Job' THEN
                      b.proj_name
                    WHEN @P_Aggregate_By = 'Employee' THEN
                      CONVERT(VARCHAR, b.ideor_employee)
                    ELSE
                      CONVERT(VARCHAR, b.invoice_num)
                  END) AS aggregateby,
                 NULL AS idpay_card_gross,
                 b.idpay_card AS idpay_card,
                 b.idinvoice,
                 b.idtimecard_billing,
                 b.idtimecard_header,
                 NULL AS idtimecard_day,
                 b.idpay_sheet,
                 NULL AS idtc_fringe,
                 b.idinvoice_group,
                 b.idbatch,
                 b.invoice_num AS invoice_number,
                 b.idclient,
                 b.client_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk1_name IS NULL
                          OR Su_Tracking_Key_Set.tk1_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk1_name
                  END) AS TK1_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk2_name IS NULL
                          OR Su_Tracking_Key_Set.tk2_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk2_name
                  END) AS TK2_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk3_name IS NULL
                          OR Su_Tracking_Key_Set.tk3_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk3_name
                  END) AS TK3_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk4_name IS NULL
                          OR Su_Tracking_Key_Set.tk4_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk4_name
                  END) AS TK4_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk5_name IS NULL
                          OR Su_Tracking_Key_Set.tk5_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk5_name
                  END) AS TK5_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk6_name IS NULL
                          OR Su_Tracking_Key_Set.tk6_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk6_name
                  END) AS TK6_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk7_name IS NULL
                          OR Su_Tracking_Key_Set.tk7_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk7_name
                  END) AS TK7_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk8_name IS NULL
                          OR Su_Tracking_Key_Set.tk8_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk8_name
                  END) AS TK8_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk9_name IS NULL
                          OR Su_Tracking_Key_Set.tk9_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk9_name
                  END) AS TK9_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk10_name IS NULL
                          OR Su_Tracking_Key_Set.tk10_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk10_name
                  END) AS TK10_name,
                 b.proj_name AS project_name,
                 b.idproject,
                 b.job_number,
                 b.invoice_date,
                 b.work_date AS work_date,
                 b.work_state AS work_state,
                 NULL AS min_aggregateby_work_date,
                 NULL AS max_aggregateby_work_date,
                 NULL AS work_date_first,
                 NULL AS work_date_last,
                 (CASE
                    WHEN isnull((b.tk1_val), '') = '' THEN
                      ''
                    ELSE
                      b.tk1_val
                  END) + (CASE
                            WHEN isnull((b.tk2_val), '') = '' THEN
                              ''
                            ELSE
                              '|' + b.tk2_val
                          END) + (CASE
                                    WHEN isnull((b.tk3_val), '') = '' THEN
                                      ''
                                    ELSE
                                      '|' + b.tk3_val
                                  END) + (CASE
                                            WHEN isnull((b.tk4_val), '') = '' THEN
                                              ''
                                            ELSE
                                              '|' + b.tk4_val
                                          END) + (CASE
                                                    WHEN isnull((b.tk5_val), '') = '' THEN
                                                      ''
                                                    ELSE
                                                      '|' + b.tk5_val
                                                  END) + (CASE
                                                            WHEN isnull((b.tk6_val), '') = '' THEN
                                                              ''
                                                            ELSE
                                                              '|' + b.tk6_val
                                                          END) + (CASE
                                                                    WHEN isnull((b.tk7_val), '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      '|' + b.tk7_val
                                                                  END) + (CASE
                                                                            WHEN isnull((b.tk8_val), '') = '' THEN
                                                                              ''
                                                                            ELSE
                                                                              '|' + b.tk8_val
                                                                          END) + (CASE
                                                                                    WHEN isnull((b.tk9_val), '') = '' THEN
                                                                                      ''
                                                                                    ELSE
                                                                                      '|' + b.tk9_val
                                                                                  END) + (CASE
                                                                                            WHEN isnull((b.tk10_val), '') = '' THEN
                                                                                              ''
                                                                                            ELSE
                                                                                              '|' + b.tk10_val
                                                                                          END) AS cost_code,
                 isnull((b.tk1_val), '') AS tk1_val,
                 isnull((b.tk2_val), '') AS tk2_val,
                 isnull((b.tk3_val), '') AS tk3_val,
                 isnull((b.tk4_val), '') AS tk4_val,
                 isnull((b.tk5_val), '') AS tk5_val,
                 isnull((b.tk6_val), '') AS tk6_val,
                 isnull((b.tk7_val), '') AS tk7_val,
                 isnull((b.tk8_val), '') AS tk8_val,
                 isnull((b.tk9_val), '') AS tk9_val,
                 isnull((b.tk10_val), '') AS tk10_val,
                 --	b.occ_description AS occupation,
                 Hg_Schedule_Occupation.schedule_occupation_id as idscheduleoccupation,
                 --	hg_schedule_occupation.description AS occupation,
                 cc.cost_group_detail_description AS occupation,
                 --	b.union_description AS union_name,
                 Ax_Union_Local.union_local_id as idunionlocal,
                 --	ax_union_local.description AS union_name,
                 Ax_Union_Local.union_id AS union_name,
                 b.pay_card_is_corp AS is_corp,
                 b.ideor_employee AS ideor_employee,
                 b.eor_employee_last_name + ', '
                 + b.eor_employee_first_name + ' '
                 + b.eor_employee_middle_initial AS employee_name,
                 -- 	(CASE WHEN LENGTH(b.eor_employee_ssn)=9
                 -- 		THEN CONCAT(LEFT(b.eor_employee_ssn,3),'-',SUBSTRING(b.eor_employee_ssn,4,2),'-',RIGHT(b.eor_employee_ssn,4))
                 -- 		ELSE b.eor_employee_ssn END) AS social_security,
                 (CASE
                    WHEN LEN(b.eor_employee_ssn) = 9 THEN
                      'xxx-xx-' + RIGHT(b.eor_employee_ssn, 4)
                    ELSE
                      b.eor_employee_ssn
                  END) AS social_security,
                 NULL AS regular_unit,
                 NULL AS regular_amount,
                 NULL AS overtime_unit,
                 NULL AS overtime_amount,
                 NULL AS other_unit,
                 NULL AS other_unit,
                 NULL AS reimbursable_unit,
                 NULL AS reimbursable_amount,
                 b.er_fica AS fica,
                 b.er_medicare AS medicare,
                 b.er_futa AS fui,
                 b.er_suta AS sui,
                 b.wc_amount AS wc,
                 ((CASE
                     WHEN tax_type_is_employer = 1 THEN
                       b.tax_amount
                     ELSE
                       0
                   END) - b.er_fica - b.er_medicare - b.er_futa - b.er_suta) AS other_tax,
                 NULL AS phw,
                 NULL AS vacation,
                 NULL AS vacation_paid,
                 NULL AS holiday,
                 NULL AS holiday_paid,
                 --	(CASE WHEN b.line_type NOT IN ('T','W','F') THEN b.amount ELSE 0 END) AS other2,
                 (CASE
                    WHEN b.line_type NOT IN('T', 'W', 'F') THEN
                      b.amount
                    ELSE
                      0
                  END) + (CASE
                            WHEN Cc_Overhead_Type.overhead_type = 'other' THEN
                              b.fee_amount
                            ELSE
                              0
                          END) AS other2,
                 --	b.fee_amount AS handling_fee,
                 (CASE
                    WHEN Cc_Overhead_Type.overhead_type = 'other' THEN
                      0
                    ELSE
                      b.fee_amount
                  END) AS handling_fee,
                 isnull((cc.cat_type), '') AS ccattype,
                 cc.cat_type_description AS ccatdesc,
                 -- 	ISNULL(cc_cat_type.cat_type,'') AS ccattype,	
                 -- 	cc_cat_type.description AS ccatdesc,
                 b.job_number AS cpono,
                 isnull((Cl_Client_Prod_Job_Num.prod_job_num), '') AS ccustprdno,
                 isnull((Cl_Client_Prod_Job_Num.description), '') AS cprddesc,
                 --	cc.cost_code_description AS ccostdesc,
                 cc.cost_group_detail_description AS ccostdesc,
                 -- 	cc_cost_group_detail.description AS ccostdesc,
                 b.eor_loan_out_corp_name AS cempyco,
                 b.eor_loan_out_corp_fed_id AS cfedid,
                 b.office_process_center_name AS process_center_name,
                 b.office_addr_line_1 AS pc_addr_line_1,
                 b.office_addr_line_2 AS pc_addr_line_2,
                 b.office_addr_city AS pc_addr_city,
                 b.office_addr_state AS pc_addr_state,
                 b.office_addr_zip AS pc_addr_zip,
                 b.office_addr_country AS pc_country,
                 b.office_phone AS pc_phone
      FROM       #stt_billings b
      INNER JOIN [CapsPay].Tc_Timecard_Header ON Tc_Timecard_Header.timecard_header_id = b.idtimecard_header
                                       AND Tc_Timecard_Header.Is_Deleted = 0
      /*
         LEFT JOIN (SELECT idtimecard_header,
                           work_date,
                           MAX(idpay_card_gross) AS idpay_card_gross
                    FROM   #tworkingearnings
                    GROUP  BY
                     idtimecard_header,
                     work_date) tWorkingEarnings_filter ON tWorkingEarnings_filter.idtimecard_header = b.idtimecard_header
                                                           AND tWorkingEarnings_filter.work_date = b.work_date
         LEFT JOIN  #tworkingearningsclone ON #tworkingearningsclone.idpay_card_gross = tWorkingEarnings_filter.idpay_card_gross
      */
      JOIN       [CapsPay].Tc_Timecard_Billing_fee tcb ON b.idtimecard_billing = tcb.timecard_billing_fee_id
                                            AND tcb.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = b.idpay_sheet
                                 AND Ps_Pay_Sheet.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Eo_Eor_Employee_Address ON Eo_Eor_Employee_Address.eor_employee_address_id = Ps_Pay_Sheet.eor_employee_address_res_id
                                            AND Eo_Eor_Employee_Address.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cl_Client ON Cl_Client.client_id = b.idclient
                              AND Cl_Client.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cl_Project ON Cl_Project.project_id = b.idproject
                               AND Cl_Project.Is_Deleted = 0
      LEFT JOIN  (SELECT     Cc_Cost_Code.eor_id,
                             Cc_Cost_Code.cost_code_id,
                             Cc_Cost_Code.tk1_val,
                             Cc_Cost_Code.tk2_val,
                             Cc_Cost_Code.tk3_val,
                             Cc_Cost_Code.tk4_val,
                             Cc_Cost_Code.tk5_val,
                             Cc_Cost_Code.tk6_val,
                             Cc_Cost_Code.tk7_val,
                             Cc_Cost_Code.tk8_val,
                             Cc_Cost_Code.tk9_val,
                             Cc_Cost_Code.tk10_val,
                             Cc_Cost_Code.acct_type AS cost_code_acct_type,
                             Cc_Cost_Code.description AS cost_code_description,
                             Cc_Cost_Group_Detail.description AS cost_group_detail_description,
                             Cc_Cost_Group.cost_group_id,
                             Cc_Cost_Group.cost_group,
                             Cc_Cost_Group.description AS cost_group_description,
                             Cc_Cat_Type.cat_type_id,
                             Cc_Cat_Type.cat_type,
                             Cc_Cat_Type.description AS cat_type_description
                  FROM       #stt_billings2
                  INNER JOIN [CapsPay].Cc_Cost_Group ON #stt_Billings2.idcost_group = Cc_Cost_Group.cost_group_id
                                              AND #stt_Billings2.ideor = Cc_Cost_Group.eor_id
                  INNER JOIN [CapsPay].Cc_Cost_Group_Detail ON Cc_Cost_Group_Detail.cost_group_id = Cc_Cost_Group.cost_group_id
                                                     AND Cc_Cost_Group_Detail.Is_Deleted = 0
                                                     AND Cc_Cost_Group.Is_Deleted = 0
                  INNER JOIN [CapsPay].Cc_Cost_Code ON Cc_Cost_Code.cost_code_id = Cc_Cost_Group_Detail.cost_code_id
                                             AND Cc_Cost_Code.eor_id = Cc_Cost_Group.eor_id
                                             AND isnull((Cc_Cost_Code.tk1_val), '') = #stt_Billings2.tk1_val
                                             AND Cc_Cost_Code.Is_Deleted = 0
                                             AND Cc_Cost_Code.acct_type = Cc_Cost_Group.acct_type
                  INNER JOIN [CapsPay].Cc_Cat_Type ON Cc_Cat_Type.cat_type_id = Cc_Cost_Group_Detail.cat_type_id
                                            AND Cc_Cat_Type.eor_id = Cc_Cost_Group.eor_id
                                            AND Cc_Cat_Type.Is_Deleted = 0
                  WHERE      (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                               OR @P_Eor_Id = Cc_Cost_Group.eor_id)) cc ON cc.eor_id = b.ideor
                                                                      AND cc.cost_group_id = COALESCE(Cl_Client.cost_group_id, Cl_Project.cost_group_id)
                                                                      AND isnull((cc.tk1_val), '') = isnull((b.tk1_val), '')
      LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = b.idclient_prod_job_num
                                           AND Cl_Client_Prod_Job_Num.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(Cl_Project.tracking_key_set_id, Cl_Client.tracking_key_set_id)
                                        AND Su_Tracking_Key_Set.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Ax_Union_Local ON Ax_Union_Local.union_local_id = Tc_Timecard_Header.union_local_id
                                   AND Ax_Union_Local.Is_Deleted = 0
      -- LEFT JOIN  Hg_schedule_occupation ON Hg_schedule_occupation.idscheduleoccupation = #tworkingearningsclone.idscheduleoccupation
      LEFT JOIN  [CapsPay].Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = tcb.schedule_occupation_id
                                           AND Hg_Schedule_Occupation.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = b.idfee_type
                                AND Cf_Fee_Type.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cc_Overhead_Type ON Cc_Overhead_Type.overhead_type_id = Cf_Fee_Type.overhead_type_id
                                     AND Cc_Overhead_Type.Is_Deleted = 0
      WHERE      (@P_Work_State IS NULL
                   OR @P_Work_State = b.work_state)
                 AND (@P_Res_State IS NULL
                       OR @P_Res_State = Eo_Eor_Employee_Address.state)
                 AND (@P_CP_Job_From IS NULL
                       OR (Cl_Client_Prod_Job_Num.prod_job_num >= @P_CP_Job_From
                           AND Cl_Client_Prod_Job_Num.prod_job_num <= @P_CP_Job_to))




      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   invoice_number,
                   idclient,
                   client_name,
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
                   project_name,
                   idproject,
                   job_number,
                   invoice_date,
                   work_date,
                   work_state,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   cost_code,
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
                   idscheduleoccupation,
                   occupation,
                   idunionlocal,
                   union_name,
                   is_corp,
                   ideor_employee,
                   employee_name,
                   social_security,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   other_tax,
                   phw,
                   vacation,
                   vacation_paid,
                   holiday,
                   holiday_paid,
                   other2,
                   handling_fee,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone)
      SELECT     'Billing' AS record_type,
                 (CASE
                    WHEN @P_Aggregate_By = 'Invoice' THEN
                      CONVERT(VARCHAR, b.invoice_num)
                    WHEN @P_Aggregate_By = 'Job' THEN
                      b.proj_name
                    WHEN @P_Aggregate_By = 'Employee' THEN
                      CONVERT(VARCHAR, b.ideor_employee)
                    ELSE
                      CONVERT(VARCHAR, b.invoice_num)
                  END) AS aggregateby,
                 NULL AS idpay_card_gross,
                 b.idpay_card AS idpay_card,
                 b.idinvoice,
                 b.idtimecard_billing,
                 b.idtimecard_header,
                 NULL AS idtimecard_day,
                 b.idpay_sheet,
                 NULL AS idtc_fringe,
                 b.idinvoice_group,
                 b.idbatch,
                 b.invoice_num AS invoice_number,
                 b.idclient,
                 b.client_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk1_name IS NULL
                          OR Su_Tracking_Key_Set.tk1_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk1_name
                  END) AS TK1_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk2_name IS NULL
                          OR Su_Tracking_Key_Set.tk2_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk2_name
                  END) AS TK2_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk3_name IS NULL
                          OR Su_Tracking_Key_Set.tk3_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk3_name
                  END) AS TK3_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk4_name IS NULL
                          OR Su_Tracking_Key_Set.tk4_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk4_name
                  END) AS TK4_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk5_name IS NULL
                          OR Su_Tracking_Key_Set.tk5_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk5_name
                  END) AS TK5_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk6_name IS NULL
                          OR Su_Tracking_Key_Set.tk6_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk6_name
                  END) AS TK6_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk7_name IS NULL
                          OR Su_Tracking_Key_Set.tk7_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk7_name
                  END) AS TK7_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk8_name IS NULL
                          OR Su_Tracking_Key_Set.tk8_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk8_name
                  END) AS TK8_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk9_name IS NULL
                          OR Su_Tracking_Key_Set.tk9_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk9_name
                  END) AS TK9_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk10_name IS NULL
                          OR Su_Tracking_Key_Set.tk10_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk10_name
                  END) AS TK10_name,
                 b.proj_name AS project_name,
                 b.idproject,
                 b.job_number,
                 b.invoice_date,
                 b.work_date AS work_date,
                 b.work_state AS work_state,
                 NULL AS min_aggregateby_work_date,
                 NULL AS max_aggregateby_work_date,
                 NULL AS work_date_first,
                 NULL AS work_date_last,
                 (CASE
                    WHEN isnull((b.tk1_val), '') = '' THEN
                      ''
                    ELSE
                      b.tk1_val
                  END) + (CASE
                            WHEN isnull((b.tk2_val), '') = '' THEN
                              ''
                            ELSE
                              '|' + b.tk2_val
                          END) + (CASE
                                    WHEN isnull((b.tk3_val), '') = '' THEN
                                      ''
                                    ELSE
                                      '|' + b.tk3_val
                                  END) + (CASE
                                            WHEN isnull((b.tk4_val), '') = '' THEN
                                              ''
                                            ELSE
                                              '|' + b.tk4_val
                                          END) + (CASE
                                                    WHEN isnull((b.tk5_val), '') = '' THEN
                                                      ''
                                                    ELSE
                                                      '|' + b.tk5_val
                                                  END) + (CASE
                                                            WHEN isnull((b.tk6_val), '') = '' THEN
                                                              ''
                                                            ELSE
                                                              '|' + b.tk6_val
                                                          END) + (CASE
                                                                    WHEN isnull((b.tk7_val), '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      '|' + b.tk7_val
                                                                  END) + (CASE
                                                                            WHEN isnull((b.tk8_val), '') = '' THEN
                                                                              ''
                                                                            ELSE
                                                                              '|' + b.tk8_val
                                                                          END) + (CASE
                                                                                    WHEN isnull((b.tk9_val), '') = '' THEN
                                                                                      ''
                                                                                    ELSE
                                                                                      '|' + b.tk9_val
                                                                                  END) + (CASE
                                                                                            WHEN isnull((b.tk10_val), '') = '' THEN
                                                                                              ''
                                                                                            ELSE
                                                                                              '|' + b.tk10_val
                                                                                          END) AS cost_code,
                 isnull((b.tk1_val), '') AS tk1_val,
                 isnull((b.tk2_val), '') AS tk2_val,
                 isnull((b.tk3_val), '') AS tk3_val,
                 isnull((b.tk4_val), '') AS tk4_val,
                 isnull((b.tk5_val), '') AS tk5_val,
                 isnull((b.tk6_val), '') AS tk6_val,
                 isnull((b.tk7_val), '') AS tk7_val,
                 isnull((b.tk8_val), '') AS tk8_val,
                 isnull((b.tk9_val), '') AS tk9_val,
                 isnull((b.tk10_val), '') AS tk10_val,
                 --	b.occ_description AS occupation,
                 Hg_Schedule_Occupation.schedule_occupation_id as idscheduleoccupation,
                 --	hg_schedule_occupation.description AS occupation,
                 cc.cost_group_detail_description AS occupation,
                 --	b.union_description AS union_name,
                 Ax_Union_Local.union_local_id as idunionlocal,
                 --	ax_union_local.description AS union_name,
                 Ax_Union_Local.union_id AS union_name,
                 b.pay_card_is_corp AS is_corp,
                 b.ideor_employee AS ideor_employee,
                 b.eor_employee_last_name + ', '
                 + b.eor_employee_first_name + ' '
                 + b.eor_employee_middle_initial AS employee_name,
                 -- 	(CASE WHEN LENGTH(b.eor_employee_ssn)=9
                 -- 		THEN CONCAT(LEFT(b.eor_employee_ssn,3),'-',SUBSTRING(b.eor_employee_ssn,4,2),'-',RIGHT(b.eor_employee_ssn,4))
                 -- 		ELSE b.eor_employee_ssn END) AS social_security,
                 (CASE
                    WHEN LEN(b.eor_employee_ssn) = 9 THEN
                      'xxx-xx-' + RIGHT(b.eor_employee_ssn, 4)
                    ELSE
                      b.eor_employee_ssn
                  END) AS social_security,
                 NULL AS regular_unit,
                 NULL AS regular_amount,
                 NULL AS overtime_unit,
                 NULL AS overtime_amount,
                 NULL AS other_unit,
                 NULL AS other_unit,
                 NULL AS reimbursable_unit,
                 NULL AS reimbursable_amount,
                 b.er_fica AS fica,
                 b.er_medicare AS medicare,
                 b.er_futa AS fui,
                 b.er_suta AS sui,
                 b.wc_amount AS wc,
                 ((CASE
                     WHEN tax_type_is_employer = 1 THEN
                       b.tax_amount
                     ELSE
                       0
                   END) - b.er_fica - b.er_medicare - b.er_futa - b.er_suta) AS other_tax,
                 NULL AS phw,
                 NULL AS vacation,
                 NULL AS vacation_paid,
                 NULL AS holiday,
                 NULL AS holiday_paid,
                 --	(CASE WHEN b.line_type NOT IN ('T','W','F') THEN b.amount ELSE 0 END) AS other2,
                 (CASE
                    WHEN b.line_type NOT IN('T', 'W', 'F') THEN
                      b.amount
                    ELSE
                      0
                  END) + (CASE
                            WHEN Cc_Overhead_Type.overhead_type = 'other' THEN
                              b.fee_amount
                            ELSE
                              0
                          END) AS other2,
                 --	b.fee_amount AS handling_fee,
                 (CASE
                    WHEN Cc_Overhead_Type.overhead_type = 'other' THEN
                      0
                    ELSE
                      b.fee_amount
                  END) AS handling_fee,
                 isnull((cc.cat_type), '') AS ccattype,
                 cc.cat_type_description AS ccatdesc,
                 -- 	ISNULL(cc_cat_type.cat_type,'') AS ccattype,	
                 -- 	cc_cat_type.description AS ccatdesc,
                 b.job_number AS cpono,
                 isnull((Cl_Client_Prod_Job_Num.prod_job_num), '') AS ccustprdno,
                 isnull((Cl_Client_Prod_Job_Num.description), '') AS cprddesc,
                 --	cc.cost_code_description AS ccostdesc,
                 cc.cost_group_detail_description AS ccostdesc,
                 -- 	cc_cost_group_detail.description AS ccostdesc,
                 b.eor_loan_out_corp_name AS cempyco,
                 b.eor_loan_out_corp_fed_id AS cfedid,
                 b.office_process_center_name AS process_center_name,
                 b.office_addr_line_1 AS pc_addr_line_1,
                 b.office_addr_line_2 AS pc_addr_line_2,
                 b.office_addr_city AS pc_addr_city,
                 b.office_addr_state AS pc_addr_state,
                 b.office_addr_zip AS pc_addr_zip,
                 b.office_addr_country AS pc_country,
                 b.office_phone AS pc_phone
      FROM       #stt_billings b
      INNER JOIN [CapsPay].Tc_Timecard_Header ON Tc_Timecard_Header.timecard_header_id = b.idtimecard_header
                                       AND Tc_Timecard_Header.Is_Deleted = 0
      /*
         LEFT JOIN (SELECT idtimecard_header,
                           work_date,
                           MAX(idpay_card_gross) AS idpay_card_gross
                    FROM   #tworkingearnings
                    GROUP  BY
                     idtimecard_header,
                     work_date) tWorkingEarnings_filter ON tWorkingEarnings_filter.idtimecard_header = b.idtimecard_header
                                                           AND tWorkingEarnings_filter.work_date = b.work_date
         LEFT JOIN  #tworkingearningsclone ON #tworkingearningsclone.idpay_card_gross = tWorkingEarnings_filter.idpay_card_gross
      */
      JOIN       [CapsPay].Tc_Timecard_Billing_workers_comp tcb ON b.idtimecard_billing = tcb.timecard_billing_workers_comp_id
                                            AND tcb.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = b.idpay_sheet
                                 AND Ps_Pay_Sheet.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Eo_Eor_Employee_Address ON Eo_Eor_Employee_Address.eor_employee_address_id = Ps_Pay_Sheet.eor_employee_address_res_id
                                            AND Eo_Eor_Employee_Address.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cl_Client ON Cl_Client.client_id = b.idclient
                              AND Cl_Client.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cl_Project ON Cl_Project.project_id = b.idproject
                               AND Cl_Project.Is_Deleted = 0
      LEFT JOIN  (SELECT     Cc_Cost_Code.eor_id,
                             Cc_Cost_Code.cost_code_id,
                             Cc_Cost_Code.tk1_val,
                             Cc_Cost_Code.tk2_val,
                             Cc_Cost_Code.tk3_val,
                             Cc_Cost_Code.tk4_val,
                             Cc_Cost_Code.tk5_val,
                             Cc_Cost_Code.tk6_val,
                             Cc_Cost_Code.tk7_val,
                             Cc_Cost_Code.tk8_val,
                             Cc_Cost_Code.tk9_val,
                             Cc_Cost_Code.tk10_val,
                             Cc_Cost_Code.acct_type AS cost_code_acct_type,
                             Cc_Cost_Code.description AS cost_code_description,
                             Cc_Cost_Group_Detail.description AS cost_group_detail_description,
                             Cc_Cost_Group.cost_group_id,
                             Cc_Cost_Group.cost_group,
                             Cc_Cost_Group.description AS cost_group_description,
                             Cc_Cat_Type.cat_type_id,
                             Cc_Cat_Type.cat_type,
                             Cc_Cat_Type.description AS cat_type_description
                  FROM       #stt_billings2
                  INNER JOIN [CapsPay].Cc_Cost_Group ON #stt_Billings2.idcost_group = Cc_Cost_Group.cost_group_id
                                              AND #stt_Billings2.ideor = Cc_Cost_Group.eor_id
                  INNER JOIN [CapsPay].Cc_Cost_Group_Detail ON Cc_Cost_Group_Detail.cost_group_id = Cc_Cost_Group.cost_group_id
                                                     AND Cc_Cost_Group_Detail.Is_Deleted = 0
                                                     AND Cc_Cost_Group.Is_Deleted = 0
                  INNER JOIN [CapsPay].Cc_Cost_Code ON Cc_Cost_Code.cost_code_id = Cc_Cost_Group_Detail.cost_code_id
                                             AND Cc_Cost_Code.eor_id = Cc_Cost_Group.eor_id
                                             AND isnull((Cc_Cost_Code.tk1_val), '') = #stt_Billings2.tk1_val
                                             AND Cc_Cost_Code.Is_Deleted = 0
                                             AND Cc_Cost_Code.acct_type = Cc_Cost_Group.acct_type
                  INNER JOIN [CapsPay].Cc_Cat_Type ON Cc_Cat_Type.cat_type_id = Cc_Cost_Group_Detail.cat_type_id
                                            AND Cc_Cat_Type.eor_id = Cc_Cost_Group.eor_id
                                            AND Cc_Cat_Type.Is_Deleted = 0
                  WHERE      (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                               OR @P_Eor_Id = Cc_Cost_Group.eor_id)) cc ON cc.eor_id = b.ideor
                                                                      AND cc.cost_group_id = COALESCE(Cl_Client.cost_group_id, Cl_Project.cost_group_id)
                                                                      AND isnull((cc.tk1_val), '') = isnull((b.tk1_val), '')
      LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = b.idclient_prod_job_num
                                           AND Cl_Client_Prod_Job_Num.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(Cl_Project.tracking_key_set_id, Cl_Client.tracking_key_set_id)
                                        AND Su_Tracking_Key_Set.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Ax_Union_Local ON Ax_Union_Local.union_local_id = Tc_Timecard_Header.union_local_id
                                   AND Ax_Union_Local.Is_Deleted = 0
      -- LEFT JOIN  Hg_schedule_occupation ON Hg_schedule_occupation.idscheduleoccupation = #tworkingearningsclone.idscheduleoccupation
      LEFT JOIN  [CapsPay].Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = tcb.schedule_occupation_id
                                           AND Hg_Schedule_Occupation.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = b.idfee_type
                                AND Cf_Fee_Type.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cc_Overhead_Type ON Cc_Overhead_Type.overhead_type_id = Cf_Fee_Type.overhead_type_id
                                     AND Cc_Overhead_Type.Is_Deleted = 0
      WHERE      (@P_Work_State IS NULL
                   OR @P_Work_State = b.work_state)
                 AND (@P_Res_State IS NULL
                       OR @P_Res_State = Eo_Eor_Employee_Address.state)
                 AND (@P_CP_Job_From IS NULL
                       OR (Cl_Client_Prod_Job_Num.prod_job_num >= @P_CP_Job_From
                           AND Cl_Client_Prod_Job_Num.prod_job_num <= @P_CP_Job_to))


      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   invoice_number,
                   idclient,
                   client_name,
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
                   project_name,
                   idproject,
                   job_number,
                   invoice_date,
                   work_date,
                   work_state,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   cost_code,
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
                   idscheduleoccupation,
                   occupation,
                   idunionlocal,
                   union_name,
                   is_corp,
                   ideor_employee,
                   employee_name,
                   social_security,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   other_tax,
                   phw,
                   vacation,
                   vacation_paid,
                   holiday,
                   holiday_paid,
                   other2,
                   handling_fee,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone)
      SELECT     'Billing' AS record_type,
                 (CASE
                    WHEN @P_Aggregate_By = 'Invoice' THEN
                      CONVERT(VARCHAR, b.invoice_num)
                    WHEN @P_Aggregate_By = 'Job' THEN
                      b.proj_name
                    WHEN @P_Aggregate_By = 'Employee' THEN
                      CONVERT(VARCHAR, b.ideor_employee)
                    ELSE
                      CONVERT(VARCHAR, b.invoice_num)
                  END) AS aggregateby,
                 NULL AS idpay_card_gross,
                 b.idpay_card AS idpay_card,
                 b.idinvoice,
                 b.idtimecard_billing,
                 b.idtimecard_header,
                 NULL AS idtimecard_day,
                 b.idpay_sheet,
                 NULL AS idtc_fringe,
                 b.idinvoice_group,
                 b.idbatch,
                 b.invoice_num AS invoice_number,
                 b.idclient,
                 b.client_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk1_name IS NULL
                          OR Su_Tracking_Key_Set.tk1_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk1_name
                  END) AS TK1_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk2_name IS NULL
                          OR Su_Tracking_Key_Set.tk2_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk2_name
                  END) AS TK2_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk3_name IS NULL
                          OR Su_Tracking_Key_Set.tk3_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk3_name
                  END) AS TK3_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk4_name IS NULL
                          OR Su_Tracking_Key_Set.tk4_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk4_name
                  END) AS TK4_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk5_name IS NULL
                          OR Su_Tracking_Key_Set.tk5_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk5_name
                  END) AS TK5_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk6_name IS NULL
                          OR Su_Tracking_Key_Set.tk6_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk6_name
                  END) AS TK6_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk7_name IS NULL
                          OR Su_Tracking_Key_Set.tk7_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk7_name
                  END) AS TK7_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk8_name IS NULL
                          OR Su_Tracking_Key_Set.tk8_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk8_name
                  END) AS TK8_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk9_name IS NULL
                          OR Su_Tracking_Key_Set.tk9_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk9_name
                  END) AS TK9_name,
                 (CASE
                    WHEN Su_Tracking_Key_Set.tk10_name IS NULL
                          OR Su_Tracking_Key_Set.tk10_name = '' THEN
                      ''
                    ELSE
                      Su_Tracking_Key_Set.tk10_name
                  END) AS TK10_name,
                 b.proj_name AS project_name,
                 b.idproject,
                 b.job_number,
                 b.invoice_date,
                 b.work_date AS work_date,
                 b.work_state AS work_state,
                 NULL AS min_aggregateby_work_date,
                 NULL AS max_aggregateby_work_date,
                 NULL AS work_date_first,
                 NULL AS work_date_last,
                 (CASE
                    WHEN isnull((b.tk1_val), '') = '' THEN
                      ''
                    ELSE
                      b.tk1_val
                  END) + (CASE
                            WHEN isnull((b.tk2_val), '') = '' THEN
                              ''
                            ELSE
                              '|' + b.tk2_val
                          END) + (CASE
                                    WHEN isnull((b.tk3_val), '') = '' THEN
                                      ''
                                    ELSE
                                      '|' + b.tk3_val
                                  END) + (CASE
                                            WHEN isnull((b.tk4_val), '') = '' THEN
                                              ''
                                            ELSE
                                              '|' + b.tk4_val
                                          END) + (CASE
                                                    WHEN isnull((b.tk5_val), '') = '' THEN
                                                      ''
                                                    ELSE
                                                      '|' + b.tk5_val
                                                  END) + (CASE
                                                            WHEN isnull((b.tk6_val), '') = '' THEN
                                                              ''
                                                            ELSE
                                                              '|' + b.tk6_val
                                                          END) + (CASE
                                                                    WHEN isnull((b.tk7_val), '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      '|' + b.tk7_val
                                                                  END) + (CASE
                                                                            WHEN isnull((b.tk8_val), '') = '' THEN
                                                                              ''
                                                                            ELSE
                                                                              '|' + b.tk8_val
                                                                          END) + (CASE
                                                                                    WHEN isnull((b.tk9_val), '') = '' THEN
                                                                                      ''
                                                                                    ELSE
                                                                                      '|' + b.tk9_val
                                                                                  END) + (CASE
                                                                                            WHEN isnull((b.tk10_val), '') = '' THEN
                                                                                              ''
                                                                                            ELSE
                                                                                              '|' + b.tk10_val
                                                                                          END) AS cost_code,
                 isnull((b.tk1_val), '') AS tk1_val,
                 isnull((b.tk2_val), '') AS tk2_val,
                 isnull((b.tk3_val), '') AS tk3_val,
                 isnull((b.tk4_val), '') AS tk4_val,
                 isnull((b.tk5_val), '') AS tk5_val,
                 isnull((b.tk6_val), '') AS tk6_val,
                 isnull((b.tk7_val), '') AS tk7_val,
                 isnull((b.tk8_val), '') AS tk8_val,
                 isnull((b.tk9_val), '') AS tk9_val,
                 isnull((b.tk10_val), '') AS tk10_val,
                 --	b.occ_description AS occupation,
                 Hg_Schedule_Occupation.schedule_occupation_id as idscheduleoccupation,
                 --	hg_schedule_occupation.description AS occupation,
                 cc.cost_group_detail_description AS occupation,
                 --	b.union_description AS union_name,
                 Ax_Union_Local.union_local_id as idunionlocal,
                 --	ax_union_local.description AS union_name,
                 Ax_Union_Local.union_id AS union_name,
                 b.pay_card_is_corp AS is_corp,
                 b.ideor_employee AS ideor_employee,
                 b.eor_employee_last_name + ', '
                 + b.eor_employee_first_name + ' '
                 + b.eor_employee_middle_initial AS employee_name,
                 -- 	(CASE WHEN LENGTH(b.eor_employee_ssn)=9
                 -- 		THEN CONCAT(LEFT(b.eor_employee_ssn,3),'-',SUBSTRING(b.eor_employee_ssn,4,2),'-',RIGHT(b.eor_employee_ssn,4))
                 -- 		ELSE b.eor_employee_ssn END) AS social_security,
                 (CASE
                    WHEN LEN(b.eor_employee_ssn) = 9 THEN
                      'xxx-xx-' + RIGHT(b.eor_employee_ssn, 4)
                    ELSE
                      b.eor_employee_ssn
                  END) AS social_security,
                 NULL AS regular_unit,
                 NULL AS regular_amount,
                 NULL AS overtime_unit,
                 NULL AS overtime_amount,
                 NULL AS other_unit,
                 NULL AS other_unit,
                 NULL AS reimbursable_unit,
                 NULL AS reimbursable_amount,
                 b.er_fica AS fica,
                 b.er_medicare AS medicare,
                 b.er_futa AS fui,
                 b.er_suta AS sui,
                 b.wc_amount AS wc,
                 ((CASE
                     WHEN tax_type_is_employer = 1 THEN
                       b.tax_amount
                     ELSE
                       0
                   END) - b.er_fica - b.er_medicare - b.er_futa - b.er_suta) AS other_tax,
                 NULL AS phw,
                 NULL AS vacation,
                 NULL AS vacation_paid,
                 NULL AS holiday,
                 NULL AS holiday_paid,
                 --	(CASE WHEN b.line_type NOT IN ('T','W','F') THEN b.amount ELSE 0 END) AS other2,
                 (CASE
                    WHEN b.line_type NOT IN('T', 'W', 'F') THEN
                      b.amount
                    ELSE
                      0
                  END) + (CASE
                            WHEN Cc_Overhead_Type.overhead_type = 'other' THEN
                              b.fee_amount
                            ELSE
                              0
                          END) AS other2,
                 --	b.fee_amount AS handling_fee,
                 (CASE
                    WHEN Cc_Overhead_Type.overhead_type = 'other' THEN
                      0
                    ELSE
                      b.fee_amount
                  END) AS handling_fee,
                 isnull((cc.cat_type), '') AS ccattype,
                 cc.cat_type_description AS ccatdesc,
                 -- 	ISNULL(cc_cat_type.cat_type,'') AS ccattype,	
                 -- 	cc_cat_type.description AS ccatdesc,
                 b.job_number AS cpono,
                 isnull((Cl_Client_Prod_Job_Num.prod_job_num), '') AS ccustprdno,
                 isnull((Cl_Client_Prod_Job_Num.description), '') AS cprddesc,
                 --	cc.cost_code_description AS ccostdesc,
                 cc.cost_group_detail_description AS ccostdesc,
                 -- 	cc_cost_group_detail.description AS ccostdesc,
                 b.eor_loan_out_corp_name AS cempyco,
                 b.eor_loan_out_corp_fed_id AS cfedid,
                 b.office_process_center_name AS process_center_name,
                 b.office_addr_line_1 AS pc_addr_line_1,
                 b.office_addr_line_2 AS pc_addr_line_2,
                 b.office_addr_city AS pc_addr_city,
                 b.office_addr_state AS pc_addr_state,
                 b.office_addr_zip AS pc_addr_zip,
                 b.office_addr_country AS pc_country,
                 b.office_phone AS pc_phone
      FROM       #stt_billings b
      INNER JOIN [CapsPay].Tc_Timecard_Header ON Tc_Timecard_Header.timecard_header_id = b.idtimecard_header
                                       AND Tc_Timecard_Header.Is_Deleted = 0
      /*
         LEFT JOIN (SELECT idtimecard_header,
                           work_date,
                           MAX(idpay_card_gross) AS idpay_card_gross
                    FROM   #tworkingearnings
                    GROUP  BY
                     idtimecard_header,
                     work_date) tWorkingEarnings_filter ON tWorkingEarnings_filter.idtimecard_header = b.idtimecard_header
                                                           AND tWorkingEarnings_filter.work_date = b.work_date
         LEFT JOIN  #tworkingearningsclone ON #tworkingearningsclone.idpay_card_gross = tWorkingEarnings_filter.idpay_card_gross
      */
      JOIN       [CapsPay].Tc_Timecard_Billing_deduction tcb ON b.idtimecard_billing = tcb.timecard_billing_deduction_id
                                            AND tcb.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = b.idpay_sheet
                                 AND Ps_Pay_Sheet.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Eo_Eor_Employee_Address ON Eo_Eor_Employee_Address.eor_employee_address_id = Ps_Pay_Sheet.eor_employee_address_res_id
                                            AND Eo_Eor_Employee_Address.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cl_Client ON Cl_Client.client_id = b.idclient
                              AND Cl_Client.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cl_Project ON Cl_Project.project_id = b.idproject
                               AND Cl_Project.Is_Deleted = 0
      LEFT JOIN  (SELECT     Cc_Cost_Code.eor_id,
                             Cc_Cost_Code.cost_code_id,
                             Cc_Cost_Code.tk1_val,
                             Cc_Cost_Code.tk2_val,
                             Cc_Cost_Code.tk3_val,
                             Cc_Cost_Code.tk4_val,
                             Cc_Cost_Code.tk5_val,
                             Cc_Cost_Code.tk6_val,
                             Cc_Cost_Code.tk7_val,
                             Cc_Cost_Code.tk8_val,
                             Cc_Cost_Code.tk9_val,
                             Cc_Cost_Code.tk10_val,
                             Cc_Cost_Code.acct_type AS cost_code_acct_type,
                             Cc_Cost_Code.description AS cost_code_description,
                             Cc_Cost_Group_Detail.description AS cost_group_detail_description,
                             Cc_Cost_Group.cost_group_id,
                             Cc_Cost_Group.cost_group,
                             Cc_Cost_Group.description AS cost_group_description,
                             Cc_Cat_Type.cat_type_id,
                             Cc_Cat_Type.cat_type,
                             Cc_Cat_Type.description AS cat_type_description
                  FROM       #stt_billings2
                  INNER JOIN [CapsPay].Cc_Cost_Group ON #stt_Billings2.idcost_group = Cc_Cost_Group.cost_group_id
                                              AND #stt_Billings2.ideor = Cc_Cost_Group.eor_id
                  INNER JOIN [CapsPay].Cc_Cost_Group_Detail ON Cc_Cost_Group_Detail.cost_group_id = Cc_Cost_Group.cost_group_id
                                                     AND Cc_Cost_Group_Detail.Is_Deleted = 0
                                                     AND Cc_Cost_Group.Is_Deleted = 0
                  INNER JOIN [CapsPay].Cc_Cost_Code ON Cc_Cost_Code.cost_code_id = Cc_Cost_Group_Detail.cost_code_id
                                             AND Cc_Cost_Code.eor_id = Cc_Cost_Group.eor_id
                                             AND isnull((Cc_Cost_Code.tk1_val), '') = #stt_Billings2.tk1_val
                                             AND Cc_Cost_Code.Is_Deleted = 0
                                             AND Cc_Cost_Code.acct_type = Cc_Cost_Group.acct_type
                  INNER JOIN [CapsPay].Cc_Cat_Type ON Cc_Cat_Type.cat_type_id = Cc_Cost_Group_Detail.cat_type_id
                                            AND Cc_Cat_Type.eor_id = Cc_Cost_Group.eor_id
                                            AND Cc_Cat_Type.Is_Deleted = 0
                  WHERE      (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                               OR @P_Eor_Id = Cc_Cost_Group.eor_id)) cc ON cc.eor_id = b.ideor
                                                                      AND cc.cost_group_id = COALESCE(Cl_Client.cost_group_id, Cl_Project.cost_group_id)
                                                                      AND isnull((cc.tk1_val), '') = isnull((b.tk1_val), '')
      LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = b.idclient_prod_job_num
                                           AND Cl_Client_Prod_Job_Num.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(Cl_Project.tracking_key_set_id, Cl_Client.tracking_key_set_id)
                                        AND Su_Tracking_Key_Set.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Ax_Union_Local ON Ax_Union_Local.union_local_id = Tc_Timecard_Header.union_local_id
                                   AND Ax_Union_Local.Is_Deleted = 0
      -- LEFT JOIN  Hg_schedule_occupation ON Hg_schedule_occupation.idscheduleoccupation = #tworkingearningsclone.idscheduleoccupation
      LEFT JOIN  [CapsPay].Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = tcb.schedule_occupation_id
                                           AND Hg_Schedule_Occupation.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = b.idfee_type
                                AND Cf_Fee_Type.Is_Deleted = 0
      LEFT JOIN  [CapsPay].Cc_Overhead_Type ON Cc_Overhead_Type.overhead_type_id = Cf_Fee_Type.overhead_type_id
                                     AND Cc_Overhead_Type.Is_Deleted = 0
      WHERE      (@P_Work_State IS NULL
                   OR @P_Work_State = b.work_state)
                 AND (@P_Res_State IS NULL
                       OR @P_Res_State = Eo_Eor_Employee_Address.state)
                 AND (@P_CP_Job_From IS NULL
                       OR (Cl_Client_Prod_Job_Num.prod_job_num >= @P_CP_Job_From
                           AND Cl_Client_Prod_Job_Num.prod_job_num <= @P_CP_Job_to))


      /* WHERE
       	(ISNULL(peor,'') = '' OR peor = b.ideor)
       	AND (ISNULL(pInvoiceDate_from,'') = '' OR pInvoiceDate_from <= b.invoice_date)
       	AND (ISNULL(pInvoiceDate_to,'') = '' OR pInvoiceDate_to >= b.invoice_date)
      	AND (ISNULL(pWorkState,'') = '' OR pWorkState = b.work_state)
      	AND (ISNULL(pResState,'') = '' OR pResState = eo_eor_employee_address.state)
       	AND (ISNULL(pCPJob_from,'') = '' OR pCPJob_from <= cl_client_prod_job_num.prod_job_num)
       	AND (ISNULL(pCPJob_to,'') = '' OR pCPJob_to >= cl_client_prod_job_num.prod_job_num)
      -- 	AND (ISNULL(pWorkDate_from,'') = '' OR pWorkDate_from <= e.work_start_date)
      -- 	AND (ISNULL(pWorkDate_to,'') = '' OR pWorkDate_to >= e.work_start_date)	
      ;*/
      UPDATE #stt_fringes
      SET    #stt_fringes.work_date = tc_timecard_gross.work_start_date,
             #stt_fringes.work_state = tc_timecard_gross.work_state
      FROM   #stt_fringes
             JOIN Capspay.Tc_Timecard_Gross ON #stt_Fringes.idtimecard_header = tc_timecard_gross.timecard_header_id
                                       AND tc_timecard_Gross.Is_Deleted = 0;

      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   invoice_number,
                   idclient,
                   client_name,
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
                   project_name,
                   idproject,
                   job_number,
                   invoice_date,
                   work_date,
                   work_state,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   cost_code,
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
                   idscheduleoccupation,
                   occupation,
                   idunionlocal,
                   union_name,
                   is_corp,
                   ideor_employee,
                   employee_name,
                   social_security,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   other_tax,
                   phw,
                   vacation,
                   vacation_paid,
                   holiday,
                   holiday_paid,
                   other2,
                   handling_fee,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone)
      SELECT    'Fringe' AS record_type,
                (CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, f.invoice_num)
                   WHEN @P_Aggregate_By = 'Job' THEN
                     f.proj_name
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     CONVERT(VARCHAR, f.ideor_employee)
                   ELSE
                     CONVERT(VARCHAR, f.invoice_num)
                 END) AS aggregateby,
                NULL AS idpay_card_gross,
                f.idpay_card AS idpay_card,
                f.idinvoice,
                NULL AS idtimecard_billing,
                f.idtimecard_header,
                f.idtimecard_day,
                f.idpay_sheet,
                f.idtc_fringe,
                f.idinvoice_group,
                f.idbatch,
                f.invoice_num AS invoice_number,
                f.idclient,
                f.client_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk1_name IS NULL
                         OR Su_Tracking_Key_Set.tk1_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk1_name
                 END) AS TK1_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk2_name IS NULL
                         OR Su_Tracking_Key_Set.tk2_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk2_name
                 END) AS TK2_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk3_name IS NULL
                         OR Su_Tracking_Key_Set.tk3_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk3_name
                 END) AS TK3_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk4_name IS NULL
                         OR Su_Tracking_Key_Set.tk4_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk4_name
                 END) AS TK4_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk5_name IS NULL
                         OR Su_Tracking_Key_Set.tk5_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk5_name
                 END) AS TK5_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk6_name IS NULL
                         OR Su_Tracking_Key_Set.tk6_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk6_name
                 END) AS TK6_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk7_name IS NULL
                         OR Su_Tracking_Key_Set.tk7_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk7_name
                 END) AS TK7_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk8_name IS NULL
                         OR Su_Tracking_Key_Set.tk8_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk8_name
                 END) AS TK8_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk9_name IS NULL
                         OR Su_Tracking_Key_Set.tk9_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk9_name
                 END) AS TK9_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk10_name IS NULL
                         OR Su_Tracking_Key_Set.tk10_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk10_name
                 END) AS TK10_name,
                f.proj_name AS project_name,
                f.idproject,
                f.job_number,
                f.invoice_date,
                f.work_date AS work_date,
                f.work_state AS work_state,
                NULL AS min_aggregateby_work_date,
                NULL AS max_aggregateby_work_date,
                NULL AS work_date_first,
                NULL AS work_date_last,
                (CASE
                   WHEN isnull((f.tk1_val), '') = '' THEN
                     ''
                   ELSE
                     f.tk1_val
                 END) + (CASE
                           WHEN isnull((f.tk2_val), '') = '' THEN
                             ''
                           ELSE
                             '|' + f.tk2_val
                         END) + (CASE
                                   WHEN isnull((f.tk3_val), '') = '' THEN
                                     ''
                                   ELSE
                                     '|' + f.tk3_val
                                 END) + (CASE
                                           WHEN isnull((f.tk4_val), '') = '' THEN
                                             ''
                                           ELSE
                                             '|' + f.tk4_val
                                         END) + (CASE
                                                   WHEN isnull((f.tk5_val), '') = '' THEN
                                                     ''
                                                   ELSE
                                                     '|' + f.tk5_val
                                                 END) + (CASE
                                                           WHEN isnull((f.tk6_val), '') = '' THEN
                                                             ''
                                                           ELSE
                                                             '|' + f.tk6_val
                                                         END) + (CASE
                                                                   WHEN isnull((f.tk7_val), '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     '|' + f.tk7_val
                                                                 END) + (CASE
                                                                           WHEN isnull((f.tk8_val), '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             '|' + f.tk8_val
                                                                         END) + (CASE
                                                                                   WHEN isnull((f.tk9_val), '') = '' THEN
                                                                                     ''
                                                                                   ELSE
                                                                                     '|' + f.tk9_val
                                                                                 END) + (CASE
                                                                                           WHEN isnull((f.tk10_val), '') = '' THEN
                                                                                             ''
                                                                                           ELSE
                                                                                             '|' + f.tk10_val
                                                                                         END) AS cost_code,
                isnull((f.tk1_val), '') AS tk1_val,
                isnull((f.tk2_val), '') AS tk2_val,
                isnull((f.tk3_val), '') AS tk3_val,
                isnull((f.tk4_val), '') AS tk4_val,
                isnull((f.tk5_val), '') AS tk5_val,
                isnull((f.tk6_val), '') AS tk6_val,
                isnull((f.tk7_val), '') AS tk7_val,
                isnull((f.tk8_val), '') AS tk8_val,
                isnull((f.tk9_val), '') AS tk9_val,
                isnull((f.tk10_val), '') AS tk10_val,
                -- 	f.occ_description AS occupation,
                -- 	f.union_description AS union_name,
                Hg_Schedule_Occupation.schedule_occupation_id as idscheduleoccupation,
                --	hg_schedule_occupation.description AS occupation,
                cc.cost_group_detail_description AS occupation,
                Ax_Union_Local.union_local_id as idunionlocal,
                --	ax_union_local.description AS union_name,
                Ax_Union_Local.union_id AS union_name,
                f.pay_card_is_corp AS is_corp,
                f.ideor_employee AS ideor_employee,
                f.eor_employee_last_name + ', '
                + f.eor_employee_first_name + ' '
                + f.eor_employee_middle_initial AS employee_name,
                -- 	(CASE WHEN LENGTH(f.eor_employee_ssn)=9
                -- 		THEN CONCAT(LEFT(f.eor_employee_ssn,3),'-',SUBSTRING(f.eor_employee_ssn,4,2),'-',RIGHT(f.eor_employee_ssn,4))
                -- 		ELSE f.eor_employee_ssn END) AS social_security,
                (CASE
                   WHEN LEN(f.eor_employee_ssn) = 9 THEN
                     'xxx-xx-' + RIGHT(f.eor_employee_ssn, 4)
                   ELSE
                     f.eor_employee_ssn
                 END) AS social_security,
                NULL AS regular_unit,
                NULL AS regular_amount,
                NULL AS overtime_unit,
                NULL AS overtime_amount,
                NULL AS other_unit,
                NULL AS other_unit,
                NULL AS reimbursable_unit,
                NULL AS reimbursable_amount,
                NULL AS fica,
                NULL AS medicare,
                NULL AS fui,
                NULL AS sui,
                NULL AS wc,
                NULL AS other_tax,
                (CASE
                   WHEN f.fringe_type_is_vacation = 0
                        AND f.fringe_type_is_holiday = 0 THEN
                     f.fringe_amount
                   ELSE
                     0
                 END) AS phw,
                NULL AS vacation,
                (CASE
                   WHEN f.fringe_type_is_vacation = 1
                        AND f.fringe_line_pay_to_employee = 1 THEN
                     f.fringe_amount
                   ELSE
                     0
                 END) AS vacation_paid,
                NULL AS holiday,
                (CASE
                   WHEN f.fringe_type_is_holiday = 1
                        AND fringe_line_pay_to_employee = 1 THEN
                     f.fringe_amount
                   ELSE
                     0
                 END) AS holiday_paid,
                NULL AS other2,
                NULL AS handling_fee,
                isnull((cc.cat_type), '') AS ccattype,
                cc.cat_type_description AS ccatdesc,
                -- 	ISNULL(cc_cat_type.cat_type,'') AS ccattype,	
                -- 	cc_cat_type.description AS ccatdesc,
                f.job_number AS cpono,
                isnull((Cl_Client_Prod_Job_Num.prod_job_num), '') AS ccustprdno,
                isnull((Cl_Client_Prod_Job_Num.description), '') AS cprddesc,
                --	cc.cost_code_description AS ccostdesc,
                cc.cost_group_detail_description AS ccostdesc,
                --	cc_cost_group_detail.description AS ccostdesc,
                f.eor_loan_out_corp_name AS cempyco,
                f.eor_loan_out_corp_fed_id AS cfedid,
                f.office_process_center_name AS process_center_name,
                f.office_addr_line_1 AS pc_addr_line_1,
                f.office_addr_line_2 AS pc_addr_line_2,
                f.office_addr_city AS pc_addr_city,
                f.office_addr_state AS pc_addr_state,
                f.office_addr_zip AS pc_addr_zip,
                f.office_addr_country AS pc_country,
                f.office_phone AS pc_phone
      FROM      #stt_fringes f
      LEFT JOIN [CapsPay].Tc_Timecard_Header ON Tc_Timecard_Header.timecard_header_id = f.idtimecard_header
                                      AND Tc_Timecard_Header.Is_Deleted = 0
      LEFT JOIN [CapsPay].Tc_Timecard_Day ON Tc_Timecard_Day.timecard_header_id = f.idtimecard_header
                                   AND Tc_Timecard_Day.timecard_day_id = f.idtimecard_day
                                   AND Tc_Timecard_Day.Is_Deleted = 0
      JOIN      [CapsPay].Tc_Fringe tcb ON f.idtc_fringe = tcb.tc_fringe_id
                                 AND tcb.Is_Deleted = 0
	  JOIN CapsPay.Fr_Fringe_Line frl ON frl.Fr_Fringe_Line_Id = tcb.Fr_Fringe_Line_Id AND frl.Is_Deleted=0 AND frl.Is_Info_Only=0
      LEFT JOIN [CapsPay].Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = f.idpay_sheet
                                AND Ps_Pay_Sheet.Is_Deleted = 0
      LEFT JOIN [CapsPay].Eo_Eor_Employee_Address ON Eo_Eor_Employee_Address.eor_employee_address_id = Ps_Pay_Sheet.eor_employee_address_res_id
                                           AND Eo_Eor_Employee_Address.Is_Deleted = 0
      LEFT JOIN [CapsPay].Cl_Client ON Cl_Client.client_id = f.idclient
                             AND Cl_Client.Is_Deleted = 0
      LEFT JOIN [CapsPay].Cl_Project ON Cl_Project.project_id = f.idproject
                              AND Cl_Project.Is_Deleted = 0
      LEFT JOIN(SELECT     Cc_Cost_Code.eor_id,
                           Cc_Cost_Code.cost_code_id,
                           Cc_Cost_Code.tk1_val,
                           Cc_Cost_Code.tk2_val,
                           Cc_Cost_Code.tk3_val,
                           Cc_Cost_Code.tk4_val,
                           Cc_Cost_Code.tk5_val,
                           Cc_Cost_Code.tk6_val,
                           Cc_Cost_Code.tk7_val,
                           Cc_Cost_Code.tk8_val,
                           Cc_Cost_Code.tk9_val,
                           Cc_Cost_Code.tk10_val,
                           Cc_Cost_Code.acct_type AS cost_code_acct_type,
                           Cc_Cost_Code.description AS cost_code_description,
                           Cc_Cost_Group_Detail.description AS cost_group_detail_description,
                           Cc_Cost_Group.cost_group_id,
                           Cc_Cost_Group.cost_group,
                           Cc_Cost_Group.description AS cost_group_description,
                           Cc_Cat_Type.cat_type_id,
                           Cc_Cat_Type.cat_type,
                           Cc_Cat_Type.description AS cat_type_description
                FROM       #stt_fringes2
                INNER JOIN [CapsPay].Cc_Cost_Group ON #stt_Fringes2.idcost_group = Cc_Cost_Group.cost_group_id
                                            AND #stt_Fringes2.ideor = Cc_Cost_Group.eor_id
                INNER JOIN [CapsPay].Cc_Cost_Group_Detail ON Cc_Cost_Group_Detail.cost_group_id = Cc_Cost_Group.cost_group_id
                                                   AND Cc_Cost_Group_Detail.Is_Deleted = 0
                                                   AND Cc_Cost_Group.Is_Deleted = 0
                INNER JOIN [CapsPay].Cc_Cost_Code ON Cc_Cost_Code.cost_code_id = Cc_Cost_Group_Detail.cost_code_id
                                           AND Cc_Cost_Code.eor_id = Cc_Cost_Group.eor_id
                                           AND isnull((Cc_Cost_Code.tk1_val), '') = #stt_Fringes2.tk1_val
                                           AND Cc_Cost_Code.Is_Deleted = 0
                                           AND Cc_Cost_Code.acct_type = Cc_Cost_Group.acct_type
                INNER JOIN [CapsPay].Cc_Cat_Type ON Cc_Cat_Type.cat_type_id = Cc_Cost_Group_Detail.cat_type_id
                                          AND Cc_Cat_Type.eor_id = Cc_Cost_Group.eor_id
                                          AND Cc_Cat_Type.Is_Deleted = 0
                WHERE      (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                             OR @P_Eor_Id = Cc_Cost_Group.eor_id)) cc ON cc.eor_id = f.ideor
                                                                    AND cc.cost_group_id = COALESCE(Cl_Client.cost_group_id, Cl_Project.cost_group_id)
                                                                    AND isnull((cc.tk1_val), '') = isnull((f.tk1_val), '')
      LEFT JOIN [CapsPay].Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = f.idclient_prod_job_num
                                          AND Cl_Client_Prod_Job_Num.Is_Deleted = 0
      LEFT JOIN [CapsPay].Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(Cl_Project.tracking_key_set_id, Cl_Client.tracking_key_set_id)
                                       AND Su_Tracking_Key_Set.Is_Deleted = 0
      LEFT JOIN [CapsPay].Ax_Union_Local ON Ax_Union_Local.union_local_id = Tc_Timecard_Header.union_local_id
                                  AND Ax_Union_Local.Is_Deleted = 0
      LEFT JOIN [CapsPay].Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = tcb.schedule_occupation_id
                                          AND Hg_Schedule_Occupation.Is_Deleted = 0
      WHERE     f.fringe_line_pay_to_employee = 0
                AND (@P_Work_State IS NULL
                      OR @P_Work_State = f.work_state)
                AND (@P_Res_State IS NULL
                      OR @P_Res_State = Eo_Eor_Employee_Address.state)
                AND (@P_CP_Job_From IS NULL
                      OR (Cl_Client_Prod_Job_Num.prod_job_num >= @P_CP_Job_From
                          AND Cl_Client_Prod_Job_Num.prod_job_num <= @P_CP_Job_to))

      /*
      WHERE f.fringe_line_pay_to_employee = 0 
      	AND (ISNULL(peor,'') = '' OR peor = f.ideor)
       	AND (ISNULL(pInvoiceDate_from,'') = '' OR pInvoiceDate_from <= f.invoice_date)
       	AND (ISNULL(pInvoiceDate_to,'') = '' OR pInvoiceDate_to >= f.invoice_date)
      	AND (ISNULL(pWorkState,'') = '' OR pWorkState = tWorkingEarningsClone.work_state)
      	AND (ISNULL(pResState,'') = '' OR pResState = eo_eor_employee_address.state)
       	AND (ISNULL(pCPJob_from,'') = '' OR pCPJob_from <= cl_client_prod_job_num.prod_job_num)
       	AND (ISNULL(pCPJob_to,'') = '' OR pCPJob_to >= cl_client_prod_job_num.prod_job_num)
      -- 	AND (ISNULL(pWorkDate_from,'') = '' OR pWorkDate_from <= e.work_start_date)
      -- 	AND (ISNULL(pWorkDate_to,'') = '' OR pWorkDate_to >= e.work_start_date)	
      ;*/
      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   invoice_number,
                   idclient,
                   client_name,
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
                   project_name,
                   idproject,
                   job_number,
                   invoice_date,
                   work_date,
                   work_state,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   cost_code,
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
                   idscheduleoccupation,
                   occupation,
                   idunionlocal,
                   union_name,
                   is_corp,
                   ideor_employee,
                   employee_name,
                   social_security,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   other_tax,
                   phw,
                   vacation,
                   vacation_paid,
                   holiday,
                   holiday_paid,
                   other2,
                   handling_fee,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone)
      SELECT    'Billing' AS record_type,
                (CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, b.invoice_num)
                   WHEN @P_Aggregate_By = 'Job' THEN
                     b.proj_name
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     NULL
                   ELSE
                     CONVERT(VARCHAR, b.invoice_num)
                 END) AS aggregateby,
                NULL AS idpay_card_gross,
                NULL AS idpay_card,
                b.idinvoice,
                NULL AS idtimecard_billing,
                NULL AS idtimecard_header,
                NULL AS idtimecard_day,
                NULL AS idpay_sheet,
                NULL AS idtc_fringe,
                b.idinvoice_group,
                b.idbatch,
                b.invoice_num AS invoice_number,
                b.idclient,
                b.client_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk1_name IS NULL
                         OR Su_Tracking_Key_Set.tk1_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk1_name
                 END) AS TK1_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk2_name IS NULL
                         OR Su_Tracking_Key_Set.tk2_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk2_name
                 END) AS TK2_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk3_name IS NULL
                         OR Su_Tracking_Key_Set.tk3_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk3_name
                 END) AS TK3_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk4_name IS NULL
                         OR Su_Tracking_Key_Set.tk4_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk4_name
                 END) AS TK4_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk5_name IS NULL
                         OR Su_Tracking_Key_Set.tk5_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk5_name
                 END) AS TK5_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk6_name IS NULL
                         OR Su_Tracking_Key_Set.tk6_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk6_name
                 END) AS TK6_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk7_name IS NULL
                         OR Su_Tracking_Key_Set.tk7_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk7_name
                 END) AS TK7_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk8_name IS NULL
                         OR Su_Tracking_Key_Set.tk8_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk8_name
                 END) AS TK8_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk9_name IS NULL
                         OR Su_Tracking_Key_Set.tk9_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk9_name
                 END) AS TK9_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk10_name IS NULL
                         OR Su_Tracking_Key_Set.tk10_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk10_name
                 END) AS TK10_name,
                b.proj_name AS project_name,
                b.idproject,
                b.job_number,
                b.invoice_date,
                b.work_date AS work_date,
                NULL AS work_state,
                NULL AS min_aggregateby_work_date,
                NULL AS max_aggregateby_work_date,
                NULL AS work_date_first,
                NULL AS work_date_last,
                (CASE
                   WHEN isnull((b.tk1_val), '') = '' THEN
                     ''
                   ELSE
                     b.tk1_val
                 END) + (CASE
                           WHEN isnull((b.tk2_val), '') = '' THEN
                             ''
                           ELSE
                             '|' + b.tk2_val
                         END) + (CASE
                                   WHEN isnull((b.tk3_val), '') = '' THEN
                                     ''
                                   ELSE
                                     '|' + b.tk3_val
                                 END) + (CASE
                                           WHEN isnull((b.tk4_val), '') = '' THEN
                                             ''
                                           ELSE
                                             '|' + b.tk4_val
                                         END) + (CASE
                                                   WHEN isnull((b.tk5_val), '') = '' THEN
                                                     ''
                                                   ELSE
                                                     '|' + b.tk5_val
                                                 END) + (CASE
                                                           WHEN isnull((b.tk6_val), '') = '' THEN
                                                             ''
                                                           ELSE
                                                             '|' + b.tk6_val
                                                         END) + (CASE
                                                                   WHEN isnull((b.tk7_val), '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     '|' + b.tk7_val
                                                                 END) + (CASE
                                                                           WHEN isnull((b.tk8_val), '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             '|' + b.tk8_val
                                                                         END) + (CASE
                                                                                   WHEN isnull((b.tk9_val), '') = '' THEN
                                                                                     ''
                                                                                   ELSE
                                                                                     '|' + b.tk9_val
                                                                                 END) + (CASE
                                                                                           WHEN isnull((b.tk10_val), '') = '' THEN
                                                                                             ''
                                                                                           ELSE
                                                                                             '|' + b.tk10_val
                                                                                         END) AS cost_code,
                isnull((b.tk1_val), '') AS tk1_val,
                isnull((b.tk2_val), '') AS tk2_val,
                isnull((b.tk3_val), '') AS tk3_val,
                isnull((b.tk4_val), '') AS tk4_val,
                isnull((b.tk5_val), '') AS tk5_val,
                isnull((b.tk6_val), '') AS tk6_val,
                isnull((b.tk7_val), '') AS tk7_val,
                isnull((b.tk8_val), '') AS tk8_val,
                isnull((b.tk9_val), '') AS tk9_val,
                isnull((b.tk10_val), '') AS tk10_val,
                NULL AS idScheduleOccupation,
                cc.cost_group_detail_description AS occupation,
                NULL AS idUnionLocal,
                NULL AS union_name,
                NULL AS is_corp,
                NULL AS ideor_employee,
                b.fee_description AS employee_name,
                NULL AS social_security,
                NULL AS regular_unit,
                NULL AS regular_amount,
                NULL AS overtime_unit,
                NULL AS overtime_amount,
                NULL AS other_unit,
                NULL AS other_unit,
                NULL AS reimbursable_unit,
                NULL AS reimbursable_amount,
                NULL AS fica,
                NULL AS medicare,
                NULL AS fui,
                NULL AS sui,
                NULL AS wc,
                NULL AS other_tax,
                /*	Manus - treat PEN/PW Fee as PHW */
                --	NULL AS phw,
                (CASE
                   WHEN Cc_Overhead_Type.overhead_type IN('PEN', 'PW') THEN
                     b.amount
                   ELSE
                     0
                 END) AS phw,
                NULL AS vacation,
                NULL AS vacation_paid,
                NULL AS holiday,
                NULL AS holiday_paid,
                NULL AS other2,
                /*	Manus - treat PEN/PW Fee as PHW */
                --	b.fee_amount AS handling_fee,
                (CASE
                   WHEN Cc_Overhead_Type.overhead_type IN('PEN', 'PW') THEN
                     0
                   ELSE
                     b.amount
                 END) AS handling_fee,
                isnull((cc.cat_type), '') AS ccattype,
                cc.cat_type_description AS ccatdesc,
                b.job_number AS cpono,
                isnull((Cl_Client_Prod_Job_Num.prod_job_num), '') AS ccustprdno,
                isnull((Cl_Client_Prod_Job_Num.description), '') AS cprddesc,
                cc.cost_group_detail_description AS ccostdesc,
                NULL AS cempyco,
                NULL AS cfedid,
                b.office_process_center_name AS process_center_name,
                b.office_addr_line_1 AS pc_addr_line_1,
                b.office_addr_line_2 AS pc_addr_line_2,
                b.office_addr_city AS pc_addr_city,
                b.office_addr_state AS pc_addr_state,
                b.office_addr_zip AS pc_addr_zip,
                b.office_addr_country AS pc_country,
                b.office_phone AS pc_phone
      FROM      #stt_batch_billings b
      LEFT JOIN Cl_Client ON Cl_Client.client_id = b.idclient
                             AND Cl_Client.Is_Deleted = 0
      LEFT JOIN Cl_Project ON Cl_Project.project_id = b.idproject
                              AND Cl_Project.Is_Deleted = 0
      LEFT JOIN(SELECT     Cc_Cost_Code.eor_id,
                           Cc_Cost_Code.cost_code_id,
                           Cc_Cost_Code.tk1_val,
                           Cc_Cost_Code.tk2_val,
                           Cc_Cost_Code.tk3_val,
                           Cc_Cost_Code.tk4_val,
                           Cc_Cost_Code.tk5_val,
                           Cc_Cost_Code.tk6_val,
                           Cc_Cost_Code.tk7_val,
                           Cc_Cost_Code.tk8_val,
                           Cc_Cost_Code.tk9_val,
                           Cc_Cost_Code.tk10_val,
                           Cc_Cost_Code.acct_type AS cost_code_acct_type,
                           Cc_Cost_Code.description AS cost_code_description,
                           Cc_Cost_Group_Detail.description AS cost_group_detail_description,
                           Cc_Cost_Group.cost_group_id,
                           Cc_Cost_Group.cost_group,
                           Cc_Cost_Group.description AS cost_group_description,
                           Cc_Cat_Type.cat_type_id,
                           Cc_Cat_Type.cat_type,
                           Cc_Cat_Type.description AS cat_type_description
                FROM       #stt_batch_billings2
                INNER JOIN [CapsPay].Cc_Cost_Group ON #stt_Batch_Billings2.idcost_group = Cc_Cost_Group.cost_group_id
                                            AND #stt_Batch_Billings2.ideor = Cc_Cost_Group.eor_id
                INNER JOIN [CapsPay].Cc_Cost_Group_Detail ON Cc_Cost_Group_Detail.cost_group_id = Cc_Cost_Group.cost_group_id
                                                   AND Cc_Cost_Group_Detail.Is_Deleted = 0
                                                   AND Cc_Cost_Group.Is_Deleted = 0
                INNER JOIN [CapsPay].Cc_Cost_Code ON Cc_Cost_Code.cost_code_id = Cc_Cost_Group_Detail.cost_code_id
                                           AND Cc_Cost_Code.eor_id = Cc_Cost_Group.eor_id
                                           AND isnull((Cc_Cost_Code.tk1_val), '') = #stt_Batch_Billings2.tk1_val
                                           AND Cc_Cost_Code.Is_Deleted = 0
                                           AND Cc_Cost_Code.acct_type = Cc_Cost_Group.acct_type
                INNER JOIN [CapsPay].Cc_Cat_Type ON Cc_Cat_Type.cat_type_id = Cc_Cost_Group_Detail.cat_type_id
                                          AND Cc_Cat_Type.eor_id = Cc_Cost_Group.eor_id
                                          AND Cc_Cat_Type.Is_Deleted = 0
                WHERE      (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                             OR @P_Eor_Id = Cc_Cost_Group.eor_id)) cc ON cc.eor_id = b.ideor
                                                                    AND cc.cost_group_id = COALESCE(Cl_Client.cost_group_id, Cl_Project.cost_group_id)
                                                                    AND isnull((cc.tk1_val), '') = isnull((b.tk1_val), '')
      LEFT JOIN [CapsPay].Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = b.idclient_prod_job_num
                                          AND Cl_Client_Prod_Job_Num.Is_Deleted = 0
      LEFT JOIN [CapsPay].Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(Cl_Project.tracking_key_set_id, Cl_Client.tracking_key_set_id)
                                       AND Su_Tracking_Key_Set.Is_Deleted = 0
      LEFT JOIN [CapsPay].Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = b.idfee_type
                               AND Cf_Fee_Type.Is_Deleted = 0
      LEFT JOIN [CapsPay].Cc_Overhead_Type ON Cc_Overhead_Type.overhead_type_id = Cf_Fee_Type.overhead_type_id
                                    AND Cc_Overhead_Type.Is_Deleted = 0
      WHERE     (@P_CP_Job_From IS NULL
                  OR (Cl_Client_Prod_Job_Num.prod_job_num >= @P_CP_Job_From
                      AND Cl_Client_Prod_Job_Num.prod_job_num <= @P_CP_Job_to))

  /*	
  WHERE
   	(ISNULL(peor,'') = '' OR peor = b.ideor)
   	AND (ISNULL(pInvoiceDate_from,'') = '' OR pInvoiceDate_from <= b.invoice_date)
   	AND (ISNULL(pInvoiceDate_to,'') = '' OR pInvoiceDate_to >= b.invoice_date)
   	AND (ISNULL(pCPJob_from,'') = '' OR pCPJob_from <= cl_client_prod_job_num.prod_job_num)
   	AND (ISNULL(pCPJob_to,'') = '' OR pCPJob_to >= cl_client_prod_job_num.prod_job_num)
  ;
  */
      -- UPDATE tWorking
      -- SET aggregateby = 	(CASE WHEN pAggregateBy = 'Invoice' THEN invoice_number
      -- 						WHEN pAggregateBy = 'Job' THEN idbatch
      -- 						WHEN pAggregateBy = 'Employee' THEN employee_name 
      -- 						ELSE invoice_number END);
      -- CREATE TEMPORARY TABLE tWorkingClone LIKE tWorking;
      -- 
      -- INSERT INTO tWorkingClone
      -- SELECT * FROM tWorking
      -- WHERE idpay_card_gross IS NOT NULL
      -- ;
      -- Ticket -- 2154 - Use Production Company for Client Name if it's available
      UPDATE #tworking
      SET    client_name = Cl_Client_Billing_Contact.production_company
      FROM   #tworking
             INNER JOIN [CapsPay].Cl_Client_Billing_Contact ON Cl_Client_Billing_Contact.client_id = #tworking.idclient
                                                     AND Cl_Client_Billing_Contact.addr_type = 'P'
                                                     AND Cl_Client_Billing_Contact.Is_Deleted = 0
      WHERE  isnull((Cl_Client_Billing_Contact.production_company), '') != ''

      -- 	AND ISNULL(i.ccustprdno,'') = ISNULL(w.ccustprdno,'')
      -- 	AND ISNULL(i.ccattype,'') = ISNULL(w.ccattype,'')
      -- 	AND ISNULL(i.cost_code,'') = ISNULL(w.cost_code,'')
      UPDATE #tworking
      SET    work_date_first = i.work_date_first,
             work_date_last = i.work_date_last
      FROM   #tworking w
             INNER JOIN(SELECT ideor_employee,
                               aggregateby,-- ccustprdno, ccattype, cost_code,
                               MIN(CASE
                                     WHEN is_negative_adjustment = 1 THEN
                                       NULL
                                     ELSE
                                       work_date
                                   END) AS work_date_first,
                               MAX(CASE
                                     WHEN is_negative_adjustment = 1 THEN
                                       NULL
                                     ELSE
                                       work_date
                                   END) AS work_date_last
                        FROM   #tworkingearnings
                        GROUP  BY
                         ideor_employee,
                         aggregateby -- , ccustprdno, ccattype, cost_code
                       ) i ON i.ideor_employee = w.ideor_employee
                              AND i.aggregateby = w.aggregateby

      UPDATE #tworking
      SET    min_aggregateby_work_date = i.min_aggregateby_work_date,
             max_aggregateby_work_date = i.max_aggregateby_work_date
      FROM   #tworking w
             INNER JOIN(SELECT aggregateby,
                               --	MIN(work_date) AS min_aggregateby_work_date,
                               --	MAX(work_date) AS max_aggregateby_work_date
                               MIN(CASE
                                     WHEN is_negative_adjustment = 1 THEN
                                       NULL
                                     ELSE
                                       work_date
                                   END) AS min_aggregateby_work_date,
                               MAX(CASE
                                     WHEN is_negative_adjustment = 1 THEN
                                       NULL
                                     ELSE
                                       work_date
                                   END) AS max_aggregateby_work_date
                        FROM   #tworkingearnings
                        GROUP  BY
                         aggregateby) i ON i.aggregateby = w.aggregateby

      SELECT *
      INTO   #tworkingclone
      FROM   #tworking

      UPDATE #tworking
      SET    idbatch_group = i.idbatch_group
      FROM   #tworking w
             INNER JOIN(SELECT aggregateby,
                               STUFF((SELECT DISTINCT
                                             concat(',', idbatch)
                                      FROM   #tworkingclone twc
                                      WHERE  #tworkingclone.aggregateby = twc.aggregateby
                                      FOR Xml Path ('')), 1, 1, '') AS idbatch_group
                        --  MAX(idbatch) /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT idbatch)*/ AS idbatch_group
                        FROM   #tworkingclone
                        GROUP  BY
                         aggregateby) i ON i.aggregateby = w.aggregateby

      --
      --	for features, indicator for Hol Accrual	
      --
      INSERT #tmpids
      SELECT DISTINCT
             idpay_card,
             idtimecard_header
      FROM   #tworking

      UPDATE #tworking
      SET    is_holiday_accrued = 1
      FROM   #tworking w,
             (SELECT     i.idpay_card,
                         SUM(isnull(tcf.fringe_amount, 0)) AS holiday_accrued_amount
              FROM       #tmpids i
              INNER JOIN [CapsPay].Tc_Fringe tcf ON i.idtimecard_header = tcf.timecard_header_id
                                          AND tcf.Is_Deleted = 0
              INNER JOIN [CapsPay].Fr_Fringe_Line frLine ON tcf.fr_fringe_line_id = frLine.fr_fringe_line_id AND frLine.Is_Info_Only=0
              INNER JOIN [CapsPay].Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
              WHERE      frType.is_holiday = 1
                         AND frLine.is_pay_to_employee = 0
              GROUP      BY
               i.idpay_card) hol
      WHERE  hol.holiday_accrued_amount != 0

      --select * FROM   #tWorking
      IF @P_Report_Type = 1
        BEGIN
            INSERT #tresult
                   (caggregate,
                    cost_code,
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
                    regular_unit,
                    regular_amount,
                    overtime_unit,
                    overtime_amount,
                    other_unit,
                    other_amount,
                    reimbursable_unit,
                    reimbursable_amount,
                    fica,
                    medicare,
                    fui,
                    sui,
                    wc,
                    other,
                    phw,
                    vacation,
                    vacation_paid,
                    holiday,
                    holiday_paid,
                    is_holiday_accrued,
                    other2,
                    handling_fee,
                    totalwageshours,
                    totalwagesdollars,
                    --TotalWagesHours2,
                    --TotalWagesDollars2,
                    fringetotal,
                    --FringeTotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   tk1_val AS cost_code,
                   tk1_name,
                   '' AS TK2_name,
                   '' AS TK3_name,
                   '' AS TK4_name,
                   '' AS TK5_name,
                   '' AS TK6_name,
                   '' AS TK7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   '' AS tk2_val,
                   '' AS tk3_val,
                   '' AS tk4_val,
                   '' AS tk5_val,
                   '' AS tk6_val,
                   '' AS tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
                   SUM(isnull(regular_unit, 0)) AS regular_units,
                   SUM(isnull(regular_amount, 0)) AS regular_amount,
                   SUM(isnull(overtime_unit, 0)) AS overtime_unit,
                   SUM(isnull(overtime_amount, 0)) AS overtime_amount,
                   SUM(isnull(other_unit, 0)) AS other_unit,
                   SUM(isnull(other_amount, 0)) AS other_amount,
                   SUM(isnull(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(isnull(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(isnull(fica, 0)) AS fica,
                   SUM(isnull(medicare, 0)) AS medicare,
                   SUM(isnull(fui, 0)) AS fui,
                   SUM(isnull(sui, 0)) AS sui,
                   SUM(isnull(wc, 0)) AS wc,
                   SUM(isnull(other_tax, 0)) AS other,
                   SUM(isnull(phw, 0)) AS phw,
                   SUM(isnull(vacation, 0)) AS vacation,
                   SUM(isnull(vacation_paid, 0)) AS vacation_paid,
                   SUM(isnull(holiday, 0)) AS holiday,
                   SUM(isnull(holiday_paid, 0)) AS holiday_paid,
                   MAX(isnull(is_holiday_accrued, 0)) AS is_holiday_accrued,
                   SUM(isnull(other2, 0)) AS other2,
                   SUM(isnull(handling_fee, 0)) AS handling_fee,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)) AS TotalWagesDollars,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(reimbursable_amount, 0)
                       + isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS LineTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @Swgv_Logopath AS logo_path,
                   @Swgv_Eor_Name AS eor_name,
                   @Swgv_Username,
                   @Swgv_Paramstr AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk1_val

            --select * from #tResult
            INSERT #tresult
                   (caggregate,
                    cost_code,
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
                    regular_unit,
                    regular_amount,
                    overtime_unit,
                    overtime_amount,
                    other_unit,
                    other_amount,
                    reimbursable_unit,
                    reimbursable_amount,
                    fica,
                    medicare,
                    fui,
                    sui,
                    wc,
                    other,
                    phw,
                    vacation,
                    vacation_paid,
                    holiday,
                    holiday_paid,
                    is_holiday_accrued,
                    other2,
                    handling_fee,
                    totalwageshours,
                    totalwagesdollars,
                    --TotalWagesHours2,
                    --TotalWagesDollars2,
                    fringetotal,
                    --FringeTotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   '' AS TK3_name,
                   '' AS TK4_name,
                   '' AS TK5_name,
                   '' AS TK6_name,
                   '' AS TK7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   '' AS tk3_val,
                   '' AS tk4_val,
                   '' AS tk5_val,
                   '' AS tk6_val,
                   '' AS tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
                   SUM(isnull(regular_unit, 0)) AS regular_units,
                   SUM(isnull(regular_amount, 0)) AS regular_amount,
                   SUM(isnull(overtime_unit, 0)) AS overtime_unit,
                   SUM(isnull(overtime_amount, 0)) AS overtime_amount,
                   SUM(isnull(other_unit, 0)) AS other_unit,
                   SUM(isnull(other_amount, 0)) AS other_amount,
                   SUM(isnull(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(isnull(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(isnull(fica, 0)) AS fica,
                   SUM(isnull(medicare, 0)) AS medicare,
                   SUM(isnull(fui, 0)) AS fui,
                   SUM(isnull(sui, 0)) AS sui,
                   SUM(isnull(wc, 0)) AS wc,
                   SUM(isnull(other_tax, 0)) AS other,
                   SUM(isnull(phw, 0)) AS phw,
                   SUM(isnull(vacation, 0)) AS vacation,
                   SUM(isnull(vacation_paid, 0)) AS vacation_paid,
                   SUM(isnull(holiday, 0)) AS holiday,
                   SUM(isnull(holiday_paid, 0)) AS holiday_paid,
                   MAX(isnull(is_holiday_accrued, 0)) AS is_holiday_accrued,
                   SUM(isnull(other2, 0)) AS other2,
                   SUM(isnull(handling_fee, 0)) AS handling_fee,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)) AS TotalWagesDollars,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(reimbursable_amount, 0)
                       + isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS LineTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @Swgv_Logopath AS logo_path,
                   @Swgv_Eor_Name AS eor_name,
                   @Swgv_Username,
                   @Swgv_Paramstr AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk1_val,
              tk2_val,
              concat((CASE
                        WHEN isnull(tk1_val, '') = '' THEN
                          ''
                        ELSE
                          tk1_val
                      END), (CASE
                               WHEN isnull(tk2_val, '') = '' THEN
                                 ''
                               ELSE
                                 concat('|', tk2_val)
                             END))

            INSERT #tresult
                   (caggregate,
                    cost_code,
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
                    regular_unit,
                    regular_amount,
                    overtime_unit,
                    overtime_amount,
                    other_unit,
                    other_amount,
                    reimbursable_unit,
                    reimbursable_amount,
                    fica,
                    medicare,
                    fui,
                    sui,
                    wc,
                    other,
                    phw,
                    vacation,
                    vacation_paid,
                    holiday,
                    holiday_paid,
                    is_holiday_accrued,
                    other2,
                    handling_fee,
                    totalwageshours,
                    totalwagesdollars,
                    --TotalWagesHours2,
                    --TotalWagesDollars2,
                    fringetotal,
                    --FringeTotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull(tk1_val, '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull(tk2_val, '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull(tk3_val, '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   '' AS TK4_name,
                   '' AS TK5_name,
                   '' AS TK6_name,
                   '' AS TK7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   '' AS tk4_val,
                   '' AS tk5_val,
                   '' AS tk6_val,
                   '' AS tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
                   SUM(isnull(regular_unit, 0)) AS regular_units,
                   SUM(isnull(regular_amount, 0)) AS regular_amount,
                   SUM(isnull(overtime_unit, 0)) AS overtime_unit,
                   SUM(isnull(overtime_amount, 0)) AS overtime_amount,
                   SUM(isnull(other_unit, 0)) AS other_unit,
                   SUM(isnull(other_amount, 0)) AS other_amount,
                   SUM(isnull(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(isnull(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(isnull(fica, 0)) AS fica,
                   SUM(isnull(medicare, 0)) AS medicare,
                   SUM(isnull(fui, 0)) AS fui,
                   SUM(isnull(sui, 0)) AS sui,
                   SUM(isnull(wc, 0)) AS wc,
                   SUM(isnull(other_tax, 0)) AS other,
                   SUM(isnull(phw, 0)) AS phw,
                   SUM(isnull(vacation, 0)) AS vacation,
                   SUM(isnull(vacation_paid, 0)) AS vacation_paid,
                   SUM(isnull(holiday, 0)) AS holiday,
                   SUM(isnull(holiday_paid, 0)) AS holiday_paid,
                   MAX(isnull(is_holiday_accrued, 0)) AS is_holiday_accrued,
                   SUM(isnull(other2, 0)) AS other2,
                   SUM(isnull(handling_fee, 0)) AS handling_fee,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)) AS TotalWagesDollars,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(reimbursable_amount, 0)
                       + isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS LineTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @Swgv_Logopath AS logo_path,
                   @Swgv_Eor_Name AS eor_name,
                   @Swgv_Username,
                   @Swgv_Paramstr AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk1_val,
              tk2_val,
              tk3_val,
              concat((CASE
                        WHEN isnull(tk1_val, '') = '' THEN
                          ''
                        ELSE
                          tk1_val
                      END), (CASE
                               WHEN isnull(tk2_val, '') = '' THEN
                                 ''
                               ELSE
                                 concat('|', tk2_val)
                             END), (CASE
                                      WHEN isnull(tk3_val, '') = '' THEN
                                        ''
                                      ELSE
                                        concat('|', tk3_val)
                                    END))

            INSERT #tresult
                   (caggregate,
                    cost_code,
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
                    regular_unit,
                    regular_amount,
                    overtime_unit,
                    overtime_amount,
                    other_unit,
                    other_amount,
                    reimbursable_unit,
                    reimbursable_amount,
                    fica,
                    medicare,
                    fui,
                    sui,
                    wc,
                    other,
                    phw,
                    vacation,
                    vacation_paid,
                    holiday,
                    holiday_paid,
                    is_holiday_accrued,
                    other2,
                    handling_fee,
                    totalwageshours,
                    totalwagesdollars,
                    totalwageshours2,
                    totalwagesdollars2,
                    fringetotal,
                    fringetotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   '' AS TK5_name,
                   '' AS TK6_name,
                   '' AS TK7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   '' AS tk5_val,
                   '' AS tk6_val,
                   '' AS tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
                   SUM(isnull(regular_unit, 0)) AS regular_units,
                   SUM(isnull(regular_amount, 0)) AS regular_amount,
                   SUM(isnull(overtime_unit, 0)) AS overtime_unit,
                   SUM(isnull(overtime_amount, 0)) AS overtime_amount,
                   SUM(isnull(other_unit, 0)) AS other_unit,
                   SUM(isnull(other_amount, 0)) AS other_amount,
                   SUM(isnull(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(isnull(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(isnull(fica, 0)) AS fica,
                   SUM(isnull(medicare, 0)) AS medicare,
                   SUM(isnull(fui, 0)) AS fui,
                   SUM(isnull(sui, 0)) AS sui,
                   SUM(isnull(wc, 0)) AS wc,
                   SUM(isnull(other_tax, 0)) AS other,
                   SUM(isnull(phw, 0)) AS phw,
                   SUM(isnull(vacation, 0)) AS vacation,
                   SUM(isnull(vacation_paid, 0)) AS vacation_paid,
                   SUM(isnull(holiday, 0)) AS holiday,
                   SUM(isnull(holiday_paid, 0)) AS holiday_paid,
                   MAX(isnull(is_holiday_accrued, 0)) AS is_holiday_accrued,
                   SUM(isnull(other2, 0)) AS other2,
                   SUM(isnull(handling_fee, 0)) AS handling_fee,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)) AS TotalWagesDollars,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS TotalWagesDollars2,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(other2, 0) + isnull(handling_fee, 0)) AS FringeTotal2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(reimbursable_amount, 0)
                       + isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS LineTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @Swgv_Logopath AS logo_path,
                   @Swgv_Eor_Name AS eor_name,
                   @Swgv_Username,
                   @Swgv_Paramstr AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk4_name,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              concat((CASE
                        WHEN isnull(tk1_val, '') = '' THEN
                          ''
                        ELSE
                          tk1_val
                      END), (CASE
                               WHEN isnull(tk2_val, '') = '' THEN
                                 ''
                               ELSE
                                 concat('|', tk2_val)
                             END), (CASE
                                      WHEN isnull(tk3_val, '') = '' THEN
                                        ''
                                      ELSE
                                        concat('|', tk3_val)
                                    END), (CASE
                                             WHEN isnull(tk4_val, '') = '' THEN
                                               ''
                                             ELSE
                                               concat('|', tk4_val)
                                           END))

            INSERT #tresult
                   (caggregate,
                    cost_code,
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
                    regular_unit,
                    regular_amount,
                    overtime_unit,
                    overtime_amount,
                    other_unit,
                    other_amount,
                    reimbursable_unit,
                    reimbursable_amount,
                    fica,
                    medicare,
                    fui,
                    sui,
                    wc,
                    other,
                    phw,
                    vacation,
                    vacation_paid,
                    holiday,
                    holiday_paid,
                    is_holiday_accrued,
                    other2,
                    handling_fee,
                    totalwageshours,
                    totalwagesdollars,
                    totalwageshours2,
                    totalwagesdollars2,
                    fringetotal,
                    fringetotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) + (CASE
                                                      WHEN isnull((tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + tk5_val
                                                    END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   '' AS TK6_name,
                   '' AS TK7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   '' AS tk6_val,
                   '' AS tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
                   SUM(isnull(regular_unit, 0)) AS regular_units,
                   SUM(isnull(regular_amount, 0)) AS regular_amount,
                   SUM(isnull(overtime_unit, 0)) AS overtime_unit,
                   SUM(isnull(overtime_amount, 0)) AS overtime_amount,
                   SUM(isnull(other_unit, 0)) AS other_unit,
                   SUM(isnull(other_amount, 0)) AS other_amount,
                   SUM(isnull(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(isnull(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(isnull(fica, 0)) AS fica,
                   SUM(isnull(medicare, 0)) AS medicare,
                   SUM(isnull(fui, 0)) AS fui,
                   SUM(isnull(sui, 0)) AS sui,
                   SUM(isnull(wc, 0)) AS wc,
                   SUM(isnull(other_tax, 0)) AS other,
                   SUM(isnull(phw, 0)) AS phw,
                   SUM(isnull(vacation, 0)) AS vacation,
                   SUM(isnull(vacation_paid, 0)) AS vacation_paid,
                   SUM(isnull(holiday, 0)) AS holiday,
                   SUM(isnull(holiday_paid, 0)) AS holiday_paid,
                   MAX(isnull(is_holiday_accrued, 0)) AS is_holiday_accrued,
                   SUM(isnull(other2, 0)) AS other2,
                   SUM(isnull(handling_fee, 0)) AS handling_fee,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)) AS TotalWagesDollars,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS TotalWagesDollars2,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(other2, 0) + isnull(handling_fee, 0)) AS FringeTotal2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(reimbursable_amount, 0)
                       + isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS LineTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @Swgv_Logopath AS logo_path,
                   @Swgv_Eor_Name AS eor_name,
                   @Swgv_Username,
                   @Swgv_Paramstr AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
                   AND isnull((tk5_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk4_name,
              tk5_name,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              (CASE
                 WHEN isnull((tk1_val), '') = '' THEN
                   ''
                 ELSE
                   tk1_val
               END) + concat((CASE
                                WHEN isnull(tk1_val, '') = '' THEN
                                  ''
                                ELSE
                                  tk1_val
                              END), (CASE
                                       WHEN isnull(tk2_val, '') = '' THEN
                                         ''
                                       ELSE
                                         concat('|', tk2_val)
                                     END), (CASE
                                              WHEN isnull(tk3_val, '') = '' THEN
                                                ''
                                              ELSE
                                                concat('|', tk3_val)
                                            END), (CASE
                                                     WHEN isnull(tk4_val, '') = '' THEN
                                                       ''
                                                     ELSE
                                                       concat('|', tk4_val)
                                                   END), (CASE
                                                            WHEN isnull(tk5_val, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              concat('|', tk5_val)
                                                          END))

            INSERT #tresult
                   (caggregate,
                    cost_code,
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
                    regular_unit,
                    regular_amount,
                    overtime_unit,
                    overtime_amount,
                    other_unit,
                    other_amount,
                    reimbursable_unit,
                    reimbursable_amount,
                    fica,
                    medicare,
                    fui,
                    sui,
                    wc,
                    other,
                    phw,
                    vacation,
                    vacation_paid,
                    holiday,
                    holiday_paid,
                    is_holiday_accrued,
                    other2,
                    handling_fee,
                    totalwageshours,
                    totalwagesdollars,
                    totalwageshours2,
                    totalwagesdollars2,
                    fringetotal,
                    fringetotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) + (CASE
                                                      WHEN isnull((tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + tk5_val
                                                    END) + (CASE
                                                              WHEN isnull((tk6_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                '|' + tk6_val
                                                            END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   tk6_name,
                   '' AS TK7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   '' AS tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
                   SUM(isnull(regular_unit, 0)) AS regular_units,
                   SUM(isnull(regular_amount, 0)) AS regular_amount,
                   SUM(isnull(overtime_unit, 0)) AS overtime_unit,
                   SUM(isnull(overtime_amount, 0)) AS overtime_amount,
                   SUM(isnull(other_unit, 0)) AS other_unit,
                   SUM(isnull(other_amount, 0)) AS other_amount,
                   SUM(isnull(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(isnull(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(isnull(fica, 0)) AS fica,
                   SUM(isnull(medicare, 0)) AS medicare,
                   SUM(isnull(fui, 0)) AS fui,
                   SUM(isnull(sui, 0)) AS sui,
                   SUM(isnull(wc, 0)) AS wc,
                   SUM(isnull(other_tax, 0)) AS other,
                   SUM(isnull(phw, 0)) AS phw,
                   SUM(isnull(vacation, 0)) AS vacation,
                   SUM(isnull(vacation_paid, 0)) AS vacation_paid,
                   SUM(isnull(holiday, 0)) AS holiday,
                   SUM(isnull(holiday_paid, 0)) AS holiday_paid,
                   MAX(isnull(is_holiday_accrued, 0)) AS is_holiday_accrued,
                   SUM(isnull(other2, 0)) AS other2,
                   SUM(isnull(handling_fee, 0)) AS handling_fee,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)) AS TotalWagesDollars,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS TotalWagesDollars2,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(other2, 0) + isnull(handling_fee, 0)) AS FringeTotal2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(reimbursable_amount, 0)
                       + isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS LineTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @Swgv_Logopath AS logo_path,
                   @Swgv_Eor_Name AS eor_name,
                   @Swgv_Username,
                   @Swgv_Paramstr AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
                   AND isnull((tk5_val), '') <> ''
                   AND isnull((tk6_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk4_name,
              tk5_name,
              tk6_name,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              (CASE
                 WHEN isnull((tk1_val), '') = '' THEN
                   ''
                 ELSE
                   tk1_val
               END) + concat((CASE
                                WHEN isnull(tk1_val, '') = '' THEN
                                  ''
                                ELSE
                                  tk1_val
                              END), (CASE
                                       WHEN isnull(tk2_val, '') = '' THEN
                                         ''
                                       ELSE
                                         concat('|', tk2_val)
                                     END), (CASE
                                              WHEN isnull(tk3_val, '') = '' THEN
                                                ''
                                              ELSE
                                                concat('|', tk3_val)
                                            END), (CASE
                                                     WHEN isnull(tk4_val, '') = '' THEN
                                                       ''
                                                     ELSE
                                                       concat('|', tk4_val)
                                                   END), (CASE
                                                            WHEN isnull(tk5_val, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              concat('|', tk5_val)
                                                          END), (CASE
                                                                   WHEN isnull(tk6_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     concat('|', tk6_val)
                                                                 END))

            INSERT #tresult
                   (caggregate,
                    cost_code,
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
                    regular_unit,
                    regular_amount,
                    overtime_unit,
                    overtime_amount,
                    other_unit,
                    other_amount,
                    reimbursable_unit,
                    reimbursable_amount,
                    fica,
                    medicare,
                    fui,
                    sui,
                    wc,
                    other,
                    phw,
                    vacation,
                    vacation_paid,
                    holiday,
                    holiday_paid,
                    is_holiday_accrued,
                    other2,
                    handling_fee,
                    totalwageshours,
                    totalwagesdollars,
                    totalwageshours2,
                    totalwagesdollars2,
                    fringetotal,
                    fringetotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) + (CASE
                                                      WHEN isnull((tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + tk5_val
                                                    END) + (CASE
                                                              WHEN isnull((tk6_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                '|' + tk6_val
                                                            END) + (CASE
                                                                      WHEN isnull((tk7_val), '') = '' THEN
                                                                        ''
                                                                      ELSE
                                                                        '|' + tk7_val
                                                                    END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   tk6_name,
                   tk7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
                   SUM(isnull(regular_unit, 0)) AS regular_units,
                   SUM(isnull(regular_amount, 0)) AS regular_amount,
                   SUM(isnull(overtime_unit, 0)) AS overtime_unit,
                   SUM(isnull(overtime_amount, 0)) AS overtime_amount,
                   SUM(isnull(other_unit, 0)) AS other_unit,
                   SUM(isnull(other_amount, 0)) AS other_amount,
                   SUM(isnull(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(isnull(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(isnull(fica, 0)) AS fica,
                   SUM(isnull(medicare, 0)) AS medicare,
                   SUM(isnull(fui, 0)) AS fui,
                   SUM(isnull(sui, 0)) AS sui,
                   SUM(isnull(wc, 0)) AS wc,
                   SUM(isnull(other_tax, 0)) AS other,
                   SUM(isnull(phw, 0)) AS phw,
                   SUM(isnull(vacation, 0)) AS vacation,
                   SUM(isnull(vacation_paid, 0)) AS vacation_paid,
                   SUM(isnull(holiday, 0)) AS holiday,
                   SUM(isnull(holiday_paid, 0)) AS holiday_paid,
                   MAX(isnull(is_holiday_accrued, 0)) AS is_holiday_accrued,
                   SUM(isnull(other2, 0)) AS other2,
                   SUM(isnull(handling_fee, 0)) AS handling_fee,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)) AS TotalWagesDollars,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS TotalWagesDollars2,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(other2, 0) + isnull(handling_fee, 0)) AS FringeTotal2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(reimbursable_amount, 0)
                       + isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS LineTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @Swgv_Logopath AS logo_path,
                   @Swgv_Eor_Name AS eor_name,
                   @Swgv_Username,
                   @Swgv_Paramstr AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
                   AND isnull((tk5_val), '') <> ''
                   AND isnull((tk6_val), '') <> ''
                   AND isnull((tk7_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk4_name,
              tk5_name,
              tk6_name,
              tk7_name,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              tk7_val,
              (CASE
                 WHEN isnull((tk1_val), '') = '' THEN
                   ''
                 ELSE
                   tk1_val
               END) + concat((CASE
                                WHEN isnull(tk1_val, '') = '' THEN
                                  ''
                                ELSE
                                  tk1_val
                              END), (CASE
                                       WHEN isnull(tk2_val, '') = '' THEN
                                         ''
                                       ELSE
                                         concat('|', tk2_val)
                                     END), (CASE
                                              WHEN isnull(tk3_val, '') = '' THEN
                                                ''
                                              ELSE
                                                concat('|', tk3_val)
                                            END), (CASE
                                                     WHEN isnull(tk4_val, '') = '' THEN
                                                       ''
                                                     ELSE
                                                       concat('|', tk4_val)
                                                   END), (CASE
                                                            WHEN isnull(tk5_val, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              concat('|', tk5_val)
                                                          END), (CASE
                                                                   WHEN isnull(tk6_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     concat('|', tk6_val)
                                                                 END), (CASE
                                                                          WHEN isnull(tk7_val, '') = '' THEN
                                                                            ''
                                                                          ELSE
                                                                            concat('|', tk7_val)
                                                                        END))

            INSERT #tresult
                   (caggregate,
                    cost_code,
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
                    regular_unit,
                    regular_amount,
                    overtime_unit,
                    overtime_amount,
                    other_unit,
                    other_amount,
                    reimbursable_unit,
                    reimbursable_amount,
                    fica,
                    medicare,
                    fui,
                    sui,
                    wc,
                    other,
                    phw,
                    vacation,
                    vacation_paid,
                    holiday,
                    holiday_paid,
                    is_holiday_accrued,
                    other2,
                    handling_fee,
                    totalwageshours,
                    totalwagesdollars,
                    totalwageshours2,
                    totalwagesdollars2,
                    fringetotal,
                    fringetotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) + (CASE
                                                      WHEN isnull((tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + tk5_val
                                                    END) + (CASE
                                                              WHEN isnull((tk6_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                '|' + tk6_val
                                                            END) + (CASE
                                                                      WHEN isnull((tk7_val), '') = '' THEN
                                                                        ''
                                                                      ELSE
                                                                        '|' + tk7_val
                                                                    END) + (CASE
                                                                              WHEN isnull((tk8_val), '') = '' THEN
                                                                                ''
                                                                              ELSE
                                                                                '|' + tk8_val
                                                                            END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   tk6_name,
                   tk7_name,
                   tk8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
                   SUM(isnull(regular_unit, 0)) AS regular_units,
                   SUM(isnull(regular_amount, 0)) AS regular_amount,
                   SUM(isnull(overtime_unit, 0)) AS overtime_unit,
                   SUM(isnull(overtime_amount, 0)) AS overtime_amount,
                   SUM(isnull(other_unit, 0)) AS other_unit,
                   SUM(isnull(other_amount, 0)) AS other_amount,
                   SUM(isnull(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(isnull(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(isnull(fica, 0)) AS fica,
                   SUM(isnull(medicare, 0)) AS medicare,
                   SUM(isnull(fui, 0)) AS fui,
                   SUM(isnull(sui, 0)) AS sui,
                   SUM(isnull(wc, 0)) AS wc,
                   SUM(isnull(other_tax, 0)) AS other,
                   SUM(isnull(phw, 0)) AS phw,
                   SUM(isnull(vacation, 0)) AS vacation,
                   SUM(isnull(vacation_paid, 0)) AS vacation_paid,
                   SUM(isnull(holiday, 0)) AS holiday,
                   SUM(isnull(holiday_paid, 0)) AS holiday_paid,
                   MAX(isnull(is_holiday_accrued, 0)) AS is_holiday_accrued,
                   SUM(isnull(other2, 0)) AS other2,
                   SUM(isnull(handling_fee, 0)) AS handling_fee,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)) AS TotalWagesDollars,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS TotalWagesDollars2,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(other2, 0) + isnull(handling_fee, 0)) AS FringeTotal2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(reimbursable_amount, 0)
                       + isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS LineTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @Swgv_Logopath AS logo_path,
                   @Swgv_Eor_Name AS eor_name,
                   @Swgv_Username,
                   @Swgv_Paramstr AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
                   AND isnull((tk5_val), '') <> ''
                   AND isnull((tk6_val), '') <> ''
                   AND isnull((tk7_val), '') <> ''
                   AND isnull((tk8_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk4_name,
              tk5_name,
              tk6_name,
              tk7_name,
              tk8_name,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              tk7_val,
              tk8_val,
              concat((CASE
                        WHEN isnull(tk1_val, '') = '' THEN
                          ''
                        ELSE
                          tk1_val
                      END), (CASE
                               WHEN isnull(tk2_val, '') = '' THEN
                                 ''
                               ELSE
                                 concat('|', tk2_val)
                             END), (CASE
                                      WHEN isnull(tk3_val, '') = '' THEN
                                        ''
                                      ELSE
                                        concat('|', tk3_val)
                                    END), (CASE
                                             WHEN isnull(tk4_val, '') = '' THEN
                                               ''
                                             ELSE
                                               concat('|', tk4_val)
                                           END), (CASE
                                                    WHEN isnull(tk5_val, '') = '' THEN
                                                      ''
                                                    ELSE
                                                      concat('|', tk5_val)
                                                  END), (CASE
                                                           WHEN isnull(tk6_val, '') = '' THEN
                                                             ''
                                                           ELSE
                                                             concat('|', tk6_val)
                                                         END), (CASE
                                                                  WHEN isnull(tk7_val, '') = '' THEN
                                                                    ''
                                                                  ELSE
                                                                    concat('|', tk7_val)
                                                                END), (CASE
                                                                         WHEN isnull(tk8_val, '') = '' THEN
                                                                           ''
                                                                         ELSE
                                                                           concat('|', tk8_val)
                                                                       END))

            INSERT #tresult
                   (caggregate,
                    cost_code,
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
                    regular_unit,
                    regular_amount,
                    overtime_unit,
                    overtime_amount,
                    other_unit,
                    other_amount,
                    reimbursable_unit,
                    reimbursable_amount,
                    fica,
                    medicare,
                    fui,
                    sui,
                    wc,
                    other,
                    phw,
                    vacation,
                    vacation_paid,
                    holiday,
                    holiday_paid,
                    is_holiday_accrued,
                    other2,
                    handling_fee,
                    totalwageshours,
                    totalwagesdollars,
                    totalwageshours2,
                    totalwagesdollars2,
                    fringetotal,
                    fringetotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) + (CASE
                                                      WHEN isnull((tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + tk5_val
                                                    END) + (CASE
                                                              WHEN isnull((tk6_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                '|' + tk6_val
                                                            END) + (CASE
                                                                      WHEN isnull((tk7_val), '') = '' THEN
                                                                        ''
                                                                      ELSE
                                                                        '|' + tk7_val
                                                                    END) + (CASE
                                                                              WHEN isnull((tk8_val), '') = '' THEN
                                                                                ''
                                                                              ELSE
                                                                                '|' + tk8_val
                                                                            END) + (CASE
                                                                                      WHEN isnull((tk9_val), '') = '' THEN
                                                                                        ''
                                                                                      ELSE
                                                                                        '|' + tk9_val
                                                                                    END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   tk6_name,
                   tk7_name,
                   tk8_name,
                   tk9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   tk9_val,
                   '' AS tk10_val,
                   SUM(isnull(regular_unit, 0)) AS regular_units,
                   SUM(isnull(regular_amount, 0)) AS regular_amount,
                   SUM(isnull(overtime_unit, 0)) AS overtime_unit,
                   SUM(isnull(overtime_amount, 0)) AS overtime_amount,
                   SUM(isnull(other_unit, 0)) AS other_unit,
                   SUM(isnull(other_amount, 0)) AS other_amount,
                   SUM(isnull(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(isnull(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(isnull(fica, 0)) AS fica,
                   SUM(isnull(medicare, 0)) AS medicare,
                   SUM(isnull(fui, 0)) AS fui,
                   SUM(isnull(sui, 0)) AS sui,
                   SUM(isnull(wc, 0)) AS wc,
                   SUM(isnull(other_tax, 0)) AS other,
                   SUM(isnull(phw, 0)) AS phw,
                   SUM(isnull(vacation, 0)) AS vacation,
                   SUM(isnull(vacation_paid, 0)) AS vacation_paid,
                   SUM(isnull(holiday, 0)) AS holiday,
                   SUM(isnull(holiday_paid, 0)) AS holiday_paid,
                   MAX(isnull(is_holiday_accrued, 0)) AS is_holiday_accrued,
                   SUM(isnull(other2, 0)) AS other2,
                   SUM(isnull(handling_fee, 0)) AS handling_fee,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)) AS TotalWagesDollars,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS TotalWagesDollars2,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(other2, 0) + isnull(handling_fee, 0)) AS FringeTotal2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(reimbursable_amount, 0)
                       + isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS LineTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @Swgv_Logopath AS logo_path,
                   @Swgv_Eor_Name AS eor_name,
                   @Swgv_Username,
                   @Swgv_Paramstr AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
                   AND isnull((tk5_val), '') <> ''
                   AND isnull((tk6_val), '') <> ''
                   AND isnull((tk7_val), '') <> ''
                   AND isnull((tk8_val), '') <> ''
                   AND isnull((tk9_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk4_name,
              tk5_name,
              tk6_name,
              tk7_name,
              tk8_name,
              tk9_name,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              tk7_val,
              tk8_val,
              tk9_val,
              (CASE
                 WHEN isnull((tk1_val), '') = '' THEN
                   ''
                 ELSE
                   tk1_val
               END) + concat((CASE
                                WHEN isnull(tk1_val, '') = '' THEN
                                  ''
                                ELSE
                                  tk1_val
                              END), (CASE
                                       WHEN isnull(tk2_val, '') = '' THEN
                                         ''
                                       ELSE
                                         concat('|', tk2_val)
                                     END), (CASE
                                              WHEN isnull(tk3_val, '') = '' THEN
                                                ''
                                              ELSE
                                                concat('|', tk3_val)
                                            END), (CASE
                                                     WHEN isnull(tk4_val, '') = '' THEN
                                                       ''
                                                     ELSE
                                                       concat('|', tk4_val)
                                                   END), (CASE
                                                            WHEN isnull(tk5_val, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              concat('|', tk5_val)
                                                          END), (CASE
                                                                   WHEN isnull(tk6_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     concat('|', tk6_val)
                                                                 END), (CASE
                                                                          WHEN isnull(tk7_val, '') = '' THEN
                                                                            ''
                                                                          ELSE
                                                                            concat('|', tk7_val)
                                                                        END), (CASE
                                                                                 WHEN isnull(tk8_val, '') = '' THEN
                                                                                   ''
                                                                                 ELSE
                                                                                   concat('|', tk8_val)
                                                                               END), (CASE
                                                                                        WHEN isnull(tk9_val, '') = '' THEN
                                                                                          ''
                                                                                        ELSE
                                                                                          concat('|', tk9_val)
                                                                                      END))

            INSERT #tresult
                   (caggregate,
                    cost_code,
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
                    regular_unit,
                    regular_amount,
                    overtime_unit,
                    overtime_amount,
                    other_unit,
                    other_amount,
                    reimbursable_unit,
                    reimbursable_amount,
                    fica,
                    medicare,
                    fui,
                    sui,
                    wc,
                    other,
                    phw,
                    vacation,
                    vacation_paid,
                    holiday,
                    holiday_paid,
                    is_holiday_accrued,
                    other2,
                    handling_fee,
                    totalwageshours,
                    totalwagesdollars,
                    totalwageshours2,
                    totalwagesdollars2,
                    fringetotal,
                    fringetotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) + (CASE
                                                      WHEN isnull((tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + tk5_val
                                                    END) + (CASE
                                                              WHEN isnull((tk6_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                '|' + tk6_val
                                                            END) + (CASE
                                                                      WHEN isnull((tk7_val), '') = '' THEN
                                                                        ''
                                                                      ELSE
                                                                        '|' + tk7_val
                                                                    END) + (CASE
                                                                              WHEN isnull((tk8_val), '') = '' THEN
                                                                                ''
                                                                              ELSE
                                                                                '|' + tk8_val
                                                                            END) + (CASE
                                                                                      WHEN isnull((tk9_val), '') = '' THEN
                                                                                        ''
                                                                                      ELSE
                                                                                        '|' + tk9_val
                                                                                    END) + (CASE
                                                                                              WHEN isnull((tk10_val), '') = '' THEN
                                                                                                ''
                                                                                              ELSE
                                                                                                '|' + tk10_val
                                                                                            END) AS cost_code,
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
                   SUM(isnull(regular_unit, 0)) AS regular_units,
                   SUM(isnull(regular_amount, 0)) AS regular_amount,
                   SUM(isnull(overtime_unit, 0)) AS overtime_unit,
                   SUM(isnull(overtime_amount, 0)) AS overtime_amount,
                   SUM(isnull(other_unit, 0)) AS other_unit,
                   SUM(isnull(other_amount, 0)) AS other_amount,
                   SUM(isnull(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(isnull(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(isnull(fica, 0)) AS fica,
                   SUM(isnull(medicare, 0)) AS medicare,
                   SUM(isnull(fui, 0)) AS fui,
                   SUM(isnull(sui, 0)) AS sui,
                   SUM(isnull(wc, 0)) AS wc,
                   SUM(isnull(other_tax, 0)) AS other,
                   SUM(isnull(phw, 0)) AS phw,
                   SUM(isnull(vacation, 0)) AS vacation,
                   SUM(isnull(vacation_paid, 0)) AS vacation_paid,
                   SUM(isnull(holiday, 0)) AS holiday,
                   SUM(isnull(holiday_paid, 0)) AS holiday_paid,
                   MAX(isnull(is_holiday_accrued, 0)) AS is_holiday_accrued,
                   SUM(isnull(other2, 0)) AS other2,
                   SUM(isnull(handling_fee, 0)) AS handling_fee,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)) AS TotalWagesDollars,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS TotalWagesDollars2,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(other2, 0) + isnull(handling_fee, 0)) AS FringeTotal2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(reimbursable_amount, 0)
                       + isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS LineTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @Swgv_Logopath AS logo_path,
                   @Swgv_Eor_Name AS eor_name,
                   @Swgv_Username,
                   @Swgv_Paramstr AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
                   AND isnull((tk5_val), '') <> ''
                   AND isnull((tk6_val), '') <> ''
                   AND isnull((tk7_val), '') <> ''
                   AND isnull((tk8_val), '') <> ''
                   AND isnull((tk9_val), '') <> ''
                   AND isnull((tk10_val), '') <> ''
            GROUP  BY
              aggregateby,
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
              (CASE
                 WHEN isnull((tk1_val), '') = '' THEN
                   ''
                 ELSE
                   tk1_val
               END) + concat((CASE
                                WHEN isnull(tk1_val, '') = '' THEN
                                  ''
                                ELSE
                                  tk1_val
                              END), (CASE
                                       WHEN isnull(tk2_val, '') = '' THEN
                                         ''
                                       ELSE
                                         concat('|', tk2_val)
                                     END), (CASE
                                              WHEN isnull(tk3_val, '') = '' THEN
                                                ''
                                              ELSE
                                                concat('|', tk3_val)
                                            END), (CASE
                                                     WHEN isnull(tk4_val, '') = '' THEN
                                                       ''
                                                     ELSE
                                                       concat('|', tk4_val)
                                                   END), (CASE
                                                            WHEN isnull(tk5_val, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              concat('|', tk5_val)
                                                          END), (CASE
                                                                   WHEN isnull(tk6_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     concat('|', tk6_val)
                                                                 END), (CASE
                                                                          WHEN isnull(tk7_val, '') = '' THEN
                                                                            ''
                                                                          ELSE
                                                                            concat('|', tk7_val)
                                                                        END), (CASE
                                                                                 WHEN isnull(tk8_val, '') = '' THEN
                                                                                   ''
                                                                                 ELSE
                                                                                   concat('|', tk8_val)
                                                                               END), (CASE
                                                                                        WHEN isnull(tk9_val, '') = '' THEN
                                                                                          ''
                                                                                        ELSE
                                                                                          concat('|', tk9_val)
                                                                                      END), (CASE
                                                                                               WHEN isnull(tk10_val, '') = '' THEN
                                                                                                 ''
                                                                                               ELSE
                                                                                                 concat('|', tk10_val)
                                                                                             END))

            SELECT caggregate,
                   batch_number,
                   invoice_number,
                   client_name,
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
                   project_name,
                   job_number,
                   invoice_date,
                   min_invoice_work_date,
                   max_invoice_work_date,
                   work_date_first,
                   work_date_last,
                   cost_code,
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
                   occupation,
                   union_name,
                   is_corp,
                   employee_name,
                   social_security,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   other,
                   phw,
                   vacation,
                   vacation_paid,
                   holiday,
                   holiday_paid,
                   is_holiday_accrued,
                   other2,
                   handling_fee,
                   totalwageshours,
                   totalwagesdollars,
                   totalwageshours2,
                   totalwagesdollars2,
                   fringetotal,
                   fringetotal2,
                   linetotal,
                   eff_rate_numerator,
                   eff_rate_denominator,
                   lbilldedu,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   logo_path,
                   eor_name,
                   user_name,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
                   parameters
            FROM   #tresult
            ORDER  BY
              caggregate,
              ccustprdno,
              ccattype,
              cost_code,
              employee_name

            SELECT *
            FROM   #tresult
        END
      ELSE
        BEGIN
            INSERT #tresult
                   (caggregate,
                    batch_number,
                    invoice_number,
                    client_name,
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
                    project_name,
                    job_number,
                    invoice_date,
                    min_invoice_work_date,
                    max_invoice_work_date,
                    work_date_first,
                    work_date_last,
                    cost_code,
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
                    occupation,
                    union_name,
                    is_corp,
                    ideor_employee,
                    employee_name,
                    social_security,
                    regular_unit,
                    regular_amount,
                    overtime_unit,
                    overtime_amount,
                    other_unit,
                    other_amount,
                    reimbursable_unit,
                    reimbursable_amount,
                    fica,
                    medicare,
                    fui,
                    sui,
                    wc,
                    other,
                    phw,
                    vacation,
                    vacation_paid,
                    holiday,
                    holiday_paid,
                    is_holiday_accrued,
                    other2,
                    handling_fee,
                    totalwageshours,
                    totalwagesdollars,
                    totalwageshours2,
                    totalwagesdollars2,
                    fringetotal,
                    fringetotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    lbilldedu,
                    ccattype,
                    ccatdesc,
                    cpono,
                    ccustprdno,
                    cprddesc,
                    ccostdesc,
                    cempyco,
                    cfedid,
                    logo_path,
                    eor_name,
                    user_name,
                    process_center_name,
                    pc_addr_line_1,
                    pc_addr_line_2,
                    pc_addr_city,
                    pc_addr_state,
                    pc_addr_zip,
                    pc_country,
                    pc_phone,
                    parameters)
            SELECT aggregateby,
                   --	idbatch,
                   idbatch_group AS batch_number,
                   invoice_number,
                   client_name,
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
                   project_name,
                   --		idproject AS job_number,
                   MAX(job_number) AS job_number,
                   invoice_date,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   cost_code,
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
                   occupation,
                   union_name,
                   MAX(is_corp) AS is_corp,
                   ideor_employee,
                   employee_name,
                   social_security,
                   SUM(isnull(regular_unit, 0)) AS regular_units,
                   SUM(isnull(regular_amount, 0)) AS regular_amount,
                   SUM(isnull(overtime_unit, 0)) AS overtime_unit,
                   SUM(isnull(overtime_amount, 0)) AS overtime_amount,
                   SUM(isnull(other_unit, 0)) AS other_unit,
                   SUM(isnull(other_amount, 0)) AS other_amount,
                   SUM(isnull(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(isnull(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(isnull(fica, 0)) AS fica,
                   SUM(isnull(medicare, 0)) AS medicare,
                   SUM(isnull(fui, 0)) AS fui,
                   SUM(isnull(sui, 0)) AS sui,
                   SUM(isnull(wc, 0)) AS wc,
                   SUM(isnull(other_tax, 0)) AS other,
                   SUM(isnull(phw, 0)) AS phw,
                   SUM(isnull(vacation, 0)) AS vacation,
                   SUM(isnull(vacation_paid, 0)) AS vacation_paid,
                   SUM(isnull(holiday, 0)) AS holiday,
                   SUM(isnull(holiday_paid, 0)) AS holiday_paid,
                   MAX(isnull(is_holiday_accrued, 0)) AS is_holiday_accrued,
                   SUM(isnull(other2, 0)) AS other2,
                   SUM(isnull(handling_fee, 0)) AS handling_fee,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)) AS TotalWagesDollars,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS TotalWagesDollars2,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(other2, 0) + isnull(handling_fee, 0)) AS FringeTotal2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(reimbursable_amount, 0)
                       + isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS LineTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   NULL AS lbilldedu,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   @Swgv_Logopath AS logo_path,
                   @Swgv_Eor_Name AS eor_name,
                   @Swgv_Username,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
                   @Swgv_Paramstr AS parameters
            FROM   #tworking
            GROUP  BY
              aggregateby,
              idbatch_group,
              invoice_number,
              client_name,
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
              project_name,
              idproject,
              invoice_date,
              min_aggregateby_work_date,
              max_aggregateby_work_date,
              work_date_first,
              work_date_last,
              cost_code,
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
              occupation,
              union_name,
              ideor_employee,
              employee_name,
              social_security,
              ccattype,
              ccatdesc,
              cpono,
              ccustprdno,
              cprddesc,
              ccostdesc,
              cempyco,
              cfedid,
              process_center_name,
              pc_addr_line_1,
              pc_addr_line_2,
              pc_addr_city,
              pc_addr_state,
              pc_addr_zip,
              pc_country,
              pc_phone

            IF @P_Report_Type = 2 -- called from another SP, only want tResult, not the resultset (SELECT)
              RETURN
                SELECT caggregate,
                       batch_number,
                       invoice_number,
                       client_name,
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
                       project_name,
                       job_number,
                       invoice_date,
                       min_invoice_work_date,
                       max_invoice_work_date,
                       work_date_first,
                       work_date_last,
                       cost_code,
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
                       occupation,
                       union_name,
                       is_corp,
                       employee_name,
                       social_security,
                       regular_unit,
                       regular_amount,
                       overtime_unit,
                       overtime_amount,
                       other_unit,
                       other_amount,
                       reimbursable_unit,
                       reimbursable_amount,
                       fica,
                       medicare,
                       fui,
                       sui,
                       wc,
                       other,
                       phw,
                       vacation,
                       vacation_paid,
                       holiday,
                       holiday_paid,
                       is_holiday_accrued,
                       other2,
                       handling_fee,
                       totalwageshours,
                       totalwagesdollars,
                       totalwageshours2,
                       totalwagesdollars2,
                       fringetotal,
                       fringetotal2,
                       linetotal,
                       eff_rate_numerator,
                       eff_rate_denominator,
                       lbilldedu,
                       ccattype,
                       ccatdesc,
                       cpono,
                       ccustprdno,
                       cprddesc,
                       ccostdesc,
                       cempyco,
                       cfedid,
                       logo_path,
                       eor_name,
                       user_name,
                       process_center_name,
                       pc_addr_line_1,
                       pc_addr_line_2,
                       pc_addr_city,
                       pc_addr_state,
                       pc_addr_zip,
                       pc_country,
                       pc_phone,
                       parameters
                FROM   #tresult
                ORDER  BY
                  caggregate,
                  batch_number,
                  ccustprdno,
                  ccattype,
                  cost_code,
                  employee_name
        END

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tWorkingClone') IS NOT NULL
        DROP TABLE #tworkingclone

      IF OBJECT_ID('tempdb..#tWorkingEarnings') IS NOT NULL
        DROP TABLE #tworkingearnings

      IF OBJECT_ID('tempdb..#tWorkingEarningsClone') IS NOT NULL
        DROP TABLE #tworkingearningsclone

      IF OBJECT_ID('tempdb..#tmpIDs') IS NOT NULL
        DROP TABLE #tmpids

      IF OBJECT_ID('tempdb..#cost_code_list') IS NOT NULL
        DROP TABLE #cost_code_list

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_earnings2') IS NOT NULL
        DROP TABLE #stt_earnings2

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_billings2') IS NOT NULL
        DROP TABLE #stt_billings2

      IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
        DROP TABLE #stt_batch_billings

      IF OBJECT_ID('tempdb..#stt_batch_billings2') IS NOT NULL
        DROP TABLE #stt_batch_billings2

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#stt_fringes2') IS NOT NULL
        DROP TABLE #stt_fringes2
  END 

GO


