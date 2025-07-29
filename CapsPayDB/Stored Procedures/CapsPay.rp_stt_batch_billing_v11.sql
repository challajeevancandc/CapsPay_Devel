SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON

GO
CREATE  PROCEDURE [CapsPay].[rp_stt_batch_billings_v11] @P_Eor_Id                   TINYINT,                                                     
                                                      @P_Invoice_Number_From      BIGINT,
                                                      @P_Invoice_Number_To        BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	  BEGIN TRY

   SET @P_Invoice_Number_From      = ISNULL(@P_Invoice_Number_From,-1)  
   SET @P_Invoice_Number_To        = ISNULL(@P_Invoice_Number_To,@P_Invoice_Number_From)  
        
   DROP TABLE IF EXISTS #tmp_billingkeys  
   CREATE TABLE #tmp_billingkeys  
   (  
   Tcbillingkey_Id BIGINT,  
   Line_Type VARCHAR(10)  
   )  
  
    
   DECLARE @sqltext NVARCHAR(MAX)  
   DECLARE @where NVARCHAR(MAX)  
  
   --1.Batch Billing keys
   DECLARE @sqltax NVARCHAR(max)
   SET @sqltax = '' 
     
   SET @sqltax='  
    SELECT
                                billing.Batch_Billing_Id
                        FROM
                                CapsPay.Pr_Invoice       inv
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
									   AND inv.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pa_Batch         pb
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       
                            INNER JOIN
                                CapsPay.Pa_Batch_Billing billing
                                    ON pb.Batch_Id = billing.Batch_Id
                                       AND pb.Is_Deleted = 0
                                       AND billing.Is_Deleted = 0'
         
   --2.Where clause
   SET @where = ''

   SET @where=  
   '  
   WHERE  (invg.eor_id = '+CONVERT(VARCHAR,@P_Eor_Id)+')    
             AND ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+'  =-1  
                   OR (inv.invoice_num >= '+CONVERT(VARCHAR,@P_Invoice_Number_From)+'  
                       AND inv.invoice_num <= '+CONVERT(VARCHAR,@P_Invoice_Number_To)+'))  
             '
  
		 --7.set final sqltext
		 SET @sqltext = ''

		 SET @sqltext = 'INSERT INTO #tmp_billingkeys (Tcbillingkey_Id)
		 '+@sqltax
		 +@where
			
			EXEC SP_EXECUTESQL @sqltext
 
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
      SELECT     billing.batch_billing_id,
                 invg.invoice_group_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 invg.pay_date AS invoice_date,
                 TRIM(billing.tk1_val),
                 TRIM(billing.tk2_val),
                 TRIM(billing.tk3_val),
                 TRIM(billing.tk4_val),
                 TRIM(billing.tk5_val),
                 TRIM(billing.tk6_val),
                 TRIM(billing.tk7_val),
                 TRIM(billing.tk8_val),
                 TRIM(billing.tk9_val),
                 TRIM(billing.tk10_val),
                 billing.fee_type_id,
                 TRIM(fee.fee_type),
                 TRIM(fee.description) AS fee_description,
                 fee.overhead_type_id AS overhead_type_id,
                 pb.work_start_date AS work_date,
                 TRIM(billing.description) AS billing_description,
                 billing.amount AS amount,
                 invg.eor_id,
                 TRIM(eor.corp_code) AS eor_corp_code,
                 TRIM(eor.corp_name) AS eor_corp_name,
                 invg.office_id,
                 TRIM(ofce.process_center_name),
                 TRIM(ofce.process_center_name) AS office_process_center_name,
                 TRIM(ofce.addr_line_1) AS office_addr_line_1,
                 TRIM(ofce.addr_line_2) AS office_addr_line_2,
                 TRIM(ofce.addr_city) AS office_addr_city,
                 TRIM(ofce.addr_state) AS office_addr_state,
                 TRIM(ofce.addr_zip) AS office_addr_zip,
                 TRIM(ofce.addr_country) AS office_addr_country,
                 TRIM(ofce.phone) AS office_phone,
                 invg.client_id,
                 TRIM(cli.client_name),
                 invg.project_id,
                 TRIM(proj.proj_name),
                 TRIM(proj.job_number),
                 pb.client_prod_job_num_id,
                 invg.is_checks_printed,
                 invg.is_sent_to_accounting
      FROM       #tmp_billingkeys bkey
	   INNER JOIN capspay.Pa_Batch_Billing billing ON billing.Batch_Billing_Id = bkey.Tcbillingkey_Id
                                     AND billing.is_deleted = 0                                   
	  INNER JOIN capspay.Pa_Batch pb ON	 pb.batch_id = billing.batch_id
                                    AND pb.is_deleted = 0
      INNER JOIN capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                               AND inv.is_deleted = 0
      INNER JOIN capspay.Pr_Invoice_Group invg ON inv.invoice_group_id = invg.invoice_group_id
                                     AND invg.is_deleted = 0
      INNER JOIN capspay.Cf_Fee_Type fee ON billing.fee_type_id = fee.fee_type_id
      INNER JOIN capspay.Aa_Eor eor ON eor.eor_id = invg.eor_id
      INNER JOIN capspay.Ax_Office ofce ON ofce.Office_Id = invg.Invoice_Office_Id
      INNER JOIN capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN capspay.Cl_Client cli ON proj.client_id = cli.client_id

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

