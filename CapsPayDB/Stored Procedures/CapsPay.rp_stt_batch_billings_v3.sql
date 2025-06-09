SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON

GO
CREATE  PROCEDURE [CapsPay].[rp_stt_batch_billings_v3] @P_Eor_Id                   TINYINT,                                                   
                                                       @P_Invoice_Number_From      BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

       BEGIN TRY    

	DROP TABLE IF EXISTS #tmp_batch_billing_key 
	   CREATE TABLE #tmp_batch_billing_key    
	   (    
	   batch_billing_key BIGINT 
	   )    
     
	   
	   INSERT INTO #tmp_batch_billing_key (batch_billing_key)    
	   SELECT DISTINCT Batch_Billing_Id    
	  FROM CapsPay.Pa_Batch pb
      INNER JOIN CapsPay.Pa_Batch_Billing billing ON pb.batch_id = billing.batch_id
                                     AND pb.is_deleted = 0
                                     AND billing.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                               AND inv.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
                                     AND invg.is_deleted = 0
       WHERE invg.Eor_Id =@P_Eor_Id
	   AND	inv.Invoice_Num  =@P_Invoice_Number_From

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
                 TRIM(Pa_Batch_Billing.tk1_val),
                 TRIM(Pa_Batch_Billing.tk2_val),
                 TRIM(Pa_Batch_Billing.tk3_val),
                 TRIM(Pa_Batch_Billing.tk4_val),
                 TRIM(Pa_Batch_Billing.tk5_val),
                 TRIM(Pa_Batch_Billing.tk6_val),
                 TRIM(Pa_Batch_Billing.tk7_val),
                 TRIM(Pa_Batch_Billing.tk8_val),
                 TRIM(Pa_Batch_Billing.tk9_val),
                 TRIM(Pa_Batch_Billing.tk10_val),
                 Pa_Batch_Billing.fee_type_id,
                 TRIM(Cf_Fee_Type.fee_type),
                 TRIM(Cf_Fee_Type.description) AS fee_description,
                 Cf_Fee_Type.overhead_type_id AS overhead_type_id,
                 Pa_Batch.work_start_date AS work_date,
                 TRIM(Pa_Batch_Billing.description) AS billing_description,
                 Pa_Batch_Billing.amount AS amount,
                 Pr_Invoice_Group.eor_id,
                 TRIM(Aa_Eor.corp_code) AS eor_corp_code,
                 TRIM(Aa_Eor.corp_name) AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 TRIM(Ax_Office.process_center_name),
                 TRIM(Ax_Office.process_center_name) AS office_process_center_name,
                 TRIM(Ax_Office.addr_line_1) AS office_addr_line_1,
                 TRIM(Ax_Office.addr_line_2) AS office_addr_line_2,
                 TRIM(Ax_Office.addr_city) AS office_addr_city,
                 TRIM(Ax_Office.addr_state) AS office_addr_state,
                 TRIM(Ax_Office.addr_zip) AS office_addr_zip,
                 TRIM(Ax_Office.addr_country) AS office_addr_country,
                 TRIM(Ax_Office.phone) AS office_phone,
                 Pr_Invoice_Group.client_id,
                 TRIM(Cl_Client.client_name),
                 Pr_Invoice_Group.project_id,
                 TRIM(Cl_Project.proj_name),
                 TRIM(Cl_Project.job_number),
                 Pa_Batch.client_prod_job_num_id,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       #tmp_batch_billing_key
	  INNER JOIN  CapsPay.Pa_Batch_Billing ON batch_billing_key = batch_billing_key AND Pa_Batch_Billing.Is_Deleted = 0
      INNER JOIN CapsPay.Pa_Batch ON Pa_Batch.batch_id = Pa_Batch_Billing.batch_id
                                     AND Pa_Batch.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice ON Pa_Batch.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
      INNER JOIN CapsPay.Cf_Fee_Type ON Pa_Batch_Billing.fee_type_id = Cf_Fee_Type.fee_type_id
      INNER JOIN CapsPay.Aa_Eor ON Aa_Eor.eor_id = Pr_Invoice_Group.eor_id
      INNER JOIN CapsPay.Ax_Office ON Ax_Office.Office_Id = Pr_Invoice_Group.Invoice_Office_Id
      INNER JOIN CapsPay.Cl_Project ON Pa_Batch.project_id = Cl_Project.project_id
      INNER JOIN CapsPay.Cl_Client ON Cl_Project.client_id = Cl_Client.client_id
      
 END TRY

      BEGIN CATCH
           SELECT ERROR_NUMBER() AS Errornumber,
                 ERROR_SEVERITY() AS Errorseverity,
                 ERROR_STATE() AS Errorstate,
                 ERROR_PROCEDURE() AS Errorprocedure,
                 ERROR_LINE() AS Errorline,
                 ERROR_MESSAGE() AS Errormessage;
      END CATCH

	  END



