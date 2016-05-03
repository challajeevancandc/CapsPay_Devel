SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO


ALTER  PROCEDURE [CapsPay].[rp_stt_batch_billings_v2] @P_EOR_Id                    VARCHAR(50),
                                                 @P_Invoice_group_id_from     VARCHAR(50),
                                                 @P_Invoice_group_id_to       VARCHAR(50),
                                                 @P_Invoice_id_from           VARCHAR(50),
                                                 @P_Invoice_id_to             VARCHAR(50),
                                                 @P_Invoice_number_from      VARCHAR(50),
                                                 @P_Invoice_number_to        VARCHAR(50),
                                                 @P_Batch_Id_from             VARCHAR(50),
                                                 @P_Batch_Id_to               VARCHAR(50),
                                                 @P_Office_id_from            VARCHAR(50),
                                                 @P_Office_id_to              VARCHAR(50),
                                                 @P_process_center_name_from VARCHAR(50),
                                                 @P_process_center_name_to   VARCHAR(50),
                                                 @P_Client_id_from            VARCHAR(50),
                                                 @P_Client_id_to              VARCHAR(50),
                                                 @P_Client_name_from         VARCHAR(50),
                                                 @P_Client_name_to           VARCHAR(50),
                                                 @P_Project_id_from           VARCHAR(50),
                                                 @P_Project_id_to             VARCHAR(50),
                                                 @P_proj_name_from           VARCHAR(50),
                                                 @P_proj_name_to             VARCHAR(50),
                                                 @P_Invoice_Date_from         VARCHAR(50),
                                                 @P_Invoice_Date_to           VARCHAR(50)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      INSERT INTO #stt_batch_billings
                  (idBatch_Billing,
                   idInvoice_group,
                   idBatch,
                   idInvoice,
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
      SELECT pa_batch_billing.Batch_Billing_id,
             pr_invoice_group.Invoice_group_id,
             pa_batch.Batch_Id,
             pr_invoice.Invoice_Id,
             pr_invoice.invoice_num,
             pr_invoice_group.pay_date AS invoice_date,
             pa_batch_billing.tk1_val,
             pa_batch_billing.tk2_val,
             pa_batch_billing.tk3_val,
             pa_batch_billing.tk4_val,
             pa_batch_billing.tk5_val,
             pa_batch_billing.tk6_val,
             pa_batch_billing.tk7_val,
             pa_batch_billing.tk8_val,
             pa_batch_billing.tk9_val,
             pa_batch_billing.tk10_val,
             pa_batch_billing.Fee_type_id,
             cf_fee_type.fee_type,
             cf_fee_type.description AS fee_description,
             cf_fee_type.overhead_type_id AS overhead_type_id,
             pa_batch.Work_Start_Date AS work_date,
             pa_batch_billing.description AS billing_description,
             pa_batch_billing.amount AS amount,
             pr_invoice_group.eor_id,
             aa_eor.corp_code AS eor_corp_code,
             aa_eor.corp_name AS eor_corp_name,
             pr_invoice_group.Office_Id,
             ax_office.Process_Center_Name,
             ax_office.Process_Center_Name AS office_process_center_name,
             ax_office.Addr_Line_1 AS office_addr_line_1,
             ax_office.Addr_Line_2 AS office_addr_line_2,
             ax_office.Addr_City AS office_addr_city,
             ax_office.Addr_State AS office_addr_state,
             ax_office.Addr_Zip AS office_addr_zip,
             ax_office.Addr_Country AS office_addr_country,
             ax_office.phone AS office_phone,
             pr_invoice_group.Client_id,
             cl_client.client_name,
             pr_invoice_group.Project_id,
             cl_project.proj_name,
             cl_project.job_number,
             pa_batch.client_prod_job_num_id,
             pr_invoice_group.is_checks_printed,
             pr_invoice_group.is_sent_to_accounting
      FROM   pa_batch
             INNER JOIN pa_batch_billing ON pa_batch.Batch_Id = pa_batch_billing.Batch_Id
                                            AND pa_batch.Is_Deleted = 0
                                            AND pa_batch_billing.Is_Deleted = 0
             INNER JOIN pr_invoice ON pa_batch.Invoice_Id = pr_invoice.Invoice_Id
                                      AND pr_invoice.Is_Deleted = 0
             INNER JOIN pr_invoice_group ON pr_invoice.Invoice_group_id = pr_invoice_group.Invoice_group_id
                                            AND pr_invoice_group.Is_Deleted = 0
             INNER JOIN cf_fee_type ON pa_batch_billing.Fee_type_id = cf_fee_type.Fee_type_id
             INNER JOIN aa_eor ON aa_eor.eor_id = pr_invoice_group.eor_id
             LEFT JOIN ax_office ON ax_office.Office_id = pr_invoice_group.Office_id
             INNER JOIN cl_project ON pa_batch.Project_id = cl_project.Project_id
             INNER JOIN cl_client ON cl_project.Client_id = cl_client.Client_id
      WHERE  (aa_eor.eor_id = @P_EOR_Id)
             AND (@P_Invoice_group_id_from IS NULL
                   OR (pr_invoice_group.Invoice_group_id >= @P_Invoice_group_id_from
                       AND pr_invoice_group.Invoice_group_id <= @P_Invoice_group_id_to))
             AND (@P_Invoice_id_from IS NULL
                   OR (pr_invoice.Invoice_Id >= @P_Invoice_id_from
                       AND pr_invoice.Invoice_Id <= @P_Invoice_id_to))
             AND (@P_Invoice_number_from IS NULL
                   OR (pr_invoice.invoice_num >= @P_Invoice_number_from
                       AND pr_invoice.invoice_num <= @P_Invoice_number_to))
             AND (@P_Batch_Id_from IS NULL
                   OR (pa_batch.Batch_Id >= @P_Batch_Id_from
                       AND pa_batch.Batch_Id <= @P_Batch_Id_to))
             AND (@P_Client_name_from IS NULL
                   OR (cl_client.am_customer_num >= @P_Client_name_from
                       AND cl_client.am_customer_num <= @P_Client_name_to))
             AND (@P_proj_name_from IS NULL
                   OR (cl_project.proj_name >= @P_proj_name_from
                       AND cl_project.proj_name <= @P_proj_name_to))
             AND (@P_Invoice_Date_from IS NULL
                   OR (pr_invoice_group.pay_date >= @P_Invoice_Date_from
                       AND pr_invoice_group.pay_date <= @P_Invoice_Date_to))
             AND (@P_Office_id_from IS NULL
                   OR (pr_invoice_group.Office_Id >= @P_Office_id_from
                       AND pr_invoice_group.Office_Id <= @P_Office_id_to))
             AND (@P_process_center_name_from IS NULL
                   OR (ax_office.Process_Center_Name >= @P_process_center_name_from
                       AND ax_office.Process_Center_Name <= @P_process_center_name_to))
             AND (@P_Client_id_from IS NULL
                   OR (pr_invoice_group.Client_Id >= @P_Client_id_from
                       AND pr_invoice_group.Client_Id <= @P_Client_id_to))
             AND (@P_Project_id_from IS NULL
                   OR (pr_invoice_group.Project_Id >= @P_Project_id_from
                       AND pr_invoice_group.Project_Id <= @P_Project_id_to))
             --  	AND (idUnionlocal_from IS NULL OR (ax_union_local.idunionlocal >= idUnionlocal_from AND ax_union_local.idunionlocal <= idUnionlocal_to))
             --  	AND (union_id_from IS NULL OR (ax_union_local.union_id >= union_id_from AND ax_union_local.union_id <= union_id_to))
             --  	AND (idContract_from IS NULL OR (tc_timecard_header.idcontract >= idContract_from AND tc_timecard_header.idcontract <= idContract_to))
             --  	AND (Contract_name_from IS NULL OR (hg_contract.contract_name >= Contract_name_from AND hg_contract.contract_name <= Contract_name_to))
             -- 	AND (CheckDate_from IS NULL OR (ps_pay_sheet.pay_date >= CheckDate_from AND ps_pay_sheet.pay_date <= CheckDate_to))
             AND (pr_invoice_group.is_sent_to_accounting = 1
                   OR ((@P_Invoice_group_id_from IS NOT NULL
                        AND @P_Invoice_group_id_from = @P_Invoice_group_id_to)
                        OR (@P_Invoice_number_from IS NOT NULL
                            AND @P_Invoice_number_from = @P_Invoice_number_to)
                        OR (@P_Batch_Id_from IS NOT NULL
                            AND @P_Batch_Id_from = @P_Batch_Id_to)))
  
  END 
  


GO
GRANT EXECUTE ON  [CapsPay].[rp_stt_batch_billings_v2] TO [db_executor]
GO
