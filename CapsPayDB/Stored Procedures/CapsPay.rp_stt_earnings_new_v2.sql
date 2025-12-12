SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_stt_earnings_new_v2] @P_Eor_Id           TINYINT,  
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
                                            @P_Client_Id                VARCHAR(MAX),  
                                            @P_Project_Id               VARCHAR(MAX),  
                                            @P_Invoice_Date_From        DATE,  
                                            @P_Invoice_Date_To          DATE,  
                                            @P_Check_Date_From          DATE,  
                                            @P_Check_Date_To            DATE,  
                                            @P_Work_Start_Date_From     DATE,  
                                            @P_Work_Start_Date_To       DATE,  
                                            @P_Work_State_From          VARCHAR(20),  
                                            @P_Work_State_To            VARCHAR(20)  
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
	  SET @P_Office_Id_To    = ISNULL(@P_Office_Id_To,@P_Office_Id_From)    
	  SET @P_Process_Center_Name_From = ISNULL(@P_Process_Center_Name_From,-1)    
	  SET @P_Process_Center_Name_To = ISNULL(@P_Process_Center_Name_To,@P_Process_Center_Name_From)    
	  SET @P_Invoice_Date_From        = ISNULL(@P_Invoice_Date_From,'1900-01-01')    
	  SET @P_Invoice_Date_To   = ISNULL(@P_Invoice_Date_To,@P_Invoice_Date_From)    
	  SET @P_Check_Date_From      = ISNULL(@P_Check_Date_From,'1900-01-01')    
	  SET @P_Check_Date_To      = ISNULL(@P_Check_Date_To,@P_Check_Date_From)   
	  SET @P_Work_Start_Date_From = ISNULL(@P_Work_Start_Date_From,'1900-01-01')  
	  SET @P_Work_Start_Date_To = ISNULL(@P_Work_Start_Date_To, @P_Work_Start_Date_From)  
	  SET @P_Work_State_From = ISNULL(@P_Work_State_From,'NONE')  
	  SET @P_Work_State_To = ISNULL(@P_Work_State_To, @P_Work_State_From)  
  
	  DECLARE @Sql NVARCHAR(MAX);  
	   
	  DROP TABLE IF EXISTS #tmp_client_id  
	  CREATE TABLE #tmp_client_id  
	    (  
	       client_id INT  
	    )  
	   
	  SET @Sql='INSERT INTO #tmp_client_id Select '  
	           + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')  
	   
	  EXEC sp_executesql  
	    @Sql  
	   
	  DROP TABLE IF EXISTS #tmp_project_id  
	  CREATE TABLE #tmp_project_id  
	    (  
	       project_id INT  
	    )  
	   
	  SET @Sql='INSERT INTO #tmp_project_id Select '  
	           + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')  
	   
	  EXEC sp_executesql  
	  @Sql  
  
  
	  IF(@P_Client_Id IS NOT NULL AND @P_Project_Id IS NULL)    
	     BEGIN    
	       INSERT INTO #tmp_project_id    
	           (    
	               project_id    
	           )    
	       SELECT proj.Project_Id    
	       FROM #tmp_client_id cl    
	       JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.client_id AND proj.Is_Deleted=0    
	     END    
  
  
	  DROP TABLE IF EXISTS #tmp_earningkeys    
	  CREATE TABLE #tmp_earningkeys    
	  (    
	  Tcearningkey_Id BIGINT,    
	  Line_Type VARCHAR(10)    
	  )   
  
	  DECLARE @sqltext NVARCHAR(MAX)    
	  DECLARE @where NVARCHAR(MAX)    
  
  
	  --1.crew card gross details  
	  DECLARE @sqlcrew NVARCHAR(max)  
	  SET @sqlcrew = ''  
	    
	  SET @sqlcrew = '  
	  SELECT tcg.Timecard_Gross_Id, ''C'' AS line_type  
	  FROM [CapsPay].Pr_Invoice_Group ig    
	  INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
	  INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id AND inv.is_deleted = 0  
	  INNER JOIN [CapsPay].Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0   
	  INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
	  INNER JOIN [Capspay].Tc_Timecard_Day tcd ON Tcd.timecard_header_id = tch.timecard_header_id AND Tcd.is_deleted = 0  
	  INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = tch.timecard_header_id AND Tcg.timecard_day_id = Tcd.timecard_day_id AND Tcg.is_deleted = 0  
	  INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tcg.pay_type_id = pt.pay_type_id  
	  INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
	  LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)'  
	    
	    
	  --2.Hour card gross details  
	  DECLARE @sqlhr NVARCHAR(max)  
	  SET @sqlhr = ''  
	    
	  SET @sqlhr = '  
	  SELECT tcg.Timecard_Gross_Id, ''H'' AS line_type  
	  FROM [CapsPay].Pr_Invoice_Group ig    
	  INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
	  INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id AND inv.is_deleted = 0  
	  INNER JOIN [CapsPay].Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0   
	  INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
	  INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = tch.timecard_header_id AND  Tcg.is_deleted = 0 AND Tcg.timecard_day_id IS NULL  
	  INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tcg.pay_type_id = pt.pay_type_id  
	  INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
	  LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)'  
	    
	    
	  --3.Tc_Expense details  
	  DECLARE @sqlexp NVARCHAR(MAX)  
	  SET @sqlexp = ''  
	    
	  SET @sqlexp = '  
	  SELECT tce.Timecard_Expense_Id, ''E'' AS line_type  
	  FROM [CapsPay].Pr_Invoice_Group ig    
	  INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
	  INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id AND inv.is_deleted = 0  
	  INNER JOIN [CapsPay].Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0   
	  INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
	  INNER JOIN [Capspay].Tc_Expense tce ON Tce.timecard_header_id = Tch.timecard_header_id AND Tce.is_deleted = 0  
	  INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tce.pay_type_id = pt.pay_type_id  
	  INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
	  LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)  
	  LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = isnull(Tce.location_id, Tch.location_id) AND Loc.is_deleted = 0'  
	    
	    
	  --4.Tc_Other_Pay details  
	  DECLARE @sqlother NVARCHAR(MAX)  
	  SET @sqlother = ''  
	    
	  SET @sqlother = '  
	  SELECT tco.Timecard_Other_Pay_Id, ''O'' AS line_type  
	  FROM [CapsPay].Pr_Invoice_Group ig    
	  INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
	  INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id AND inv.is_deleted = 0  
	  INNER JOIN [CapsPay].Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0   
	  INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
	  INNER JOIN [Capspay].Tc_Other_Pay tco ON tco.timecard_header_id = Tch.timecard_header_id AND tco.is_deleted = 0  
	  INNER JOIN [CapsPay].Pr_Pay_Type pt ON tco.pay_type_id = pt.pay_type_id  
	  INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
	  LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)  
	  LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = Tch.location_id AND Loc.is_deleted = 0'  
  
  
	  --5.client and project table  
	  DECLARE @sqlproj NVARCHAR(MAX)  
	  SET @sqlproj = ''  
	    
	  IF(@P_Project_Id IS NOT NULL OR @P_Client_Id IS NOT NULL)    
	  BEGIN    
	  SET @sqlproj = '  
	  INNER JOIN #tmp_project_id p on p.project_id= pb.project_id     
	  INNER JOIN Capspay.Cl_Project proj ON p.project_id = proj.project_id AND proj.Is_Deleted=0    
	  INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id AND cl.Is_Deleted=0'      
	  END  
	    
	    
	  --6.where clause  
	  SET @where = ''  
  
	  SET @where = '  
	  WHERE  ig.Is_Deleted=0    
      AND (eor.eor_id = '+CONVERT(VARCHAR,@P_Eor_Id)+')  
      AND ('+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+' = -1  
            OR (ig.invoice_group_id >= '+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+'  
                AND ig.invoice_group_id <= '+CONVERT(VARCHAR,@P_Invoice_Group_Id_To)+'))  
      AND ('+CONVERT(VARCHAR,@P_Invoice_Id_From)+' = -1  
            OR (inv.invoice_id >= '+CONVERT(VARCHAR,@P_Invoice_Id_From)+'  
                AND inv.invoice_id <= '+CONVERT(VARCHAR,@P_Invoice_Id_To)+'))  
      AND ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+' = -1  
            OR (inv.invoice_num >= '+CONVERT(VARCHAR,@P_Invoice_Number_From)+'  
                AND inv.invoice_num <= '+CONVERT(VARCHAR,@P_Invoice_Number_To)+'))  
      AND ('+CONVERT(VARCHAR,@P_Batch_Id_From)+' = -1  
            OR (pb.batch_id >= '+CONVERT(VARCHAR,@P_Batch_Id_From)+'  
                AND pb.batch_id <= '+CONVERT(VARCHAR,@P_Batch_Id_To)+'))  
      AND ('''+CONVERT(VARCHAR,@P_Invoice_Date_From)+''' = ''1900-01-01''  
            OR (ig.pay_date >= '''+CONVERT(VARCHAR,@P_Invoice_Date_From)+'''  
                AND ig.pay_date <= '''+CONVERT(VARCHAR,@P_Invoice_Date_To)+'''))  
      AND ('+CONVERT(VARCHAR,@P_Office_Id_From)+' = -1  
            OR (ig.office_id >= '+CONVERT(VARCHAR,@P_Office_Id_From)+'  
                AND ig.office_id <= '+CONVERT(VARCHAR,@P_Office_Id_To)+'))  
      AND ('+CONVERT(VARCHAR,@P_Process_Center_Name_From)+' = -1  
            OR (ofc.process_center_name >= CAST('+CONVERT(VARCHAR,@P_Process_Center_Name_From)+' AS VARCHAR)  
                AND ofc.process_center_name <= CAST('+CONVERT(VARCHAR,@P_Process_Center_Name_To)+' AS VARCHAR)))  
      AND ('''+CONVERT(VARCHAR,@P_Check_Date_From)+''' = ''1900-01-01''  
            OR (ps.pay_date >= '''+CONVERT(VARCHAR,@P_Check_Date_From)+'''  
                AND ps.pay_date <= '''+CONVERT(VARCHAR,@P_Check_Date_To)+'''))  
      AND (ig.is_sent_to_accounting = 1  
            OR (('+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+' != -1  
                 AND '+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+' = '+CONVERT(VARCHAR,@P_Invoice_Group_Id_To)+')  
                 OR ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+' != -1  
                     AND '+CONVERT(VARCHAR,@P_Invoice_Number_From)+' = '+CONVERT(VARCHAR,@P_Invoice_Number_To)+')  
                 OR ('+CONVERT(VARCHAR,@P_Batch_Id_From)+' != -1  
                     AND '+CONVERT(VARCHAR,@P_Batch_Id_From)+' = '+CONVERT(VARCHAR,@P_Batch_Id_To)+')))'  
  
  
	  DECLARE @where_crew_hr NVARCHAR(MAX)  
	  SET @where_crew_hr = ''  
	    
	  SET @where_crew_hr = '  
      AND ('''+CONVERT(VARCHAR,@P_Work_Start_Date_From)+''' = ''1900-01-01''  
                             OR (Tcg.work_start_date >= '''+CONVERT(VARCHAR,@P_Work_Start_Date_From)+'''  
                                 AND Tcg.work_start_date <= '''+CONVERT(VARCHAR,@P_Work_Start_Date_To)+'''))  
                       AND ('''+CONVERT(VARCHAR,@P_Work_State_From)+''' = ''NONE''  
                             OR (Tcg.work_state >= '''+CONVERT(VARCHAR,@P_Work_State_From)+'''  
                                 AND Tcg.work_state <= '''+CONVERT(VARCHAR,@P_Work_State_To)+'''))'  
  
  
	  DECLARE @where_exp NVARCHAR(MAX)  
	  SET @where_exp = ''  
	    
	  SET @where_exp = '  
      AND ('''+CONVERT(VARCHAR,@P_Work_Start_Date_From)+''' = ''1900-01-01''  
                             OR (Tce.expense_date >= '''+CONVERT(VARCHAR,@P_Work_Start_Date_From)+'''  
                                 AND Tce.expense_date <= '''+CONVERT(VARCHAR,@P_Work_Start_Date_To)+'''))  
                       AND ('''+CONVERT(VARCHAR,@P_Work_State_From)+''' = ''NONE''  
                             OR (Loc.loc_state >= '''+CONVERT(VARCHAR,@P_Work_State_From)+'''  
                                 AND Loc.loc_state <= '''+CONVERT(VARCHAR,@P_Work_State_To)+'''))'  
  
  
	  DECLARE @where_other NVARCHAR(MAX)  
	  SET @where_other = ''  
	    
	  SET @where_other = '  
      AND ('''+CONVERT(VARCHAR,@P_Work_Start_Date_From)+''' = ''1900-01-01''  
                             OR (tco.other_pay_date >= '''+CONVERT(VARCHAR,@P_Work_Start_Date_From)+'''  
                                 AND tco.other_pay_date <= '''+CONVERT(VARCHAR,@P_Work_Start_Date_To)+'''))  
                       AND ('''+CONVERT(VARCHAR,@P_Work_State_From)+''' = ''NONE''  
                             OR (Loc.loc_state >= '''+CONVERT(VARCHAR,@P_Work_State_From)+'''  
                                 AND Loc.loc_state <= '''+CONVERT(VARCHAR,@P_Work_State_To)+'''))'  
  
  
	  --7. insert into #tmp_earningkeys          
	  SET @sqltext = ''  
	    
	  SET @sqltext = 'INSERT INTO #tmp_earningkeys'  
	  +@sqlcrew +@sqlproj +@where +@where_crew_hr+  
	  'UNION ALL'  
	  +@sqlhr +@sqlproj +@where +@where_crew_hr+  
	  'UNION ALL'  
	  +@sqlexp +@sqlproj +@where +@where_exp+  
	  'UNION ALL'  
	  +@sqlother +@sqlproj +@where +@where_other  
  
  
	  EXEC sp_executesql @sqltext   

	  CREATE INDEX Tcearningkeyid_Idx  
	  ON #tmp_earningkeys(Tcearningkey_Id)
  
  
	  --1.CREW CARD GROSS DETAILS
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
	   SELECT     tcg.Timecard_Gross_Id AS Pay_card_gross_id,  
                  tch.timecard_header_id AS Pay_card_id,  
                  ISNULL(tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,  
                  pb.batch_id,  
                  inv.invoice_id,  
                  TRIM(pb.batch_type),  
                  inv.invoice_num,  
                  ig.pay_date AS Invoice_date,  
                  ig.invoice_group_id,  
                  tch.timecard_header_id,  
                  Tcg.timecard_day_id,  
                  ps.pay_sheet_id,  
                  ps.pay_date AS Pay_sheet_pay_date,  
                  TRIM(Tcg.tk1_val),  
                  TRIM(Tcg.tk2_val),  
                  TRIM(Tcg.tk3_val),  
                  TRIM(Tcg.tk4_val),  
                  TRIM(Tcg.tk5_val),  
                  TRIM(Tcg.tk6_val),  
                  TRIM(Tcg.tk7_val),  
                  TRIM(Tcg.tk8_val),  
                  TRIM(Tcg.tk9_val),  
                  TRIM(Tcg.tk10_val),  
                  Tcg.g_mult AS Multiplier,  
                  Tcg.g_calc_pay_rate AS Calc_rate,  
                  Tcg.hourly_scale_rate,  
                  Tcg.g_hours AS Pay_units,  
                  Tcg.g_gross AS Pay_amount,  
                  (CASE  
                     WHEN pt.is_regular_pay = 1  
                          AND ISNULL(pt.is_vacation, 0) <> 1  
                          AND ISNULL(pt.is_holiday, 0) <> 1 THEN  
                       g_hours  
                     ELSE  
                       0  
                   END) AS Regular_hours,  
                   (CASE  
                      WHEN pt.is_regular_pay = 1  
                           AND ISNULL(pt.is_vacation, 0) <> 1  
                           AND ISNULL(pt.is_holiday, 0) <> 1 THEN  
                        Tcg.g_gross  
                      ELSE  
                        0  
                    END) AS Regular_earnings,  
                    (CASE  
                       WHEN pt.is_overtime_pay = 1  
                            AND ISNULL(pt.is_vacation, 0) <> 1  
                            AND ISNULL(pt.is_holiday, 0) <> 1 THEN  
                         g_hours  
                       ELSE  
                         0  
                     END) AS Overtime_hours,  
                     (CASE  
                        WHEN pt.is_overtime_pay = 1  
                             AND ISNULL(pt.is_vacation, 0) <> 1  
                             AND ISNULL(pt.is_holiday, 0) <> 1 THEN  
                          Tcg.g_gross  
                        ELSE  
                          0  
                      END) AS Overtime_earnings,  
                      (CASE  
                         WHEN pt.is_vacation = 1 THEN  
                           g_hours  
                         ELSE  
                           0  
                       END) AS Vacation_hours,  
                       (CASE  
                          WHEN pt.is_vacation = 1 THEN  
                            Tcg.g_gross  
                          ELSE  
                            0  
                        END) AS Vacation_earnings,  
                       (CASE  
                          WHEN pt.is_holiday = 1 THEN  
                            g_hours  
                          ELSE  
                            0  
                        END) AS Holiday_hours,  
                       (CASE  
                          WHEN pt.is_holiday = 1 THEN  
                            Tcg.g_gross  
                          ELSE  
                            0  
                        END) AS Holiday_earnings,  
                       Tcg.g_pension_hours AS Pension_hours,  
                       ig.pay_date AS Invoice_group_pay_date,  
                       Tcg.work_start_date,  
                       Tcg.work_end_date,  
                       TRIM(Tcg.work_state),  
                       Tcg.schedule_occupation_id,  
                       TRIM(schedocc.occ_code),  
                       TRIM(schedocc.description) AS Occ_description,  
                       Tcg.pay_type_id,  
                       TRIM(pt.pay_type),  
                       TRIM(pt.description) AS Pay_type_description,  
                       pt.scale AS Pay_type_scale,  
                       pt.is_taxable AS Pay_type_is_taxable,  
                       pt.is_fringeable AS Pay_type_is_fringeable,  
                       pt.is_regular_pay AS Pay_type_is_regular_pay,  
                       pt.is_overtime_pay AS Pay_type_is_overtime_pay,  
                       pt.is_vacation AS Pay_type_is_vacation,  
                       pt.is_holiday AS Pay_type_is_holiday,  
                       pt.is_expense AS Pay_type_is_expense,  
                       pt.is_other_pay AS pay_type_is_session,  
                       Tcg.union_local_id,  
                       unlocal.union_id,  
                       TRIM(unlocal.description) AS Union_description,  
                       Tcg.contract_id,  
                       TRIM(cont.contract_name),  
                       TRIM(cont.description) AS Contract_description,  
                       cont.contract_type_id,  
                       tch.project_employee_id,  
                       tch.eor_employee_id,  
                       TRIM(empm.last_name) AS Eor_employee_last_name,  
                       TRIM(empm.first_name) AS Eor_employee_first_name,  
                       TRIM(empm.middle_initial) AS Eor_employee_middle_initial,  
                       TRIM(empm.ssn) AS Eor_employee_ssn,  
                       TRIM(loc.corp_name) AS Eor_loan_out_corp_name,  
                       TRIM(loc.fed_id) AS Eor_loan_out_corp_fed_id,  
                       TRIM(clemp.am_employee_num) AS Am_employee_num,  
                       clemp.is_corp_ind AS Pay_card_is_corp,  
                       ig.eor_id,  
                       TRIM(eor.corp_code) AS Eor_corp_code,  
                       TRIM(eor.corp_name) AS Eor_corp_name,  
                       ig.office_id,  
                       ig.office_id,  
                       TRIM(ofc.process_center_name) AS Office_process_center_name,  
                       TRIM(ofc.addr_line_1) AS Office_addr_line_1,  
                       TRIM(ofc.addr_line_2) AS Office_addr_line_2,  
                       TRIM(ofc.addr_city) AS Office_addr_city,  
                       TRIM(ofc.addr_state) AS Office_addr_state,  
                       TRIM(ofc.addr_zip) AS Office_addr_zip,  
                       TRIM(ofc.addr_country) AS Office_addr_country,  
                       TRIM(ofc.phone) AS Office_phone,  
                       ig.client_id AS Idclient,  
                       TRIM(cl.client_name),  
                       COALESCE(proj.cost_group_id, cl.cost_group_id) AS Idcost_group,  
                       ig.project_id AS Idproject,  
                       TRIM(proj.proj_name),  
                       TRIM(proj.job_number),  
                       prodjobnum.client_prod_job_num_id AS Idclient_prod_job_num,  
                       TRIM(prodjobnum.prod_job_num) AS Client_prod_job_num,  
                       TRIM(prodjobnum.description) AS Client_prod_job_description,  
                       signt.signatory_id,  
                       TRIM(signt.signatory_number),  
                       TRIM(signt.signatory_name),  
                       pt.is_fringeable,  
                       ig.is_checks_printed,  
                       ig.is_sent_to_accounting,  
                       ig.finalized_date  
            FROM  #tmp_earningkeys ekey  
			INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON ekey.Tcearningkey_Id = tcg.Timecard_Gross_Id AND tcg.Is_Deleted = 0  
			INNER JOIN [Capspay].Tc_Timecard_Day tcd ON Tcg.timecard_day_id = Tcd.timecard_day_id  AND Tcd.is_deleted = 0  
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON Tcd.timecard_header_id = tch.timecard_header_id AND Tcg.timecard_header_id = tch.timecard_header_id AND tch.is_deleted = 0  
            INNER JOIN [CapsPay].Pa_Batch pb ON tch.batch_id = pb.batch_id AND pb.is_deleted = 0  
            INNER JOIN [CapsPay].Cl_Project proj ON pb.project_id = proj.project_id  
            INNER JOIN [CapsPay].Cl_Client cl ON proj.client_id = cl.client_id  
            INNER JOIN [CapsPay].Pr_Invoice inv ON pb.invoice_id = inv.invoice_id AND inv.is_deleted = 0  
            INNER JOIN [CapsPay].Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id AND ig.is_deleted = 0  
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id AND ps.is_deleted = 0  
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tcg.pay_type_id = pt.pay_type_id  
            INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
            LEFT JOIN  [CapsPay].Ax_Union_Local unlocal ON unlocal.union_local_id = Tcg.union_local_id  
            LEFT JOIN  [CapsPay].Hg_Contract cont ON cont.contract_id = Tcg.contract_id  
            LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)  
            LEFT JOIN  [CapsPay].Hg_Schedule_Occupation schedocc ON schedocc.schedule_occupation_id = Tcg.schedule_occupation_id  
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num prodjobnum ON prodjobnum.client_prod_job_num_id = iif(isnull(Tcg.client_prod_job_num_id, 0) <> 0, Tcg.client_prod_job_num_id,  
                                                                                                           iif(isnull(pb.client_prod_job_num_id, 0) <> 0,  
            pb.client_prod_job_num_id, iif(isnull(  
                                                                                                           proj.client_prod_job_num_id, 0) <> 0, proj.client_prod_job_num_id, NULL)))  
            LEFT JOIN  [CapsPay].Aa_Signatory signt ON signt.signatory_number = proj.signatory_number  
                                                 AND signt.eor_id = ig.eor_id  
                                                 AND signt.is_deleted = 0  
            LEFT JOIN  [CapsPay].Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id  
            LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id  
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id  
            LEFT JOIN  [CapsPay].Em_Project_Employee projemp ON projemp.project_employee_id = Tcg.project_employee_id  
            LEFT JOIN  [CapsPay].Em_Employee clemp ON clemp.employee_id = projemp.employee_id  
            LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id  
                                                                     AND tcha.is_deleted = 0  
            WHERE ekey.Line_Type = 'C'  
  
  
	  --2.HOUR CARD GROSS DETAILS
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
       SELECT     Tcg.timecard_gross_id AS Pay_card_gross_id,  
                  tch.timecard_header_id AS Pay_card_id,  
                  0 AS Is_negative_adjustment,  
                  pb.batch_id,  
                  inv.invoice_id,  
                  TRIM(pb.batch_type),  
                  inv.invoice_num,  
                  ig.pay_date AS Invoice_date,  
                  ig.invoice_group_id,  
                  tch.timecard_header_id,  
                  Tcg.timecard_day_id,  
                  ps.pay_sheet_id,  
                  ps.pay_date AS Pay_sheet_pay_date,  
                  TRIM(Tcg.tk1_val),  
                  TRIM(Tcg.tk2_val),  
                  TRIM(Tcg.tk3_val),  
                  TRIM(Tcg.tk4_val),  
                  TRIM(Tcg.tk5_val),  
                  TRIM(Tcg.tk6_val),  
                  TRIM(Tcg.tk7_val),  
                  TRIM(Tcg.tk8_val),  
                  TRIM(Tcg.tk9_val),  
                  TRIM(Tcg.tk10_val),  
                  Tcg.g_mult AS Multiplier,  
                  Tcg.g_calc_pay_rate AS Calc_rate,  
                  Tcg.hourly_scale_rate,  
                  Tcg.g_hours AS Pay_units,  
                  Tcg.g_gross AS Pay_amount,  
                  (CASE  
                     WHEN pt.is_regular_pay = 1  
                          AND ISNULL(pt.is_vacation, 0) <> 1  
                          AND ISNULL(pt.is_holiday, 0) <> 1 THEN  
                       g_hours  
                     ELSE  
                       0  
                   END) AS Regular_hours,  
                   (CASE  
                      WHEN pt.is_regular_pay = 1  
                           AND ISNULL(pt.is_vacation, 0) <> 1  
                           AND ISNULL(pt.is_holiday, 0) <> 1 THEN  
                        Tcg.g_gross  
                      ELSE  
                        0  
                    END) AS Regular_earnings,  
                    (CASE  
                       WHEN pt.is_overtime_pay = 1  
                            AND ISNULL(pt.is_vacation, 0) <> 1  
                            AND ISNULL(pt.is_holiday, 0) <> 1 THEN  
                         g_hours  
                       ELSE  
                         0  
                     END) AS Overtime_hours,  
                     (CASE  
                        WHEN pt.is_overtime_pay = 1  
                             AND ISNULL(pt.is_vacation, 0) <> 1  
                             AND ISNULL(pt.is_holiday, 0) <> 1 THEN  
                          Tcg.g_gross  
                        ELSE  
                          0  
                      END) AS Overtime_earnings,  
                       (CASE  
                          WHEN pt.is_vacation = 1 THEN  
                            g_hours  
                          ELSE  
                            0  
                        END) AS Vacation_hours,  
                       (CASE  
                          WHEN pt.is_vacation = 1 THEN  
                            Tcg.g_gross  
                          ELSE  
                            0  
                        END) AS Vacation_earnings,  
                       (CASE  
                          WHEN pt.is_holiday = 1 THEN  
                            g_hours  
                          ELSE  
                            0  
                        END) AS Holiday_hours,  
                       (CASE  
                          WHEN pt.is_holiday = 1 THEN  
                            Tcg.g_gross  
                          ELSE  
                            0  
                        END) AS Holiday_earnings,  
                       Tcg.g_pension_hours AS Pension_hours,  
                       ig.pay_date AS Invoice_group_pay_date,  
                       Tcg.work_start_date,  
                       Tcg.work_end_date,  
                       TRIM(Tcg.work_state),  
                       Tcg.schedule_occupation_id,  
                       TRIM(schedocc.occ_code),  
                       TRIM(schedocc.description) AS Occ_description,  
                       Tcg.pay_type_id,  
                       TRIM(pt.pay_type),  
                       TRIM(pt.description) AS Pay_type_description,  
                       pt.scale AS Pay_type_scale,  
                       pt.is_taxable AS Pay_type_is_taxable,  
                       pt.is_fringeable AS Pay_type_is_fringeable,  
                       pt.is_regular_pay AS Pay_type_is_regular_pay,  
                       pt.is_overtime_pay AS Pay_type_is_overtime_pay,  
                       pt.is_vacation AS Pay_type_is_vacation,  
                       pt.is_holiday AS Pay_type_is_holiday,  
                       pt.is_expense AS Pay_type_is_expense,  
                       -- pt.is_session AS pay_type_is_session,  
                       0 AS Pay_type_is_session,  
                       Tcg.union_local_id,  
                       unlocal.union_id,  
                       TRIM(unlocal.description) AS Union_description,  
                       Tcg.contract_id,  
                       TRIM(cont.contract_name),  
                       TRIM(cont.description) AS Contract_description,  
                       cont.contract_type_id,  
                       tch.project_employee_id,  
                       tch.eor_employee_id,  
                       TRIM(empm.last_name) AS Eor_employee_last_name,  
					   TRIM(empm.first_name) AS Eor_employee_first_name,  
                       TRIM(empm.middle_initial) AS Eor_employee_middle_initial,  
                       TRIM(empm.ssn) AS Eor_employee_ssn,  
                       TRIM(loc.corp_name) AS Eor_loan_out_corp_name,  
                       TRIM(loc.fed_id) AS Eor_loan_out_corp_fed_id,  
                       TRIM(clemp.am_employee_num) AS Am_employee_num,  
                       clemp.is_corp_ind AS Pay_card_is_corp,  
                       ig.eor_id,  
                       TRIM(eor.corp_code) AS Eor_corp_code,  
                       TRIM(eor.corp_name) AS Eor_corp_name,  
                       ig.office_id,  
                       ig.office_id,  
                       TRIM(ofc.process_center_name) AS Office_process_center_name,  
                       TRIM(ofc.addr_line_1) AS Office_addr_line_1,  
                       TRIM(ofc.addr_line_2) AS Office_addr_line_2,  
                       TRIM(ofc.addr_city) AS Office_addr_city,  
                       TRIM(ofc.addr_state) AS Office_addr_state,  
                       TRIM(ofc.addr_zip) AS Office_addr_zip,  
                       TRIM(ofc.addr_country) AS Office_addr_country,  
                       TRIM(ofc.phone) AS Office_phone,  
                       ig.client_id AS Idclient,  
                       TRIM(cl.client_name),  
                       COALESCE(proj.cost_group_id, cl.cost_group_id) AS Idcost_group,  
                       ig.project_id AS Idproject,  
                       TRIM(proj.proj_name),  
                       TRIM(proj.job_number),  
                       prodjobnum.client_prod_job_num_id AS Idclient_prod_job_num,  
                       TRIM(prodjobnum.prod_job_num) AS Client_prod_job_num,  
                       TRIM(prodjobnum.description) AS Client_prod_job_description,  
                       signt.signatory_id,  
                       TRIM(signt.signatory_number),  
                       TRIM(signt.signatory_name),  
                       pt.is_fringeable,  
                       ig.is_checks_printed,  
                       ig.is_sent_to_accounting,  
                       ig.finalized_date  
            FROM #tmp_earningkeys ekey    
			INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON ekey.Tcearningkey_Id = tcg.Timecard_Gross_Id AND Tcg.is_deleted = 0 AND tcg.Timecard_Day_Id IS NULL  
			INNER JOIN [CapsPay].Tc_Timecard_Header tch  ON Tcg.timecard_header_id = tch.timecard_header_id  AND tch.is_deleted = 0   
            INNER JOIN [CapsPay].Pa_Batch pb ON tch.batch_id = pb.batch_id AND pb.is_deleted = 0  
            INNER JOIN [CapsPay].Cl_Project proj ON pb.project_id = proj.project_id  
            INNER JOIN [CapsPay].Cl_Client cl ON proj.client_id = cl.client_id  
            INNER JOIN [CapsPay].Pr_Invoice inv ON pb.invoice_id = inv.invoice_id AND inv.is_deleted = 0  
            INNER JOIN [CapsPay].Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id AND ig.is_deleted = 0  
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id AND ps.is_deleted = 0  
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tcg.pay_type_id = pt.pay_type_id  
            INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
            LEFT JOIN  [CapsPay].Ax_Union_Local unlocal ON unlocal.union_local_id = Tcg.union_local_id  
            LEFT JOIN  [CapsPay].Hg_Contract cont ON cont.contract_id = Tcg.contract_id  
            LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)  
            LEFT JOIN  [CapsPay].Hg_Schedule_Occupation schedocc ON schedocc.schedule_occupation_id = Tcg.schedule_occupation_id  
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num prodjobnum ON prodjobnum.client_prod_job_num_id = IIF(ISNULL(Tcg.client_prod_job_num_id, 0) <> 0, Tcg.client_prod_job_num_id,  
                                                                                                           IIF(ISNULL(pb.client_prod_job_num_id, 0) <> 0,  
            pb.client_prod_job_num_id, IIF(ISNULL(  
                                                                                                           proj.client_prod_job_num_id, 0) <> 0, proj.client_prod_job_num_id, NULL)))  
            LEFT JOIN  [CapsPay].Aa_Signatory signt ON signt.signatory_number = proj.signatory_number  
                                                 AND signt.eor_id = ig.eor_id  
                                                 AND signt.is_deleted = 0  
            LEFT JOIN  [CapsPay].Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id  
            LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master empm ON emp.eor_employee_master_id = empm.eor_employee_master_id  
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id  
            LEFT JOIN  [CapsPay].Em_Project_Employee projemp ON projemp.project_employee_id = Tcg.project_employee_id  
            LEFT JOIN  [CapsPay].Em_Employee clemp ON clemp.employee_id = projemp.employee_id  
            WHERE ekey.Line_Type = 'H'  
              
  
	  --3.TC_EXPENSE  DETAILS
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
       SELECT     NULL AS Pay_card_gross_id,  
                  Tch.timecard_header_id AS Pay_card_id,  
                  0 AS Is_negative_adjustment,  
                  Pb.batch_id,  
                  Inv.invoice_id,  
                  TRIM(Pb.batch_type),  
                  Inv.invoice_num,  
                  Ig.pay_date AS Invoice_date,  
                  Ig.invoice_group_id,  
                  Tch.timecard_header_id,  
                  NULL Timecard_day_id,  
                  Ps.pay_sheet_id,  
                  Ps.pay_date AS Pay_sheet_pay_date,  
                  TRIM(Tce.tk1_val),  
                  TRIM(Tce.tk2_val),  
                  TRIM(Tce.tk3_val),  
                  TRIM(Tce.tk4_val),  
                  TRIM(Tce.tk5_val),  
                  TRIM(Tce.tk6_val),  
                  TRIM(Tce.tk7_val),  
                  TRIM(Tce.tk8_val),  
                  TRIM(Tce.tk9_val),  
                  TRIM(Tce.tk10_val),  
                  100 AS Multiplier,  
                  Tce.expense_rate AS Calc_rate,  
                  0 AS Hourly_scale_rate,  
                  Tce.expense_quantity AS Pay_units,  
                  Tce.expense_amount AS Pay_amount,  
                  (CASE  
                     WHEN Pt.is_regular_pay = 1  
                          AND isnull(Pt.is_vacation, 0) <> 1  
                          AND isnull(Pt.is_holiday, 0) <> 1 THEN  
                       Tce.expense_quantity  
                     ELSE  
                       0  
                   END) AS Regular_hours,  
                   (CASE  
                      WHEN Pt.is_regular_pay = 1  
                           AND isnull(Pt.is_vacation, 0) <> 1  
                           AND isnull(Pt.is_holiday, 0) <> 1 THEN  
                        Tce.expense_amount  
                      ELSE  
                        0  
                    END) AS Regular_earnings,  
                    (CASE  
                       WHEN Pt.is_overtime_pay = 1  
                            AND isnull(Pt.is_vacation, 0) <> 1  
                            AND isnull(Pt.is_holiday, 0) <> 1 THEN  
                         Tce.expense_quantity  
                       ELSE  
                         0  
                     END) AS Overtime_hours,  
                     (CASE  
                        WHEN Pt.is_overtime_pay = 1  
                               AND isnull(Pt.is_vacation, 0) <> 1  
                               AND isnull(Pt.is_holiday, 0) <> 1 THEN  
                            Tce.expense_amount  
                          ELSE  
                            0  
                      END) AS Overtime_earnings,  
                       (CASE  
                          WHEN Pt.is_vacation = 1 THEN  
                            Tce.expense_quantity  
                          ELSE  
                            0  
                        END) AS Vacation_hours,  
                       (CASE  
                          WHEN Pt.is_vacation = 1 THEN  
                            Tce.expense_amount  
                          ELSE  
                            0  
                        END) AS Vacation_earnings,  
                       (CASE  
                          WHEN Pt.is_holiday = 1 THEN  
                            Tce.expense_quantity  
                          ELSE  
                            0  
                        END) AS Holiday_hours,  
                       (CASE  
                          WHEN Pt.is_holiday = 1 THEN  
                            Tce.expense_amount  
                          ELSE  
                            0  
                        END) AS Holiday_earnings,  
                       iif(Tce.is_fringeable = 1, iif(Tce.expense_quantity = 0, 1.0, Tce.expense_quantity), 0) AS Pension_hours,  
                       Ig.pay_date AS Invoice_group_pay_date,  
                       Tce.expense_date AS Work_start_date,  
                       Tce.expense_date AS Work_end_date,  
                       TRIM(Loc.loc_state) AS Work_state,  
                       Occ.schedule_occupation_id,  
                       TRIM(Sched_occ.occ_code),  
                       TRIM(Sched_occ.description) AS Occ_description,  
                       Tce.pay_type_id,  
                       TRIM(Pt.pay_type),  
                       TRIM(Pt.description) AS Pay_type_description,  
                       Pt.scale AS Pay_type_scale,  
                       Pt.is_taxable AS Pay_type_is_taxable,  
                       Pt.is_fringeable AS Pay_type_is_fringeable,  
                       Pt.is_regular_pay AS Pay_type_is_regular_pay,  
                       Pt.is_overtime_pay AS Pay_type_is_overtime_pay,  
                       Pt.is_vacation AS Pay_type_is_vacation,  
                       Pt.is_holiday AS Pay_type_is_holiday,  
                       Pt.is_expense AS Pay_type_is_expense,  
                       0 AS Pay_type_is_session,  
                       Tch.union_local_id,  
                       Un.union_id,  
                       TRIM(Un.description) AS Union_description,  
                       Tch.contract_id,  
                       TRIM(Cont.contract_name),  
                       TRIM(Cont.description) AS Contract_description,  
                       Cont.contract_type_id,  
                       Tch.project_employee_id,  
                       Tch.eor_employee_id,  
                       TRIM(Emp_m.last_name) AS Eor_employee_last_name,  
                       TRIM(Emp_m.first_name) AS Eor_employee_first_name,  
                       TRIM(Emp_m.middle_initial) AS Eor_employee_middle_initial,  
                       TRIM(Emp_m.ssn) AS Eor_employee_ssn,  
                       TRIM(Eor_loc.corp_name) AS Eor_loan_out_corp_name,  
                       Eor_loc.fed_id AS Eor_loan_out_corp_fed_id,  
                       TRIM(Cl_emp.am_employee_num) AS Am_employee_num,  
                       -- pc_pay_card.is_corp AS pay_card_is_corp,  
                       Cl_emp.is_corp_ind AS Pay_card_is_corp,  
                       Ig.eor_id,  
                       TRIM(Eor.corp_code) AS Eor_corp_code,  
                       TRIM(Eor.corp_name) AS Eor_corp_name,  
                       Ig.office_id,  
                       Ig.office_id,  
                       TRIM(Ofc.process_center_name) AS Office_process_center_name,  
                       TRIM(Ofc.addr_line_1) AS Office_addr_line_1,  
                       TRIM(Ofc.addr_line_2) AS Office_addr_line_2,  
                       TRIM(Ofc.addr_city) AS Office_addr_city,  
                       TRIM(Ofc.addr_state) AS Office_addr_state,  
                       TRIM(Ofc.addr_zip) AS Office_addr_zip,  
                       TRIM(Ofc.addr_country) AS Office_addr_country,  
                       TRIM(Ofc.phone) AS Office_phone,  
                       Ig.client_id AS Idclient,  
                       TRIM(Cl.client_name),  
                       COALESCE(Proj.cost_group_id, Cl.cost_group_id) AS Idcost_group,  
                       Ig.project_id AS Idproject,  
                       TRIM(Proj.proj_name),  
                       TRIM(Proj.job_number),  
                       Cpjn.client_prod_job_num_id AS Idclient_prod_job_num,  
                       TRIM(Cpjn.prod_job_num) AS Client_prod_job_num,  
                       TRIM(Cpjn.description) AS Client_prod_job_description,  
                       Signatory.signatory_id,  
                       TRIM(Signatory.signatory_number),  
                       TRIM(Signatory.signatory_name),  
                       Pt.is_fringeable,  
                       Ig.is_checks_printed,  
                       Ig.is_sent_to_accounting,  
                       Ig.finalized_date  
            FROM  #tmp_earningkeys ekey    
			INNER JOIN [Capspay].Tc_Expense tce ON ekey.Tcearningkey_Id = tce.Timecard_Expense_Id AND tce.Is_Deleted = 0  
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON Tce.timecard_header_id = Tch.timecard_header_id AND Tch.is_deleted = 0  
            INNER JOIN [CapsPay].Pa_Batch pb ON Tch.batch_id = Pb.batch_id AND Pb.is_deleted = 0  
            INNER JOIN [CapsPay].Cl_Project proj ON Pb.project_id = Proj.project_id AND Proj.is_deleted = 0  
            INNER JOIN [CapsPay].Cl_Client cl ON Proj.client_id = Cl.client_id AND Cl.is_deleted = 0  
            INNER JOIN [CapsPay].Pr_Invoice inv ON Pb.invoice_id = Inv.invoice_id AND Inv.is_deleted = 0 AND Inv.is_deleted = 0  
            INNER JOIN [CapsPay].Pr_Invoice_Group ig ON Inv.invoice_group_id = Ig.invoice_group_id AND Ig.is_deleted = 0  
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON Tch.pay_sheet_id = Ps.pay_sheet_id AND Ps.is_deleted = 0  
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tce.pay_type_id = Pt.pay_type_id AND Pt.is_deleted = 0  
            INNER JOIN [CapsPay].Aa_Eor eor ON Ig.eor_id = Eor.eor_id AND Eor.is_deleted = 0  
            LEFT JOIN  [CapsPay].Ax_Union_Local un ON Un.union_local_id = Tch.union_local_id AND Un.is_deleted = 0  
            LEFT JOIN  [CapsPay].Hg_Contract cont ON Cont.contract_id = Tch.contract_id AND Cont.is_deleted = 0  
            LEFT JOIN  [CapsPay].Ax_Office ofc ON Ofc.office_id = COALESCE(Ig.invoice_office_id, Pb.invoice_office_id)  
            LEFT JOIN  Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id AND Occ.is_deleted = 0  
            LEFT JOIN  [CapsPay].Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id AND Sched_occ.is_deleted = 0  
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = iif(isnull(Tce.client_prod_job_num_id, 0) <> 0, Tce.client_prod_job_num_id, iif(  
                                                                                              isnull(Pb.client_prod_job_num_id, 0) <> 0, Pb.client_prod_job_num_id,  
                                                                iif(isnull(Proj.client_prod_job_num_id, 0) <> 0,  
                                                                Proj.client_prod_job_num_id, NULL)))  
            LEFT JOIN  [CapsPay].Aa_Signatory signatory ON Signatory.signatory_number = Proj.signatory_number AND Signatory.eor_id = Ig.eor_id AND Signatory.is_deleted = 0  
            LEFT JOIN  [CapsPay].Eo_Eor_Employee emp ON Emp.eor_employee_id = Tch.eor_employee_id  
            LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master emp_m ON Emp.eor_employee_master_id = Emp_m.eor_employee_master_id  
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp eor_loc ON Eor_loc.eor_loan_out_corp_id = Ps.eor_loan_out_corp_id  
            LEFT JOIN  [CapsPay].Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id  
            LEFT JOIN  [CapsPay].Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id  
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = isnull(Tce.location_id, Tch.location_id) AND Loc.is_deleted = 0  
            WHERE ekey.Line_Type = 'E'  
  
  
  
	  --4.TC_OTHER_PAY  DETAILS 
	  insert into #stt_earnings  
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
       SELECT     NULL AS Pay_card_gross_id,  
                  Tch.timecard_header_id AS Pay_card_id,  
                  0 AS Is_negative_adjustment,  
                  Pb.batch_id,  
                  Inv.invoice_id,  
                  TRIM(Pb.batch_type),  
                  Inv.invoice_num,  
                  Ig.pay_date AS Invoice_date,  
                  Ig.invoice_group_id,  
                  Tch.timecard_header_id,  
                  NULL Timecard_day_id,  
                  Ps.pay_sheet_id,  
                  Ps.pay_date AS Pay_sheet_pay_date,  
                  TRIM(tco.tk1_val),  
                  TRIM(tco.tk2_val),  
                  TRIM(tco.tk3_val),  
                  TRIM(tco.tk4_val),  
                  TRIM(tco.tk5_val),  
                  TRIM(tco.tk6_val),  
                  TRIM(tco.tk7_val),  
                  TRIM(tco.tk8_val),  
                  TRIM(tco.tk9_val),  
                  TRIM(tco.tk10_val),  
                  100 AS Multiplier,  
                  tco.other_pay_rate AS Calc_rate,  
                  0 AS Hourly_scale_rate,  
                  tco.other_pay_quantity AS Pay_units,  
                  tco.other_pay_total_gross AS Pay_amount,  
                  (CASE  
                     WHEN Pt.is_regular_pay = 1  
                          AND isnull(Pt.is_vacation, 0) <> 1  
                          AND isnull(Pt.is_holiday, 0) <> 1 THEN  
                       tco.other_pay_quantity  
                     ELSE  
                       0  
                   END) AS Regular_hours,  
                   (CASE  
                      WHEN Pt.is_regular_pay = 1  
                           AND isnull(Pt.is_vacation, 0) <> 1  
                           AND isnull(Pt.is_holiday, 0) <> 1 THEN  
                        tco.other_pay_total_gross  
                      ELSE  
                        0  
                    END) AS Regular_earnings,  
                    (CASE  
                       WHEN Pt.is_overtime_pay = 1  
                            AND isnull(Pt.is_vacation, 0) <> 1  
                            AND isnull(Pt.is_holiday, 0) <> 1 THEN  
                         tco.other_pay_quantity  
                       ELSE  
                         0  
                     END) AS Overtime_hours,  
                     (CASE  
                        WHEN Pt.is_overtime_pay = 1  
                             AND isnull(Pt.is_vacation, 0) <> 1  
                             AND isnull(Pt.is_holiday, 0) <> 1 THEN  
                          tco.other_pay_total_gross  
                        ELSE  
                          0  
                      END) AS Overtime_earnings,  
                      (CASE  
                         WHEN Pt.is_vacation = 1 THEN  
                           tco.other_pay_quantity  
                         ELSE  
                           0  
                       END) AS Vacation_hours,  
                      (CASE  
                         WHEN Pt.is_vacation = 1 THEN  
                           tco.other_pay_total_gross  
                         ELSE  
                           0  
                       END) AS Vacation_earnings,  
                      (CASE  
                         WHEN Pt.is_holiday = 1 THEN  
                           tco.other_pay_quantity  
                         ELSE  
                           0  
                       END) AS Holiday_hours,  
                      (CASE  
                         WHEN Pt.is_holiday = 1 THEN  
                           tco.other_pay_total_gross  
                         ELSE  
                           0  
                       END) AS Holiday_earnings,  
                       iif(tco.is_fringeable = 1, iif(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS Pension_hours,  
                       Ig.pay_date AS Invoice_group_pay_date,  
                       tco.other_pay_date AS Work_start_date,  
                       tco.other_pay_date AS Work_end_date,  
                       TRIM(Loc.loc_state) AS Work_state,  
                       Occ.schedule_occupation_id,  
                       TRIM(Sched_occ.occ_code),  
                       TRIM(Sched_occ.description) AS Occ_description,  
                       tco.pay_type_id,  
                       TRIM(Pt.pay_type),  
                       TRIM(Pt.description) AS Pay_type_description,  
                       Pt.scale AS Pay_type_scale,  
                       Pt.is_taxable AS Pay_type_is_taxable,  
                       Pt.is_fringeable AS Pay_type_is_fringeable,  
                       Pt.is_regular_pay AS Pay_type_is_regular_pay,  
                       Pt.is_overtime_pay AS Pay_type_is_overtime_pay,  
                       Pt.is_vacation AS Pay_type_is_vacation,  
                       Pt.is_holiday AS Pay_type_is_holiday,  
                       Pt.is_expense AS Pay_type_is_expense,  
                       0 AS Pay_type_is_session,  
                       Tch.union_local_id,  
                       Un.union_id,  
                       TRIM(Un.description) AS Union_description,  
                       Tch.contract_id,  
                       TRIM(Cont.contract_name),  
                       TRIM(Cont.description) AS Contract_description,  
                       Cont.contract_type_id,  
                       Tch.project_employee_id,  
                       Tch.eor_employee_id,  
                       TRIM(Emp_m.last_name) AS Eor_employee_last_name,  
                       TRIM(Emp_m.first_name) AS Eor_employee_first_name,  
                       TRIM(Emp_m.middle_initial) AS Eor_employee_middle_initial,  
                       TRIM(Emp_m.ssn) AS Eor_employee_ssn,  
                       TRIM(Eor_loc.corp_name) AS Eor_loan_out_corp_name,  
                       TRIM(Eor_loc.fed_id) AS Eor_loan_out_corp_fed_id,  
                       TRIM(Cl_emp.am_employee_num) AS Am_employee_num,  
                       Cl_emp.is_corp_ind AS Pay_card_is_corp,  
                       Ig.eor_id,  
                       TRIM(Eor.corp_code) AS Eor_corp_code,  
                       TRIM(Eor.corp_name) AS Eor_corp_name,  
                       Ig.office_id,  
                       Ig.office_id,  
                       TRIM(Ofc.process_center_name) AS Office_process_center_name,  
                       TRIM(Ofc.addr_line_1) AS Office_addr_line_1,  
                       TRIM(Ofc.addr_line_2) AS Office_addr_line_2,  
                       TRIM(Ofc.addr_city) AS Office_addr_city,  
                       TRIM(Ofc.addr_state) AS Office_addr_state,  
                       TRIM(Ofc.addr_zip) AS Office_addr_zip,  
                       TRIM(Ofc.addr_country) AS Office_addr_country,  
                       TRIM(Ofc.phone) AS Office_phone,  
                       Ig.client_id AS Idclient,  
                       TRIM(Cl.client_name),  
                       COALESCE(Proj.cost_group_id, Cl.cost_group_id) AS Idcost_group,  
                       Ig.project_id AS Idproject,  
                       TRIM(Proj.proj_name),  
                       TRIM(Proj.job_number),  
                       Cpjn.client_prod_job_num_id AS Idclient_prod_job_num,  
                       TRIM(Cpjn.prod_job_num) AS Client_prod_job_num,  
                       TRIM(Cpjn.description) AS Client_prod_job_description,  
                       Signatory.signatory_id,  
                       TRIM(Signatory.signatory_number),  
                       TRIM(Signatory.signatory_name),  
                       Pt.is_fringeable,  
                       Ig.is_checks_printed,  
                       Ig.is_sent_to_accounting,  
                       Ig.finalized_date  
            FROM  #tmp_earningkeys ekey   
			INNER JOIN [Capspay].Tc_Other_Pay tco ON ekey.Tcearningkey_Id = tco.Timecard_Other_Pay_Id AND tco.Is_Deleted = 0  
			INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tco.timecard_header_id = Tch.timecard_header_id AND tch.is_deleted = 0  
			INNER JOIN [CapsPay].Pa_Batch pb ON Tch.batch_id = Pb.batch_id AND Pb.is_deleted = 0  
            INNER JOIN [CapsPay].Cl_Project proj ON Pb.project_id = Proj.project_id AND Proj.is_deleted = 0  
            INNER JOIN [CapsPay].Cl_Client cl ON Proj.client_id = Cl.client_id AND Cl.is_deleted = 0  
            INNER JOIN [CapsPay].Pr_Invoice inv ON Pb.invoice_id = Inv.invoice_id AND Inv.is_deleted = 0  AND Inv.is_deleted = 0  
            INNER JOIN [CapsPay].Pr_Invoice_Group ig ON Inv.invoice_group_id = Ig.invoice_group_id AND Ig.is_deleted = 0  
            INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON Tch.pay_sheet_id = Ps.pay_sheet_id AND Ps.is_deleted = 0  
            INNER JOIN [CapsPay].Pr_Pay_Type pt ON tco.pay_type_id = Pt.pay_type_id AND Pt.is_deleted = 0  
            INNER JOIN [CapsPay].Aa_Eor eor ON Ig.eor_id = Eor.eor_id AND Eor.is_deleted = 0  
            LEFT JOIN  [CapsPay].Ax_Union_Local un ON Un.union_local_id = Tch.union_local_id AND Un.is_deleted = 0  
            LEFT JOIN  [CapsPay].Hg_Contract cont ON Cont.contract_id = Tch.contract_id AND Cont.is_deleted = 0  
            LEFT JOIN  [CapsPay].Ax_Office ofc ON Ofc.office_id = COALESCE(Ig.invoice_office_id, Pb.invoice_office_id)  
            LEFT JOIN  Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id AND Occ.is_deleted = 0  
            LEFT JOIN  [CapsPay].Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id AND Sched_occ.is_deleted = 0  
            LEFT JOIN  [CapsPay].Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = iif(isnull(tch.client_prod_job_num_id, 0) <> 0, tch.client_prod_job_num_id, iif(  
                                                                                              isnull(Pb.client_prod_job_num_id, 0) <> 0, Pb.client_prod_job_num_id,  
                                                                iif(isnull(Proj.client_prod_job_num_id, 0) <> 0,  
                                                                Proj.client_prod_job_num_id, NULL)))  
            LEFT JOIN  [CapsPay].Aa_Signatory signatory ON Signatory.signatory_number = Proj.signatory_number  
                                                           AND Signatory.eor_id = Ig.eor_id  
                                                           AND Signatory.is_deleted = 0  
            LEFT JOIN  [CapsPay].Eo_Eor_Employee emp ON Emp.eor_employee_id = Tch.eor_employee_id  
            LEFT JOIN  [CapsPay].Eo_Eor_Employee_Master emp_m ON Emp.eor_employee_master_id = Emp_m.eor_employee_master_id  
            LEFT JOIN  [CapsPay].Eo_Eor_Loan_Out_Corp eor_loc ON Eor_loc.eor_loan_out_corp_id = Ps.eor_loan_out_corp_id  
            LEFT JOIN  [CapsPay].Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id  
            LEFT JOIN  [CapsPay].Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id  
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = Tch.location_id  
                                                  AND Loc.is_deleted = 0  
            WHERE  ekey.Line_Type = 'O'    
     
                                
      END TRY  
  
      BEGIN CATCH  
          SELECT error_number() AS Errornumber,  
                 error_severity() AS Errorseverity,  
                 error_state() AS Errorstate,  
                 error_procedure() AS Errorprocedure,  
                 error_line() AS Errorline,  
                 error_message() AS Errormessage;  
      END CATCH  
  END   