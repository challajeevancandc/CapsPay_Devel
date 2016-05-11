SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

Create PROCEDURE [dbo].[rp_stt_earnings_ftv_cpas] @ideor                    VARCHAR(50),
                                                  @idinvoice_group_from     VARCHAR(50),
                                                  @idinvoice_group_to       VARCHAR(50),
                                                  @idinvoice_from           VARCHAR(50),
                                                  @idinvoice_to             VARCHAR(50),
                                                  @invoice_number_from      VARCHAR(50),
                                                  @invoice_number_to        VARCHAR(50),
                                                  @idbatch_from             VARCHAR(50),
                                                  @idbatch_to               VARCHAR(50),
                                                  @idoffice_from            VARCHAR(50),
                                                  @idoffice_to              VARCHAR(50),
                                                  @process_center_name_from VARCHAR(50),
                                                  @process_center_name_to   VARCHAR(50),
                                                  @idclient_from            VARCHAR(50),
                                                  @idclient_to              VARCHAR(50),
                                                  @client_name_from         VARCHAR(100),
                                                  @client_name_to           VARCHAR(100),
                                                  @idproject_from           VARCHAR(50),
                                                  @idproject_to             VARCHAR(50),
                                                  @proj_name_from           VARCHAR(50),
                                                  @proj_name_to             VARCHAR(50),
                                                  @idunionlocal_from        VARCHAR(50),
                                                  @idunionlocal_to          VARCHAR(50),
                                                  @union_id_from            VARCHAR(50),
                                                  @union_id_to              VARCHAR(50),
                                                  @idcontract_from          VARCHAR(50),
                                                  @idcontract_to            VARCHAR(50),
                                                  @contract_name_from       VARCHAR(50),
                                                  @contract_name_to         VARCHAR(50),
                                                  @invoicedate_from         VARCHAR(50),
                                                  @invoicedate_to           VARCHAR(50),
                                                  @checkdate_from           VARCHAR(50),
                                                  @checkdate_to             VARCHAR(50),
                                                  @workstartdate_from       VARCHAR(50),
                                                  @workstartdate_to         VARCHAR(50),
                                                  @workstate_from           VARCHAR(50),
                                                  @workstate_to             VARCHAR(50)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      /*
      CALL rp_stt_earnings_v2(
      	1,NULL,NULL,NULL,NULL,
      	NULL, NULL, NULL, NULL,NULL,NULL,
      	NULL,NULL,NULL,NULL,'SUPPLY & DEMAND, INC.', 'SUPPLY & DEMAND, INC.',
      	NULL,NULL,'SPORTS AUTHORITY --14007','SPORTS AUTHORITY --14007',NULL,NULL,
      	NULL,NULL,NULL,NULL,NULL,NULL,
      	'2014-01-01','2014-03-20',NULL,NULL,NULL,NULL,
      	NULL,NULL);
      
      
      
        IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
      	DROP TABLE #stt_earnings;
      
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
               pay_amount                   DECIMAL(9, 2),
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
               office_addr_line_1           VARCHAR(50),
               office_addr_line_2           VARCHAR(50),
               office_addr_city             VARCHAR(50),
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
               invoice_group_finalized_date DATETIME
            )
      
      
      exec [dbo].[rp_stt_earnings_v2] @ideor                    = null,
                                               @idinvoice_group_from     = null,
                                               @idinvoice_group_to       = null,
                                               @idinvoice_from           = '1000565531',
                                               @idinvoice_to             = '1000565531',
                                               @invoice_number_from      = null,
                                               @invoice_number_to        = null,
                                               @idbatch_from             = null,
                                               @idbatch_to               = null,
                                               @idoffice_from            = null,
                                               @idoffice_to              = null,
                                               @process_center_name_from = null,
                                               @process_center_name_to   = null,
                                               @idclient_from            = null,
                                               @idclient_to              = null,
                                               @client_name_from         = null,
                                               @client_name_to           = null,
                                               @idproject_from           = null,
                                               @idproject_to             = null,
                                               @proj_name_from           = null,
                                               @proj_name_to             = null,
                                               @idunionlocal_from        = null,
                                               @idunionlocal_to          = null,
                                               @union_id_from            = null,
                                               @union_id_to              = null,
                                               @idcontract_from          = null,
                                               @idcontract_to            = null,
                                               @contract_name_from       = null,
                                               @contract_name_to         = null,
                                               @invoicedate_from         = null,
                                               @invoicedate_to           = null,
                                               @checkdate_from           = null,
                                               @checkdate_to             = null,
                                               @workstartdate_from       = null,
                                               @workstartdate_to         = null,
                                               @workstate_from           = null,
                                               @workstate_to             = null
      
      
      
      
      
      
      
      
      */
      BEGIN Try
          IF OBJECT_ID('tempdb..#stt_earnings_clone') IS NOT NULL
            DROP TABLE #stt_earnings_clone;

          IF OBJECT_ID('tempdb..#stt_earnings_clone1') IS NOT NULL
            DROP TABLE #stt_earnings_clone1;

          SELECT *,
                 CAST(0 AS BIGINT) AS idtimecard_gross
          INTO   #stt_earnings_clone1
          FROM   #stt_earnings
          WHERE  1 = 2;

          INSERT INTO #stt_earnings_clone1
                      (idpay_card_gross,
                       idpay_card,
                       is_negative_adjustment,
                       idbatch,
                       idinvoice,
                       batch_type,
                       invoice_num,
                       invoice_date,
                       idinvoice_group,
                       idtimecard_header,
                       idtimecard_day,
                       idpay_sheet,
                       pay_sheet_pay_date,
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
                       pay_multiplier,
                       calc_rate,
                       hourly_scale_rate,
                       pay_units,
                       pay_amount,
                       regular_hours,
                       regular_earnings,
                       overtime_hours,
                       overtime_earnings,
                       vacation_hours,
                       vacation_earnings,
                       holiday_hours,
                       holiday_earnings,
                       pension_hours,
                       invoice_group_pay_date,
                       work_start_date,
                       work_end_date,
                       work_state,
                       idscheduleoccupation,
                       occ_code,
                       occ_description,
                       idpay_type,
                       pay_type,
                       pay_type_description,
                       pay_type_scale,
                       pay_type_is_taxable,
                       pay_type_is_fringeable,
                       pay_type_is_regular_pay,
                       pay_type_is_overtime_pay,
                       pay_type_is_vacation,
                       pay_type_is_holiday,
                       pay_type_is_expense,
                       pay_type_is_session,
                       idunionlocal,
                       union_id,
                       union_description,
                       idcontract,
                       contract_name,
                       contract_description,
                       contract_type,
                       idproject_employee,
                       ideor_employee,
                       eor_employee_last_name,
                       eor_employee_first_name,
                       eor_employee_middle_initial,
                       eor_employee_ssn,
                       eor_loan_out_corp_name,
                       eor_loan_out_corp_fed_id,
                       am_employee_num,
                       pay_card_is_corp,
                       ideor,
                       eor_corp_code,
                       eor_corp_name,
                       idoffice,
                       idoffice_invoice,
                       office_process_center_name,
                       office_addr_line_1,
                       office_addr_line_2,
                       office_addr_city,
                       office_addr_state,
                       office_addr_zip,
                       office_addr_country,
                       office_phone,
                       idclient,
                       client_name,
                       idcost_group,
                       idproject,
                       proj_name,
                       job_number,
                       idclient_prod_job_num,
                       client_prod_job_num,
                       client_prod_job_description,
                       idsignatory,
                       signatory_number,
                       signatory_name,
                       is_fringeable,
                       is_checks_printed,
                       is_sent_to_accounting,
                       invoice_group_finalized_date,
                       idtimecard_gross)
          SELECT     Pc_pay_card_gross.idpay_card_gross,
                     Pc_pay_card.idpay_card,
                     Pc_pay_card.is_negative_adjustment,
                     Pa_batch.idbatch,
                     Pr_invoice.idinvoice,
                     Pa_batch.batch_type,
                     Pr_invoice.invoice_num,
                     Pr_invoice_group.pay_date AS invoice_date,
                     Pr_invoice_group.idinvoice_group,
                     Pc_pay_card.idtimecard_header,
                     Pc_pay_card_gross.idtimecard_day,
                     Pc_pay_card_gross.idpay_sheet,
                     Ps_pay_sheet.pay_date AS pay_sheet_pay_date,
                     Pc_pay_card_gross.tk1_val,
                     Pc_pay_card_gross.tk2_val,
                     Pc_pay_card_gross.tk3_val,
                     Pc_pay_card_gross.tk4_val,
                     Pc_pay_card_gross.tk5_val,
                     Pc_pay_card_gross.tk6_val,
                     Pc_pay_card_gross.tk7_val,
                     Pc_pay_card_gross.tk8_val,
                     Pc_pay_card_gross.tk9_val,
                     Pc_pay_card_gross.tk10_val,
                     Pc_pay_card_gross.multiplier,
                     Pc_pay_card_gross.calc_rate,
                     Pc_pay_card_gross.hourly_scale_rate,
                     Pc_pay_card_gross.pay_units,
                     Pc_pay_card_gross.pay_amount,
                     (CASE
                        WHEN Pr_pay_type.is_regular_pay = 1
                             AND isnull(Pr_pay_type.is_vacation, 0) <> 1
                             AND isnull(Pr_pay_type.is_holiday, 0) <> 1 THEN
                          pay_units
                        ELSE
                          0
                      END) AS regular_hours,
                     (CASE
                        WHEN Pr_pay_type.is_regular_pay = 1
                             AND isnull(Pr_pay_type.is_vacation, 0) <> 1
                             AND isnull(Pr_pay_type.is_holiday, 0) <> 1 THEN
                          pay_amount
                        ELSE
                          0
                      END) AS regular_earnings,
                     (CASE
                        WHEN Pr_pay_type.is_overtime_pay = 1
                             AND isnull(Pr_pay_type.is_vacation, 0) <> 1
                             AND isnull(Pr_pay_type.is_holiday, 0) <> 1 THEN
                          pay_units
                        ELSE
                          0
                      END) AS overtime_hours,
                     (CASE
                        WHEN Pr_pay_type.is_overtime_pay = 1
                             AND isnull(Pr_pay_type.is_vacation, 0) <> 1
                             AND isnull(Pr_pay_type.is_holiday, 0) <> 1 THEN
                          pay_amount
                        ELSE
                          0
                      END) AS overtime_earnings,
                     (CASE
                        WHEN Pr_pay_type.is_vacation = 1 THEN
                          pay_units
                        ELSE
                          0
                      END) AS vacation_hours,
                     (CASE
                        WHEN Pr_pay_type.is_vacation = 1 THEN
                          pay_amount
                        ELSE
                          0
                      END) AS vacation_earnings,
                     (CASE
                        WHEN Pr_pay_type.is_holiday = 1 THEN
                          pay_units
                        ELSE
                          0
                      END) AS holiday_hours,
                     (CASE
                        WHEN Pr_pay_type.is_holiday = 1 THEN
                          pay_amount
                        ELSE
                          0
                      END) AS holiday_earnings,
                     Pc_pay_card_gross.pension_hours,
                     Pr_invoice_group.pay_date AS invoice_group_pay_date,
                     Pc_pay_card_gross.work_start_date,
                     Pc_pay_card_gross.work_end_date,
                     Pc_pay_card_gross.work_state,
                     Pc_pay_card_gross.idscheduleoccupation,
                     Hg_schedule_occupation.occ_code,
                     Hg_schedule_occupation.description AS occ_description,
                     Pc_pay_card_gross.idpay_type,
                     Pr_pay_type.pay_type,
                     Pr_pay_type.description AS pay_type_description,
                     Pr_pay_type.scale AS pay_type_scale,
                     Pr_pay_type.is_taxable AS pay_type_is_taxable,
                     Pr_pay_type.is_fringeable AS pay_type_is_fringeable,
                     Pr_pay_type.is_regular_pay AS pay_type_is_regular_pay,
                     Pr_pay_type.is_overtime_pay AS pay_type_is_overtime_pay,
                     Pr_pay_type.is_vacation AS pay_type_is_vacation,
                     Pr_pay_type.is_holiday AS pay_type_is_holiday,
                     Pr_pay_type.is_expense AS pay_type_is_expense,
                     Pr_pay_type.is_session AS pay_type_is_session,
                     Pc_pay_card_gross.idunionlocal,
                     Ax_union_local.union_id,
                     Ax_union_local.description AS union_description,
                     Pc_pay_card_gross.idcontract,
                     Hg_contract.contract_name,
                     Hg_contract.description AS contract_description,
                     Hg_contract.contract_type,
                     Pc_pay_card_gross.idproject_employee,
                     Pc_pay_card_gross.ideor_employee,
                     Eo_eor_employee.last_name AS eor_employee_last_name,
                     Eo_eor_employee.first_name AS eor_employee_first_name,
                     Eo_eor_employee.middle_initial AS eor_employee_middle_initial,
                     Eo_eor_employee.ssn AS eor_employee_ssn,
                     Eo_eor_loan_out_corp.corp_name AS eor_loan_out_corp_name,
                     Eo_eor_loan_out_corp.fed_id AS eor_loan_out_corp_fed_id,
                     Em_employee.am_employee_num AS am_employee_num,
                     Pc_pay_card.is_corp AS pay_card_is_corp,
                     Pr_invoice_group.ideor,
                     Aa_eor.corp_code AS eor_corp_code,
                     Aa_eor.corp_name AS eor_corp_name,
                     Pr_invoice_group.idoffice,
                     Pr_invoice_group.idoffice_invoice,
                     Ax_office.process_center_name AS office_process_center_name,
                     Ax_office.addr_line_1 AS office_addr_line_1,
                     Ax_office.addr_line_2 AS office_addr_line_2,
                     Ax_office.addr_city AS office_addr_city,
                     Ax_office.addr_state AS office_addr_state,
                     Ax_office.addr_zip AS office_addr_zip,
                     Ax_office.addr_country AS office_addr_country,
                     Ax_office.phone AS office_phone,
                     Pr_invoice_group.idclient,
                     Cl_client.client_name,
                     COALESCE(Cl_project.idcost_group, Cl_client.idcost_group) AS idcost_group,
                     Pr_invoice_group.idproject,
                     Cl_project.proj_name,
                     Cl_project.job_number,
                     Cl_client_prod_job_num.idclient_prod_job_num AS idclient_prod_job_num,
                     Cl_client_prod_job_num.prod_job_num AS client_prod_job_num,
                     Cl_client_prod_job_num.description AS client_prod_job_description,
                     Aa_signatory.idsignatory,
                     Aa_signatory.signatory_number,
                     Aa_signatory.signatory_name,
                     Pc_pay_card_gross.is_fringeable,
                     Pr_invoice_group.is_checks_printed,
                     Pr_invoice_group.is_sent_to_accounting,
                     Pr_invoice_group.finalized_date,
                     Pc_pay_card_gross.idtimecard_gross
          FROM       Pc_pay_card
          INNER JOIN Pa_batch ON Pc_pay_card.idbatch = Pa_batch.idbatch
                                 AND Pc_pay_card.deleted = 0
                                 AND Pa_batch.deleted = 0
          INNER JOIN Cl_project ON Pa_batch.idproject = Cl_project.idproject
          INNER JOIN Cl_client ON Cl_project.idclient = Cl_client.idclient
          INNER JOIN Pr_invoice ON Pa_batch.idinvoice = Pr_invoice.idinvoice
                                   AND Pr_invoice.deleted = 0
          INNER JOIN Pr_invoice_group ON Pr_invoice.idinvoice_group = Pr_invoice_group.idinvoice_group
                                         AND Pr_invoice_group.deleted = 0
          INNER JOIN Tc_timecard_header ON Pc_pay_card.idtimecard_header = Tc_timecard_header.idtimecard_header
                                           AND Tc_timecard_header.deleted = 0
          INNER JOIN Ps_pay_sheet ON Tc_timecard_header.idpay_sheet = Ps_pay_sheet.idpay_sheet
                                     AND Ps_pay_sheet.deleted = 0
          INNER JOIN Pc_pay_card_gross ON Pc_pay_card.idpay_card = Pc_pay_card_gross.idpay_card
                                          AND Pc_pay_card_gross.deleted = 0
          INNER JOIN Pr_pay_type ON Pc_pay_card_gross.idpay_type = Pr_pay_type.idpay_type
          INNER JOIN Aa_eor ON Pr_invoice_group.ideor = Aa_eor.ideor
          LEFT JOIN  Ax_union_local ON Ax_union_local.idunionlocal = Pc_pay_card_gross.idunionlocal
          LEFT JOIN  Hg_contract ON Hg_contract.idcontract = Pc_pay_card_gross.idcontract
          LEFT JOIN  Ax_office ON Ax_office.idoffice = COALESCE(Pr_invoice_group.idoffice_invoice, Pa_batch.idoffice_invoice)
          LEFT JOIN  Hg_schedule_occupation ON Hg_schedule_occupation.idscheduleoccupation = Pc_pay_card_gross.idscheduleoccupation
          LEFT JOIN  Cl_client_prod_job_num ON Cl_client_prod_job_num.idclient_prod_job_num = iif(isnull(Pc_pay_card_gross.idclient_prod_job_num, 0) <> 0, Pc_pay_card_gross.idclient_prod_job_num,
                                                                                              iif(isnull(Pa_batch.idclient_prod_job_num, 0) <> 0,
          Pa_batch.idclient_prod_job_num,
                                                                                              iif(isnull(Cl_project.idclient_prod_job_num, 0) <> 0, Cl_project.idclient_prod_job_num, NULL)))
          LEFT JOIN  Aa_signatory ON Aa_signatory.signatory_number = Cl_project.signatory_number
                                     AND Aa_signatory.ideor = Pr_invoice_group.ideor
                                     AND Aa_signatory.deleted = 0
          LEFT JOIN  Eo_eor_employee ON Eo_eor_employee.ideor_employee = Pc_pay_card_gross.ideor_employee
          LEFT JOIN  Eo_eor_loan_out_corp ON Eo_eor_loan_out_corp.ideor_loan_out_corp = Ps_pay_sheet.ideor_loan_out_corp
          LEFT JOIN  Em_project_employee ON Em_project_employee.idproject_employee = Pc_pay_card_gross.idproject_employee
          LEFT JOIN  Em_employee ON Em_employee.idemployee = Em_project_employee.idemployee
          WHERE      (Aa_eor.ideor = @ideor)
                     AND (@idinvoice_group_from IS NULL
                           OR (Pr_invoice_group.idinvoice_group >= @idinvoice_group_from
                               AND Pr_invoice_group.idinvoice_group <= @idinvoice_group_to))
                     AND (@idinvoice_from IS NULL
                           OR (Pr_invoice.idinvoice >= @idinvoice_from
                               AND Pr_invoice.idinvoice <= @idinvoice_to))
                     AND (@invoice_number_from IS NULL
                           OR (Pr_invoice.invoice_num >= @invoice_number_from
                               AND Pr_invoice.invoice_num <= @invoice_number_to))
                     AND (@idbatch_from IS NULL
                           OR (Pa_batch.idbatch >= @idbatch_from
                               AND Pa_batch.idbatch <= @idbatch_to))
                     AND (@client_name_from IS NULL
                           OR (Cl_client.am_customer_num >= @client_name_from
                               AND Cl_client.am_customer_num <= @client_name_to))
                     AND (@proj_name_from IS NULL
                           OR (Cl_project.proj_name >= @proj_name_from
                               AND Cl_project.proj_name <= @proj_name_to))
                     AND (@invoicedate_from IS NULL
                           OR (Pr_invoice_group.pay_date >= @invoicedate_from
                               AND Pr_invoice_group.pay_date <= @invoicedate_to))
                     AND (@idoffice_from IS NULL
                           OR (Pr_invoice_group.idoffice_invoice >= @idoffice_from
                               AND Pr_invoice_group.idoffice_invoice <= @idoffice_to))
                     AND (@process_center_name_from IS NULL
                           OR (Ax_office.process_center_name >= @process_center_name_from
                               AND Ax_office.process_center_name <= @process_center_name_to))
                     AND (@idclient_from IS NULL
                           OR (Pr_invoice_group.idclient >= @idclient_from
                               AND Pr_invoice_group.idclient <= @idclient_to))
                     AND (@idproject_from IS NULL
                           OR (Pr_invoice_group.idproject >= @idproject_from
                               AND Pr_invoice_group.idproject <= @idproject_to))
                     AND (@idunionlocal_from IS NULL
                           OR (Pc_pay_card_gross.idunionlocal >= @idunionlocal_from
                               AND Pc_pay_card_gross.idunionlocal <= @idunionlocal_to))
                     AND (@union_id_from IS NULL
                           OR (Ax_union_local.union_id >= @union_id_from
                               AND Ax_union_local.union_id <= @union_id_to))
                     AND (@idcontract_from IS NULL
                           OR (Pc_pay_card_gross.idcontract >= @idcontract_from
                               AND Pc_pay_card_gross.idcontract <= @idcontract_to))
                     AND (@contract_name_from IS NULL
                           OR (Hg_contract.contract_name >= @contract_name_from
                               AND Hg_contract.contract_name <= @contract_name_to))
                     AND (@checkdate_from IS NULL
                           OR (Ps_pay_sheet.pay_date >= @checkdate_from
                               AND Ps_pay_sheet.pay_date <= @checkdate_to))
                     AND (@workstartdate_from IS NULL
                           OR (Pc_pay_card_gross.work_start_date >= @workstartdate_from
                               AND Pc_pay_card_gross.work_start_date <= @workstartdate_to))
                     AND (@workstate_from IS NULL
                           OR (Pc_pay_card_gross.work_state >= @workstate_from
                               AND Pc_pay_card_gross.work_state <= @workstate_to))
                     AND (Pr_invoice_group.is_sent_to_accounting = 1
                           OR ((@idinvoice_group_from IS NOT NULL
                                AND @idinvoice_group_from = @idinvoice_group_to)
                                OR (@invoice_number_from IS NOT NULL
                                    AND @invoice_number_from = @invoice_number_to)
                                OR (@idbatch_from IS NOT NULL
                                    AND @idbatch_from = @idbatch_to)))

          IF OBJECT_ID('tempdb..#stt_earnings_clone') IS NOT NULL
            DROP TABLE #stt_earnings_clone

          SELECT    idpay_card_gross,
                    idpay_card,
                    is_negative_adjustment,
                    idbatch,
                    idinvoice,
                    batch_type,
                    invoice_num,
                    invoice_date,
                    idinvoice_group,
                    idtimecard_header,
                    idtimecard_day,
                    idpay_sheet,
                    pay_sheet_pay_date,
                    isnull(tcga.tk1_val, e.tk1_val) AS tk1_val,
                    isnull(tcga.tk2_val, e.tk2_val) AS tk2_val,
                    isnull(tcga.tk3_val, e.tk3_val) AS tk3_val,
                    isnull(tcga.tk4_val, e.tk4_val) AS tk4_val,
                    isnull(tcga.tk5_val, e.tk5_val) AS tk5_val,
                    isnull(tcga.tk6_val, e.tk6_val) AS tk6_val,
                    isnull(tcga.tk7_val, e.tk7_val) AS tk7_val,
                    isnull(tcga.tk8_val, e.tk8_val) AS tk8_val,
                    isnull(tcga.tk9_val, e.tk9_val) AS tk9_val,
                    isnull(tcga.tk10_val, e.tk10_val) AS tk10_val,
                    pay_multiplier,
                    calc_rate,
                    hourly_scale_rate,
                    CASE
                      WHEN payType.is_show_hours = 0 THEN
                        COALESCE(tcga.split_hours, e.pay_units, 0)
                      ELSE
                        0
                    END AS pay_units,
                    COALESCE(tcga.split_gross, e.pay_amount, 0) AS pay_amount,
                    CASE
                      WHEN pay_type_is_regular_pay = 1 THEN
                        COALESCE(tcga.split_hours, e.pay_units, 0)
                      ELSE
                        0
                    END AS regular_hours,
                    CASE
                      WHEN pay_type_is_regular_pay = 1 THEN
                        COALESCE(tcga.split_gross, e.pay_amount, 0)
                      ELSE
                        0
                    END AS regular_earnings,
                    CASE
                      WHEN pay_type_is_overtime_pay = 1 THEN
                        COALESCE(tcga.split_hours, e.pay_units, 0)
                      ELSE
                        0
                    END AS overtime_hours,
                    CASE
                      WHEN pay_type_is_overtime_pay = 1 THEN
                        COALESCE(tcga.split_gross, e.pay_amount, 0)
                      ELSE
                        0
                    END AS overtime_earnings,
                    CASE
                      WHEN pay_type_is_vacation = 1 THEN
                        COALESCE(tcga.split_hours, e.pay_units, 0)
                      ELSE
                        0
                    END AS vacation_hours,
                    CASE
                      WHEN pay_type_is_vacation = 1 THEN
                        COALESCE(tcga.split_gross, e.pay_amount, 0)
                      ELSE
                        0
                    END AS vacation_earnings,
                    CASE
                      WHEN pay_type_is_holiday = 1 THEN
                        COALESCE(tcga.split_hours, e.pay_units, 0)
                      ELSE
                        0
                    END AS holiday_hours,
                    CASE
                      WHEN pay_type_is_holiday = 1 THEN
                        COALESCE(tcga.split_gross, e.pay_amount, 0)
                      ELSE
                        0
                    END AS holiday_earnings,
                    COALESCE(tcga.split_hours, e.pay_units, 0) AS pension_hours,
                    invoice_group_pay_date,
                    work_start_date,
                    work_end_date,
                    work_state,
                    idscheduleoccupation,
                    occ_code,
                    occ_description,
                    e.idpay_type,
                    e.pay_type,
                    pay_type_description,
                    pay_type_scale,
                    pay_type_is_taxable,
                    pay_type_is_fringeable,
                    pay_type_is_regular_pay,
                    pay_type_is_overtime_pay,
                    pay_type_is_vacation,
                    pay_type_is_holiday,
                    pay_type_is_expense,
                    pay_type_is_session,
                    idunionlocal,
                    union_id,
                    union_description,
                    idcontract,
                    contract_name,
                    contract_description,
                    contract_type,
                    idproject_employee,
                    ideor_employee,
                    eor_employee_last_name,
                    eor_employee_first_name,
                    eor_employee_middle_initial,
                    eor_employee_ssn,
                    eor_loan_out_corp_name,
                    eor_loan_out_corp_fed_id,
                    am_employee_num,
                    pay_card_is_corp,
                    ideor,
                    eor_corp_code,
                    eor_corp_name,
                    idoffice,
                    idoffice_invoice,
                    office_process_center_name,
                    office_addr_line_1,
                    office_addr_line_2,
                    office_addr_city,
                    office_addr_state,
                    office_addr_zip,
                    office_addr_country,
                    office_phone,
                    idclient,
                    client_name,
                    idcost_group,
                    idproject,
                    proj_name,
                    job_number,
                    idclient_prod_job_num,
                    client_prod_job_num,
                    client_prod_job_description,
                    idsignatory,
                    signatory_number,
                    signatory_name,
                    e.is_fringeable,
                    is_checks_printed,
                    is_sent_to_accounting,
                    invoice_group_finalized_date,
                    idtimecard_gross
          INTO      #stt_earnings_clone
          FROM      #stt_earnings_clone1 e
          JOIN      Pr_pay_type payType ON e.idpay_type = payType.idpay_type
                                           AND payType.deleted = 0
          LEFT JOIN Dbo.Tc_timecard_gross_alloc tcga ON tcga.timecard_gross_id = e.idtimecard_gross
                                                        AND tcga.is_deleted = 0;

          TRUNCATE TABLE #stt_earnings;

          ALTER TABLE #stt_earnings_clone1
            DROP COLUMN idtimecard_gross;

          ALTER TABLE #stt_earnings_clone
            DROP COLUMN idtimecard_gross;

          INSERT INTO #stt_earnings
          SELECT *
          FROM   #stt_earnings_clone;

          IF OBJECT_ID('tempdb..#stt_earnings_clone') IS NOT NULL
            DROP TABLE #stt_earnings_clone;

          IF OBJECT_ID('tempdb..#stt_earnings_clone1') IS NOT NULL
            DROP TABLE #stt_earnings_clone1;
      --		  ALTER TABLE #stt_earnings DROP COLUMN idtimecard_gross;
      END Try

      BEGIN Catch
          SELECT error_number() AS ErrorNumber,
                 error_severity() AS ErrorSeverity,
                 error_state() AS ErrorState,
                 error_procedure() AS ErrorProcedure,
                 error_line() AS ErrorLine,
                 error_message() AS ErrorMessage;
      END Catch
  END 
GO
