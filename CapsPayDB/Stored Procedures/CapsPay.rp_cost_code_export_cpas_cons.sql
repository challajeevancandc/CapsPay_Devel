SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_cost_code_export_cpas_cons] @P_Invoice_From BIGINT,
                                                           @P_Invoice_To   BIGINT,
                                                           @P_Rpt_Fmt      VARCHAR(50),
                                                           @P_User_Id      INT,
                                                           @P_Eor_Id       TINYINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Spacing VARCHAR(8000);
      DECLARE @V_Field_Delimiter VARCHAR(8000);
      DECLARE @V_User_Name VARCHAR(8000);

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult;

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal;

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport;

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking;

      IF OBJECT_ID('tempdb..#tmpTK') IS NOT NULL
        DROP TABLE #tmptk;

      IF OBJECT_ID('tempdb..#tmpTK1') IS NOT NULL
        DROP TABLE #tmptk1;

      IF OBJECT_ID('tempdb..#t_cost_codes') IS NOT NULL
        DROP TABLE #t_cost_codes;

      IF OBJECT_ID('tempdb..#t_cost_group') IS NOT NULL
        DROP TABLE #t_cost_group;

      IF OBJECT_ID('tempdb..#tcostcodes') IS NOT NULL
        DROP TABLE #tcostcodes;

      IF OBJECT_ID('tempdb..#tcostcodes_tcd') IS NOT NULL
        DROP TABLE #tcostcodes_tcd;

      SET @V_Spacing =68;

      CREATE TABLE #tresult
        (
           record_type               VARCHAR(50),
           invoice_number            VARCHAR(255),
           invoice_date              DATE,
           work_date                 DATE,
           pono                      VARCHAR(20),
           cattype                   VARCHAR(10),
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
           fringe_code               VARCHAR(100),
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           masked_social_security    VARCHAR(15),
           employee_name             VARCHAR(100),
           earnings_units            DECIMAL(18, 2) DEFAULT 0,
           rate                      DECIMAL(20, 6),
           transaction_amount        DECIMAL(18, 2),
           overtime_amount           DECIMAL(18, 2) DEFAULT 0,
           earnings_amount           DECIMAL(18, 2) DEFAULT 0,
           check_number              INT,
           check_date                DATE,
           employee_address1         VARCHAR(50),
           employee_address2         VARCHAR(50),
           employee_city             VARCHAR(50),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           fica                      DECIMAL(18, 2) DEFAULT 0,
           medicare                  DECIMAL(18, 2) DEFAULT 0,
           fui                       DECIMAL(18, 2) DEFAULT 0,
           sui                       DECIMAL(18, 2) DEFAULT 0,
           wc                        DECIMAL(18, 2) DEFAULT 0,
           handling_fee              DECIMAL(18, 2) DEFAULT 0,
           phw                       DECIMAL(18, 2) DEFAULT 0,
           week_ending_date          DATE
        )

      CREATE TABLE #texport
        (
           rec_id       BIGINT IDENTITY NOT NULL,
           record_order INT,
           data_record  VARCHAR(1000),
           line_amount  DECIMAL(18, 2),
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
           invoice_date              DATE,
           work_date                 DATE,
           original_work_date        DATE,
		   work_state				 VARCHAR(10),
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
           is_corp                   TINYINT,
           employee_first_name       VARCHAR(45),
           employee_last_name        VARCHAR(45),
           employee_middle_initial   VARCHAR(2),
           employee_name             VARCHAR(100),
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           masked_social_security    VARCHAR(15),
           idpay_type                BIGINT,
           pay_type                  VARCHAR(20),
           is_regular_pay            TINYINT,
           is_ot_pay                 TINYINT,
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
           employee_address1         VARCHAR(50),
           employee_address2         VARCHAR(50),
           employee_city             VARCHAR(50),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           week_ending_date          DATE,
           tax_rebate                DECIMAL(18, 2),
           fringe_code               VARCHAR(100),
           is_standard_earnings_flag TINYINT,
           idoverhead_type           BIGINT,
           overhead_type             VARCHAR(10),
           overhead_type_description VARCHAR(40),
           is_holiday                INT,
           is_vacation               INT,
           PRIMARY KEY (recid)
        )

      CREATE INDEX Idx_tworking_idpay_sheet
        ON #tworking (idpay_sheet)

      CREATE INDEX Idx_tworking_idpaycardgross
        ON #tworking (idpay_card_gross)

      CREATE INDEX Idx_tworking_recordtype
        ON #tworking (record_type, idpay_card_gross)

      CREATE INDEX Idx_tworking_idinvoicegroup
        ON #tworking (idinvoice_group)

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

      IF UPPER(@P_Rpt_Fmt) = 'CSV'
        SET @V_Field_Delimiter ='|'
      ELSE
        SET @V_Field_Delimiter = ''

      SET @V_User_Name = (SELECT concat(isnull(first_name, ''), ' ', isnull(last_name, ''))
                          FROM   CapsPay.Sys_Security_User
                          WHERE  is_deleted = 0
                                 AND Security_User_Id = @P_User_Id)

      EXECUTE Capspay.rp_stt_cost_code_export_ftv_cpas
        NULL,--@P_Invoice_Group_Id_From
        NULL,--@P_Invoice_Group_Id_To
        NULL,--@P_Invoice_Id_From
        NULL,--@P_Invoice_Id_To
        @P_Invoice_From,
        @P_Invoice_To,
        NULL,--@P_Batch_Id_From
        NULL,--@P_Batch_Id_To
        NULL,--@P_Rpt_Format
        NULL,--@P_User_Id
        @P_Eor_Id

      UPDATE #tworking
      SET    #tworking.is_vacation = pt.is_vacation,
             #tworking.is_holiday = pt.is_holiday,
             #tworking.overhead_type_description = CASE
                                                     WHEN LEN(RTRIM(overhead_type_description)) = 0 THEN
                                                       LEFT(pt.description, 40)
                                                     ELSE
                                                       #tworking.overhead_type_description
                                                   END
      FROM   #tworking
             JOIN CapsPay.Pr_Pay_Type pt ON #tworking.idpay_type = pt.pay_type_id
                                    AND pt.is_deleted = 0

      SELECT DISTINCT
             idpay_card_gross_related,
             tk1_val,
             tk2_val,
             tk3_val,
             tk4_val,
             tk5_val,
             tk6_val,
             tk7_val,
             tk8_val,
             tk9_val,
             tk10_val
      INTO   #tmptk
      FROM   #tworking
      WHERE  record_type = 'Earnings'

      UPDATE #tworking
      SET    tk1_val = #tmptk.tk1_val
      FROM   #tworking
             JOIN #tmptk ON #tworking.idpay_card_gross_related = #tmptk.idpay_card_gross_related
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk1_val, '') = ''

      UPDATE #tworking
      SET    tk2_val = #tmptk.tk2_val
      FROM   #tworking
             JOIN #tmptk ON #tworking.idpay_card_gross_related = #tmptk.idpay_card_gross_related
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk2_val, '') = ''

      UPDATE #tworking
      SET    tk3_val = #tmptk.tk3_val
      FROM   #tworking
             JOIN #tmptk ON #tworking.idpay_card_gross_related = #tmptk.idpay_card_gross_related
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk3_val, '') = ''

      UPDATE #tworking
      SET    tk4_val = #tmptk.tk4_val
      FROM   #tworking
             JOIN #tmptk ON #tworking.idpay_card_gross_related = #tmptk.idpay_card_gross_related
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk4_val, '') = ''

      UPDATE #tworking
      SET    tk5_val = #tmptk.tk5_val
      FROM   #tworking
             JOIN #tmptk ON #tworking.idpay_card_gross_related = #tmptk.idpay_card_gross_related
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk5_val, '') = ''

      UPDATE #tworking
      SET    tk6_val = #tmptk.tk6_val
      FROM   #tworking
             JOIN #tmptk ON #tworking.idpay_card_gross_related = #tmptk.idpay_card_gross_related
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk6_val, '') = ''

      UPDATE #tworking
      SET    tk7_val = #tmptk.tk7_val
      FROM   #tworking
             JOIN #tmptk ON #tworking.idpay_card_gross_related = #tmptk.idpay_card_gross_related
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk7_val, '') = ''

      UPDATE #tworking
      SET    tk8_val = #tmptk.tk8_val
      FROM   #tworking
             JOIN #tmptk ON #tworking.idpay_card_gross_related = #tmptk.idpay_card_gross_related
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk8_val, '') = ''

      UPDATE #tworking
      SET    tk9_val = #tmptk.tk9_val
      FROM   #tworking
             JOIN #tmptk ON #tworking.idpay_card_gross_related = #tmptk.idpay_card_gross_related
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk9_val, '') = ''

      UPDATE #tworking
      SET    tk10_val = #tmptk.tk10_val
      FROM   #tworking
             JOIN #tmptk ON #tworking.idpay_card_gross_related = #tmptk.idpay_card_gross_related
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk10_val, '') = ''

      SELECT DISTINCT
             idpay_card,
             tk1_val,
             tk2_val,
             tk3_val,
             tk4_val,
             tk5_val,
             tk6_val,
             tk7_val,
             tk8_val,
             tk9_val,
             tk10_val
      INTO   #tmptk1
      FROM   #tworking
      WHERE  record_type = 'Earnings'

      UPDATE #tworking
      SET    tk1_val = #tmptk1.tk1_val
      FROM   #tworking
             JOIN #tmptk1 ON #tworking.idpay_card = #tmptk1.idpay_card
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk1_val, '') = ''

      UPDATE #tworking
      SET    tk2_val = #tmptk1.tk2_val
      FROM   #tworking
             JOIN #tmptk1 ON #tworking.idpay_card = #tmptk1.idpay_card
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk2_val, '') = ''

      UPDATE #tworking
      SET    tk3_val = #tmptk1.tk3_val
      FROM   #tworking
             JOIN #tmptk1 ON #tworking.idpay_card = #tmptk1.idpay_card
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk3_val, '') = ''

      UPDATE #tworking
      SET    tk4_val = #tmptk1.tk4_val
      FROM   #tworking
             JOIN #tmptk1 ON #tworking.idpay_card = #tmptk1.idpay_card
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk4_val, '') = ''

      UPDATE #tworking
      SET    tk5_val = #tmptk1.tk5_val
      FROM   #tworking
             JOIN #tmptk1 ON #tworking.idpay_card = #tmptk1.idpay_card
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk5_val, '') = ''

      UPDATE #tworking
      SET    tk6_val = #tmptk1.tk6_val
      FROM   #tworking
             JOIN #tmptk1 ON #tworking.idpay_card = #tmptk1.idpay_card
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk6_val, '') = ''

      UPDATE #tworking
      SET    tk7_val = #tmptk1.tk7_val
      FROM   #tworking
             JOIN #tmptk1 ON #tworking.idpay_card = #tmptk1.idpay_card
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk7_val, '') = ''

      UPDATE #tworking
      SET    tk8_val = #tmptk1.tk8_val
      FROM   #tworking
             JOIN #tmptk1 ON #tworking.idpay_card = #tmptk1.idpay_card
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk8_val, '') = ''

      UPDATE #tworking
      SET    tk9_val = #tmptk1.tk9_val
      FROM   #tworking
             JOIN #tmptk1 ON #tworking.idpay_card = #tmptk1.idpay_card
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk9_val, '') = ''

      UPDATE #tworking
      SET    tk10_val = #tmptk1.tk10_val
      FROM   #tworking
             JOIN #tmptk1 ON #tworking.idpay_card = #tmptk1.idpay_card
      WHERE  record_type = 'Billing'
             AND isnull(#tworking.tk10_val, '') = ''

      UPDATE #tworking
      SET    overhead_type = LEFT(COALESCE(overhead_type_description, fringe_code, ''), 10)
      WHERE  record_type = 'Billing'
             AND LEN(isnull(overhead_type, '')) = 0;

      CREATE TABLE #t_cost_group
        (
           idclient     BIGINT,
           idcost_group BIGINT
        );

      CREATE INDEX T_cost_group_idclient_idcost_group
        ON #t_cost_group (idclient, idcost_group);

      INSERT INTO #t_cost_group
                  (idclient,
                   idcost_group)
      SELECT c.Client_Id,
             COALESCE(p.cost_group_id, c.cost_group_id) AS idCost_group
      FROM   Capspay.Pr_Invoice inv
      JOIN   Capspay.Pa_Batch ba ON inv.invoice_id = ba.invoice_id
                                    AND inv.is_deleted = 0
                                    AND ba.is_deleted = 0
                                    AND inv.invoice_num BETWEEN @P_Invoice_From AND @P_Invoice_To
      JOIN   Capspay.Cl_Project p ON ba.project_id = p.project_id
      JOIN   Capspay.Cl_Client c ON p.client_id = c.client_id;

      CREATE TABLE #t_cost_codes
        (
           idclient        BIGINT,
           idcost_group    BIGINT,
           ideor           BIGINT,
           tk1_val         VARCHAR(20),
           tk1_val_fringe  VARCHAR(20),
           idcat_type      BIGINT,
           cat_type        VARCHAR(10),
           idoverhead_type BIGINT,
           overhead_type   VARCHAR(10)
        );

      CREATE INDEX Idx_t_cost_codes_cat_type_overhead_type
        ON #t_cost_codes (cat_type, overhead_type);

      INSERT INTO #t_cost_codes
                  (idclient,
                   idcost_group,
                   ideor,
                   tk1_val,
                   tk1_val_fringe,
                   idcat_type,
                   cat_type,
                   idoverhead_type,
                   overhead_type)
      SELECT     DISTINCT
                 pr.Client_Id,
                 cgo.Cost_Group_Id,
                 cgo.Eor_Id,
                 cc.tk1_val,
                 cgo.tk1_val AS tk1_val_fringe,
                 cat.Cat_Type_Id,
                 cat.cat_type,
                 coh.Overhead_Type_Id,
                 coh.overhead_type
      FROM       Capspay.Cl_Client cl
      JOIN       Capspay.Cl_Project pr ON cl.client_id = pr.client_id
                                          AND cl.is_deleted = 0
                                          AND pr.is_deleted = 0
      JOIN       Capspay.Cc_Cost_Group cg ON cg.cost_group_id = COALESCE(pr.cost_group_id, cl.cost_group_id)
                                             AND cg.eor_id = cl.eor_id
      JOIN       Capspay.Cc_Cost_Group_Detail cgd ON cg.cost_group_id = cgd.cost_group_id
                                                     AND cgd.cost_group_id = COALESCE(pr.cost_group_id, cl.cost_group_id)
                                                     AND cg.is_deleted = 0
                                                     AND cgd.is_deleted = 0
      JOIN       Capspay.Cc_Cat_Type cat ON cgd.cat_type_id = cat.cat_type_id
                                            AND cg.eor_id = cat.eor_id
                                            AND cat.is_deleted = 0
      JOIN       Capspay.Cc_Cost_Group_Overhead cgo ON cgo.cat_type_id = cat.cat_type_id
                                                       AND cgo.cost_group_id = COALESCE(pr.cost_group_id, cl.cost_group_id)
                                                       AND cgo.eor_id = cat.eor_id
                                                       AND cgo.is_deleted = 0
      INNER JOIN Capspay.Cc_Overhead_Type coh ON coh.eor_id = cl.eor_id
                                                 AND coh.is_deleted = 0
                                                 AND coh.overhead_type_id = cgo.overhead_type_id
      INNER JOIN Capspay.Cc_Cost_Code cc ON cc.cost_code_id = cgd.cost_code_id
                                            AND cc.is_deleted = 0
                                            AND cc.eor_id = cg.eor_id
      JOIN       #t_cost_group ON cl.client_id = #t_Cost_Group.idclient
                                  AND cgo.cost_group_id = #t_Cost_Group.idcost_group;

      DELETE FROM #tworking
      WHERE  transaction_amount = 0;

      UPDATE #tworking
      SET    #tworking.tk1_val_fringe = cc.tk1_val_fringe
      FROM   #tworking w
             JOIN #t_cost_codes cc ON w.cattype = cc.cat_type
                                      AND w.overhead_type = cc.overhead_type;

      UPDATE #tworking
      SET    record_type = CASE
                             WHEN is_vacation = 1
                                  AND fringe_code IS NULL THEN
                               'Vac/Hol Payout'
                             WHEN is_holiday = 1
                                  AND fringe_code IS NULL THEN
                               'Vac/Hol Payout'
                             ELSE
                               record_type
                           END;

      SELECT DISTINCT
             idtimecard_header,
             idtimecard_day,
             idscheduleoccupation,
             tk1_val,
             tk2_val,
             tk3_val,
             tk4_val,
             tk5_val,
             tk6_val,
             tk7_val,
             tk8_val,
             tk9_val,
             tk10_val
      INTO   #tcostcodes
      FROM   #tworking
      WHERE  record_type = 'Earnings';

      CREATE INDEX Idx_tch_tcd
        ON #tcostcodes (idtimecard_header, idtimecard_day, idscheduleoccupation);

      SELECT #tcostcodes.idtimecard_day,
             tcd.timecard_header_id,
             tcd.schedule_occupation_id,
             tcd.tk1_val,
             tcd.tk2_val,
             tcd.tk3_val,
             tcd.tk4_val,
             tcd.tk5_val,
             tcd.tk6_val,
             tcd.tk7_val,
             tcd.tk8_val,
             tcd.tk9_val,
             tcd.tk10_val
      INTO   #tcostcodes_tcd
      FROM   #tcostcodes
      JOIN   Capspay.Tc_Timecard_Day tcd ON #tcostcodes.idtimecard_header = tcd.timecard_header_id
                                            AND #tcostcodes.idtimecard_day = tcd.timecard_day_id
                                            AND tcd.is_deleted = 0
      GROUP  BY
        #tcostcodes.idtimecard_day,
        tcd.timecard_header_id,
        tcd.schedule_occupation_id,
        tcd.tk1_val,
        tcd.tk2_val,
        tcd.tk3_val,
        tcd.tk4_val,
        tcd.tk5_val,
        tcd.tk6_val,
        tcd.tk7_val,
        tcd.tk8_val,
        tcd.tk9_val,
        tcd.tk10_val

      CREATE INDEX Idx_tch_tcd_tcd
        ON #tcostcodes_tcd (Timecard_Header_Id, idtimecard_day, Schedule_Occupation_Id);

      UPDATE #tworking
      SET    #tworking.tk1_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk1_val)) = 0 THEN
                                     COALESCE(#tcostcodes_Tcd.tk1_val, #tworking.tk1_val, '')
                                   ELSE
                                     #tworking.tk1_val
                                 END,
             #tworking.tk2_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk2_val)) = 0 THEN
                                     COALESCE(#tcostcodes_Tcd.tk2_val, #tworking.tk2_val, '')
                                   ELSE
                                     #tworking.tk2_val
                                 END,
             #tworking.tk3_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk3_val)) = 0 THEN
                                     COALESCE(#tcostcodes_Tcd.tk3_val, #tworking.tk3_val, '')
                                   ELSE
                                     #tworking.tk3_val
                                 END,
             #tworking.tk4_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk4_val)) = 0 THEN
                                     COALESCE(#tcostcodes_Tcd.tk4_val, #tworking.tk4_val, '')
                                   ELSE
                                     #tworking.tk4_val
                                 END,
             #tworking.tk5_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk5_val)) = 0 THEN
                                     COALESCE(#tcostcodes_Tcd.tk5_val, #tworking.tk5_val, '')
                                   ELSE
                                     #tworking.tk5_val
                                 END,
             #tworking.tk6_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk6_val)) = 0 THEN
                                     COALESCE(#tcostcodes_Tcd.tk6_val, #tworking.tk6_val, '')
                                   ELSE
                                     #tworking.tk6_val
                                 END,
             #tworking.tk7_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk7_val)) = 0 THEN
                                     COALESCE(#tcostcodes_Tcd.tk7_val, #tworking.tk7_val, '')
                                   ELSE
                                     #tworking.tk7_val
                                 END,
             #tworking.tk8_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk8_val)) = 0 THEN
                                     COALESCE(#tcostcodes_Tcd.tk8_val, #tworking.tk8_val, '')
                                   ELSE
                                     #tworking.tk8_val
                                 END,
             #tworking.tk9_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk9_val)) = 0 THEN
                                     COALESCE(#tcostcodes_Tcd.tk9_val, #tworking.tk9_val, '')
                                   ELSE
                                     #tworking.tk9_val
                                 END,
             #tworking.tk10_val = CASE
                                    WHEN LEN(RTRIM(#tworking.tk10_val)) = 0 THEN
                                      COALESCE(#tcostcodes_Tcd.tk10_val, #tworking.tk10_val, '')
                                    ELSE
                                      #tworking.tk10_val
                                  END
      FROM   #tworking
             JOIN #tcostcodes_tcd ON #tworking.idtimecard_header = #tcostcodes_Tcd.Timecard_Header_Id
                                     AND #tworking.idtimecard_day = #tcostcodes_Tcd.idtimecard_day
                                     AND #tworking.idscheduleoccupation = #tcostcodes_Tcd.Schedule_Occupation_Id

      --		AND (is_vacation = 1 or is_holiday = 1);
      UPDATE #tworking
      SET    #tworking.tk1_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk1_val)) = 0 THEN
                                     COALESCE(#tcostcodes.tk1_val, #tworking.tk1_val, '')
                                   ELSE
                                     #tworking.tk1_val
                                 END,
             #tworking.tk2_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk2_val)) = 0 THEN
                                     COALESCE(#tcostcodes.tk2_val, #tworking.tk2_val, '')
                                   ELSE
                                     #tworking.tk2_val
                                 END,
             #tworking.tk3_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk3_val)) = 0 THEN
                                     COALESCE(#tcostcodes.tk3_val, #tworking.tk3_val, '')
                                   ELSE
                                     #tworking.tk3_val
                                 END,
             #tworking.tk4_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk4_val)) = 0 THEN
                                     COALESCE(#tcostcodes.tk4_val, #tworking.tk4_val, '')
                                   ELSE
                                     #tworking.tk4_val
                                 END,
             #tworking.tk5_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk5_val)) = 0 THEN
                                     COALESCE(#tcostcodes.tk5_val, #tworking.tk5_val, '')
                                   ELSE
                                     #tworking.tk5_val
                                 END,
             #tworking.tk6_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk6_val)) = 0 THEN
                                     COALESCE(#tcostcodes.tk6_val, #tworking.tk6_val, '')
                                   ELSE
                                     #tworking.tk6_val
                                 END,
             #tworking.tk7_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk7_val)) = 0 THEN
                                     COALESCE(#tcostcodes.tk7_val, #tworking.tk7_val, '')
                                   ELSE
                                     #tworking.tk7_val
                                 END,
             #tworking.tk8_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk8_val)) = 0 THEN
                                     COALESCE(#tcostcodes.tk8_val, #tworking.tk8_val, '')
                                   ELSE
                                     #tworking.tk8_val
                                 END,
             #tworking.tk9_val = CASE
                                   WHEN LEN(RTRIM(#tworking.tk9_val)) = 0 THEN
                                     COALESCE(#tcostcodes.tk9_val, #tworking.tk9_val, '')
                                   ELSE
                                     #tworking.tk9_val
                                 END,
             #tworking.tk10_val = CASE
                                    WHEN LEN(RTRIM(#tworking.tk10_val)) = 0 THEN
                                      COALESCE(#tcostcodes.tk10_val, #tworking.tk10_val, '')
                                    ELSE
                                      #tworking.tk10_val
                                  END
      FROM   #tworking
             JOIN #tcostcodes ON #tworking.idtimecard_header = #tcostcodes.idtimecard_header
                                 AND #tworking.idtimecard_day = #tcostcodes.idtimecard_day
                                 AND #tworking.idscheduleoccupation = #tcostcodes.idscheduleoccupation
                                 AND (is_vacation = 1
                                       OR is_holiday = 1);

      UPDATE #tworking
      SET    work_date = check_date
      WHERE  work_date IS NULL;

      UPDATE #tworking
      SET    week_ending_date = check_date
      WHERE  week_ending_date IS NULL;

      INSERT INTO #tresult
                  (record_type,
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
                   week_ending_date)
      SELECT record_type,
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
             (CASE
                WHEN is_standard_earnings_flag = 1 THEN
                  isnull(earnings_units, 0)
                ELSE
                  0
              END) AS earnings_units,
             (CASE
                WHEN is_standard_earnings_flag = 1 THEN
                  rate
                ELSE
                  0
              END) AS rate,
             isnull(transaction_amount, 0) AS transaction_amount,
             isnull(overtime_amount, 0) AS overtime_amount,
             isnull(earnings_amount, 0) AS earnings_amount,
             check_number,
             check_date,
             employee_address1,
             employee_address2,
             employee_city,
             employee_state,
             employee_zip,
             isnull(fica, 0) AS fica,
             isnull(medicare, 0) AS medicare,
             isnull(fui, 0) AS fui,
             isnull(sui, 0) AS sui,
             isnull(wc, 0) AS wc,
             isnull(handling_fee, 0) AS phw,
             isnull(phw, 0) AS phw,
             week_ending_date
      FROM   #tworking

      ALTER TABLE #tresult
        ADD is_negative_line SMALLINT DEFAULT 1;

      UPDATE #tresult
      SET    is_negative_line = 1

      SELECT record_type,
             invoice_number,
             work_date,
             pono,
             MAX(cattype) AS cattype,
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
             SUM(transaction_amount) AS earnings_amount,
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
             is_negative_line
      INTO   #tresultfinal
      FROM   #tresult
      GROUP  BY
        record_type,
        invoice_number,
        work_date,
        pono,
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
        rate,
        check_number,
        check_date,
        employee_address1,
        employee_address2,
        employee_city,
        employee_state,
        employee_zip,
        week_ending_date,
        is_negative_line;

      INSERT #texport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             concat('', LEFT(isnull(#tresultfinal.invoice_number, '')
                             + REPLICATE(' ', 10), 10), @V_Field_Delimiter, (CASE
                                                                               WHEN #tresultfinal.work_date IS NULL THEN
                                                                                 SPACE(8)
                                                                               ELSE
                                                                                 format(#tresultfinal.work_date, 'MMddyyyy')
                                                                             END), @V_Field_Delimiter, CapsPay.rpad(concat('XXX-XX-', RIGHT(isnull(#tresultfinal.formatted_social_security, ''), 4)), 11,
                                                                                                       ' ')
             ,
             @V_Field_Delimiter, LEFT((CASE
             WHEN #tresultfinal.week_ending_date IS NULL THEN
               concat('WE0000-', UPPER(record_type))
             ELSE
               concat('WE', format(#tresultfinal.week_ending_date, 'MMdd'), '-', UPPER(record_type))
             END) + REPLICATE(' ', 25), 25), LEFT(isnull(CONVERT(VARCHAR, #tresultfinal.earnings_amount), '')
                                                  + REPLICATE(' ', 16), 16), @V_Field_Delimiter, LEFT(isnull(#tresultfinal.employee_name, '')
                                                                                                      + REPLICATE(' ', 100), 100), @V_Field_Delimiter, CASE
                                                                                                                                                         WHEN record_type IN (
                                                                                                                                                              'vacation', 'vacation payout',
                                                                                                                                                              'holiday', 'holiday payout',
                                                                                                                                                              'vac/hol payout',
                                                                                                                                                              'vacation/holiday payout') THEN
                                                                                                                                                           'F'
                                                                                                                                                         ELSE
             LEFT(isnull(record_type, '') + REPLICATE(' ', 1), 1)
                                                                                                                                                       END, @V_Field_Delimiter, (CASE
                                                                                                                                                                                   WHEN
             #tresultfinal.week_ending_date IS NULL THEN
                                                                                                                                                                                     SPACE(8)
                                                                                                                                                                                   ELSE
             format(#tresultfinal.week_ending_date, 'MMddyyyy')
             END), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk1_val)), '')
                                            + REPLICATE(' ', 20), 20), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk4_val)), '')
                                                                                                + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk3_val)), '')
                                                                                                                                                    + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(
             isnull(LTRIM(RTRIM(#tresultfinal.tk2_val)), '')
             + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk5_val)), '')
                                                                 + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk6_val)), '')
                                                                                                                     + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(
             isnull(LTRIM(RTRIM(#tresultfinal.tk7_val)), '')
             + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk8_val)), '')
             + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk9_val)), '')
                                                                 + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk10_val)), '')
                                                                                                                     + REPLICATE(' ', 15), 15), @V_Field_Delimiter,
             --	'\n\r'
             --	'\r'
             '')
      FROM   #tresultfinal
      WHERE  record_type IN ('earnings')
             AND earnings_amount != 0
      ORDER  BY
        #tresultfinal.invoice_number,
        #tresultfinal.social_security,
        #tresultfinal.work_date

      INSERT #texport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             concat('', LEFT(isnull(#tresultfinal.invoice_number, '')
                             + REPLICATE(' ', 10), 10), @V_Field_Delimiter, (CASE
                                                                               WHEN MAX(#tresultfinal.week_ending_date) IS NULL THEN
                                                                                 SPACE(8)
                                                                               ELSE
                                                                                 format(MAX(#tresultfinal.week_ending_date), 'MMddyyyy')
                                                                             END), @V_Field_Delimiter, CapsPay.rpad(concat('XXX-XX-', RIGHT(isnull(#tresultfinal.formatted_social_security, ''), 4)), 11,
                                                                                                       ' ')
             ,
             @V_Field_Delimiter, LEFT((CASE
             WHEN MAX(#tresultfinal.week_ending_date) IS NULL THEN
               concat('WE0000-', UPPER('VACATION/HOLIDAY'))
             ELSE
               concat('WE', format(MAX(#tresultfinal.week_ending_date), 'MMdd'), '-', UPPER('VACATION/HOLIDAY'))
             END) + REPLICATE(' ', 25), 25), LEFT(isnull(CONVERT(VARCHAR, CONVERT(DECIMAL(16, 2), SUM(isnull(#tresultfinal.earnings_amount, 0)))), '')
                                                  + REPLICATE(' ', 16), 16), @V_Field_Delimiter, LEFT(isnull(#tresultfinal.employee_name, '')
                                                                                                      + REPLICATE(' ', 100), 100), @V_Field_Delimiter,
             -- CapsPay.RPAD(ISNULL(#tResultFinal.employee_name,''),18,' '),@V_Field_Delimiter,
             'F', @V_Field_Delimiter, (CASE
                                         WHEN MAX(#tresultfinal.week_ending_date) IS NULL THEN
                                           SPACE(8)
                                         ELSE
                                           format(MAX(#tresultfinal.week_ending_date), 'MMddyyyy')
                                       END), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk1_val)), '')
                                                                      + REPLICATE(' ', 20), 20), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk4_val)), '')
                                                                                                                          + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(
             isnull(LTRIM(RTRIM(#tresultfinal.tk3_val)), '')
             + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk2_val)), '')
             + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk5_val)), '')
                                                                 + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk6_val)), '')
                                                                                                                     + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(
             isnull(LTRIM(RTRIM(#tresultfinal.tk7_val)), '')
             + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk8_val)), '')
             + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk9_val)), '')
                                                                 + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(LTRIM(RTRIM(#tresultfinal.tk10_val)), '')
                                                                                                                     + REPLICATE(' ', 15), 15), @V_Field_Delimiter, '')
      FROM   #tresultfinal
      WHERE  record_type IN ('vacation', 'vacation payout', 'holiday', 'holiday payout',
                             'vac/hol payout', 'vacation/holiday payout')
             AND earnings_amount != 0
      GROUP  BY
        #tresultfinal.invoice_number,
        #tresultfinal.formatted_social_security,
        #tresultfinal.employee_name,
        #tresultfinal.tk1_val,
        #tresultfinal.tk2_val,
        #tresultfinal.tk3_val,
        #tresultfinal.tk4_val,
        #tresultfinal.tk5_val,
        #tresultfinal.tk6_val,
        #tresultfinal.tk7_val,
        #tresultfinal.tk8_val,
        #tresultfinal.tk9_val,
        #tresultfinal.tk10_val
      ORDER  BY
        #tresultfinal.invoice_number,
        #tresultfinal.formatted_social_security,
        #tresultfinal.employee_name

      --    ,,  #tResultFinal.cattype;
      INSERT #texport
             (record_order,
              data_record)
      SELECT 3 AS record_order,
             concat(LEFT(isnull(#tresult.invoice_number, '')
                         + REPLICATE(' ', 10), 10), @V_Field_Delimiter, /* MAX(ISNULL(#tResult.work_date, SPACE(10))) */
             (CASE
                WHEN MAX(#tresult.week_ending_date) IS NULL THEN
                  SPACE(8)
                ELSE
                  format(MAX(#tresult.week_ending_date), 'MMddyyyy')
              END), @V_Field_Delimiter, LEFT(concat(concat('XXX-XX-', RIGHT(RTRIM(isnull(#tresult.formatted_social_security, '')), 4)), REPLICATE(' ', 11)), 11), @V_Field_Delimiter,
             LEFT(concat((
             CASE
               WHEN
             MAX(#tresult.week_ending_date) IS NULL THEN
                                                                                                                                                                                          'WE0000-'
                                                                                                                                                                                        ELSE
                                                                                                                                                                                          concat('WE',
             format(
             MAX(#tresult.week_ending_date),
             'MMdd'
             ), '-')
                                                                                                                                                                                      END),
                  REPLICATE(' ', 7))
             ,
             7),
             CapsPay.rpad(isnull('FRINGES', ''), 18, ' '), @V_Field_Delimiter, CapsPay.rpad(isnull(CONVERT(VARCHAR, SUM(#tresult.transaction_amount)), ''), 16, ' '), @V_Field_Delimiter, CapsPay.rpad(
             isnull(#tresult.employee_name, ''), 100, ' '),
             @V_Field_Delimiter, LEFT(isnull('F', '') + REPLICATE(' ', 1), 1), @V_Field_Delimiter, -- CapsPay.RPAD(ISNULL('F',''),1,' '),@V_Field_Delimiter,
             (CASE
                WHEN CONVERT(VARCHAR, MAX(#tresult.week_ending_date)) IS NULL THEN
                  SPACE(8)
                ELSE
                  format(MAX(#tresult.week_ending_date), 'MMddyyyy')
              END), @V_Field_Delimiter, LEFT(isnull((MAX(#tresult.tk1_val_fringe)), '')
                                             + REPLICATE(' ', 20), 20), -- uncomment after updating stt_fringe SP
             @V_Field_Delimiter, LEFT(isnull(MAX(#tresult.tk4_val), '')
                                      + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(MAX(#tresult.tk3_val), '')
                                                                                          + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(MAX(#tresult.tk2_val), '')
                                                                                                                                              + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(
             isnull(MAX(LTRIM(RTRIM(#tresult.tk5_val))), '')
             + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(MAX(LTRIM(RTRIM(#tresult.tk6_val))), '')
                                                                 + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(MAX(LTRIM(RTRIM(#tresult.tk7_val))), '')
                                                                                                                     + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(
             isnull(MAX(LTRIM(RTRIM(#tresult.tk8_val))), '')
             + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(MAX(LTRIM(RTRIM(#tresult.tk9_val))), '')
             + REPLICATE(' ', 15), 15), @V_Field_Delimiter, LEFT(isnull(MAX(LTRIM(RTRIM(#tresult.tk10_val))), '')
                                                                 + REPLICATE(' ', 15), 15), @V_Field_Delimiter, '')
      FROM   #tresult
      WHERE  #tresult.record_type IN('Billing', 'Fringe', 'BatchBilling')
      GROUP  BY
        #tresult.invoice_number,
        #tresult.tk1_val_fringe,
        #tresult.formatted_social_security,
        #tresult.employee_name
      HAVING
        SUM(#tresult.transaction_amount) != 0
      ORDER  BY
        #tresult.invoice_number,
        #tresult.formatted_social_security,
        (CASE
           WHEN MAX(#tresult.week_ending_date) IS NULL THEN
             SPACE(8)
           ELSE
             format(MAX(#tresult.week_ending_date), 'MMddyyyy')
         END);

      SELECT data_record
      FROM   #texport
      ORDER  BY
        record_order,
        rec_id

      IF OBJECT_ID('tempdb..#tcostcodes_tcd') IS NOT NULL
        DROP TABLE #tcostcodes_tcd;

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult;

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal;

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport;

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking;

      IF OBJECT_ID('tempdb..#tmpTK') IS NOT NULL
        DROP TABLE #tmptk;

      IF OBJECT_ID('tempdb..#tmpTK1') IS NOT NULL
        DROP TABLE #tmptk1;

      IF OBJECT_ID('tempdb..#t_cost_codes') IS NOT NULL
        DROP TABLE #t_cost_codes;

      IF OBJECT_ID('tempdb..#t_cost_group') IS NOT NULL
        DROP TABLE #t_cost_group;

      IF OBJECT_ID('tempdb..#tcostcodes') IS NOT NULL
        DROP TABLE #tcostcodes;
  END

GO
