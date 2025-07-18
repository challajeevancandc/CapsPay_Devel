SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_stt_batch_billings_new_v1] @P_Eor_Id                   TINYINT,                                                    
                                                      @P_Invoice_Number_From      BIGINT,
                                                      @P_Invoice_Number_To        BIGINT
                                                      
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

	  BEGIN TRY

   SET @P_Invoice_Number_From		= ISNULL(@P_Invoice_Number_From,-1)  
   SET @P_Invoice_Number_To			= ISNULL(@P_Invoice_Number_To,@P_Invoice_Number_From) 
        
   DROP TABLE IF EXISTS #tmp_billingkeys  
   CREATE TABLE #tmp_billingkeys  
   (  
   Tcbillingkey_Id BIGINT 
 
   )  
  
   DECLARE @sqltext NVARCHAR(MAX)  
   DECLARE @where NVARCHAR(MAX)  
  
   --1.Batch Billing keys
   DECLARE @sqltax NVARCHAR(max)
   SET @sqltax = '' 
     
   SET @sqltax='  
   SELECT distinct billing.Batch_Billing_Id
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
      ' WHERE invg.Is_deleted = 0
					 AND ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+'  =-1  
						   OR (inv.invoice_num >= '+CONVERT(VARCHAR,@P_Invoice_Number_From)+'  
							   AND inv.invoice_num <= '+CONVERT(VARCHAR,@P_Invoice_Number_To)+'))'  

  --PRINT @where
		 --7.set final sqltext
		 SET @sqltext = ''

		  SET @sqltext = 'INSERT INTO #tmp_billingkeys (Tcbillingkey_Id)
		 '+@sqltax
		 +@where

		 EXEC sp_executesql @sqltext 

          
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
      SELECT     pbb.batch_billing_id,
                 ig.invoice_group_id,
                 pb.batch_id,
                 inv.invoice_id,
                 inv.invoice_num,
                 ig.pay_date AS invoice_date,
                 TRIM(pbb.tk1_val),
                 TRIM(pbb.tk2_val),
                 TRIM(pbb.tk3_val),
                 TRIM(pbb.tk4_val),
                 TRIM(pbb.tk5_val),
                 TRIM(pbb.tk6_val),
                 TRIM(pbb.tk7_val),
                 TRIM(pbb.tk8_val),
                 TRIM(pbb.tk9_val),
                 TRIM(pbb.tk10_val),
                 pbb.fee_type_id,
                 TRIM(ft.fee_type),
                 TRIM(ft.description) AS fee_description,
                 ft.overhead_type_id AS overhead_type_id,
                 pb.work_start_date AS work_date,
                 TRIM(pbb.description) AS billing_description,
                 pbb.amount AS amount,
                 ig.eor_id,
                 TRIM(eor.corp_code) AS eor_corp_code,
                 TRIM(eor.corp_name) AS eor_corp_name,
                 ig.office_id,
                 TRIM(ofc.process_center_name),
                 TRIM(ofc.process_center_name) AS office_process_center_name,
                 TRIM(ofc.addr_line_1) AS office_addr_line_1,
                 TRIM(ofc.addr_line_2) AS office_addr_line_2,
                 TRIM(ofc.addr_city) AS office_addr_city,
                 TRIM(ofc.addr_state) AS office_addr_state,
                 TRIM(ofc.addr_zip) AS office_addr_zip,
                 TRIM(ofc.addr_country) AS office_addr_country,
                 TRIM(ofc.phone) AS office_phone,
                 ig.client_id,
                 TRIM(cl.client_name),
                 ig.project_id,
                 TRIM(proj.proj_name),
                 TRIM(proj.job_number),
                 pb.client_prod_job_num_id,
                 ig.is_checks_printed,
                 ig.is_sent_to_accounting
      FROM       #tmp_billingkeys bkey
	   INNER JOIN CapsPay.Pa_Batch_Billing pbb ON pbb.Batch_Billing_Id = bkey.Tcbillingkey_Id
                                     AND pbb.is_deleted = 0                                   
	  INNER JOIN CapsPay.Pa_Batch pb ON	 Pa_Batch.batch_id = pbb.batch_id
                                    AND Pa_Batch.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice inv ON Pa_Batch.invoice_id = inv.invoice_id
                               AND inv.is_deleted = 0
	  INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                     AND ig.is_deleted = 0
      INNER JOIN CapsPay.Cf_Fee_Type ft ON pbb.fee_type_id = ft.fee_type_id
      INNER JOIN CapsPay.Aa_Eor eor ON eor.eor_id = ig.eor_id
      INNER JOIN CapsPay.Ax_Office ofc ON ofc.Office_Id = ig.Invoice_Office_Id
      INNER JOIN CapsPay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN CapsPay.Cl_Client cl ON proj.client_id = cl.client_id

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

