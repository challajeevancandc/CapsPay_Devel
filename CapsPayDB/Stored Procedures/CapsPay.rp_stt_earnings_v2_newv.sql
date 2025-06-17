SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_stt_earnings_v2_newv] 
												@P_Eor_Id                   TINYINT,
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
                                                @P_Client_Id                VARCHAR(MAX),
                                                @P_Project_Id               VARCHAR(MAX),
                                                @P_Union_Local_Id_From      VARCHAR(MAX),
                                                @P_Union_Local_Id_To        VARCHAR(MAX),
                                                @P_Contract_Id_From         VARCHAR(MAX),
                                                @P_Contract_Id_To           VARCHAR(MAX),
                                                @P_Invoice_Date_From        DATE,
                                                @P_Invoice_Date_To          DATE,
                                                @P_Check_Date_From          DATE,
                                                @P_Check_Date_To            DATE,
                                                @P_Work_Start_Date_From     DATE,
                                                @P_Work_Start_Date_To       DATE,
                                                @P_Work_State_From          VARCHAR(MAX),
                                                @P_Work_State_To            VARCHAR(MAX)
                                                
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY


		  SET @P_Invoice_Group_Id_From    = ISNULL(@P_Invoice_Group_Id_From,-1)      
		  SET @P_Invoice_Group_Id_To      = ISNULL(@P_Invoice_Group_Id_To,@P_Invoice_Group_Id_From)      
		  SET @P_Invoice_Id_From          = ISNULL(@P_Invoice_Id_From,-1)      
		  SET @P_Invoice_Id_To            = ISNULL(@P_Invoice_Id_To,@P_Invoice_Id_From)      
		  SET @P_Invoice_Number_From      = ISNULL(@P_Invoice_Number_From,-1)      
		  SET @P_Invoice_Number_To        = ISNULL(@P_Invoice_Number_To,@P_Invoice_Number_From)      
		  SET @P_Batch_Id_From            = ISNULL(@P_Batch_Id_From,-1)      
		  SET @P_Batch_Id_To              = ISNULL(@P_Batch_Id_To,@P_Batch_Id_From)      
		  SET @P_Office_Id_From           = ISNULL(@P_Office_Id_From,-1)      
		  SET @P_Office_Id_To			  = ISNULL(@P_Office_Id_To,@P_Office_Id_From)
          SET @P_Invoice_Date_From        = ISNULL(@P_Invoice_Date_From,'1900-01-01')      
		  SET @P_Invoice_Date_To		  = ISNULL(@P_Invoice_Date_To,@P_Invoice_Date_From)      
		  SET @P_Check_Date_From		  = ISNULL(@P_Check_Date_From,'1900-01-01')      
		  SET @P_Check_Date_To			  = ISNULL(@P_Check_Date_To,@P_Check_Date_From)
		  SET @P_Work_Start_Date_From		  = ISNULL(@P_Work_Start_Date_From,'1900-01-01')      
		  SET @P_Work_Start_Date_To			  = ISNULL(@P_Work_Start_Date_To,@P_Work_Start_Date_From)


          DECLARE @Sql NVARCHAR(MAX);

		  DROP TABLE IF EXISTS #tmpe_client_id
          CREATE TABLE #tmpe_client_id
            (
               client_id INT
            )

          SET @Sql='INSERT INTO #tmpe_client_id Select '
                   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql @Sql

		  DROP TABLE IF EXISTS #tmpe_project_id
          CREATE TABLE #tmpe_project_id
            (
               project_id INT
            )

          SET @Sql='INSERT INTO #tmpe_project_id Select '
                   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql @Sql


		  IF(@P_Client_Id IS NOT NULL AND @P_Project_Id IS NULL)      
		  BEGIN      
		    INSERT INTO #tmpe_project_id      
		        (      
		            project_id      
		        )      
		    SELECT proj.Project_Id      
		    FROM #tmpe_client_id cl      
		    JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.client_id AND proj.Is_Deleted=0      
		  END    
          

          DROP TABLE IF EXISTS #tmpe_union_local_id
          CREATE TABLE #tmpe_union_local_id
            (
               union_local_id INT
            )

           SET @Sql='INSERT INTO #tmpe_union_local_id Select '
                    + REPLACE(@P_Union_Local_Id_From, ',', ' UNION ALL Select ')

           EXEC sp_executesql @Sql
           

           DROP TABLE IF EXISTS #tmpe_contract_id
           CREATE TABLE #tmpe_contract_id
             (
                contract_id INT
             )

           SET @Sql='INSERT INTO #tmpe_contract_id Select '
                    + REPLACE(@P_Contract_Id_from, ',', ' UNION ALL Select ')

           EXEC sp_executesql @Sql
            
		   
		   DROP TABLE IF EXISTS #tmpe_work_state_id
		   CREATE TABLE #tmpe_work_state_id
		   (
				work_state_id VARCHAR(5)
		   )

		   SET @P_Work_State_from = ''''
                                    + REPLACE(@P_Work_State_from, ',', ''',''')
                                    + ''''

		   SET @Sql='INSERT INTO #tmpe_work_state_id Select '
                         + REPLACE(@P_Work_State_from, ',', ' UNION ALL Select ')

           EXEC sp_executesql @Sql
         


			DROP TABLE IF EXISTS #tmpe_earningkeys      
			CREATE TABLE #tmpe_earningkeys      
			(      
			Tcearningkey_Id BIGINT,      
			Line_Type VARCHAR(10)      
			)     
			 
			DECLARE @sqltext NVARCHAR(MAX)      
			DECLARE @where NVARCHAR(MAX)      
			 
			 
			--1.Gross details    
			DECLARE @sqlgross NVARCHAR(max)    
			SET @sqlgross = ''    
			    
			SET @sqlgross = '    
			SELECT gross.Timecard_Gross_Id, ''G'' AS line_type    
			FROM [CapsPay].Pr_Invoice_Group inv_grp
			INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id AND sheet.Is_Deleted=0      
			INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = inv_grp.invoice_group_id AND inv.is_deleted = 0    
			INNER JOIN [CapsPay].Pa_Batch batch ON batch.Invoice_Id = inv.Invoice_Id AND batch.Is_Deleted=0     
			INNER JOIN [CapsPay].Tc_Timecard_Header tched ON tched.Pay_Sheet_Id = sheet.Pay_Sheet_Id AND  batch.batch_id = tched.batch_id AND tched.Is_Deleted=0 
			INNER JOIN Capspay.vw_Tc_Timecard_Gross gross ON gross.timecard_header_id = tched.timecard_header_id AND gross.is_deleted = 0    
			INNER JOIN [CapsPay].Pr_Pay_Type payType ON gross.pay_type_id = payType.pay_type_id    
			INNER JOIN [CapsPay].Aa_Eor eor ON inv_grp.eor_id = eor.eor_id    
			LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id'

			--2.Expense details    
			DECLARE @sqlexp NVARCHAR(max)    
			SET @sqlexp = ''    
			    
			SET @sqlexp = '    
			SELECT expense.timecard_expense_id, ''E'' AS line_type    
			FROM [CapsPay].Pr_Invoice_Group inv_grp
			INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id AND sheet.Is_Deleted=0      
			INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = inv_grp.invoice_group_id AND inv.is_deleted = 0    
			INNER JOIN [CapsPay].Pa_Batch batch ON batch.Invoice_Id = inv.Invoice_Id AND batch.Is_Deleted=0     
			INNER JOIN [CapsPay].Tc_Timecard_Header tched ON tched.Pay_Sheet_Id = sheet.Pay_Sheet_Id AND  batch.batch_id = tched.batch_id AND tched.Is_Deleted=0 
			INNER JOIN Capspay.vw_tc_expense expense ON expense.timecard_header_id = tched.timecard_header_id AND expense.is_deleted = 0    
			INNER JOIN [CapsPay].Pr_Pay_Type payType ON expense.pay_type_id = payType.pay_type_id    
			INNER JOIN [CapsPay].Aa_Eor eor ON inv_grp.eor_id = eor.eor_id    
			LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id'

			--3.OtherPay details    
			DECLARE @sqlother NVARCHAR(max)    
			SET @sqlother = ''    
			    
			SET @sqlother = '    
			SELECT other.timecard_other_pay_id, ''O'' AS line_type    
			FROM [CapsPay].Pr_Invoice_Group inv_grp
			INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id AND sheet.Is_Deleted=0      
			INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = inv_grp.invoice_group_id AND inv.is_deleted = 0    
			INNER JOIN [CapsPay].Pa_Batch batch ON batch.Invoice_Id = inv.Invoice_Id AND batch.Is_Deleted=0     
			INNER JOIN [CapsPay].Tc_Timecard_Header tched ON tched.Pay_Sheet_Id = sheet.Pay_Sheet_Id AND  batch.batch_id = tched.batch_id AND tched.Is_Deleted=0 
			INNER JOIN CapsPay.vw_Tc_Other_Pay other ON other.timecard_header_id = tched.timecard_header_id AND other.is_deleted = 0    
			INNER JOIN [CapsPay].Pr_Pay_Type payType ON other.pay_type_id = payType.pay_type_id    
			INNER JOIN [CapsPay].Aa_Eor eor ON inv_grp.eor_id = eor.eor_id    
			LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id'
			

			--4.client and project table
			DECLARE @sqlproj NVARCHAR(MAX)    
			SET @sqlproj = ''    
			    
			IF(@P_Project_Id IS NOT NULL OR @P_Client_Id IS NOT NULL)      
			BEGIN      
			SET @sqlproj = '    
			INNER JOIN #tmpe_project_id p on p.project_id= batch.project_id       
			INNER JOIN Capspay.Cl_Project proj ON p.project_id = proj.project_id AND proj.Is_Deleted=0      
			INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id AND cl.Is_Deleted=0'        
			END 


			--5.unionlocal table
			DECLARE @sqlunLoc NVARCHAR(MAX)
			SET @sqlunLoc = ''

			IF(@P_Union_Local_Id_From IS NOT NULL)
			BEGIN
			SET @sqlunLoc = '
			INNER JOIN #tmpe_union_local_id tu ON tu.union_local_id = tcHed.union_local_id
			INNER JOIN Capspay.Ax_Union_Local unLoc ON tu.union_local_id = unLoc.union_local_id AND unLoc.Is_Deleted=0'
            END

			--5.1 workstate table
			DECLARE @sqlworkstate_gross NVARCHAR(MAX)
			SET @sqlworkstate_gross = ''

			IF (@P_Work_State_from IS NOT NULL)
			BEGIN
			SET @sqlworkstate_gross = '
			INNER JOIN #tmpe_work_state_id tws ON tws.work_state_id = gross.work_state'
            END


			DECLARE @sqlworkstate_exp NVARCHAR(MAX)
			SET @sqlworkstate_exp = ''

			IF (@P_Work_State_from IS NOT NULL)
			BEGIN
			SET @sqlworkstate_exp = '
			LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = ISNULL(expense.location_id, tcHed.location_id) AND Loc.is_deleted = 0
			INNER JOIN #tmpe_work_state_id tws ON tws.work_state_id = loc.loc_state'
            END


			DECLARE @sqlworkstate_other NVARCHAR(MAX)
			SET @sqlworkstate_other = ''

			IF (@P_Work_State_from IS NOT NULL)
			BEGIN
			SET @sqlworkstate_other = '
			LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = tcHed.location_id AND Loc.is_deleted = 0
			INNER JOIN #tmpe_work_state_id tws ON tws.work_state_id = loc.loc_state'
            END
			
                  

			--6.contract table
			DECLARE @sqlcont NVARCHAR(MAX)
			SET @sqlcont = ''

			IF(@P_Contract_Id_From IS NOT NULL)
			BEGIN
			SET @sqlcont = '
			INNER JOIN #tmpe_contract_id tc ON tc.contract_id = tcHed.contract_id '
			END


			--7.where clause
			SET @where = ''

			SET @where = '
			WHERE  inv_grp.Is_Deleted=0      
			AND (eor.eor_id = '+CONVERT(VARCHAR,@P_Eor_Id)+')    
			AND ('+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+' = -1    
			      OR (inv_grp.invoice_group_id >= '+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+'    
			          AND inv_grp.invoice_group_id <= '+CONVERT(VARCHAR,@P_Invoice_Group_Id_To)+'))    
			AND ('+CONVERT(VARCHAR,@P_Invoice_Id_From)+' = -1    
			      OR (inv.invoice_id >= '+CONVERT(VARCHAR,@P_Invoice_Id_From)+'    
			          AND inv.invoice_id <= '+CONVERT(VARCHAR,@P_Invoice_Id_To)+'))    
			AND ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+' = -1    
			      OR (inv.invoice_num >= '+CONVERT(VARCHAR,@P_Invoice_Number_From)+'    
			          AND inv.invoice_num <= '+CONVERT(VARCHAR,@P_Invoice_Number_To)+'))    
			AND ('+CONVERT(VARCHAR,@P_Batch_Id_From)+' = -1    
			      OR (batch.batch_id >= '+CONVERT(VARCHAR,@P_Batch_Id_From)+'    
			          AND batch.batch_id <= '+CONVERT(VARCHAR,@P_Batch_Id_To)+'))    
			AND ('''+CONVERT(VARCHAR,@P_Invoice_Date_From)+''' = ''1900-01-01''    
			      OR (inv_grp.pay_date >= '''+CONVERT(VARCHAR,@P_Invoice_Date_From)+'''    
			          AND inv_grp.pay_date <= '''+CONVERT(VARCHAR,@P_Invoice_Date_To)+'''))    
			AND ('+CONVERT(VARCHAR,@P_Office_Id_From)+' = -1    
			      OR (inv_grp.office_id >= '+CONVERT(VARCHAR,@P_Office_Id_From)+'    
			          AND inv_grp.office_id <= '+CONVERT(VARCHAR,@P_Office_Id_To)+'))    
			AND ('''+CONVERT(VARCHAR,@P_Check_Date_From)+''' = ''1900-01-01''    
			      OR (sheet.pay_date >= '''+CONVERT(VARCHAR,@P_Check_Date_From)+'''    
			          AND sheet.pay_date <= '''+CONVERT(VARCHAR,@P_Check_Date_To)+'''))    
			AND (inv_grp.is_sent_to_accounting = 1    
            OR (('+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+' != -1    
                 AND '+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+' = '+CONVERT(VARCHAR,@P_Invoice_Group_Id_To)+')    
                 OR ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+' != -1    
                     AND '+CONVERT(VARCHAR,@P_Invoice_Number_From)+' = '+CONVERT(VARCHAR,@P_Invoice_Number_To)+')    
                 OR ('+CONVERT(VARCHAR,@P_Batch_Id_From)+' != -1    
                     AND '+CONVERT(VARCHAR,@P_Batch_Id_From)+' = '+CONVERT(VARCHAR,@P_Batch_Id_To)+')))'  


			DECLARE @where_gross NVARCHAR(MAX)  
	        SET @where_gross = ''  
	          
	        SET @where_gross = '  
            AND ('''+CONVERT(VARCHAR,@P_Work_Start_Date_From)+''' = ''1900-01-01''  
                                   OR (gross.work_start_date >= '''+CONVERT(VARCHAR,@P_Work_Start_Date_From)+'''  
                                       AND gross.work_start_date <= '''+CONVERT(VARCHAR,@P_Work_Start_Date_To)+'''))'
  	        
  	        
	        DECLARE @where_exp NVARCHAR(MAX)  
	        SET @where_exp = ''  
	          
	        SET @where_exp = '  
            AND ('''+CONVERT(VARCHAR,@P_Work_Start_Date_From)+''' = ''1900-01-01''  
                                   OR (expense.expense_date >= '''+CONVERT(VARCHAR,@P_Work_Start_Date_From)+'''  
                                       AND expense.expense_date <= '''+CONVERT(VARCHAR,@P_Work_Start_Date_To)+'''))'
  	        
  	        
	        DECLARE @where_other NVARCHAR(MAX)  
	        SET @where_other = ''  
	          
	        SET @where_other = '  
            AND ('''+CONVERT(VARCHAR,@P_Work_Start_Date_From)+''' = ''1900-01-01''  
                                   OR (other.other_pay_date >= '''+CONVERT(VARCHAR,@P_Work_Start_Date_From)+'''  
                                       AND other.other_pay_date <= '''+CONVERT(VARCHAR,@P_Work_Start_Date_To)+'''))'

		SET @sqltext = ''

		SET @sqltext = 'INSERT INTO #tmpe_earningkeys'
		+@sqlgross +@sqlproj +@sqlunLoc +@sqlworkstate_gross +@sqlcont +@where +@where_gross +
		'UNION ALL'
		+@sqlexp +@sqlproj +@sqlunLoc +@sqlworkstate_exp +@sqlcont +@where +@where_exp +
		'UNION ALL'
		+@sqlother +@sqlproj +@sqlunLoc +@sqlworkstate_other +@sqlcont +@where +@where_other 


		--PRINT @sqltext

		EXEC sp_executesql @sqltext     
  
		CREATE INDEX Tcearningkeyid_Idx    
		ON #tmpe_earningkeys(Tcearningkey_Id) 


		--1.GROSS
		INSERT INTO #stt_earnings  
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
                         invoice_group_finalized_date)  
            SELECT     gross.timecard_gross_id AS idpay_card_gross,  
                       tcHed.timecard_header_id AS idpay_card,  
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,  
                       batch.batch_id AS idbatch,  
                       inv.invoice_id AS idinvoice,  
                       batch.batch_type,  
                       inv.invoice_num,  
                       inv_grp.pay_date AS invoice_date,  
                       inv_grp.invoice_group_id AS idinvoice_group,  
                       tcHed.timecard_header_id AS idtimecard_header,  
                       gross.timecard_day_id AS idtimecard_day,  
                       tcHed.pay_sheet_id AS idpay_sheet,  
                       sheet.pay_date AS pay_sheet_pay_date,  
                       gross.tk1_val,  
                       gross.tk2_val,  
                       gross.tk3_val,  
                       gross.tk4_val,  
                       gross.tk5_val,  
                       gross.tk6_val,  
                       gross.tk7_val,  
                       gross.tk8_val,  
                       gross.tk9_val,  
                       gross.tk10_val,  
                       gross.g_mult AS multiplier,  
                       gross.g_calc_pay_rate AS calc_rate,  
                       gross.hourly_scale_rate,  
                       gross.g_hours AS pay_units,  
                       gross.g_gross AS pay_amount,  
                       (CASE  
                          WHEN payType.is_regular_pay = 1  
                               AND ISNULL(payType.is_vacation, 0) <> 1  
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN  
                            gross.g_hours  
                          ELSE  
                            0  
                        END) AS regular_hours,  
                       (CASE  
                          WHEN payType.is_regular_pay = 1  
                               AND ISNULL(payType.is_vacation, 0) <> 1  
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN  
                            gross.g_gross  
                          ELSE  
                            0  
                        END) AS regular_earnings,  
                       (CASE  
                          WHEN payType.is_overtime_pay = 1  
                               AND ISNULL(payType.is_vacation, 0) <> 1  
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN  
                            gross.g_hours  
                          ELSE  
                            0  
                        END) AS overtime_hours,  
                       (CASE  
                          WHEN payType.is_overtime_pay = 1  
                               AND ISNULL(payType.is_vacation, 0) <> 1  
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN  
                            gross.g_gross  
                          ELSE  
                            0  
                        END) AS overtime_earnings,  
                       (CASE  
                          WHEN payType.is_vacation = 1 THEN  
                            gross.g_hours  
                          ELSE  
                            0  
                        END) AS vacation_hours,  
                       (CASE  
                          WHEN payType.is_vacation = 1 THEN  
                            gross.g_gross  
                          ELSE  
                            0  
                        END) AS vacation_earnings,  
                       (CASE  
                          WHEN payType.is_holiday = 1 THEN  
                            gross.g_hours  
                          ELSE  
                            0  
                        END) AS holiday_hours,  
                       (CASE  
                          WHEN payType.is_holiday = 1 THEN  
                            gross.g_gross  
                          ELSE  
                            0  
                        END) AS holiday_earnings,  
                       (CASE  
                          WHEN payType.is_fringeable = 1 THEN  
                            gross.g_hours  
                          ELSE  
                            0  
                        END) AS pension_hours,  
                       inv_grp.pay_date AS invoice_group_pay_date,  
                       gross.work_start_date,  
                       gross.work_end_date,  
                       gross.work_state,  
                       em_occ.schedule_occupation_id AS idschedule_occupation,  
                       occ.occ_code,  
                       occ.description AS occ_description,  
                       gross.pay_type_id AS idpay_type,  
                       payType.pay_type,  
                       payType.description AS pay_type_description,  
                       payType.scale AS pay_type_scale,  
                       payType.is_taxable AS pay_type_is_taxable,  
                       payType.is_fringeable AS pay_type_is_fringeable,  
                       payType.is_regular_pay AS pay_type_is_regular_pay,  
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,  
                       payType.is_vacation AS pay_type_is_vacation,  
                       payType.is_holiday AS pay_type_is_holiday,  
                       payType.is_expense AS pay_type_is_expense,  
                       payType.is_other_pay AS pay_type_is_session,  
                       tcHed.union_local_id AS idUnionlocal,  
                       unLoc.union_id,  
                       unLoc.description AS union_description,  
                       tcHed.contract_id AS idContract,  
                       cont.contract_name,  
                       cont.description AS contract_description,  
                       contType.contract_type,  
                       gross.project_employee_id AS idProject_employee,  
                       tcHed.eor_employee_id AS ideor_employee,  
                       mast.last_name AS eor_employee_last_name,  
                       mast.first_name AS eor_employee_first_name,  
                       mast.middle_initial AS eor_employee_middle_initial,  
                       mast.ssn AS eor_employee_ssn,  
                       loan.corp_name AS eor_loan_out_corp_name,  
                       loan.fed_id AS eor_loan_out_corp_fed_id,  
                       mast.ssn AS am_employee_num,  
                       (CASE  
                          WHEN eor_emp.employee_type_id = 2 THEN  
                            1  
                          ELSE  
                            0  
                        END) AS pay_card_is_corp,  
                       inv_grp.eor_id AS ideor,  
                       eor.corp_code AS eor_corp_code,  
                       eor.corp_name AS eor_corp_name,  
                       inv_grp.office_id AS idOffice,  
                       inv_grp.invoice_office_id idOffice_Invoice,  
                       office.process_center_name AS office_process_center_name,  
                       office.addr_line_1 AS office_addr_line_1,  
                       office.addr_line_2 AS office_addr_line_2,  
                       office.addr_city AS office_addr_city,  
                       office.addr_state AS office_addr_state,  
                       office.addr_zip AS office_addr_zip,  
                       office.addr_country AS office_addr_country,  
                       office.phone AS office_phone,  
                       inv_grp.client_id AS idClient,  
                       cli.client_name,  
                       COALESCE(proj.cost_group_id, cli.cost_group_id) AS idcost_group,  
                       inv_grp.project_id AS idProject,  
                       proj.proj_name,  
                       proj.job_number,  
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,  
                       cliProd.prod_job_num AS client_prod_job_num,  
                       cliProd.description AS client_prod_job_description,  
                       sig.signatory_id AS idsignatory,  
                       sig.signatory_number,  
                       sig.signatory_name,  
                       payType.is_fringeable,  
                       inv_grp.is_checks_printed,  
                       inv_grp.is_sent_to_accounting,  
                       inv_grp.finalized_date  
            FROM #tmpe_earningkeys ekey
			INNER JOIN CapsPay.vw_tc_timecard_gross gross ON ekey.Tcearningkey_Id = gross.Timecard_Gross_Id  AND gross.is_deleted = 0 
			INNER JOIN Capspay.Tc_Timecard_Header tcHed ON gross.timecard_header_id = tcHed.timecard_header_id AND tcHed.Is_Deleted = 0
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id AND tcHed.is_deleted = 0 AND batch.is_deleted = 0  
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id  
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id  
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id AND inv.is_deleted = 0  
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id AND inv_grp.is_deleted = 0  
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id AND sheet.is_deleted = 0  
            INNER JOIN Capspay.Pr_Pay_Type payType ON gross.pay_type_id = payType.pay_type_id  
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id  
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id  
            LEFT JOIN  Capspay.Hg_Contract cont ON COALESCE(gross.contract_id, tcHed.contract_id) = cont.contract_id  
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id  
            LEFT JOIN  Capspay.Em_Occupation em_occ ON ISNULL(gross.occupation_id, tcHed.occupation_id) = em_occ.occupation_id  
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id  
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON  
            IIF(ISNULL(gross.client_prod_job_num_id, 0) <> 0, gross.client_prod_job_num_id,  
            IIF(ISNULL(batch.client_prod_job_num_id, 0) <> 0, batch.client_prod_job_num_id, IIF(  
            ISNULL(Proj.client_prod_job_num_id, 0) <> 0, Proj.client_prod_job_num_id, NULL))) = cliprod.client_prod_job_num_id  
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number AND inv_grp.eor_id = sig.eor_id AND sig.is_deleted = 0  
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id  
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id  
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id  
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id  
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id  
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id  
            WHERE  ekey.Line_Type = 'G'   


			--2.EXPENSE
			INSERT INTO #stt_earnings  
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
                         invoice_group_finalized_date) 
			SELECT     expense.timecard_expense_id AS idpay_card_gross,  
                       tcHed.timecard_header_id AS idpay_card,  
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,  
                       batch.batch_id AS idbatch,  
                       inv.invoice_id AS idinvoice,  
                       batch.batch_type,  
                       inv.invoice_num,  
                       inv_grp.pay_date AS invoice_date,  
                       inv_grp.invoice_group_id AS idinvoice_group,  
                       tcHed.timecard_header_id AS idtimecard_header,  
                       '' AS idtimecard_day,  
                       tcHed.pay_sheet_id AS idpay_sheet,  
                       sheet.pay_date AS pay_sheet_pay_date,  
                       expense.tk1_val,  
                       expense.tk2_val,  
                       expense.tk3_val,  
                       expense.tk4_val,  
                       expense.tk5_val,  
                       expense.tk6_val,  
                       expense.tk7_val,  
                       expense.tk8_val,  
                       expense.tk9_val,  
                       expense.tk10_val,  
                       '100' AS multiplier,  
                       expense.expense_rate AS calc_rate,  
                       expense.expense_rate AS Hourly_Scale_Rate,  
                       1.00 AS pay_units,  
                       Expense.expense_amount AS pay_amount,  
                       (CASE  
                          WHEN payType.is_regular_pay = 1  
                               AND ISNULL(payType.is_vacation, 0) <> 1  
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN  
                            1  
                          ELSE  
                            0  
                        END) AS regular_hours,  
                       (CASE  
                          WHEN payType.is_regular_pay = 1  
                               AND ISNULL(payType.is_vacation, 0) <> 1  
                  AND ISNULL(payType.is_holiday, 0) <> 1 THEN  
                            expense.expense_amount  
                          ELSE  
                            0  
                        END) AS regular_earnings,  
                       (CASE  
                          WHEN payType.is_overtime_pay = 1  
                               AND ISNULL(payType.is_vacation, 0) <> 1  
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN  
                            1  
                          ELSE  
                            0  
                        END) AS overtime_hours,  
                       (CASE  
                          WHEN payType.is_overtime_pay = 1  
                               AND ISNULL(payType.is_vacation, 0) <> 1  
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN  
                            expense.expense_amount  
                          ELSE  
                            0  
                        END) AS overtime_earnings,  
                       (CASE  
                          WHEN payType.is_vacation = 1 THEN  
                            1  
                          ELSE  
                            0  
                        END) AS vacation_hours,  
                       (CASE  
                          WHEN payType.is_vacation = 1 THEN  
                            expense.expense_amount  
                          ELSE  
                            0  
                        END) AS vacation_earnings,  
                       (CASE  
                          WHEN payType.is_holiday = 1 THEN  
                            1  
                          ELSE  
                            0  
                        END) AS holiday_hours,  
                       (CASE  
                          WHEN payType.is_holiday = 1 THEN  
                            expense.expense_amount  
                          ELSE  
                            0  
                        END) AS holiday_earnings,  
                       (CASE  
                          WHEN payType.is_fringeable = 1 THEN  
                            1  
                          ELSE  
                            0  
                        END) AS pension_hours,  
                       inv_grp.pay_date AS invoice_group_pay_date,  
                       expense.expense_date AS Work_Start_Date,  
                       expense.expense_date AS Work_End_Date,  
                       Loc.loc_state AS Work_State,  
                       em_occ.schedule_occupation_id AS idschedule_occupation,  
                       occ.occ_code,  
                       occ.description AS occ_description,  
                       expense.pay_type_id AS idpay_type,  
                       payType.pay_type,  
                       payType.description AS pay_type_description,  
                       payType.scale AS pay_type_scale,  
                       payType.is_taxable AS pay_type_is_taxable,  
                       payType.is_fringeable AS pay_type_is_fringeable,  
                       payType.is_regular_pay AS pay_type_is_regular_pay,  
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,  
                       payType.is_vacation AS pay_type_is_vacation,  
                       payType.is_holiday AS pay_type_is_holiday,  
                       payType.is_expense AS pay_type_is_expense,  
                       payType.is_other_pay AS pay_type_is_session,  
                       tcHed.union_local_id AS idUnionlocal,  
                       unLoc.union_id,  
                       unLoc.description AS union_description,  
                       tcHed.contract_id AS idContract,  
                       cont.contract_name,  
                       cont.description AS contract_description,  
                       contType.contract_type,  
                       tcHed.project_employee_id AS idProject_employee,  
                       tcHed.eor_employee_id AS ideor_employee,  
                       mast.last_name AS eor_employee_last_name,  
                       mast.first_name AS eor_employee_first_name,  
                       mast.middle_initial AS eor_employee_middle_initial,  
                       mast.ssn AS eor_employee_ssn,  
                       loan.corp_name AS eor_loan_out_corp_name,  
                       loan.fed_id AS eor_loan_out_corp_fed_id,  
                       mast.ssn AS am_employee_num,  
                       (CASE  
                          WHEN eor_emp.employee_type_id = 2 THEN  
                            1  
                          ELSE  
                            0  
                        END) AS pay_card_is_corp,  
                       inv_grp.eor_id AS ideor,  
                       eor.corp_code AS eor_corp_code,  
                       eor.corp_name AS eor_corp_name,  
                       inv_grp.office_id AS idOffice,  
                       inv_grp.invoice_office_id idOffice_Invoice,  
                       office.process_center_name AS office_process_center_name,  
                       office.addr_line_1 AS office_addr_line_1,  
                       office.addr_line_2 AS office_addr_line_2,  
                       office.addr_city AS office_addr_city,  
                       office.addr_state AS office_addr_state,  
                       office.addr_zip AS office_addr_zip,  
                       office.addr_country AS office_addr_country,  
                       office.phone AS office_phone,  
                       inv_grp.client_id AS idClient,  
                       cli.client_name,  
                       COALESCE(proj.cost_group_id, cli.cost_group_id) AS idcost_group,  
                       inv_grp.project_id AS idProject,  
                       proj.proj_name,  
                       proj.job_number,  
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,  
                       cliProd.prod_job_num AS client_prod_job_num,  
                       cliProd.description AS client_prod_job_description,  
                       sig.signatory_id AS idsignatory,  
                       sig.signatory_number,  
                       sig.signatory_name,  
                       payType.is_fringeable,  
                       inv_grp.is_checks_printed,  
                       inv_grp.is_sent_to_accounting,  
                       inv_grp.finalized_date  
            FROM #tmpe_earningkeys ekey  
			INNER JOIN CapsPay.vw_tc_expense expense ON ekey.Tcearningkey_Id = expense.Timecard_Expense_Id AND expense.is_deleted = 0
			INNER JOIN Capspay.Tc_Timecard_Header tcHed ON tcHed.timecard_header_id = expense.timecard_header_id AND tcHed.Is_Deleted = 0 
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id AND tcHed.is_deleted = 0 AND batch.is_deleted = 0  
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id  
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id  
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id AND inv.is_deleted = 0  
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id AND inv_grp.is_deleted = 0  
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id AND sheet.is_deleted = 0  
            INNER JOIN Capspay.Pr_Pay_Type payType ON expense.pay_type_id = payType.pay_type_id  
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id  
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id  
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id  
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id  
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id  
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id  
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON IIF(ISNULL(expense.client_prod_job_num_id, 0) <> 0, expense.client_prod_job_num_id,  
                                                                 IIF(ISNULL(batch.client_prod_job_num_id, 0) <> 0, batch.client_prod_job_num_id, IIF(  
                                                                 ISNULL(Proj.client_prod_job_num_id, 0) <> 0, Proj.client_prod_job_num_id, NULL))) = cliprod.client_prod_job_num_id  
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number AND inv_grp.eor_id = sig.eor_id AND sig.is_deleted = 0  
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id  
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id  
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id  
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id  
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id  
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id  
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = ISNULL(expense.location_id, tcHed.location_id) AND Loc.is_deleted = 0  
            WHERE ekey.Line_Type = 'E'
                    

			--3.OTHER PAY
			INSERT INTO #stt_earnings  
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
                         invoice_group_finalized_date)
			SELECT     other.timecard_other_pay_id AS idpay_card_gross,  
                       tcHed.timecard_header_id AS idpay_card,  
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,  
                       batch.batch_id AS idbatch,  
                       inv.invoice_id AS idinvoice,  
                       batch.batch_type,  
                       inv.invoice_num,  
                       inv_grp.pay_date AS invoice_date,  
                       inv_grp.invoice_group_id AS idinvoice_group,  
                       tcHed.timecard_header_id AS idtimecard_header,  
                       '' AS idtimecard_day,  
                       tcHed.pay_sheet_id AS idpay_sheet,  
                       sheet.pay_date AS pay_sheet_pay_date,  
                       other.tk1_val,  
                       other.tk2_val,  
                       other.tk3_val,  
                       other.tk4_val,  
                       other.tk5_val,  
                       other.tk6_val,  
                       other.tk7_val,  
                       other.tk8_val,  
                       other.tk9_val,  
                       other.tk10_val,  
                       '100' AS multiplier,  
                       other.other_pay_rate AS calc_rate,  
                       other.other_pay_rate AS Hourly_Scale_Rate,  
                       1.00 AS pay_units,  
                       other.other_pay_total_gross AS pay_amount,  
                       (CASE  
                          WHEN payType.is_regular_pay = 1  
                               AND ISNULL(payType.is_vacation, 0) <> 1  
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN  
                            1  
						ELSE  
                            0  
                        END) AS regular_hours,  
                       (CASE  
                          WHEN payType.is_regular_pay = 1  
                               AND ISNULL(payType.is_vacation, 0) <> 1  
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN  
                            other.other_pay_total_gross  
                          ELSE  
                            0  
                        END) AS regular_earnings,  
                       (CASE  
                          WHEN payType.is_overtime_pay = 1  
                               AND ISNULL(payType.is_vacation, 0) <> 1  
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN  
                            1  
                          ELSE  
                            0  
                        END) AS overtime_hours,  
                       (CASE  
                          WHEN payType.is_overtime_pay = 1  
                               AND ISNULL(payType.is_vacation, 0) <> 1  
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN  
                            other.other_pay_total_gross  
                          ELSE  
                            0  
                        END) AS overtime_earnings,  
                       (CASE  
                          WHEN payType.is_vacation = 1 THEN  
                            1  
                          ELSE  
                            0  
                        END) AS vacation_hours,  
                       (CASE  
                          WHEN payType.is_vacation = 1 THEN  
                            other.other_pay_total_gross  
                          ELSE  
                            0  
                        END) AS vacation_earnings,  
                       (CASE  
                          WHEN payType.is_holiday = 1 THEN  
                            1  
                          ELSE  
                            0  
                        END) AS holiday_hours,  
                       (CASE  
                          WHEN payType.is_holiday = 1 THEN  
                            other.other_pay_total_gross  
                          ELSE  
                            0  
                        END) AS holiday_earnings,  
                       (CASE  
                          WHEN payType.is_fringeable = 1 THEN  
                            1  
                          ELSE  
                            0  
                        END) AS pension_hours,  
                       inv_grp.pay_date AS invoice_group_pay_date,  
                       other.other_pay_date AS Work_Start_Date,  
                       other.other_pay_date AS Work_End_Date,  
                       Loc.loc_state AS Work_State,  
                       em_occ.schedule_occupation_id AS idschedule_occupation,  
                       occ.occ_code,  
                       occ.description AS occ_description,  
                       other.pay_type_id AS idpay_type,  
                       payType.pay_type,  
                       payType.description AS pay_type_description,  
                       payType.scale AS pay_type_scale,  
                       payType.is_taxable AS pay_type_is_taxable,  
                       payType.is_fringeable AS pay_type_is_fringeable,  
                       payType.is_regular_pay AS pay_type_is_regular_pay,  
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,  
                       payType.is_vacation AS pay_type_is_vacation,  
                       payType.is_holiday AS pay_type_is_holiday,  
                       payType.is_expense AS pay_type_is_expense,  
                       payType.is_other_pay AS pay_type_is_session,  
                       tcHed.union_local_id AS idUnionlocal,  
                       unLoc.union_id,  
                       unLoc.description AS union_description,  
                       tcHed.contract_id AS idContract,  
                       cont.contract_name,  
                       cont.description AS contract_description,  
                       contType.contract_type,  
                       tcHed.project_employee_id AS idProject_employee,  
                       tcHed.eor_employee_id AS ideor_employee,  
                       mast.last_name AS eor_employee_last_name,  
                       mast.first_name AS eor_employee_first_name,  
                       mast.middle_initial AS eor_employee_middle_initial,  
                       mast.ssn AS eor_employee_ssn,  
                       loan.corp_name AS eor_loan_out_corp_name,  
                       loan.fed_id AS eor_loan_out_corp_fed_id,  
                       mast.ssn AS am_employee_num,  
                       (CASE  
                          WHEN eor_emp.employee_type_id = 2 THEN  
                            1  
                          ELSE  
                            0  
                        END) AS pay_card_is_corp,  
                       inv_grp.eor_id AS ideor,  
                       eor.corp_code AS eor_corp_code,  
                       eor.corp_name AS eor_corp_name,  
                       inv_grp.office_id AS idOffice,  
                       inv_grp.invoice_office_id idOffice_Invoice,  
                       office.process_center_name AS office_process_center_name,  
                       office.addr_line_1 AS office_addr_line_1,  
                       office.addr_line_2 AS office_addr_line_2,  
                       office.addr_city AS office_addr_city,  
                       office.addr_state AS office_addr_state,  
                       office.addr_zip AS office_addr_zip,  
                       office.addr_country AS office_addr_country,  
                       office.phone AS office_phone,  
                       inv_grp.client_id AS idClient,  
                       cli.client_name,  
                       COALESCE(proj.cost_group_id, cli.cost_group_id) AS idcost_group,  
                       inv_grp.project_id AS idProject,  
                       proj.proj_name,  
                       proj.job_number,  
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,  
                       cliProd.prod_job_num AS client_prod_job_num,  
                       cliProd.description AS client_prod_job_description,  
                       sig.signatory_id AS idsignatory,  
                       sig.signatory_number,  
                       sig.signatory_name,  
                       payType.is_fringeable,  
                       inv_grp.is_checks_printed,  
                       inv_grp.is_sent_to_accounting,  
                       inv_grp.finalized_date  
            FROM #tmpe_earningkeys ekey
			INNER JOIN CapsPay.vw_Tc_Other_Pay other ON ekey.Tcearningkey_Id = other.Timecard_Other_Pay_Id AND other.is_deleted = 0
			INNER JOIN Capspay.Tc_Timecard_Header tcHed ON tcHed.timecard_header_id = other.timecard_header_id AND tcHed.is_deleted = 0
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id AND batch.is_deleted = 0  
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id  
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id  
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id AND inv.is_deleted = 0  
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id AND inv_grp.is_deleted = 0  
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id AND sheet.is_deleted = 0  
            INNER JOIN Capspay.Pr_Pay_Type payType ON other.pay_type_id = payType.pay_type_id  
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id  
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id  
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id  
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id  
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id  
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id  
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON  
            IIF(ISNULL(tched.client_prod_job_num_id, 0) <> 0, tched.client_prod_job_num_id,  
            IIF(ISNULL(batch.client_prod_job_num_id, 0) <> 0, batch.client_prod_job_num_id, IIF(  
            ISNULL(Proj.client_prod_job_num_id, 0) <> 0, Proj.client_prod_job_num_id, NULL))) = cliprod.client_prod_job_num_id  
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number AND inv_grp.eor_id = sig.eor_id AND sig.is_deleted = 0  
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id  
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id  
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id  
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id  
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id  
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id  
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = tcHed.location_id AND Loc.is_deleted = 0  
            WHERE ekey.Line_Type = 'O'  
            
          
      END TRY

      BEGIN CATCH
          SELECT ERROR_NUMBER() AS ErrorNumber,
                 ERROR_SEVERITY() AS ErrorSeverity,
                 ERROR_STATE() AS ErrorState,
                 ERROR_PROCEDURE() AS ErrorProcedure,
                 ERROR_LINE() AS ErrorLine,
                 ERROR_MESSAGE() AS ErrorMessage;
      END CATCH
  END

GO