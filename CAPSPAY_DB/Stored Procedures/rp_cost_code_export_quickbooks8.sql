SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_quickbooks8] @P_Invoice_Number_From VARCHAR(50),
                                                             @P_Invoice_Number_To   VARCHAR(50),
                                                             @P_Rpt_Format          VARCHAR(50),
                                                             @P_User_Id             BIGINT,
                                                             @P_Eor_Id              BIGINT
AS
    SPROC:

  BEGIN
      /*
			  EXEC [CapsPay].[rp_cost_code_export_quickbooks8]
				@P_Invoice_Number_From = '1000636224',
				@P_Invoice_Number_To = '1000636224',
				@P_Rpt_Format = 'QB8',
				@P_User_Id = 707,
				@P_Eor_Id = 1
      
          EXEC [CapsPay].[rp_cost_code_export_quickbooks8]
            @P_Invoice_Number_From = '1000628487',
            @P_Invoice_Number_To = '1000628487',
            @P_Rpt_Format = 'CSV',
            @P_User_Id = 707,
            @P_Eor_Id = 1
      
      */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Swgv_Field_Delimiter VARCHAR(20)
      DECLARE @Swgv_Username VARCHAR(100)
      DECLARE @Swgv_Earnings_Record_Count BIGINT;
      DECLARE @V_Pay_Sheets INT
      DECLARE @V_Min_Work_Date DATE
      DECLARE @V_Max_Work_Date DATE
      DECLARE @V_Date_Diff INT
      DECLARE @I INT=0
      DECLARE @J INT=0


      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultEarnings') IS NOT NULL
        DROP TABLE #tresultearnings

      IF OBJECT_ID('tempdb..#tResultFringes') IS NOT NULL
        DROP TABLE #tresultfringes

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tmp_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_pay_sheets

      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff

      IF OBJECT_ID('tempdb..#tmp_pay_sheet_emp_work_dates') IS NOT NULL
        DROP TABLE #tmp_pay_sheet_emp_work_dates

      IF OBJECT_ID('tempdb..#generic_dates_stuff1') IS NOT NULL
        DROP TABLE #generic_dates_stuff1

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3

      IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines


      CREATE TABLE #tmp_pay_sheets
        (
           pay_sheet_id INT
        )

      CREATE INDEX Ix_#tmp_pay_sheets_pay_sheet_id
        ON #tmp_pay_sheets(pay_sheet_id)


      CREATE TABLE #tresult
        (
           record_type               VARCHAR(50),
           idpay_card_gross_related  BIGINT,
           po_number                 VARCHAR(20),
           tk1_val                   VARCHAR(15),
           tk1_val_fringe            VARCHAR(20),
           cost_code                 VARCHAR(100),
           employee_name             VARCHAR(100),
           check_date                DATETIME,
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           transaction_amount        DECIMAL(18, 2) DEFAULT 0,
           check_number              INT,
           invoice_number            VARCHAR(255),
           invoice_date              DATETIME,
           idscheduleoccupation      BIGINT,
           occupation                VARCHAR(50),
           employee_address1         VARCHAR(40),
           employee_address2         VARCHAR(40),
           employee_city             VARCHAR(30),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           idcost_group              BIGINT,
           idcat_type                BIGINT,
           idfee_type                BIGINT,
           overhead_type_description VARCHAR(40),
		   work_dates			     VARCHAR(MAX)
        )

      CREATE TABLE #texport
        (
           rec_id                    BIGINT IDENTITY NOT NULL,
           record_order              INT,
           data_record               VARCHAR(1000),
           social_security           VARCHAR(15),
           employee_name             VARCHAR(100),
           overhead_type_description VARCHAR(40),
           PRIMARY KEY(rec_id)
        )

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
           invoice_date              DATETIME,
           work_date                 DATETIME,
           original_work_date        DATETIME,
           idcost_code               BIGINT,
           idcost_group              BIGINT,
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
           check_week_ending_date    DATETIME,
           employee_address1         VARCHAR(40),
           employee_address2         VARCHAR(40),
           employee_city             VARCHAR(30),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           week_ending_date          DATETIME,
           tax_rebate                DECIMAL(18, 2),
           fringe_code               VARCHAR(100),
           is_standard_earnings_flag SMALLINT,
           idoverhead_type           BIGINT,
           overhead_type             VARCHAR(10),
           overhead_type_description VARCHAR(40),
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


      CREATE TABLE #tmp_gross_lines
        (
           table_id               INT IDENTITY PRIMARY KEY,
           timecard_header_id     BIGINT,
           eor_employee_id        INT,
           client_prod_job_num_id INT,
           work_start_date        DATE,
           work_state             VARCHAR(20),
           pay_units              DECIMAL(9, 2),
           pay_amount             DECIMAL(20, 6),
           pay_type_id            INT,
           is_taxable             BIT,
           pay_sheet_id           INT,
           location_id            INT,
           occ_description        VARCHAR(255),
           calc_rate              DECIMAL(16, 6),
           work_end_date          DATE,
           union_local_id         INT,
           union_description      VARCHAR(255),
           loc_code               VARCHAR(15),
           client_name            VARCHAR(100),
           proj_name              VARCHAR(45),
           job_number             VARCHAR(20),
           contract_type          VARCHAR(30),
           invoice_num            BIGINT,
           batch_id               BIGINT,
           client_id              BIGINT
        )

      CREATE INDEX Ix_#tmp_gross_lines_pay_sheet_id
        ON #tmp_gross_lines(pay_sheet_id)

      CREATE TABLE #tmp_tcg_work_date_pay_sheets
        (
           pay_sheet_id INT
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

      IF UPPER(@P_Rpt_Format) = 'CSV' OR UPPER(@P_Rpt_Format) = 'QB8'
        SET @Swgv_Field_Delimiter = '","'
      ELSE
        SET @Swgv_Field_Delimiter = '|'

      SET @Swgv_Username = (SELECT concat(isnull((first_name), ''), ' ', isnull((last_name), ''))
                            FROM   [CapsPay].Sys_Security_User
                            WHERE  is_deleted = 0
                                   AND security_user_id = @P_User_Id)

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
        @P_Eor_Id





            INSERT INTO #tmp_pay_sheets
            SELECT DISTINCT
                   pay_sheet_id
            FROM   (SELECT     Ps.pay_sheet_id
                    FROM       Capspay.Pr_Invoice_Group ig
                    INNER JOIN Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                         AND Inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON Inv.invoice_id = Pb.invoice_id
                                                      AND Pb.is_deleted = 0
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.invoice_group_id = Ig.invoice_group_id
                                                          AND Ig.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                          AND Proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                       AND Cl.is_deleted = 0
                    INNER JOIN Capspay.Ax_Office ofc ON Pb.office_id = Ofc.office_id
                                                        AND Ofc.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                 AND Tch.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                                AND Tcg.is_deleted = 0
                    LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = COALESCE(Tcg.client_prod_job_num_id, Pb.client_prod_job_num_id, Proj.client_prod_job_num_id, 0)
                                                                      AND Cpjn.is_deleted = 0
                    WHERE      (@P_Invoice_Number_From IS NULL
                                     OR (Inv.invoice_num >= @P_Invoice_Number_From
                                         AND Inv.invoice_num <= @P_Invoice_Number_To))
                    UNION ALL
                    SELECT     Ps.pay_sheet_id
                    FROM       Capspay.Pr_Invoice_Group ig
                    INNER JOIN Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                         AND Inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON Inv.invoice_id = Pb.invoice_id
                                                      AND Pb.is_deleted = 0
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.invoice_group_id = Ig.invoice_group_id
                                                          AND Ig.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                          AND Proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                       AND Cl.is_deleted = 0
                    INNER JOIN Capspay.Ax_Office ofc ON Pb.office_id = Ofc.office_id
                                                        AND Ofc.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                 AND Tch.is_deleted = 0
                    INNER JOIN Capspay.Tc_Expense tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcg.is_deleted = 0
                    LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = COALESCE(Tcg.client_prod_job_num_id, Pb.client_prod_job_num_id, Proj.client_prod_job_num_id, 0)
                                                                      AND Cpjn.is_deleted = 0
                    WHERE  (@P_Invoice_Number_From IS NULL
                                     OR (Inv.invoice_num >= @P_Invoice_Number_From
                                         AND Inv.invoice_num <= @P_Invoice_Number_To))
                    UNION ALL
                    SELECT     Ps.pay_sheet_id
                    FROM       Capspay.Pr_Invoice_Group ig
                    INNER JOIN Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                         AND Inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch pb ON Inv.invoice_id = Pb.invoice_id
                                                      AND Pb.is_deleted = 0
                    INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.invoice_group_id = Ig.invoice_group_id
                                                          AND Ig.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                          AND Proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                       AND Cl.is_deleted = 0
                    INNER JOIN Capspay.Ax_Office ofc ON Pb.office_id = Ofc.office_id
                                                        AND Ofc.is_deleted = 0
                    INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                 AND Tch.is_deleted = 0
                    INNER JOIN Capspay.Tc_Other_Pay tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                           AND Tcg.is_deleted = 0
                    LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = COALESCE(tch.client_prod_job_num_id, Pb.client_prod_job_num_id, Proj.client_prod_job_num_id, 0)
                                                                      AND Cpjn.is_deleted = 0
                    WHERE (@P_Invoice_Number_From IS NULL
                                     OR (Inv.invoice_num >= @P_Invoice_Number_From
                                         AND Inv.invoice_num <= @P_Invoice_Number_To))
					) AS a

            --Gross
            INSERT INTO #tmp_gross_lines
            SELECT *
            FROM   (SELECT          Tch.timecard_header_id,
                                    Tch.eor_employee_id,
                                    COALESCE(Tcg.client_prod_job_num_id, Tcd.client_prod_job_num_id, Tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                                    isnull(Tcg.work_start_date, Tcd.g_date) AS Work_start_date,
                                    Tcg.work_state,
                                    Tcg.g_hours AS Pay_units,
                                    Tcg.g_gross AS Pay_amount,
                                    Tcg.pay_type_id,
                                    Tcg.is_taxable,
                                    Tch.pay_sheet_id,
                                    Loc.location_id,
                                    Sched_occ.[description] AS Occ_desc,
                                    Tcg.g_calc_pay_rate AS Calc_rate,
                                    isnull(Tcg.work_end_date, Tcd.g_date) AS Work_end_date,
                                    Un_local.union_local_id,
                                    Un_local.[description] AS Union_description,
                                    Loc.loc_code,
                                    Cl.client_name,
                                    Proj.proj_name,
                                    Proj.job_number,
                                    Cont_type.contract_type,
                                    Inv.invoice_num,
                                    Pb.batch_id,
                                    Cl.client_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      #tmp_pay_sheets ON #tmp_Pay_Sheets.pay_sheet_id = Tch.pay_sheet_id
                    INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                                   AND Tcd.is_deleted = 0
                    INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                                     AND Tcg.timecard_day_id = Tcd.timecard_day_id
                                                                     AND Tcg.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tcd.occupation_id, Tch.occupation_id)
                                                                 AND Occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule sched ON Sched.schedule_id = Sched_occ.schedule_id
                                                                 AND Sched.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = COALESCE(Tcg.project_location_id, Tcd.project_location_id)
                                                                            AND Proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc ON Loc.location_id = COALESCE(Proj_loc.location_id, Tcd.location_id)
                                                               AND Loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un_local ON Un_local.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                       AND Un_local.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                           AND Pb.is_deleted = 0
                    INNER JOIN      Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                    INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                               AND Proj.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                            AND Cl.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Proj.contract_type_id
                                                                          AND Cont_type.is_deleted = 0
                    WHERE           Tch.is_deleted = 0
                    UNION ALL
                    --Hour card expenses with no timecard day
                    SELECT          Tch.timecard_header_id,
                                    Tch.eor_employee_id,
                                    COALESCE(Tcg.client_prod_job_num_id, Tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                                    Tcg.work_start_date AS Work_start_date,
                                    Tcg.work_state,
                                    Tcg.g_hours AS Pay_units,
                                    Tcg.g_gross AS Pay_amount,
                                    Tcg.pay_type_id,
                                    Tcg.is_taxable,
                                    Tch.pay_sheet_id,
                                    Loc.location_id,
                                    Sched_occ.[description] AS Occ_desc,
                                    Tcg.g_calc_pay_rate AS Calc_rate,
                                    Tcg.work_end_date AS Work_end_date,
                                    Un_local.union_local_id,
                                    Un_local.[description] AS Union_description,
                                    Loc.loc_code,
                                    Cl.client_name,
                                    Proj.proj_name,
                                    Proj.job_number,
                                    Cont_type.contract_type,
                                    Inv.invoice_num,
                                    Pb.batch_id,
                                    Cl.client_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      #tmp_pay_sheets ON #tmp_Pay_Sheets.pay_sheet_id = Tch.pay_sheet_id
                    INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                                     AND Tcg.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = COALESCE(Tcg.occupation_id, Tch.occupation_id)
                                                                 AND Occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule sched ON Sched.schedule_id = Sched_occ.schedule_id
                                                                 AND Sched.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = Tcg.project_location_id
                                                                            AND Proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc ON Loc.location_id = Proj_loc.location_id
                                                               AND Loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un_local ON Un_local.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                       AND Un_local.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                           AND Pb.is_deleted = 0
                    INNER JOIN      Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                    INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                               AND Proj.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                            AND Cl.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Proj.contract_type_id
                                                                          AND Cont_type.is_deleted = 0
                    WHERE           Tch.is_deleted = 0
                                    AND Tcg.timecard_day_id IS NULL
                    --Expenses
                    UNION ALL
                    SELECT          Tch.timecard_header_id,
                                    Tch.eor_employee_id,
                                    COALESCE(Tce.client_prod_job_num_id, Tch.client_prod_job_num_id) AS Client_prod_job_num_id,
                                    Tce.expense_date AS Work_start_date,
                                    Loc.loc_state AS Work_state,
                                    Tce.expense_quantity AS Pay_units,
                                    Tce.expense_amount AS Pay_amount,
                                    Tce.pay_type_id,
                                    Tce.is_taxable,
                                    Tch.pay_sheet_id,
                                    Loc.location_id,
                                    Sched_occ.[description] AS Occ_desc,
                                    Tce.expense_rate AS Pay_rate,
                                    Tce.expense_date AS Work_end_date,
                                    Un_local.union_local_id,
                                    Un_local.[description] AS Union_description,
                                    Loc.loc_code,
                                    Cl.client_name,
                                    Proj.proj_name,
                                    Proj.job_number,
                                    Cont_type.contract_type,
                                    Inv.invoice_num,
                                    Pb.batch_id,
                                    Cl.client_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      #tmp_pay_sheets ON #tmp_Pay_Sheets.pay_sheet_id = Tch.pay_sheet_id
                    INNER JOIN      Capspay.Tc_Expense tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                              AND Tce.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                                 AND occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule sched ON Sched.schedule_id = Sched_occ.schedule_id
                                                                 AND Sched.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = isnull(Tce.project_location_id, Tch.project_location_id)
                                                                            AND Proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc ON Loc.location_id = COALESCE(Tce.location_id, Proj_loc.location_id, Tch.location_id)
                                                               AND Loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un_local ON Un_local.union_local_id = tch.union_local_id
                                                                       AND Un_local.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                           AND Pb.is_deleted = 0
                    INNER JOIN      Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                    INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                               AND Proj.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                            AND Cl.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Proj.contract_type_id
                                                                          AND Cont_type.is_deleted = 0
                    WHERE           Tch.is_deleted = 0
                                    AND isnull(Tch.timecard_type_id, 0) != 5
                    --Other Pay
                    UNION ALL
                    SELECT          Tch.timecard_header_id,
                                    Tch.eor_employee_id,
                                    Tch.client_prod_job_num_id AS Client_prod_job_num_id,
                                    Tco.other_pay_date AS Work_start_date,
                                    Loc.loc_state AS Work_state,
                                    Tco.other_pay_quantity AS Pay_units,
                                    Tco.other_pay_total_gross AS Pay_amount,
                                    Tco.pay_type_id,
                                    is_taxable AS Is_taxable,
                                    Tch.pay_sheet_id,
                                    Loc.location_id,
                                    Sched_occ.[description] AS Occ_desc,
                                    Tco.other_pay_rate AS Pay_rate,
                                    Tco.other_pay_date AS Work_end_date,
                                    Un_local.union_local_id,
                                    Un_local.[description] AS Union_description,
                                    Loc.loc_code,
                                    Cl.client_name,
                                    Proj.proj_name,
                                    Proj.job_number,
                                    Cont_type.contract_type,
                                    Inv.invoice_num,
                                    Pb.batch_id,
                                    Cl.client_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      #tmp_pay_sheets ON #tmp_Pay_Sheets.pay_sheet_id = Tch.pay_sheet_id
                    INNER JOIN      Capspay.Tc_Other_Pay tco ON Tco.timecard_header_id = Tch.timecard_header_id
                                                                AND Tco.is_deleted = 0
                    INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                                 AND occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                AND Sched_occ.is_deleted = 0
                    INNER JOIN      Capspay.Hg_Schedule sched ON Sched.schedule_id = Sched_occ.schedule_id
                                                                 AND Sched.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = Tch.project_location_id
                                                                            AND Proj_loc.is_deleted = 0
                    INNER JOIN      Capspay.Su_Location loc ON Loc.location_id = Proj_loc.location_id
                                                               AND Loc.is_deleted = 0
                    INNER JOIN      Capspay.Ax_Union_Local un_local ON Un_local.union_local_id = tch.union_local_id
                                                                       AND Un_local.is_deleted = 0
                    INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                           AND Pb.is_deleted = 0
                    INNER JOIN      Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                    INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                               AND Proj.is_deleted = 0
                    INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                            AND Cl.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Proj.contract_type_id
                                                                          AND Cont_type.is_deleted = 0
                    WHERE           Tch.is_deleted = 0
                                    AND isnull(Tch.timecard_type_id, 0) != 5) AS A


      SELECT pay_sheet_id,
             work_start_date AS min_work_date,
             work_end_date AS max_work_date,
             row_number()
               OVER(
                 ORDER BY pay_sheet_id) AS rownum
      INTO   #tmp_pay_sheet_emp_work_dates
      FROM   #tmp_gross_lines


      CREATE TABLE #generic_gross_dates_stuff
        (
           pay_sheet_id    BIGINT,
           work_start_date DATE,
           dt              INT,
           dm              INT,
           dy              INT
        )

      SET @V_Pay_Sheets=(SELECT COUNT(*)
                         FROM   #tmp_pay_sheet_emp_work_dates)

      WHILE @J <= @V_Pay_Sheets
        BEGIN
            SELECT @V_Min_Work_Date = min_work_date,
                   @V_Max_Work_Date = max_work_date
            FROM   #tmp_pay_sheet_emp_work_dates
            WHERE  rownum = @J

            SET @V_Date_Diff= DATEDIFF(Day, @V_Min_Work_Date, @V_Max_Work_Date)

            WHILE @I <= @V_Date_Diff
              BEGIN
                  INSERT INTO #generic_gross_dates_stuff
                  SELECT DISTINCT
                         pay_sheet_id,
                         DATEADD(Day, @I, @V_Min_Work_Date),
                         DATENAME(Day, DATEADD(Day, @I, @V_Min_Work_Date)) AS dt,
                         MONTH(DATEADD(Day, @I, @V_Min_Work_Date)) AS dm,
                         YEAR(DATEADD(Day, @I, @V_Min_Work_Date)) AS dy
                  FROM   #tmp_pay_sheet_emp_work_dates
                  WHERE  rownum = @J

                  SET @I=@I + 1
              END

            SET @I=0
            SET @J=@J + 1
        END

      SELECT DISTINCT
             *
      INTO   #generic_dates_stuff
      FROM   #generic_gross_dates_stuff

      SELECT DISTINCT
             t2.pay_sheet_id,
             dense_rank()
               OVER(
                 ORDER BY dy, dm) AS rk,
             dy,
             concat(' ', dm, '/', STUFF((SELECT concat(', ', dt)
                                         FROM   #generic_dates_stuff AS t1
                                         WHERE  t1.pay_sheet_id = t2.pay_sheet_id
                                                AND t1.dm = t2.dm
                                                AND t1.dy = t2.dy
                                         GROUP  BY
                                          dt
                                         ORDER  BY
                                          CONVERT(INT, dt)
                                         FOR Xml Path('')), 1, 1, '')) AS returnval
      INTO   #generic_dates_stuff2
      FROM   #generic_dates_stuff AS t2

      SELECT DISTINCT
             pay_sheet_id,
             dense_rank()
               OVER(
                 ORDER BY dy) AS rk,
             concat(STUFF((SELECT concat(',', t1.returnval)
                           FROM   #generic_dates_stuff2 t1
                           WHERE  t1.pay_sheet_id = t2.pay_sheet_id
                                  AND t1.dy = t2.dy
                           ORDER  BY
                            rk
                           FOR Xml Path('')), 1, 1, ''), '/', dy) AS returnval
      INTO   #generic_dates_stuff3
      FROM   #generic_dates_stuff2 t2


      SELECT DISTINCT
             t2.pay_sheet_id,
             STUFF((SELECT concat(',', t1.returnval)
                    FROM   #generic_dates_stuff3 t1
                    WHERE  t1.pay_sheet_id = t2.pay_sheet_id
                    ORDER  BY
                     rk
                    FOR Xml Path('')), 1, 1, '') AS returnval
      INTO   #generic_dates_stuff4
      FROM   #generic_dates_stuff3 t2


	 -- select * from #generic_dates_stuff4;




     
      -- SELECT * FROM #tWorking
      --SELECT * FROM #tResult where idpay_card_gross_related='64960505'
      INSERT INTO #tresult
                  (record_type,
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
				   work_dates
				   )
      SELECT #tworking.record_type,
             #tworking.idpay_card_gross_related,
             #tworking.po_number,
             #tworking.tk1_val,
             #tworking.tk1_val_fringe,
             #tworking.cost_code,
             #tworking.employee_name,
             #tworking.check_date,
             #tworking.social_security,
             #tworking.formatted_social_security,
             #tworking.transaction_amount,
             #tworking.check_number,
             #tworking.invoice_number,
             #tworking.invoice_date,
             #tworking.idscheduleoccupation,
             COALESCE(hg_schedule_occupation.description, #tworking.occupation),
             #tworking.employee_address1,
             #tworking.employee_address2,
             #tworking.employee_city,
             #tworking.employee_state,
             #tworking.employee_zip,
             idcost_group,
             idcat_type,
             idfee_type,
             UPPER(CASE
                     WHEN record_type = 'fringe' THEN
                       #tworking.fringe_code
                     WHEN record_type = 'billing' THEN
                       #tworking.overhead_type_description
                     ELSE
                       #tworking.catdesc
                   END) AS overhead_type_description,
			#generic_dates_stuff4.returnval
      FROM   #tworking
	  left JOIN capspay.hg_schedule_occupation on #tworking.idscheduleoccupation = hg_schedule_occupation.schedule_occupation_id
		and hg_schedule_occupation.is_deleted = 0
	  LEFT JOIN #generic_dates_stuff4 on #tworking.idpay_sheet = #generic_dates_stuff4.pay_sheet_id;

	 -- SELECT * FROM #tresult;


      SELECT record_type,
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
			 overhead_type_description,
			 invoice_date,
			 work_dates
      INTO   #tresultearnings
      FROM   #tresult
      WHERE  record_type = 'Earnings'
      GROUP  BY
        record_type,
        po_number,
        tk1_val,
        employee_name,
        check_date,
        social_security,
        formatted_social_security,
        check_number,
        invoice_number,
        occupation,
        employee_address1,
        employee_address2,
        employee_city,
        employee_state,
        employee_zip,
  	    overhead_type_description,
		invoice_date,
		work_dates




      --select * from #tResult where tk1_val_fringe=841
      -- If there are no earnings records, then it is a batch fee only billing and we must create a "dummy employee" earnings record using fringe record info
      --
      SET @Swgv_Earnings_Record_Count = CAST((SELECT COUNT(*)
                                              FROM   #tresult
                                              WHERE  record_type = 'Earnings') AS VARCHAR(Max))

      IF @Swgv_Earnings_Record_Count < 1
        INSERT INTO #tresultearnings
                    (record_type,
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
                     employee_zip)
        SELECT 'Earnings' AS record_type,
               po_number,
               '001' AS tk1_val,
               'EMPLOYEE, TEST' AS employee_name,
               COALESCE(MAX(check_date), MAX(invoice_date)) AS check_date,
               '123456789' AS social_security,
               '123-45-6789' AS formatted_social_security,
               0 AS transaction_amount,
               '000000' AS check_number,
               invoice_number,
               'EARNINGS' AS occupation,
               '' AS employee_address1,
               '' AS employee_address2,
               '' AS employee_city,
               '' AS employee_state,
               '' AS employee_zip
        FROM   #tresult
        WHERE  isnull(CONVERT(VARCHAR, record_type), '') <> 'Earnings'
        GROUP  BY
          po_number,
          invoice_number

      -- 	overhead_type_description,
      SELECT po_number,
             (tk1_val_fringe) AS tk1_val_fringe,
             --	overhead_type_description,
             overhead_type_description,
             (COALESCE(check_date, invoice_date)) AS check_date,
             '000000000' AS social_security,
             '000-00-0000' AS formatted_social_security,
             SUM(transaction_amount) AS transaction_amount,
             '000000' AS check_number,
             (invoice_number) AS invoice_number,
             '' AS employee_address1,
             '' AS employee_address2,
             '' AS employee_city,
             '' AS employee_state,
             '' AS employee_zip,
			 employee_name,
			 invoice_date,
			 occupation,
			 work_dates
      INTO   #tresultfringes
      FROM   #tresult
      WHERE  isnull(CONVERT(VARCHAR, record_type), '') <> 'Earnings'
             AND (#tresult.overhead_type_description NOT LIKE '%PER DIEM%')
      GROUP  BY
        po_number,
        tk1_val_fringe,
        COALESCE(check_date, invoice_date),
		invoice_date,
        invoice_number,
		employee_name,
		occupation,
		overhead_type_description,
		work_dates

      -- SELECT * INTO ##tResult  FROM #tResult
      --select * from 
      -- select record_type,idpay_card_gross_related,transaction_amount from #tWorking where tk1_val_fringe=841 AND transaction_amount='-15.20' order by idpay_card_gross_related desc
      --select * from #tResultFringes where tk1_val_fringe=841 order by transaction_amount desc


      INSERT #texport
             (record_order,
              data_record,
              social_security,
              employee_name,
              overhead_type_description)
      SELECT 0 AS record_order,
             CONCAT(
 			 REPLACE(@Swgv_Field_Delimiter, '",', ''),
			 isnull(('Invoice Number'), ''),
			 @Swgv_Field_Delimiter,
			 isnull('Invoice Date', ''),
             @Swgv_Field_Delimiter,
             isnull('GL Code', ''),
             @Swgv_Field_Delimiter,
             isnull('Project', ''),
             @Swgv_Field_Delimiter, 
             isnull('Employee Name', ''),
             @Swgv_Field_Delimiter,
			 isnull('Position', ''),
			 @Swgv_Field_Delimiter ,
			 'Category',
             @Swgv_Field_Delimiter,
			 'Work Dates',
			 @Swgv_Field_Delimiter,
			 'Pay Date',
             @Swgv_Field_Delimiter,
             'Amount',
             @Swgv_Field_Delimiter,
			 'Type',
			 REPLACE(@Swgv_Field_Delimiter, ',"','')
			 ),
             '000-00-0000',
             '',
             ''

      INSERT #texport
             (record_order,
              data_record,
              social_security,
              employee_name,
              overhead_type_description)
      SELECT 1 AS record_order,
             CONCAT(
 			 REPLACE(@Swgv_Field_Delimiter, '",', ''),
			 isnull((invoice_number), ''),
			 @Swgv_Field_Delimiter,
			 (CASE  WHEN invoice_date IS NULL THEN
                                            SPACE(8)
                                          ELSE
                                            CONVERT(VARCHAR, invoice_date, 1)
                                        END),
             @Swgv_Field_Delimiter,
             isnull(CONVERT(VARCHAR, tk1_val), ''),
             @Swgv_Field_Delimiter,
             isnull(CONVERT(VARCHAR, po_number), ''),
             @Swgv_Field_Delimiter, 
             isnull((employee_name), ''),
             @Swgv_Field_Delimiter,
			 isnull((UPPER(occupation)), ''),
			 @Swgv_Field_Delimiter ,
			 'WAGES',
             @Swgv_Field_Delimiter,
			 work_dates,
			 @Swgv_Field_Delimiter,
			 (CASE  WHEN check_date IS NULL THEN
                                            SPACE(8)
                                          ELSE
                                            CONVERT(VARCHAR, check_date, 1)
                                        END) ,
             @Swgv_Field_Delimiter,
             LEFT(isnull(CONVERT(VARCHAR, transaction_amount), ''), 20),
             @Swgv_Field_Delimiter,
			 overhead_type_description,
			 REPLACE(@Swgv_Field_Delimiter, ',"', '')
			 ),
             social_security,
             employee_name,
             [CapsPay].rpad(isnull((UPPER(occupation)), ''), 30, ' ') AS overhead_type_description
      FROM   #tresultearnings tResult
      ORDER  BY
        invoice_number,
        social_security

      /* 2014-12-04: add per diem deductions to output */
      INSERT #texport
             (record_order,
              data_record,
              social_security,
              employee_name,
              overhead_type_description)
      SELECT 1 AS record_order,
             CONCAT(
			 REPLACE(@Swgv_Field_Delimiter, '",', ''),
			 isnull((invoice_number), ''),
			 @Swgv_Field_Delimiter,
			 (CASE  WHEN invoice_date IS NULL THEN
                                            SPACE(8)
                                          ELSE
                                            CONVERT(VARCHAR, invoice_date, 1)
                                        END),
             @Swgv_Field_Delimiter,
             isnull(CONVERT(VARCHAR, tk1_val), ''),
             @Swgv_Field_Delimiter,
             isnull(CONVERT(VARCHAR, po_number), ''),
             @Swgv_Field_Delimiter, 
             isnull((employee_name), ''),
             @Swgv_Field_Delimiter,
			 isnull((UPPER(occupation)), ''),
			 @Swgv_Field_Delimiter ,
			 'WAGES',
             @Swgv_Field_Delimiter,
			 work_dates,
             @Swgv_Field_Delimiter,
			 (CASE  WHEN check_date IS NULL THEN
                                            SPACE(8)
                                          ELSE
                                            CONVERT(VARCHAR, check_date, 1)
                                        END) ,
			@Swgv_Field_Delimiter,
             isnull(CONVERT(VARCHAR, transaction_amount), ''),
			 @Swgv_Field_Delimiter,
			 overhead_type_description,
			 REPLACE(@Swgv_Field_Delimiter, ',"', '')
			 ),
             social_security,
             employee_name,
             overhead_type_description
      FROM   #tresult
      WHERE  isnull(CONVERT(VARCHAR, record_type), '') <> 'Earnings'
             AND (#tresult.overhead_type_description LIKE '%PER DIEM%')
      ORDER  BY
        invoice_number,
        tk1_val_fringe

      INSERT #texport
             (record_order,
              data_record,
              overhead_type_description)
      SELECT 2 AS record_order,
			CONCAT(
			REPLACE(@Swgv_Field_Delimiter, '",', ''),
			isnull(invoice_number, ''),
			@Swgv_Field_Delimiter,
			(CASE
                                          WHEN invoice_date IS NULL THEN
                                            SPACE(8)
                                          ELSE
                                            CONVERT(VARCHAR, invoice_date, 1)
                                        END),
			 @Swgv_Field_Delimiter,
             isnull((tk1_val_fringe), ''),
             @Swgv_Field_Delimiter,
             isnull(CONVERT(VARCHAR, po_number), ''),
             @Swgv_Field_Delimiter,
             employee_name, 
			 @Swgv_Field_Delimiter,
			 occupation,
             @Swgv_Field_Delimiter,
             'FRINGE', 
             @Swgv_Field_Delimiter,
			 work_dates,
			 @Swgv_Field_Delimiter,
			 			(CASE
                                          WHEN invoice_date IS NULL THEN
                                            SPACE(8)
                                          ELSE
                                            CONVERT(VARCHAR, invoice_date, 1)
                                        END),
			 @Swgv_Field_Delimiter,
            isnull(CONVERT(VARCHAR, transaction_amount), ''),
			 @Swgv_Field_Delimiter,
			 isnull(overhead_type_description, ''),
			 REPLACE(@Swgv_Field_Delimiter, ',"', '')
			 ),
             overhead_type_description
      FROM   #tresultfringes tResult
      ORDER  BY
        invoice_number,
        tk1_val_fringe

      SELECT data_record
      FROM   #texport
      ORDER  BY
        record_order,
        social_security,
        employee_name,
        overhead_type_description,
        rec_id

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultEarnings') IS NOT NULL
        DROP TABLE #tresultearnings

      IF OBJECT_ID('tempdb..#tResultFringes') IS NOT NULL
        DROP TABLE #tresultfringes

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport


      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking
  END

GO
GRANT EXECUTE ON  [CapsPay].[rp_cost_code_export_quickbooks8] TO [db_executor]
GO
