SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_stt_batch_billings_v2] @P_Eor_Id                   TINYINT,
                                                      @P_Invoice_Group_Id_From    BIGINT,
                                                      @P_Invoice_Group_Id_To      BIGINT,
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
                                                      @P_Invoice_Date_From        DATE,
                                                      @P_Invoice_Date_To          DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      INSERT INTO #stt_batch_billings
                  (idbatch_billing,
                   idinvoice_group,
                   idbatch,
                   idinvoice,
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
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   work_date,
                   billing_description,
                   amount,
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
                   is_sent_to_accounting)
      SELECT     Pa_Batch_Billing.batch_billing_id,
                 Pr_Invoice_Group.invoice_group_id,
                 Pa_Batch.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 Pa_Batch_Billing.tk1_val,
                 Pa_Batch_Billing.tk2_val,
                 Pa_Batch_Billing.tk3_val,
                 Pa_Batch_Billing.tk4_val,
                 Pa_Batch_Billing.tk5_val,
                 Pa_Batch_Billing.tk6_val,
                 Pa_Batch_Billing.tk7_val,
                 Pa_Batch_Billing.tk8_val,
                 Pa_Batch_Billing.tk9_val,
                 Pa_Batch_Billing.tk10_val,
                 Pa_Batch_Billing.fee_type_id,
                 Cf_Fee_Type.fee_type,
                 Cf_Fee_Type.description AS fee_description,
                 Cf_Fee_Type.overhead_type_id AS overhead_type_id,
                 Pa_Batch.work_start_date AS work_date,
                 Pa_Batch_Billing.description AS billing_description,
                 Pa_Batch_Billing.amount AS amount,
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
                 Pa_Batch.client_prod_job_num_id,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       Pa_Batch
      INNER JOIN Pa_Batch_Billing ON Pa_Batch.batch_id = Pa_Batch_Billing.batch_id
                                     AND Pa_Batch.is_deleted = 0
                                     AND Pa_Batch_Billing.is_deleted = 0
      INNER JOIN Pr_Invoice ON Pa_Batch.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
      INNER JOIN Cf_Fee_Type ON Pa_Batch_Billing.fee_type_id = Cf_Fee_Type.fee_type_id
      INNER JOIN Aa_Eor ON Aa_Eor.eor_id = Pr_Invoice_Group.eor_id
      LEFT JOIN  Ax_Office ON Ax_Office.office_id = Pr_Invoice_Group.office_id
      INNER JOIN Cl_Project ON Pa_Batch.project_id = Cl_Project.project_id
      INNER JOIN Cl_Client ON Cl_Project.client_id = Cl_Client.client_id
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
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))
  END

Go

GRANT EXECUTE ON [CapsPay].[rp_stt_batch_billings_v2] TO [db_executor]

Go 
