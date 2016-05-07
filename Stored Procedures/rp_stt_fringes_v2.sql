SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_stt_fringes_v2] @P_Eor_Id                   TINYINT,
                                               @P_Invoice_Group_Id_From    INT,
                                               @P_Invoice_Group_Id_To      INT,
                                               @P_Invoice_Id_From          INT,
                                               @P_Invoice_Id_To            INT,
                                               @P_Invoice_Number_From      BIGINT,
                                               @P_Invoice_Number_To        BIGINT,
                                               @P_Batch_Id_From            INT,
                                               @P_Batch_Id_To              INT,
                                               @P_Office_Id_From           INT,
                                               @P_Office_Id_To             INT,
                                               @P_Process_Center_Name_From VARCHAR(45),
                                               @P_Process_Center_Name_To   VARCHAR(45),
                                               @P_Client_Id_From           INT,
                                               @P_Client_Id_To             INT,
                                               @P_Client_Name_From         VARCHAR(100),
                                               @P_Client_Name_To           VARCHAR(100),
                                               @P_Project_Id_From          INT,
                                               @P_Project_Id_To            INT,
                                               @P_Proj_Name_From           VARCHAR(45),
                                               @P_Proj_Name_To             VARCHAR(45),
                                               @P_Union_Local_Id_From      INT,
                                               @P_Union_Local_Id_To        INT,
                                               @P_Union_Id_From            VARCHAR(20),
                                               @P_Union_Id_To              VARCHAR(20),
                                               @P_Contract_Id_From         INT,
                                               @P_Contract_Id_To           INT,
                                               @P_Contract_Name_From       VARCHAR(128),
                                               @P_Contract_Name_To         VARCHAR(128),
                                               @P_Invoice_Date_From        DATE,
                                               @P_Invoice_Date_To          DATE,
                                               @P_Check_Date_From          DATE,
                                               @P_Check_Date_To            DATE
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      ----------------------------------------------------------------------------------------------------
      -- Temp tables	
      IF OBJECT_ID('tempdb..#tmpPCCostCodes') IS NOT NULL
        DROP TABLE #tmppccostcodes

      IF OBJECT_ID('tempdb..#tmpNullFringeCostCodes') IS NOT NULL
        DROP TABLE #tmpnullfringecostcodes

      IF OBJECT_ID('tempdb..#tmpFringeCostCodes') IS NOT NULL
        DROP TABLE #tmpfringecostcodes

      IF OBJECT_ID('tempdb..#tmpFringes') IS NOT NULL
        DROP TABLE #tmpfringes

      IF OBJECT_ID('tempdb..#tmpMultiFringeCodes') IS NOT NULL
        DROP TABLE #tmpmultifringecodes

      IF OBJECT_ID('tempdb..#tmpRateGroup') IS NOT NULL
        DROP TABLE #tmprategroup

      IF OBJECT_ID('tempdb..#tmpRateGroupByPayCard') IS NOT NULL
        DROP TABLE #tmprategroupbypaycard

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmppccostcodes
        (
           ideor             VARCHAR(50),
           idcost_group      BIGINT,
           idtimecard_header BIGINT,
           tk1_val           VARCHAR(20),
           idcat_type        BIGINT
        )

      CREATE INDEX Ix_tmppccostcodes
        ON #tmppccostcodes(idtimecard_header)

      CREATE TABLE #tmpnullfringecostcodes
        (
           idtimecard_header  BIGINT,
           idtc_fringe        BIGINT,
           tk1_val_pcg        VARCHAR(20),
           tk1_val_cgo        VARCHAR(20),
           tk1_val_tcf        VARCHAR(20),
           tk1_val_fringe_tcf VARCHAR(20),
           overhead_type      VARCHAR(10)
        )

      CREATE INDEX Ix_#tmpnullfringecostcodes
        ON #tmpnullfringecostcodes(idtimecard_header, idtc_fringe)

      CREATE TABLE #tmpfringecostcodes
        (
           idfr_fringe_type BIGINT,
           idbatch          BIGINT,
           tk1_val_fringe   VARCHAR(20)
        )

      CREATE INDEX Ix_tmpfringecostcodes
        ON #tmpfringecostcodes(idfr_fringe_type, idbatch)

      CREATE TABLE #tmpfringes
        (
           fringe_code        VARCHAR(50),
           fringe_description VARCHAR(255),
           idfr_fringe_line   BIGINT,
           idfr_fringe_rule   BIGINT,
           idfr_fringe_type   BIGINT,
           pay_type_code      VARCHAR(15),
           effective_date     DATETIME,
           expiry_date        DATE,
           amount             DECIMAL(9, 6)
        )

      CREATE INDEX Ix_tmpfringes
        ON #tmpfringes(idfr_fringe_line, idfr_fringe_rule, idfr_fringe_type)

      CREATE TABLE #tmpmultifringecodes
        (
           pay_type_code    VARCHAR(15),
           idfr_fringe_rule BIGINT,
           cnt              INT
        )

      CREATE INDEX Ix_tmpmultifringecodes
        ON #tmpmultifringecodes(idfr_fringe_rule)

      CREATE TABLE #tmprategroup
        (
           fringe_code        VARCHAR(50),
           fringe_description VARCHAR(255),
           idfr_fringe_line   BIGINT,
           idfr_fringe_rule   BIGINT,
           idfr_fringe_type   BIGINT,
           pay_type_code      VARCHAR(15),
           effective_date     DATETIME,
           expiry_date        DATE,
           amount             DECIMAL(9, 6)
        )

      CREATE INDEX Ix_tmprategroup
        ON #tmprategroup(idfr_fringe_line, idfr_fringe_rule, idfr_fringe_type)

      CREATE TABLE #tmprategroupbypaycard
        (
           idpay_card BIGINT,
           rate_group VARCHAR(25)
        )

      CREATE INDEX Ix_tmprategroupbypaycard
        ON #tmprategroupbypaycard(idpay_card, rate_group)

      INSERT INTO #stt_fringes
                  (idtc_fringe,
                   idfr_fringe_line,
                   idfr_fringe_type,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   batch_type,
                   invoice_num,
                   invoice_date,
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
                   idscheduleoccupation,
                   occ_code,
                   occ_description,
                   fringe_type,
                   fringe_sub_type,
                   fringe_type_is_vacation,
                   fringe_type_is_holiday,
                   fringe_type_is_pension,
                   fringe_type_is_welfare,
                   fringe_type_is_annuity,
                   fringe_type_is_401k,
                   fringe_type_description,
                   fringe_quantity,
                   fringe_rate,
                   fringe_multiplier_code,
                   fringe_amount,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract_name,
                   contract_description,
                   contract_type,
                   idproject_employee,
                   ideor_employee,
                   pay_card_is_corp,
                   eor_employee_last_name,
                   eor_employee_first_name,
                   eor_employee_middle_initial,
                   eor_employee_ssn,
                   eor_loan_out_corp_name,
                   eor_loan_out_corp_fed_id,
                   am_employee_num,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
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
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting,
                   fringe_line_pay_to_employee,
                   idfr_fringe_rule,
                   pay_type_code,
                   effective_date,
                   idcost_group)
      SELECT     Tc_Fringe.tc_fringe_id,
                 Fr_Fringe_Line.fr_fringe_line_id,
                 Fr_Fringe_Type.fr_fringe_type_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Tc_Fringe.timecard_day_id,
                 --	tc_timecard_day.idTimecard_day,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Pr_Invoice_Group.invoice_group_id,
                 --	pc_pay_card.idPay_Card,
                 Tc_Timecard_Header.timecard_header_id AS idpay_card,
                 Pa_Batch.batch_id,
                 Pr_Invoice.invoice_id,
                 Pa_Batch.batch_type,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 Tc_Fringe.tk1_val,
                 Tc_Fringe.tk2_val,
                 Tc_Fringe.tk3_val,
                 Tc_Fringe.tk4_val,
                 Tc_Fringe.tk5_val,
                 Tc_Fringe.tk6_val,
                 Tc_Fringe.tk7_val,
                 Tc_Fringe.tk8_val,
                 Tc_Fringe.tk9_val,
                 Tc_Fringe.tk10_val,
                 Tc_Fringe.tk1_val_fringe,
                 Hg_Schedule_Occupation.schedule_occupation_id,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 --	hg_schedule_occupation.occ_code as occ_code,
                 --	hg_schedule_occupation.description as occ_description,
                 Fr_Fringe_Type.fringe_type,
                 Fr_Fringe_Type.fringe_sub_type,
                 isnull(Fr_Fringe_Type.is_vacation, 0) AS fringe_type_is_vacation,
                 isnull(Fr_Fringe_Type.is_holiday, 0) AS fringe_type_is_holiday,
                 isnull(Fr_Fringe_Type.is_pension, 0) AS fringe_type_is_pension,
                 isnull(Fr_Fringe_Type.is_welfare, 0) AS fringe_type_is_welfare,
                 isnull(Fr_Fringe_Type.is_annuity, 0) AS fringe_type_is_annuity,
                 isnull(Fr_Fringe_Type.is_401k, 0) AS fringe_type_is_401k,
                 Fr_Fringe_Type.description AS fringe_type_description,
                 Tc_Fringe.fringe_quantity,
                 Tc_Fringe.fringe_rate,
                 Tc_Fringe.multiplier_code AS fringe_multiplier_code,
                 Tc_Fringe.fringe_amount AS fringe_amount,
                 Ax_Union_Local.union_local_id,
                 --	tc_timecard_header.union_id,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 --	tc_timecard_header.idContract,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 -- pc_pay_card.is_corp AS pay_card_is_corp,
                 Em_Employee.is_corp_ind AS pay_card_is_corp,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                 Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_Employee.am_employee_num AS am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 Cl_Client.client_name,
                 Pr_Invoice_Group.project_id,
                 Cl_Project.proj_name,
                 Cl_Project.job_number,
                 Tc_Fringe.client_prod_job_num_id,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting,
                 Fr_Fringe_Line.is_pay_to_employee AS fringe_line_pay_to_employee,
                 Fr_Fringe_Line.fr_fringe_rule_id,
                 Fr_Fringe_Line.pay_type_code,
                 Tc_Fringe.fringe_effective_date,
                 COALESCE(Cl_Project.cost_group_id, Cl_Client.cost_group_id) idcost_group
      FROM       Pa_Batch
      INNER JOIN Cl_Project ON Pa_Batch.project_id = Cl_Project.project_id
                               AND Pa_Batch.is_deleted = 0
      INNER JOIN Cl_Client ON Cl_Project.client_id = Cl_Client.client_id
      INNER JOIN Pr_Invoice ON Pa_Batch.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
      INNER JOIN Tc_Timecard_Header ON Pa_Batch.batch_id = Tc_Timecard_Header.batch_id
                                       -- 		ON pc_pay_card.idTimecard_header = tc_timecard_header.idTimecard_header
                                       AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id
                                 AND Ps_Pay_Sheet.is_deleted = 0
      /*	INNER JOIN tc_timecard_day
      		ON tc_timecard_header.idtimecard_header = tc_timecard_day.idtimecard_header
      			AND tc_timecard_day.Is_Deleted = 0
      */
      INNER JOIN Tc_Fringe ON Tc_Timecard_Header.timecard_header_id = Tc_Fringe.timecard_header_id
                              --			and tc_timecard_day.idTimecard_day = tc_fringe.idTimecard_day
                              AND Tc_Fringe.is_deleted = 0
      INNER JOIN Fr_Fringe_Line ON Fr_Fringe_Line.fr_fringe_line_id = Tc_Fringe.fr_fringe_line_id
      INNER JOIN Fr_Fringe_Type ON Fr_Fringe_Type.fr_fringe_type_id = Fr_Fringe_Line.fr_fringe_type_id
                                   AND Fr_Fringe_Type.is_deleted = 0
      INNER JOIN Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      LEFT JOIN  Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = Tc_Fringe.schedule_occupation_id
      --		ON hg_schedule_occupation.idScheduleOccupation = COALESCE(tc_fringe.idScheduleOccupation,tc_timecard_day.idScheduleOccupation)
      LEFT JOIN  Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
      LEFT JOIN  Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT JOIN  Hg_Contract_Type ON Hg_Contract_Type.contract_type_id = Hg_Contract.contract_type_id
      LEFT JOIN  Ax_Office ON Pr_Invoice_Group.office_id = Ax_Office.office_id
      LEFT JOIN  Eo_Eor_Employee ON Ps_Pay_Sheet.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  Eo_Eor_Employee_Master ON Eo_Eor_Employee_Master.eor_employee_master_id = Eo_Eor_Employee.eor_employee_master_id
      LEFT JOIN  Eo_Eor_Loan_Out_Corp ON Ps_Pay_Sheet.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT JOIN  Em_Project_Employee ON Ps_Pay_Sheet.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT JOIN  Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      WHERE      (Aa_Eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND Pr_Invoice_Group.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (Pr_Invoice.invoice_num >= @P_Invoice_Number_From
                           AND Pr_Invoice.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (Pa_Batch.batch_id >= @P_Batch_Id_From
                           AND Pa_Batch.batch_id <= @P_Batch_Id_To))
                 AND (@P_Client_Name_From IS NULL
                       OR (Cl_Client.am_customer_num >= @P_Client_Name_From
                           AND Cl_Client.am_customer_num <= @P_Client_Name_To))
                 AND (@P_Proj_Name_From IS NULL
                       OR (Cl_Project.proj_name >= @P_Proj_Name_From
                           AND Cl_Project.proj_name <= @P_Proj_Name_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                           AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (Pr_Invoice_Group.office_id >= @P_Office_Id_From
                           AND Pr_Invoice_Group.office_id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (@P_Client_Id_From IS NULL
                       OR (Pr_Invoice_Group.client_id >= @P_Client_Id_From
                           AND Pr_Invoice_Group.client_id <= @P_Client_Id_To))
                 AND (@P_Project_Id_From IS NULL
                       OR (Pr_Invoice_Group.project_id >= @P_Project_Id_From
                           AND Pr_Invoice_Group.project_id <= @P_Project_Id_To))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id >= @P_Union_Local_Id_From
                           AND Ax_Union_Local.union_local_id <= @P_Union_Local_Id_To))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_id >= @P_Union_Id_From
                           AND Ax_Union_Local.union_id <= @P_Union_Id_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Tc_Timecard_Header.contract_id >= @P_Contract_Id_From
                           AND Tc_Timecard_Header.contract_id <= @P_Contract_Id_To))
                 AND (@P_Contract_Name_From IS NULL
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)));

      --------------------------------------------------------------------------------------------------
      -- Drop Temp tables	
      IF OBJECT_ID('tempdb..#tmpPCCostCodes') IS NOT NULL
        DROP TABLE #tmppccostcodes

      IF OBJECT_ID('tempdb..#tmpNullFringeCostCodes') IS NOT NULL
        DROP TABLE #tmpnullfringecostcodes

      IF OBJECT_ID('tempdb..#tmpFringeCostCodes') IS NOT NULL
        DROP TABLE #tmpfringecostcodes

      IF OBJECT_ID('tempdb..#tmpFringes') IS NOT NULL
        DROP TABLE #tmpfringes

      IF OBJECT_ID('tempdb..#tmpMultiFringeCodes') IS NOT NULL
        DROP TABLE #tmpmultifringecodes

      IF OBJECT_ID('tempdb..#tmpRateGroup') IS NOT NULL
        DROP TABLE #tmprategroup

      IF OBJECT_ID('tempdb..#tmpRateGroupByPayCard') IS NOT NULL
        DROP TABLE #tmprategroupbypaycard
  --------------------------------------------------------------------------------------------------
  END

Go

GRANT EXECUTE ON [CapsPay].[rp_stt_fringes_v2] TO [db_executor]

Go 
