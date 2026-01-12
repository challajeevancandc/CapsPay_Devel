

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Original Author	  	: Unknown
-- Original Create date	: Unknown
-- Description: Pre Gtn Process  

-- Change History:
-- 01/20/2020 Mahender Muske : TKT-7854 Performance Optimization https://castandcrew.assembla.com/spaces/capspay-new/tickets/7854-pre-gtn-sp/details
-- =============================================

CREATE PROCEDURE [CapsPay].[usp_pre_gtn_by_invg]
@P_Invoice_Group_Id BIGINT,
														
                                                 @P_Is_Finalizing    BIT,
                                                 @P_User_Id          INT,
                                                 @P_Proc_Return_Code INT OUTPUT
AS
  BEGIN
  
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Bad_Rows INT = 0
      DECLARE @V_Tc_Count1 INT = 0
      DECLARE @V_Executive_Count INT = 0
      DECLARE @V_Is_Executive INT = 0
      DECLARE @V_Message VARCHAR(4000)
      DECLARE @V_Ig_Eor TINYINT=(SELECT DISTINCT
										   eor_id
									FROM   Capspay.Pr_Invoice_Group
									WHERE  invoice_group_id = @P_Invoice_Group_Id
										   AND is_deleted = 0);
	  DECLARE @V_Pay_Date DATE;
	  DECLARE @V_Is_Adjustment BIT=0;
	  SET @V_Is_Adjustment=ISNULL((SELECT CASE when count(*) >= 1 then 1 else NULL end
									FROM CapsPay.Ps_Pay_Sheet ps 
									JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
									JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
									WHERE ps.Invoice_Group_Id= @P_Invoice_Group_Id),0)
								 
      BEGIN TRY
          SET @P_Proc_Return_Code = 1;
		  SET @V_Pay_Date = (SELECT [Pay_Date] FROM CapsPay.Pr_Invoice_Group WHERE Invoice_Group_Id=@P_Invoice_Group_Id);


		DECLARE @emp_fed_id TABLE
		(Eor_Employee_W4_Fed_Id BIGINT,
		 Eor_Employee_Id BIGINT,
		 Effective_DATE DATE);

		INSERT INTO @emp_fed_id(Eor_Employee_W4_Fed_Id,Eor_Employee_Id, Effective_DATE)
		EXEC CapsPay.usp_eor_employee_w4_fed_details @P_Invoice_Group_Id,NULL,NULL,@V_Pay_Date;

          -- Delete Errors and Warnings From pr_Invoice message for this Invoice Group
          UPDATE inv_msgs
          SET    is_deleted = 1
          FROM   Capspay.Pr_Invoice_Messages inv_msgs
          WHERE  inv_msgs.invoice_group_id = @P_Invoice_Group_Id
                 AND inv_msgs.is_deleted = 0

            DROP TABLE IF EXISTS #tmp_gross_lines
					   
          
					CREATE TABLE #tmp_gross_lines
					(
						 [rownum] bigint NULL,
						 [timecard_header_id] bigint,
						 [timecard_gross_id] bigint NULL,
						 [Timecard_Expense_Id] bigint NULL,
						 [contract_id] int,
						 [union_local_id] int,
						 [project_location_id] int,
						 [occupation_id] int,
						 [schedule_occupation_id] int,
						 [occ_code] varchar(20) NULL,
						 [Work_Start_Date] date NULL,
						 [Work_End_Date] date NULL,
						 [work_state] varchar(20) NULL,
						 [tk1_val] varchar(20) NULL,
						 [pay_type] varchar(20) NULL,
						 [pay_amount] decimal(20, 6) NULL,
						 [hourly_scale_rate] decimal(20, 6),
						 [benefit_hourly_scale_rate] decimal(20, 6),
						 [is_compable] bit NULL,
						 [is_fringeable] bit NULL,
						 [geocode] varchar(40) NULL,
						 [pay_sheet_id] bigint,
						 [pay_type_id] int NULL,
						 [batch_id] bigint NULL,
						 [project_id] int NULL,
						 [eor_employee_id] int NULL,
						 [timecard_header_adjusted_from_id] bigint NULL,
						 [is_taxable] bit NULL,
						 [location_id] smallint,
						 [invoice_group_id] bigint,
						 [is_cfwt_exempt] int NULL,
						 [work_status] varchar(30) NULL,
						 [work_zone] varchar(20) NULL,
						 [is_on_prod] bit NULL,
						 [work_day_num] int NULL,
						 Employee_Type_Id INT,
						 Extras_Project_Type_Id INT NULL,
						 Contract_Type_Id INT NULL,
						 wc_group_id INT,
						 is_force_wc_on_res BIT,
						 Eor_Employee_Address_Res_Id INT,
						 country VARCHAR(20),
						 Wcomp_Type_Code VARCHAR(20),
						 Is_Wc_Setup_Misssing BIT,
						 ssn VARCHAR(20),
						 last_name VARCHAR(50),
						 first_name VARCHAR(50)

				)
	  
	 INSERT     INTO      #tmp_gross_lines					

	
     SELECT					0,																   
							tch.timecard_header_id,
                            tcg.timecard_gross_id,
                            NULL AS Timecard_Expense_Id,
                            cont.contract_id,
                            un.union_local_id,
                            proj_loc.project_location_id,
                            occ.occupation_id,
                            sched_occ.schedule_occupation_id,
                            sched_occ.occ_code,
                            ISNULL(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                            ISNULL(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                            tcg.work_state,
                            COALESCE(tcg.tk1_val, tcd.tk1_val, tch_tk.tk1_val) AS tk1_val,
                            tcg.pay_type,
                            tcg.g_gross AS pay_amount,
                            tcg.hourly_scale_rate,
                            tcg.benefit_hourly_scale_rate,
                            tcg.is_compable,
                            tcg.is_pensionable AS is_fringeable,
                            tcg.geocode,
                            ps.pay_sheet_id,
                            tcg.pay_type_id,
                            tch.batch_id,
                            pb.project_id,
                            tch.eor_employee_id,
                            tch.timecard_header_adjusted_from_id,
                            tcg.is_taxable,
                            loc.location_id,
                            ig.invoice_group_id,
					COALESCE(tcg.is_cfwt_exempt,tch.is_cfwt_exempt,0) AS is_cfwt_exempt,
							NULL,
							NULL,
							NULL,
							NULL,
							ps.Employee_Type_Id,
							proj.Extras_Project_Type_Id,
							proj.Contract_Type_Id,
							COALESCE(proj.Wc_Group_Id, cl.Wc_Group_Id) AS wc_group_id,
							cl.Is_Force_Wc_On_Res AS is_force_wc_on_res,
						    ps.Eor_Employee_Address_Res_Id,
						    loc.Country,
						    sched_occ.Wcomp_Type_Code,
						    1 AS Is_Wc_Setup_Misssing,
						    ps.Ssn,
						    ps.Last_Name,
						    ps.First_Name
            FROM            CapsPay.Pr_Invoice_Group ig
			INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0 AND ig.is_deleted = 0
			INNER JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
			INNER JOIN CapsPay.Cl_Project proj on proj.Project_Id=pb.Project_Id AND proj.is_deleted=0
			INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0 
			INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id AND tch.Is_Deleted=0
            INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                           AND tcd.is_deleted = 0
            INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.timecard_day_id = tcd.timecard_day_id
                                                             AND tcg.is_deleted = 0                                                           
            INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tcg.occupation_id
                                                         AND occ.is_deleted = 0
            INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                        AND sched_occ.is_deleted = 0
            INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tcg.project_location_id
                                                                    AND proj_loc.is_deleted = 0
            INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                       AND loc.is_deleted = 0
            INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tcg.contract_id
                                                        AND cont.is_deleted = 0
            INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tcg.union_local_id
                                                         AND un.is_deleted = 0          
            LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                    AND tch_tk.is_deleted = 0
            INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND ps.is_deleted = 0
            WHERE           tch.is_deleted = 0
                            AND ig.invoice_group_id = @P_Invoice_Group_Id
                          
						  --Expenses

	  INSERT     INTO      #tmp_gross_lines			
                          SELECT          0,
										  tch.timecard_header_id,
                                          NULL AS timecard_gross_id,
                                          tce.timecard_expense_id AS Timecard_Expense_Id,
                                          cont.contract_id,
                                          un.union_local_id,
                                          proj_loc.project_location_id,
                                          occ.occupation_id,
                                          sched_occ.schedule_occupation_id,
                                          sched_occ.occ_code,
                                          tce.expense_date AS Work_Start_Date,
                                          tce.expense_date AS Work_End_Date,
                                          loc.loc_state AS work_state,
                                          ISNULL(tce.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                          exp_def.am_pay_code AS Pay_type,
                                          tce.expense_amount AS pay_amount,
                                          0 AS hourly_scale_rate,
                                          0 AS benefit_hourly_scale_rate,
                                          tce.is_compable AS is_compable,
                                          tce.is_fringeable AS is_fringeable,
                                          loc.geocode,
                                          ps.pay_sheet_id,
                                          tce.pay_type_id,
                                          tch.batch_id,
                                          pb.project_id,
                                          tch.eor_employee_id,
                                          tch.timecard_header_adjusted_from_id,
                                          tce.is_taxable,
                                          loc.location_id,
                                          ig.invoice_group_id,
										  COALESCE(tch.is_cfwt_exempt,0) AS is_cfwt_exempt,
										  NULL,
									      NULL,
									      NULL,
									      NULL,
									      ps.Employee_Type_Id,
									      proj.Extras_Project_Type_Id,
									      proj.Contract_Type_Id,
										  COALESCE(proj.Wc_Group_Id, cl.Wc_Group_Id) AS wc_group_id,
									      cl.Is_Force_Wc_On_Res AS is_force_wc_on_res,
						                  ps.Eor_Employee_Address_Res_Id,
						                  loc.Country,
						                  sched_occ.Wcomp_Type_Code,
						                  1 AS Is_Wc_Setup_Misssing,
						                  ps.Ssn,
						                  ps.Last_Name,
						                  ps.First_Name
            FROM            CapsPay.Pr_Invoice_Group ig
			INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0 AND ig.is_deleted = 0
			INNER JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
			INNER JOIN CapsPay.Cl_Project proj on proj.Project_Id=pb.Project_Id AND proj.is_deleted=0
			INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0 
			INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id AND tch.Is_Deleted=0
            INNER JOIN      CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                      AND tce.is_deleted = 0
            INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
            INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                        AND sched_occ.is_deleted = 0
            INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
                                                                    AND proj_loc.is_deleted = 0
            INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                       AND loc.is_deleted = 0
            INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                        AND cont.is_deleted = 0
            INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                         AND un.is_deleted = 0
            INNER JOIN      Capspay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                     AND exp_def.is_deleted = 0
            LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                    AND tch_tk.is_deleted = 0
            INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND ps.is_deleted = 0
            WHERE           tch.is_deleted = 0
                            AND ig.invoice_group_id = @P_Invoice_Group_Id
                            AND ISNULL(tch.timecard_type_id, 0) != 5
             --Other Pay
	INSERT     INTO      #tmp_gross_lines	
                           SELECT          0,
										   tch.timecard_header_id,
                                           NULL AS timecard_gross_id,
                                           NULL AS Timecard_Expense_Id,
                                           cont.contract_id,
                                           un.union_local_id,
                                           proj_loc.project_location_id,
                                           occ.occupation_id,
                                           sched_occ.schedule_occupation_id,
                                           sched_occ.occ_code,
                                           tco.other_pay_date AS Work_Start_Date,
                                           tco.other_pay_date AS Work_End_Date,
                                           loc.loc_state AS work_state,
                                           ISNULL(tco.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                           other_pay_def.am_pay_code AS Pay_type,
                                           tco.other_pay_total_gross AS pay_amount,
                                           0 AS hourly_scale_rate,
                                           0 AS benefit_hourly_scale_rate,
                                           is_compable AS is_compable,
                                           is_fringeable is_fringeable,
                                           loc.geocode,
                                           ps.pay_sheet_id,
                                           tco.pay_type_id,
                                           tch.batch_id,
                                           pb.project_id,
                                           tch.eor_employee_id,
                                           tch.timecard_header_adjusted_from_id,
                                           tco.is_taxable,
                                           loc.location_id,
                                           ig.invoice_group_id,
										   COALESCE(tch.is_cfwt_exempt,0) AS is_cfwt_exempt,
                                           NULL,
									       NULL,
									       NULL,
									       NULL,
									       ps.Employee_Type_Id,
									       proj.Extras_Project_Type_Id,
									       proj.Contract_Type_Id,
										   COALESCE(proj.Wc_Group_Id, cl.Wc_Group_Id) AS wc_group_id,
									       cl.Is_Force_Wc_On_Res AS is_force_wc_on_res,
						                   ps.Eor_Employee_Address_Res_Id,
						                   loc.Country,
						                   sched_occ.Wcomp_Type_Code,
						                   1 AS Is_Wc_Setup_Misssing,
						                   ps.Ssn,
						                   ps.Last_Name,
						                   ps.First_Name
            FROM            CapsPay.Pr_Invoice_Group ig
			INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0 AND ig.is_deleted = 0
			INNER JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
			INNER JOIN CapsPay.Cl_Project proj on proj.Project_Id=pb.Project_Id AND proj.is_deleted=0
			INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0 
			INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id AND tch.Is_Deleted=0
          INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                      AND tco.is_deleted = 0
          INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
          INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                      AND sched_occ.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                  AND proj_loc.is_deleted = 0
          INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                     AND loc.is_deleted = 0
          INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                      AND cont.is_deleted = 0
          INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                       AND un.is_deleted = 0
          INNER JOIN      Capspay.As_Other_Pay_Definition other_pay_def ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                           AND other_pay_def.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                  AND tch_tk.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                     AND ps.is_deleted = 0
          WHERE           tch.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND ISNULL(tch.timecard_type_id, 0) != 5
																									  

           CREATE CLUSTERED INDEX Pk_#tmp_gross_lines
            ON #tmp_gross_lines(rownum)
	
		 CREATE INDEX Ix_#tmp_gross_lines_timecard_gross_id
            ON #tmp_gross_lines(timecard_gross_id)

          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines(timecard_header_id)
            INCLUDE (Work_zone, Work_day_num, Is_on_prod, Work_status, Work_start_date, Occ_code, Timecard_gross_id, Tk1_val, Pay_amount, Contract_id, Union_local_id, Schedule_occupation_id,
          Is_fringeable,
          Timecard_expense_id, Benefit_hourly_scale_rate, Hourly_scale_rate)

		  UPDATE tgl
		  SET tgl.rownum = tgl.newrownum
		  FROM (
		  SELECT rownum,ROW_NUMBER() OVER(ORDER BY t.timecard_header_id, t.timecard_gross_id, t.timecard_expense_id) as newrownum
		  FROM  #tmp_gross_lines t
		  LEFT OUTER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_gross_id = t.timecard_gross_id) tgl
		  WHERE tgl.rownum <> tgl.newrownum AND tgl.rownum IS NOT NULL


          CREATE INDEX Ix_#tmp_gross_lines_pay_amount
            ON #tmp_gross_lines(pay_amount)

          CREATE INDEX Ix_#tmp_gross_lines_schedule_occupation_id
            ON #tmp_gross_lines(schedule_occupation_id)

          CREATE INDEX Ix_#tmp_gross_lines_work_start_date
            ON #tmp_gross_lines(work_start_date)

          CREATE INDEX Ix_#tmp_gross_lines_work_end_date
            ON #tmp_gross_lines(work_end_date)

          CREATE INDEX Ix_#tmp_gross_lines_occupation_id
            ON #tmp_gross_lines(occupation_id)

          CREATE INDEX Ix_#tmp_gross_lines_is_fringeable
            ON #tmp_gross_lines(is_fringeable)

          CREATE INDEX Ix_#tmp_gross_lines_work_status
            ON #tmp_gross_lines(work_status)

          CREATE INDEX Ix_#tmp_gross_lines_contract_id
            ON #tmp_gross_lines(contract_id)

          /*Update denormalized columns on Pay Sheets
            Check for execute invoice    
            Check whether all employees has gross amount or not*/
          SELECT     TOP(1) @V_Tc_Count1 = COUNT(tcg.pay_sheet_id)
          FROM       #tmp_gross_lines tcg
          WHERE      tcg.invoice_group_id = @P_Invoice_Group_Id
          GROUP      BY
            tcg.pay_sheet_id
          HAVING
            SUM(tcg.pay_amount) >= 1

          -- Check whether any employees paid using non executive occupation or job title 
          SELECT     TOP(1) @V_Executive_Count = COUNT(sheet.pay_sheet_id)
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = ig.invoice_group_id
                                                   AND sheet.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tcg.timecard_header_id = tch.timecard_header_id
          INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                                 AND sched_occ.is_deleted = 0
                                                                 AND sched_occ.is_executive = 0
          WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP      BY
            sheet.pay_sheet_id,
            sched_occ.is_executive

          IF @V_Executive_Count IS NULL
            SET @V_Executive_Count = 0

          -- all employees in the invoice has executive occupations and all are paying more than 10000, then mark invoice group as EXECUTIVE invoice.
          IF @V_Executive_Count = 0
             AND @V_Tc_Count1 >= 1
            SET @V_Is_Executive = 1

          UPDATE Capspay.Pr_Invoice_Group
          SET    is_executive_pay = @V_Is_Executive
          WHERE  invoice_group_id = @P_Invoice_Group_Id

          IF OBJECT_ID('tempdb..#tmp_invg_paysheets_adjust_1') IS NOT NULL
            DROP TABLE #tmp_invg_paysheets_adjust_1 -- Ticket --2997 & 3117
          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     CASE
                       WHEN tcha.is_adjust_orig_geocode = 1 THEN
                         COALESCE(ig_adj_from.pay_date, ig.pay_date)
                       ELSE
                         ig.pay_date
                     END AS origAddressPayDate,
                     CASE
                       WHEN tcha.is_adjust_orig_fed_state_w4 = 1 THEN
                         COALESCE(ig_adj_from.pay_date, ig.pay_date)
                       ELSE
                         ig.pay_date
                     END AS origW4PayDate
          INTO       #tmp_invg_paysheets_adjust_1
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
                                                                   AND tch.timecard_header_adjusted_from_id IS NOT NULL
          INNER JOIN Capspay.Tc_Timecard_Header tch_adj_from ON tch.timecard_header_adjusted_from_id = tch_adj_from.timecard_header_id
                                                                AND tch_adj_from.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps_adj_from ON tch_adj_from.pay_sheet_id = ps_adj_from.pay_sheet_id
                                                         AND ps_adj_from.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig_adj_from ON ps_adj_from.invoice_group_id = ig_adj_from.invoice_group_id
                                                             AND ig_adj_from.is_sent_to_accounting = 1
                                                             AND ig_adj_from.is_deleted = 0

          IF OBJECT_ID('tempdb..#zz_invg_paysheets') IS NOT NULL
            DROP TABLE #zz_invg_paysheets
		;WITH empFedW4
		AS
		(SELECT          ps.eor_employee_id,
                                          MAX(emp_w4_fed.eor_employee_w4_fed_id) AS eor_employee_w4_fed_id,
                                          MAX(ISNULL(ps_adjust1.origw4paydate,ps.State_W4_Effective_Date)) AS origW4PayDate
                          FROM            Capspay.Ps_Pay_Sheet ps
                          LEFT OUTER JOIN #tmp_invg_paysheets_adjust_1 ps_adjust1 ON ps.pay_sheet_id = ps_adjust1.pay_sheet_id
                          INNER JOIN      Capspay.Eo_Eor_Employee_W4_Fed emp_w4_fed ON ps.eor_employee_id = emp_w4_fed.eor_employee_id
						  INNER JOIN @emp_fed_id fedid ON fedid.Eor_Employee_W4_Fed_Id = emp_w4_fed.Eor_Employee_W4_Fed_Id
                                                                                       AND ps.is_deleted = 0
                                                                                       AND emp_w4_fed.is_deleted = 0
																					   AND emp_w4_fed.Is_Latest=1
                          WHERE           ps.invoice_group_id = @P_Invoice_Group_Id
                                          AND COALESCE(ps_adjust1.origw4paydate, emp_w4_fed.effective_date) >= CAST(emp_w4_fed.effective_date AS DATE)
                          GROUP           BY
                           ps.eor_employee_id),
		 empRes
		 AS
		 (SELECT          ps.eor_employee_id,
                                          MAX(emp_addr.eor_employee_address_id) AS eor_employee_address_id,
                                          MAX(ps_adjust2.origaddresspaydate) AS origAddressPayDate
                          FROM            Capspay.Ps_Pay_Sheet ps
                          LEFT OUTER JOIN #tmp_invg_paysheets_adjust_1 ps_adjust2 ON ps.pay_sheet_id = ps_adjust2.pay_sheet_id
                          INNER JOIN      Capspay.Eo_Eor_Employee_Address emp_addr ON ps.eor_employee_id = emp_addr.eor_employee_id
                                                                                      AND ps.is_deleted = 0
                                                                                      AND emp_addr.is_deleted = 0
                                                                                      AND emp_addr.addr_type = 'P'
																					  AND emp_addr.Is_Latest=1
                          WHERE           ps.invoice_group_id = @P_Invoice_Group_Id
                                          AND COALESCE(ps_adjust2.origaddresspaydate, emp_addr.effective_date) >= CAST(emp_addr.effective_date AS DATE)
                          GROUP           BY
                           ps.eor_employee_id),
		 empMail
		 AS
		 (SELECT          ps.eor_employee_id,
                                          MAX(emp_addr.eor_employee_address_id) AS eor_employee_address_id
                          FROM            Capspay.Ps_Pay_Sheet ps
                          LEFT OUTER JOIN #tmp_invg_paysheets_adjust_1 ps_adjust3 ON ps.pay_sheet_id = ps_adjust3.pay_sheet_id
                          INNER JOIN      Capspay.Eo_Eor_Employee_Address emp_addr ON ps.eor_employee_id = emp_addr.eor_employee_id
                                                                                      AND ps.is_deleted = 0
                                                                                      AND emp_addr.is_deleted = 0
                                                                                      AND emp_addr.addr_type = 'M'
																					  AND emp_addr.Is_Latest=1
                          WHERE           ps.invoice_group_id = @P_Invoice_Group_Id and ISNULL(emp_addr.is_mailing_active,0)=1
                                          AND COALESCE(ps_adjust3.origaddresspaydate, emp_addr.effective_date) >= CAST(emp_addr.effective_date AS DATE)
                          GROUP           BY
                           ps.eor_employee_id)


          SELECT          ps.pay_sheet_id,
                          CASE
                            WHEN emp.employee_type_id = 2
                                 AND emp.eor_loan_out_corp_id IS NOT NULL THEN
                              CONCAT(COALESCE(loan_out_corp.corp_name, '**missing LOC name**'), ' /FSO ', emp_m.first_name, (CASE
                                                                                                                               WHEN COALESCE(emp_m.middle_initial, '') <> '' THEN
                                                                                                                                 CONCAT(' ', emp_m.middle_initial)
                                                                                                                               ELSE
                                                                                                                                 ''
                                                                                                                             END), ' ', emp_m.last_name)
                            ELSE
                              CONCAT(emp_m.first_name, (CASE
   WHEN COALESCE(emp_m.middle_initial, '') <> '' THEN
                                                            CONCAT(' ', emp_m.middle_initial)
                                                          ELSE
                                                            ''
                                                        END), ' ', emp_m.last_name)
                          END AS payee,
                          emp.employee_type_id,
                          ISNULL(IIF(projemp.Is_Pay_To_Agent=1,1,NULL), emp.Is_Pay_To_Agent) AS Is_Pay_To_Agent,
                          emp_m.ssn,
                          emp_m.first_name,
                          emp_m.last_name,
                          emp_m.middle_initial,
                          IIF(projemp.Is_Pay_To_Agent = 1, projemp.Agent_Id, emp.Agent_Id) AS Agent_Id,
                          emp.eor_loan_out_corp_id,
						  ISNULL(ps.pay_frequency,  COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '')) AS pay_frequency,
                          w4.eor_employee_w4_fed_id,
                          w4.origw4paydate,
                          res.eor_employee_address_id AS eor_employee_address_res_id,
                          res.origaddresspaydate,
                          mail.eor_employee_address_id AS eor_employee_address_mail_id,
                          emp.check_memo
          INTO            #zz_invg_paysheets
          FROM            Capspay.Ps_Pay_Sheet ps
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                         AND ps.is_deleted = 0
                                                         AND ps.invoice_group_id = @P_Invoice_Group_Id
		  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                       AND tch.is_deleted = 0
		  INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id AND pb.is_deleted = 0
		  INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id AND proj.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                  AND emp_m.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp loan_out_corp ON emp.eor_loan_out_corp_id = loan_out_corp.eor_loan_out_corp_id
                                                                        AND loan_out_corp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Ax_Agent agent ON agent.agent_id = emp.agent_id
                                                    AND agent.is_deleted = 0
          LEFT OUTER JOIN empFedW4 w4 ON ps.eor_employee_id = w4.eor_employee_id
          LEFT OUTER JOIN empRes res ON ps.eor_employee_id = res.eor_employee_id
          LEFT OUTER JOIN empMail mail ON ps.eor_employee_id = mail.eor_employee_id
		   INNER JOIN CapsPay.Em_Project_Employee projemp
                ON projemp.Project_Employee_Id = tch.Project_Employee_Id
                   AND projemp.Is_Deleted = 0
          WHERE           ps.invoice_group_id = @P_Invoice_Group_Id

          --update denormalized columns
          UPDATE ps2
          SET    payee = x1.payee,
                 employee_type_id = x1.employee_type_id,
                 is_pay_to_agent = x1.is_pay_to_agent,
                 ssn = x1.ssn,
                 first_name = x1.first_name,
                 last_name = x1.last_name,
                 middle_initial = x1.middle_initial,
                 agent_id = x1.agent_id,
                 eor_loan_out_corp_id = x1.eor_loan_out_corp_id,
                 pay_frequency = x1.pay_frequency,
                 eor_employee_w4_fed_id = x1.eor_employee_w4_fed_id,
                 check_memo = x1.check_memo,
                 eor_employee_address_res_id = COALESCE(x1.eor_employee_address_res_id, ps2.eor_employee_address_res_id),
                 state_w4_effective_date = CASE WHEN @V_Is_Adjustment=0 THEN ps2.State_W4_Effective_Date
				 ELSE CASE
                                             WHEN @V_Is_Adjustment=1 AND x1.origw4paydate < ps2.pay_date THEN
                                               x1.origw4paydate
                                             ELSE
                                               NULL
                                           END END,
                 eor_employee_address_mail_id = COALESCE(x1.eor_employee_address_mail_id, ps2.eor_employee_address_mail_id)
/* OLD CODE
          FROM   Capspay.Ps_Pay_Sheet ps2,
                 #zz_invg_paysheets x1
          WHERE  ps2.pay_sheet_id = x1.pay_sheet_id
*/
          FROM   Capspay.Ps_Pay_Sheet ps2
          INNER JOIN  #zz_invg_paysheets x1
          ON ps2.pay_sheet_id = x1.pay_sheet_id
		  WHERE ps2.Invoice_Group_Id=@P_Invoice_Group_Id

          IF OBJECT_ID('tempdb..#tmp_invg_paysheets_adjust_1') IS NOT NULL
            DROP TABLE #tmp_invg_paysheets_adjust_1

          IF OBJECT_ID('tempdb..#zz_invg_paysheets') IS NOT NULL
            DROP TABLE #zz_invg_paysheets;

          IF OBJECT_ID('tempdb..#tmp_adj_garns') IS NOT NULL
            DROP TABLE #tmp_adj_garns;

          /* Adjustment inside "Week" Window (or no longer a Minor or Force MTF Refund) - START								-- Ticket --2389 - PS 6/2/2014
             OK to write negative CapsPay.Ps_DeductionS for Garnishments and MTFs*/
          SELECT          DISTINCT
                          sel.pay_sheet_id,
                          pd.eor_employee_garnishment_id,
                          pd.eor_employee_minor_trust_fund_id,
                          pd.deduction_date,
                          pd.amount amount,
                          pd.ps_deduction_id,
                          pd.calc_by,
                          pd.amount_calculated_on AS calculated_on
          INTO            #tmp_adj_garns
          FROM            Capspay.Ps_Deduction pd
          INNER JOIN      (SELECT     DISTINCT
                                      ps.invoice_group_id,
                                      ig.pay_date AS adj_pay_date,
                                      igold.pay_date AS orig_pay_date,
                                      ps.pay_sheet_id,
                                      emp_m.birth_date,
                                      CASE
                                        WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'D' THEN
                                          tch_old.work_period_d
                                        WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'W' THEN
                                          tch_old.work_period_w
                                        WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'BW' THEN
                                          tch_old.work_period_bw
                                        WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'SM' THEN
                                          tch_old.work_period_sm
                                        WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'M' THEN
                                          tch_old.work_period_m
                                        WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'Q' THEN
                                          tch_old.work_period_q
                                        WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'SA' THEN
                                          tch_old.work_period_sa
                                        WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'A' THEN
                                          tch_old.work_period_a
                                        ELSE
                                          tch_old.work_period_w
                                      END AS work_period,
                                      tcha.is_force_mtf_refund AS is_force_mtf_refund,-- CR --2773 --PS 6/18/2014
                                      tch_old.pay_sheet_id AS pay_sheet_id_old
                           FROM       Capspay.Tc_Timecard_Header tch
                           INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                    AND tcha.is_deleted = 0
                           INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                 AND ps.is_deleted = 0
                           INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                                     AND ig.is_deleted = 0
						   INNER JOIN Capspay.Cl_Project proj ON proj.project_id = ig.project_id AND proj.is_deleted = 0
 
                           INNER JOIN Capspay.Tc_Timecard_Header tch_old ON tch_old.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                                            AND tch_old.is_deleted = 0
                           INNER JOIN Capspay.Ps_Pay_Sheet ps_old ON tch_old.pay_sheet_id = ps_old.pay_sheet_id
                                                                     AND ps_old.is_deleted = 0
                           INNER JOIN Capspay.Pr_Invoice_Group igold ON ps_old.invoice_group_id = igold.invoice_group_id
                                                                        AND igold.is_deleted = 0
                           INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                                     AND emp.is_deleted = 0
                           INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                              AND emp_m.is_deleted = 0
                           WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                      AND tch.is_deleted = 0
                                      AND tcha.is_negative_adjustment = 1
                                      AND tcha.is_check_reissue = 0) sel ON sel.pay_sheet_id_old = pd.pay_sheet_id -- AND sel.idPay_Card_Old = pd.idPay_Card_Void
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund mtf ON pd.eor_employee_minor_trust_fund_id = mtf.eor_employee_minor_trust_fund_id
          LEFT OUTER JOIN Capspay.Su_Minor_Trust wlookup ON mtf.state = wlookup.state
          LEFT OUTER JOIN Capspay.Ps_Deduction psdnew ON sel.pay_sheet_id = psdnew.pay_sheet_id
                                                         AND (pd.eor_employee_garnishment_id = psdnew.eor_employee_garnishment_id
                                                               OR pd.eor_employee_minor_trust_fund_id = psdnew.eor_employee_minor_trust_fund_id)
                                                         AND psdnew.is_deleted = 0
   WHERE           pd.is_deleted = 0
                          AND (pd.eor_employee_minor_trust_fund_id IS NOT NULL)
                          AND ((DATEDIFF(DAY, sel.adj_pay_date, sel.orig_pay_date) >= 0
                                AND DATEDIFF(DAY, sel.adj_pay_date, sel.orig_pay_date) <= 6
                                AND DATEPART(Dw, sel.adj_pay_date) >= DATEPART(Dw, sel.orig_pay_date)
                                AND DATEDIFF(DAY, CONVERT(DATE, GETDATE()), sel.orig_pay_date) >= 0
                                AND DATEDIFF(DAY, CONVERT(DATE, GETDATE()), sel.orig_pay_date) <= 6
                                AND DATEPART(Dw, GETDATE()) >= DATEPART(Dw, sel.orig_pay_date))
                                OR (pd.eor_employee_minor_trust_fund_id IS NOT NULL
                                    AND (DATEADD(YEAR, COALESCE(wlookup.cutoff_age, 18), sel.birth_date) <= sel.adj_pay_date
                                          -- For MTF always create negative row if Employee is at or over the cut-off age (usually 18)
                                          OR sel.is_force_mtf_refund = 1))) -- or MTF Refund is being Forced			-- CR --2773 --PS 6/18/2014
                          AND psdnew.ps_deduction_id IS NULL

          INSERT INTO Capspay.Ps_Deduction
                      (pay_sheet_id,
                       eor_employee_garnishment_id,
                       eor_employee_minor_trust_fund_id,
                       deduction_date,
                       amount,
                       calc_by,
                       amount_calculated_on,
                       is_not_taken,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT pay_sheet_id,
                 eor_employee_garnishment_id,
                 eor_employee_minor_trust_fund_id,
                 deduction_date,
                 SUM(amount) * -1 AS amount,
                 calc_by,
                 SUM(calculated_on) * -1 AS calculated_on,
                 0 AS is_not_taken,
                 0 AS Deleted,
                 0 AS update_count,
                 GETDATE() AS create_datetime,
                 GETDATE() AS update_datetime,
                 @P_User_Id AS update_user
          FROM   #tmp_adj_garns
          GROUP  BY
            pay_sheet_id,
            eor_employee_garnishment_id,
            eor_employee_minor_trust_fund_id,
            deduction_date,
            calc_by

          -- consolidate all error message and insert into temp table.

          DECLARE @tmp_invalid_timecards TABLE
            (
               invoice_group_id   BIGINT,
               batch_id           BIGINT,
               timecard_header_id BIGINT,
               eor_employee_id    BIGINT,
               process_type       VARCHAR(10),
               severity           VARCHAR(2),
               err_message        VARCHAR(255)
            )
DROP TABLE IF EXISTS #tmp_canada_deductions
          SELECT     Emp_m.ssn,
                     emp.eor_employee_id,
                     Emp_m.first_name,
                     Emp_m.last_name,
                     invoice_group_id,
                     tcg.timecard_header_id,
                     SUM(tcg.pay_amount) AS gross,
                     SUM(IIF(ded_type.deduction_type = 'CANADA', tc_ded.amount, 0)) AS ded_amount,
                     tcg.is_cfwt_exempt
          INTO       #tmp_canada_deductions
          FROM       #tmp_gross_lines tcg
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tcg.eor_employee_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
          INNER JOIN Capspay.Su_Location loc ON loc.location_id = tcg.location_id
                                                AND loc.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                             AND tc_ded.is_deleted = 0
          LEFT JOIN  Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                           AND ded_type.Is_Active = 1
														   AND ded_type.is_deleted = 0
          WHERE      loc.country = 'CA'
                     AND tcg.is_taxable = 1
          GROUP      BY
            Emp_m.ssn,
            emp.eor_employee_id,
            Emp_m.first_name,
            Emp_m.last_name,
            invoice_group_id,
            tcg.timecard_header_id,
            tcg.is_cfwt_exempt

			    
          --missing canada taxes
        /*  INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT     DISTINCT
                     NULL AS Invoice_id,
                     NULL AS Invoice_sheet_id,
                     'GTN' AS Message_type,
                     'Employee -' + ssn + ' - ' + first_name + ' '
                     + last_name
                     + ' should have Canada deductions.' AS [Message],
                     0 AS Deleted,
                     GETDATE() AS Created_on,
                     @P_User_Id AS Created_by,
                     invoice_group_id,
                     'E' AS Severity
          FROM       #tmp_canada_deductions canada_ded
          INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = canada_ded.eor_employee_id
          WHERE      ISNULL(gross, 0) > 0
                     AND ISNULL(emp.employee_type_id, 0) <> 2
                     AND ISNULL(ded_amount, 0) = 0
                     AND ISNULL(is_cfwt_exempt, 0) = 0
				*/

          --incorrect locations
          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT     DISTINCT
                     NULL AS Invoice_id,
                     NULL AS Invoice_sheet_id,
                     'GTN' AS Message_type,
                     'Timecard -' + CONVERT(VARCHAR(200),tcg.Timecard_Header_Id) + ' work state in gross does not match with location setup' AS [Message],
                     0 AS Deleted,
                     GETDATE() AS Created_on,
                     @P_User_Id AS Created_by,
                     invoice_group_id,
                     'E' AS Severity
          FROM       #tmp_gross_lines tcg
          INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id = tcg.Location_Id AND loc.Is_Deleted=0
          WHERE      ISNULL(tcg.Work_State,'')!=ISNULL(loc.Loc_State,'')
		  AND loc.Country='US'

--------Project_type 'EXTRAS' and Extras_Project_Type_Id  is null display error message


 INSERT INTO CapsPay.Pr_Invoice_Messages
(
    Invoice_Id,
    Invoice_Sheet_Id,
    Message_Type,
    MESSAGE,
    Is_Deleted,
    Created_On,
    Created_By,
    Invoice_Group_Id,
    Severity
)
SELECT DISTINCT
       NULL AS Invoice_id,
       NULL AS Invoice_sheet_id,
       'GTN' AS Message_type,
       '"Extras Project Type is not selected for this project", please contact system support',
       0 AS Deleted,
       GETDATE() AS Created_on,
       @P_User_Id AS Created_by,
       @P_Invoice_Group_Id,
       'E' AS Severity
FROM   #tmp_gross_lines tcg
WHERE ISNULL(tcg.Extras_Project_Type_Id ,0)=0
      AND tcg.Contract_Type_Id=7
	 
   INSERT INTO CapsPay.Pr_Invoice_Messages
(
    Invoice_Id,
    Invoice_Sheet_Id,
    Message_Type,
    Message,
    Is_Deleted,
    Created_On,
    Created_By,
    Invoice_Group_Id,
    Severity
)
SELECT DISTINCT NULL AS Invoice_id,
       NULL AS Invoice_sheet_id,
       'GTN' AS Message_type,
       'This Employee has  Work location ''HI'', please contact system support',
       0 AS Deleted,
       GETDATE() AS Created_on,
       @P_User_Id AS Created_by,
       @P_Invoice_Group_Id,
       'W' AS Severity
WHERE EXISTS(SELECT 1 FROM #tmp_gross_lines tcg
WHERE tcg.work_state = 'HI' AND tcg.Employee_Type_Id=1)

  INSERT INTO CapsPay.Pr_Invoice_Messages
(
    Invoice_Id,
    Invoice_Sheet_Id,
    Message_Type,
    Message,
    Is_Deleted,
    Created_On,
    Created_By,
    Invoice_Group_Id,
    Severity
)
SELECT DISTINCT
       NULL AS Invoice_id,
       NULL AS Invoice_sheet_id,
       'GTN' AS Message_type,
       'This Employee has Work location ''HI'' and Resident state ''CA'', please contact system support',
       0 AS Deleted,
       GETDATE() AS Created_on,
       @P_User_Id AS Created_by,
       @P_Invoice_Group_Id,
       'W' AS Severity
	   
FROM #tmp_gross_lines tg
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON tg.pay_sheet_id = ps.Pay_Sheet_Id
           AND ps.Is_Deleted = 0
    LEFT JOIN CapsPay.Eo_Eor_Employee_Address eadd
        ON eadd.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id AND eadd.Is_Deleted=0
WHERE tg.work_state = 'HI'
      AND eadd.State = 'CA'
       AND tg.Employee_Type_Id=1;


	INSERT INTO CapsPay.Pr_Invoice_Messages (   Invoice_Id ,
										Invoice_Sheet_Id ,
										Message_Type , -- AS Process_Type,
										[Message] ,    -- AS compute_msg,
										Is_Deleted ,   -- AS Deleted,
										Created_On ,
										Created_By ,
										Invoice_Group_Id ,
										Severity
									)
     SELECT NULL AS Invoice_id ,
								   NULL AS Invoice_sheet_id ,
								   'GTN' AS Message_type ,
								CONCAT('xxx-xx-', RIGHT(empm.ssn, 4), ' ', empm.First_Name,' ', empm.Last_Name, ' : ',' Non-US Resident location.(',addr.Country,') SUI state not specified.' 
                      ) AS [Message]  ,
								   0 AS Deleted ,
								   GETDATE() AS Created_on ,
								   @P_User_Id AS Created_by ,
								   @P_Invoice_Group_Id as Invoice_Group_Id ,
								   'E' AS Severity
          FROM CapsPay.Pr_Invoice_Group AS ing
              JOIN CapsPay.Pr_Invoice AS Inv
                  ON Inv.Invoice_Group_Id = ing.Invoice_Group_Id
                     AND Inv.Is_Deleted = 0
              JOIN CapsPay.Pa_Batch AS pb
                  ON pb.Invoice_Id = Inv.Invoice_Id
                     AND pb.Is_Deleted = 0
              JOIN CapsPay.Cl_Project AS proj
                  ON proj.Project_Id = pb.Project_Id
                     AND proj.Is_Deleted = 0
              JOIN CapsPay.Cl_Client AS cl
                  ON cl.Client_Id = proj.Client_Id
                     AND cl.Is_Deleted = 0
              JOIN CapsPay.Tc_Timecard_Header AS tch
                  ON tch.Batch_Id = pb.Batch_Id
                     AND tch.Is_Deleted = 0
              JOIN CapsPay.Eo_Eor_Employee AS emp
                  ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                     AND emp.Is_Deleted = 0
              JOIN CapsPay.Eo_Eor_Employee_Master AS empm
                  ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                     AND empm.Is_Deleted = 0
              JOIN CapsPay.Eo_Eor_Employee_Address AS addr
                  ON addr.Eor_Employee_Id = emp.Eor_Employee_Id
                     AND addr.Is_Deleted = 0
                     AND addr.Addr_Type = 'P'
                     AND addr.Is_Latest = 1
                     AND ISNULL(addr.Country, '') != 'US'
              JOIN CapsPay.Eo_Eor_Employee_W4_Fed AS w4fed
                  ON w4fed.Eor_Employee_Id = emp.Eor_Employee_Id
                     AND w4fed.Is_Deleted = 0
                     AND w4fed.Is_Latest = 1
                     AND w4fed.Is_Current_W4_Federal = 1
          WHERE  (
                    ISNULL(w4fed.Is_Sui_Res_State, 0) =1
                    OR ISNULL(cl.Is_Force_Sui_On_Res, 0) =1
                )
				    AND   ISNULL(w4fed.Sui_State, '') = ''
				    AND   ing.Invoice_Group_Id = @P_Invoice_Group_Id;

          -- Check Invalid cc_prodco/cc_project
          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT     NULL AS Invoice_id,
                     NULL AS Invoice_sheet_id,
                     'GTN' AS Message_type,
                     CONCAT('Client/Project - ', cl.client_name + '/' + proj.proj_name, ' has invalid ccProd Co/ccProject. Please contact CAPS Setup Team') AS [Message],
                     0 AS Deleted,
                     GETDATE() AS Created_on,
                     @P_User_Id AS Created_by,
                     invoice_group_id,
                     'E' AS Severity
          FROM       Capspay.Pr_Invoice_Group invg
          INNER JOIN Capspay.Cl_Client cl ON cl.client_id = invg.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = invg.project_id
                                                AND proj.is_deleted = 0
          WHERE      (ISNULL(cl.cc_prodco, 0) = 0
                       OR ISNULL(proj.cc_project, 0) = 0)
                     AND invg.is_deleted = 0
                     AND invg.invoice_group_id = @P_Invoice_Group_Id

          ----Check Client Status
		  INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT     inv.Invoice_Id AS Invoice_id,
                     NULL AS Invoice_sheet_id,
                     'GTN' AS Message_type,
                     'Client is Inactive - Cannot complete the process' AS [Message],
                     0 AS Deleted,
                     GETDATE() AS Created_on,
                     @P_User_Id AS Created_by,
                     invoice_group_id,
                     'E' AS Severity
          FROM       Capspay.Pr_Invoice inv
          INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
		             AND pb.Is_Deleted=0
          INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
		                AND proj.Is_Deleted=0
          INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id
		            AND cl.Is_Deleted=0
          WHERE     inv.invoice_group_id = @P_Invoice_Group_Id 
                     AND inv.is_deleted = 0 AND cl.Is_Active=0

         	 INSERT INTO Capspay.Pr_Invoice_Messages  
           (invoice_id,  
                       invoice_sheet_id,  
                       message_type,
                       [message],  
                       is_deleted,  
                       created_on,  
                       created_by,  
                       invoice_group_id,  
                       severity)  
          SELECT    NULL AS invoice_id,  
                    NULL AS invoice_sheet_id,  
                    'GTN' AS message_type,  
                    'Cannot process invoice group, arrival date and time should be mandatory.' AS [Message], 
                    0 AS Deleted,  
                    GETDATE() AS created_on,  
                    @P_User_Id AS created_by,  
                    @P_invoice_group_id,  
                    'E' AS severity  
			WHERE  EXISTS ( 
							SELECT 1
							FROM    Capspay.Pr_Invoice inv
							JOIN	Capspay.Pa_Batch pb 
							ON		pb.Invoice_Id = inv.Invoice_Id
									AND pb.Is_Deleted=0
							WHERE   inv.invoice_group_id = @P_Invoice_Group_Id 
							AND		inv.is_deleted		 = 0 
							AND	(
									ISNULL(pb.Arrival_Time, '') = ''
									OR ISNULL(pb.Arrival_Date_Time, '') = ''
								)
							)
                      
			-- Multiple pay-frequencies
				--IF OBJECT_ID('tempdb..#tmp_multiple_pay_frequencies') IS NOT NULL
				--	DROP TABLE #tmp_multiple_pay_frequencies;

						INSERT INTO CapsPay.Pr_Invoice_Messages (   Invoice_Id ,
															Invoice_Sheet_Id ,
															Message_Type , -- AS Process_Type,
															[Message] ,    -- AS compute_msg,
															Is_Deleted ,   -- AS Deleted,
															Created_On ,
															Created_By ,
															Invoice_Group_Id ,
															Severity
														)
							SELECT NULL AS Invoice_id ,
								   NULL AS Invoice_sheet_id ,
								   'GTN' AS Message_type ,
								   CONCAT(
											 'SSN - ' ,
											 empm.Ssn + ' ' + empm.First_Name + ', ' + empm.Last_Name
											 + ' has multiple pay-frequencies in Invoice Group id # '
											 + CONVERT(VARCHAR(20), @P_Invoice_Group_Id)
										 ) AS [Message] ,
								   0 AS Deleted ,
								   GETDATE() AS Created_on ,
								   @P_User_Id AS Created_by ,
								   @P_Invoice_Group_Id as Invoice_Group_Id ,
								   'E' AS Severity
							FROM     CapsPay.Pa_Batch pb
					INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id
																AND tch.Is_Deleted = 0
					INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id
														AND proj.Is_Deleted = 0
					INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
															AND emp.Is_Deleted = 0
					INNER JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
					LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
					join capspay.pr_invoice inv on inv.invoice_id=pb.invoice_id and inv.is_deleted=0
		WHERE    inv.invoice_group_id=@P_Invoice_Group_Id
		AND pb.Is_Deleted=0 AND ISNULL(tcha.Is_Negative_Adjustment,0)=0
		GROUP BY empm.SSN ,
					empm.First_Name ,
					empm.Last_Name ,
					emp.Eor_Employee_Id
		HAVING   COUNT(DISTINCT
							COALESCE(IIF(ISNULL(tch.Pay_Freq, '') = '' ,
										NULL ,
										tch.Pay_Freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.Pay_Frequency)
						) > 1

          --canada taxes exempt
          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
       SELECT DISTINCT
                 NULL AS Invoice_id,
                 NULL AS Invoice_sheet_id,
                 'GTN' AS Message_type,
                 'Employee -' + ssn + ' - ' + first_name + ' '
                 + last_name
                 + ' is exempt from Canada taxes, please remove Canada deductions.";' AS [Message],
                 0 AS Deleted,
                 GETDATE() AS Created_on,
                 @P_User_Id AS Created_by,
                 invoice_group_id,
                 'E' AS Severity
           FROM   #tmp_canada_deductions canada
          WHERE  ISNULL(gross, 0) > 0
                 AND ISNULL(ded_amount, 0) > 0
                 AND ISNULL(is_cfwt_exempt, 0) = 1
				 AND NOT EXISTS(SELECT 1
                 FROM #tmp_gross_lines tcg
                 WHERE tcg.Timecard_Header_Id=canada.Timecard_Header_Id
                 AND tcg.is_cfwt_exempt=0)

          --#6486 Check for canada deductions in corporation timecard
          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT     NULL AS Invoice_id,
                     NULL AS Invoice_sheet_id,
                     'GTN' AS Message_type,
                     'There should be no Canada deductions in corporation timecard' AS [Message],
                     0 AS Deleted,
                     GETDATE() AS Created_on,
                     @P_User_Id AS Created_by,
                     @P_Invoice_Group_Id,
                     'E' AS Severity
          FROM       Capspay.Ps_Pay_Sheet ps
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                    AND ig.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                             AND tc_ded.is_deleted = 0
          INNER JOIN Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                           AND ded_type.Is_Active = 1
														   AND ded_type.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                    AND emp.is_deleted = 0
          WHERE      ded_type.deduction_class_id = 13
                     AND emp.employee_type_id = 2
                     AND ig.invoice_group_id = @P_Invoice_Group_Id

INSERT INTO CapsPay.Pr_Invoice_Messages
    (
        Invoice_Id,
        Invoice_Sheet_Id,
        Message_Type, -- AS Process_Type,
        [Message],    -- AS compute_msg,
        Is_Deleted,   -- AS Deleted,
        Created_On,
        Created_By,
        Invoice_Group_Id,
        Severity
    )
            SELECT
                    NULL               AS Invoice_id,
                    NULL               AS Invoice_sheet_id,
                    'GTN'              AS Message_type,
                    CONCAT(
                              'SSN - ',
                              empm.SSN + ' ' + empm.First_Name + ', ' + empm.Last_Name + '  Registration expired - Reverify.'
                          )            AS [Message],
                    0                  AS Deleted,
                    GETDATE()          AS Created_on,
                    @P_User_Id         AS Created_by,
                    @P_Invoice_Group_Id,
                    'E'  AS Severity
            FROM
                    #tmp_gross_lines                   t
                JOIN
                    CapsPay.Eo_Eor_Employee            ee
                        ON ee.Eor_Employee_Id = t.Eor_Employee_Id
                           AND ee.Is_Deleted = 0
                JOIN
                    CapsPay.Eo_Eor_Loan_Out_Corp       AS eeloc
                        ON eeloc.Eor_Loan_Out_Corp_Id = ee.Eor_Loan_Out_Corp_Id
                           AND eeloc.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Eo_Eor_Loan_Out_Corp_State AS eelocs
                        ON eelocs.Eor_Loan_Out_Corp_Id = eeloc.Eor_Loan_Out_Corp_Id
                           AND eelocs.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Eo_Eor_Employee_Master     empm
                        ON empm.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
                           AND empm.Is_Deleted = 0
            WHERE
                    eelocs.Status = 'ACT'
                    AND eelocs.Verification_Expiry_Date < t.Work_Start_Date
                    AND ISNULL(t.work_state, '') = ISNULL(eelocs.State, '')
            GROUP BY
                    empm.SSN,
                    empm.First_Name,
                    empm.Last_Name,
                    ee.eor_employee_id;

          IF EXISTS (SELECT 1
                     FROM   Capspay.Pr_Invoice_Messages
                     WHERE  invoice_group_id = @P_Invoice_Group_Id
                            AND is_deleted = 0
                            AND ([message] = 'There should be no Canada deductions in corporation timecard'))
            BEGIN
                SET @V_Bad_Rows=1

                GOTO Bad_rows
            END

          SELECT @V_Bad_Rows = COUNT(invoice_group_id)
          FROM   @tmp_invalid_timecards
          WHERE  process_type = 'GTN'
                 AND severity = 'E'

          IF @V_Bad_Rows > 0
            BEGIN
                SET @P_Proc_Return_Code = -1
                SET @V_Message = 'Pre GTN Validation Error.';

				UPDATE CapsPay.Pr_Invoice_Group
				SET Is_Finalized=0,Finalized_Date=NULL
				WHERE Invoice_Group_Id=@P_Invoice_Group_Id
				AND Is_Finalized=1;

                RETURN
            END

          -- Employee with payroll after Adjustment started
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'E',
                     CONCAT(' has had payroll (Inv. Grp. - ', ig_oth.invoice_group_id,
                     ') since this Adjustment was processed, Unconsolidate the Invoice Group, and re-run Pre-Invoicing when the other payroll has been completed')
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                              AND tcha.is_deleted = 0
                                                                   AND ISNULL(tcha.is_negative_adjustment, 0) = 1
                                                                   AND tch.timecard_header_adjusted_from_id IS NOT NULL
                                                                   AND tch.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps_oth ON ps.eor_employee_id = ps_oth.eor_employee_id
                                                    AND ps.invoice_group_id != ps_oth.invoice_group_id
                                                    AND ps_oth.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig_oth ON ps_oth.invoice_group_id = ig_oth.invoice_group_id
                                                        AND ig_oth.is_finalized = 1
                                                        AND (ig_oth.finalized_date > ig.created_on
                                                              OR ig_oth.is_sent_to_accounting = 0
                                                              OR (ig_oth.is_sent_to_accounting = 1
                                                                  AND ig_oth.updated_on > ig.created_on))
                                                        AND ig_oth.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND @P_Is_Finalizing = 1
          GROUP      BY
            emp.eor_employee_id,
            ig_oth.invoice_group_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          /*Check for Adjustments inside the "Weekly Window" that have Garnishments and/or MTFs 
          but don't have negative CapsPay.Ps_Deductions (should be very rare) - -- Ticket --2389 - PS 6/3/2014*/
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          ' has a Garnishment and/or MTF that is inside the Weekly Window without a corresponding refund, Unconsolidate the Invoice Group and re-run Pre-Invoicing'
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                                  AND (tc_ded.eor_employee_garnishment_id IS NOT NULL
                                                                        OR tc_ded.eor_employee_minor_trust_fund_id IS NOT NULL)
                                                                  AND tc_ded.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
        AND ISNULL(tcha.is_negative_adjustment, 0) = 1
                                                                        AND tch.timecard_header_adjusted_from_id IS NOT NULL
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch_old ON tch.timecard_header_adjusted_from_id = tch_old.timecard_header_id
                                                                AND tch.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps_old ON tch_old.pay_sheet_id = ps_old.pay_sheet_id
                                                         AND ps_old.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig_old ON ps_old.invoice_group_id = ig_old.invoice_group_id
                                                             AND ig_old.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND tc_ded.timecard_deduction_id IS NOT NULL
                          AND DATEDIFF(DAY, ig.pay_date, ig_old.pay_date) >= 0
                          AND DATEDIFF(DAY, ig.pay_date, ig_old.pay_date) <= 6
                          AND DATEPART(Dw, ig.pay_date) >= DATEPART(Dw, ig_old.pay_date)
                          AND DATEDIFF(DAY, CONVERT(DATE, GETDATE()), ig_old.pay_date) >= 0
                          AND DATEDIFF(DAY, CONVERT(DATE, GETDATE()), ig_old.pay_date) <= 6
                          AND DATEPART(Dw, GETDATE()) >= DATEPART(Dw, ig_old.pay_date)
          GROUP           BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for bad US Permanent Resident Address
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          ' when Permanent Resident address is in the US it must be valid according to Symmetry (geo-coded) - The most common error is a bad Zip code'
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
        INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.employee_type_id != 2
                                                         AND emp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address paddr ON emp.eor_employee_id = paddr.eor_employee_id
                                                                   AND paddr.addr_type = 'P'
                                                                   AND paddr.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND (paddr.eor_employee_address_id IS NULL
                                OR (paddr.eor_employee_address_id = (SELECT TOP(1) eor_employee_address_id
                                                                     FROM   Capspay.Eo_Eor_Employee_Address t2
                                                                     WHERE  t2.eor_employee_id = emp.eor_employee_id
                                                                            AND t2.addr_type = 'P'
                                                                            AND t2.is_deleted = 0
                                                                            AND CONVERT(DATE, t2.effective_date) <= @V_Pay_Date
                                                                     ORDER  BY
                                                                      t2.effective_date DESC)
                                    AND paddr.country = 'US'
                                    AND paddr.addr_geocode <= ' '))
          GROUP           BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for eor-employees in other running IGs
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'E',
                     CONCAT(' - is in another invoice group (', MAX(psdup.invoice_group_id), ') which is running - please rerun when this is finished')
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
                                             AND ig.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN(SELECT     ps2.eor_employee_id,
                                ing2.client_id,
                                ing2.eor_id,
                                ing2.invoice_group_id
                     FROM       Capspay.Pr_Invoice_Group ing2
                     INNER JOIN Capspay.Ps_Pay_Sheet ps2 ON ing2.invoice_group_id = ps2.invoice_group_id
                                                            AND ing2.invoice_group_id != @P_Invoice_Group_Id
                                                            AND ps2.is_deleted = 0
                                                            AND ing2.is_deleted = 0
                                                            AND ing2.status = 'Running') psdup ON psdup.eor_id = ig.eor_id --AND psdup.client_id = ig.client_id
                                                AND psdup.eor_id = @V_Ig_Eor
                                                                                                  AND psdup.eor_employee_id = ps.eor_employee_id
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                     AND ig.is_executive_pay = 0
          GROUP      BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for eor-employees in other finalized IG without checks printed (Non COD Clients)
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'E',
                     CONCAT(' - is in another invoice group (', MAX(psdup.invoice_group_id), ') which is finalized but checks are not printed.  This can cause YTD problems')
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND ig.is_executive_pay = 0
                                             AND cl.is_deleted = 0
                                             AND ig.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN (SELECT     ps2.eor_employee_id,
                                 ing2.client_id,
                                 ing2.eor_id,
                                 ing2.invoice_group_id
                      FROM       Capspay.Pr_Invoice_Group ing2
                      INNER JOIN Capspay.Ps_Pay_Sheet ps2 ON ing2.invoice_group_id = ps2.invoice_group_id
                                                             AND ing2.invoice_group_id != @P_Invoice_Group_Id
                                                             AND @P_Is_Finalizing = 1
                                                             AND ps2.is_deleted = 0
                                                             AND ing2.is_deleted = 0
                                                             AND ing2.is_finalized = 1
                                                             AND ing2.is_checks_printed = 0) psdup ON psdup.eor_id = ig.eor_id
                                                                                                      AND psdup.eor_id = @V_Ig_Eor
                                                                                                      AND psdup.eor_employee_id = ps.eor_employee_id
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                     AND @P_Is_Finalizing = 1
          GROUP      BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

      /* Check for eor-employees in other finalized IG without checks printed (COD Clients)
       2990 - PS 7/2/2014 Warning for COD Clients, Error for all other Clients*/
      /*      INSERT INTO @tmp_invalid_timecards
                        (invoice_group_id,
                         batch_id,
                         timecard_header_id,
                         eor_employee_id,
                         process_type,
                         severity,
                         err_message)
            SELECT     ig.invoice_group_id,
                       0,
                       tch.timecard_header_id,
                       emp.eor_employee_id,
                       'GTN',
                       'W',
                       CONCAT(' - is in another invoice group (', MAX(psdup.invoice_group_id), ') which is finalized but checks are not printed.  This can cause YTD problems')
            FROM       Capspay.Pr_Invoice_Group ig
            INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                               AND ig.is_executive_pay = 0
                                               AND cl.is_deleted = 0
                                               AND ig.invoice_group_id = @P_Invoice_Group_Id
            INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                  AND ps.is_deleted = 0
            INNER JOIN (SELECT     ps2.eor_employee_id,
                                   ing2.client_id,
                                   ing2.eor_id,
                                   ing2.invoice_group_id
                        FROM       Capspay.Pr_Invoice_Group ing2
                        INNER JOIN Capspay.Ps_Pay_Sheet ps2 ON ing2.invoice_group_id = ps2.invoice_group_id
                                                               AND ing2.invoice_group_id != @P_Invoice_Group_Id
                                                               AND @P_Is_Finalizing = 1
                                                               AND ps2.is_deleted = 0
                                                               AND ing2.is_deleted = 0
                                                               AND ing2.is_finalized = 1
                                                               AND ing2.is_checks_printed = 0) psdup ON psdup.client_id = ig.client_id
                                                                                                        AND psdup.eor_id = @V_Ig_Eor
                                                                                                        AND psdup.eor_employee_id = ps.eor_employee_id
            INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                             AND inv.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
                                                         AND tch.timecard_header_adjusted_from_id IS NULL
            INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                              AND pb.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                  AND proj.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                      AND @V_Ig_Eor = emp.eor_id
            WHERE      ig.is_deleted = 0
                       AND ig.invoice_group_id = @P_Invoice_Group_Id
                       AND @P_Is_Finalizing = 1
            GROUP      BY
              emp.eor_employee_id,
              ig.invoice_group_id,
              tch.timecard_header_id
      */
          -- Check for bad IRS Levy
		 
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'W',
                     ' has an IRS Levy with a zero exempt amount'
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Garnishment gar ON emp.eor_employee_id = gar.eor_employee_id
		  AND (ISNULL(gar.Pay_Cycle,'')='' OR gar.Pay_Cycle=COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, proj.pay_frequency),
                                   emp.pay_frequency,''
                               ))
          AND COALESCE((CASE
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, proj.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'W' THEN
                       COALESCE(gar.Pay_Period_Weekly_Exempt_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, proj.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'BW' THEN
                       COALESCE(gar.Pay_Period_Bi_Weekly_Exempt_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, proj.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'SM' THEN
                       COALESCE(gar.Pay_Period_Semi_Monthly_Exempt_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, proj.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'M' THEN
                       COALESCE(gar.Pay_Period_Monthly_Exempt_Amount, 0)
                   WHEN COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, proj.pay_frequency),
                                   emp.pay_frequency,''
                               ) = 'A' THEN
                       COALESCE(gar.Pay_Period_Annual_Exempt_Amount, 0)
                   ELSE
                       COALESCE(gar.Pay_Period_Exempt_Amt, 0) END),0) = 0
                                                                AND COALESCE(gar.effective_date, '2000-01-01') <= @V_Pay_Date
                                                                AND COALESCE(gar.expiry_date, '2099-01-01') >= @V_Pay_Date
                                                                AND gar.is_active = 1
                                                                AND gar.is_deleted = 0
          INNER JOIN Capspay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = gar.garnishment_type_id
                                                              AND garn_type.is_deleted = 0
                                                              AND garn_type.garnishment_type = 'IRS_LEVY'
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
					 AND COALESCE(
                                   IIF(ISNULL(tch.pay_freq, '') = '', NULL, tch.pay_freq),
                                   IIF(tch.timecard_type_id = 5, NULL, proj.pay_frequency),
                                   emp.pay_frequency,''
                               ) NOT IN ('D','Q','SA')
          GROUP      BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id;

          -- Check for no assigned Fringe
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          ' does not have an assigned Fringe'
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                  AND tcg.is_fringeable = 1
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                                AND occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Work_Status ws ON tcg.work_status = ws.work_status_desc
                                                       AND proj.contract_type_id = ws.contract_type_id
                                                       AND (tcg.union_local_id = ws.union_local_id
                                                             OR ws.union_local_id = 0)
                                                       AND ws.is_deleted = 0
          INNER JOIN      Capspay.Hg_Contract hc ON tcg.contract_id = hc.contract_id
                                                    AND hc.is_deleted = 0
          INNER JOIN      Capspay.Ax_Union_Local ul ON tcg.union_local_id = ul.union_local_id
                                                       AND ul.is_non_union = 0
                                                       AND ul.is_deleted = 0
          INNER JOIN      Capspay.Hg_Union_Contract uc ON tcg.contract_id = uc.contract_id
                                                          AND ul.union_local_id = uc.union_local_id
                                                          AND uc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Fr_Fringe_Rule_Assignment fra ON tcg.contract_id = fra.contract_id
                                                                   AND (fra.union_contract_id = uc.union_contract_id
                                                                         OR fra.union_contract_id IS NULL)
                                                                   AND (fra.schedule_id = occ.schedule_id
                                                                         OR fra.schedule_id IS NULL)
                                                                   AND (fra.schedule_occupation_id = tcg.schedule_occupation_id
                                                                         OR fra.schedule_occupation_id IS NULL)
                                                                   AND (fra.project_category_id = proj.project_category_id
                                                                         OR fra.project_category_id IS NULL)
                                                                   AND (fra.project_special_rule_id = proj.project_special_rule_id
                                                                         OR fra.project_special_rule_id IS NULL)
                                                                   AND (fra.budget_type_id = proj.budget_type_id
                                                                         OR fra.budget_type_id IS NULL)
                                                                   AND fra.work_zone IN(tcg.work_zone, '')
                                                                   AND fra.is_prod IN(tcg.is_on_prod, '')
                                                                   AND COALESCE(fra.day_type, '') IN(COALESCE(ws.work_status, tcg.work_status), '')
                                                                   AND COALESCE(fra.work_status_desc, '') IN(COALESCE(ws.work_status_desc, '*' + tcg.work_status), '')
                                                                   AND fra.day_number IN(tcg.work_day_num, '')
                                                                   AND ((Fra.day_of_week IN (CONVERT(VARCHAR(10),Datepart(WEEKDAY, Tcg.work_start_date)), '' ) AND fra.Day_Of_Week NOT IN ('MF','SS'))
																   OR  (fra.day_of_week ='MF' AND DATENAME(WEEKDAY, Tcg.work_start_date) IN ('Monday','Tuesday','Wednesday','Thursday','Friday'))
															       OR  (fra.day_of_week ='SS' AND DATENAME(WEEKDAY, Tcg.work_start_date) IN ('Saturday','Sunday')))
                                                                   AND fra.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP           BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id
          HAVING
            MAX(COALESCE(fra.fr_fringe_rule_assignment_id, 0)) = 0;

          -- Check for no assigned Fringe
          WITH Fringe_rate_amt(timecard_header_id, fringe_rate, fringe_amount)
               AS (SELECT tcg.timecard_header_id,
                          tcf.fringe_rate,
                          SUM(tcf.fringe_amount) AS Fringe_Amount
                   FROM   #tmp_gross_lines tcg
                   JOIN   Capspay.Tc_Fringe tcf ON tcg.timecard_header_id = tcf.timecard_header_id
                   GROUP  BY
                    tcg.timecard_header_id,
                    tcf.fringe_rate)

          -- Check for Fringes that require a Scale Rate, but none defined
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          @P_Invoice_Group_Id,
                          0,
                          tcg.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          CONCAT(' has a Fringe(s) that requires a Scale Rate ', MAX(fr.fringe_code), '-', COALESCE(MAX(fl.overhead_type), ''))
          FROM            #tmp_gross_lines tcg
          INNER JOIN      Capspay.Cl_Project proj ON tcg.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON tcg.eor_employee_id = emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                                AND occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Work_Status ws ON tcg.work_status = ws.work_status_desc
                                                       AND proj.contract_type_id = ws.contract_type_id
                                                       AND (tcg.union_local_id = ws.union_local_id
                                                             OR ws.union_local_id = 0)
                                                       AND ws.is_deleted = 0
          INNER JOIN      Capspay.Ax_Union_Local ul ON tcg.union_local_id = ul.union_local_id
                                                       AND ul.is_non_union = 0
          INNER JOIN      Capspay.Hg_Union_Contract uc ON tcg.contract_id = uc.contract_id
                                                          AND ul.union_local_id = uc.union_local_id
          INNER JOIN      Capspay.Fr_Fringe_Rule_Assignment fra ON tcg.contract_id = fra.contract_id
                                                                   AND (fra.union_contract_id = uc.union_contract_id
                                                                         OR fra.union_contract_id IS NULL)
                                                                   AND (fra.schedule_id = occ.schedule_id
                                                                         OR fra.schedule_id IS NULL)
                                                                   AND (fra.schedule_occupation_id = tcg.schedule_occupation_id
                                                                         OR fra.schedule_occupation_id IS NULL)
                                                                   AND (fra.project_category_id = proj.project_category_id
                                                                         OR fra.project_category_id IS NULL)
                                                                   AND (fra.project_special_rule_id = proj.project_special_rule_id
                                                                         OR fra.project_special_rule_id IS NULL)
                                                                   AND (fra.budget_type_id = proj.budget_type_id
                                                                         OR fra.budget_type_id IS NULL)
                                                                   AND fra.work_zone IN(tcg.work_zone, '')
                                                                   AND fra.is_prod IN(tcg.is_on_prod, '')
                                                                   AND COALESCE(fra.day_type, '') IN(COALESCE(ws.work_status, tcg.work_status), '')
                                                                   AND COALESCE(fra.work_status_desc, '') IN(COALESCE(ws.work_status_desc, '*' + tcg.work_status), '')
                                                                   AND fra.day_number IN(tcg.work_day_num, '')
                                                                   AND ((Fra.day_of_week IN ( CONVERT(VARCHAR(10),Datepart(WEEKDAY, Tcg.work_start_date)), '' ) AND fra.Day_Of_Week NOT IN ('MF','SS'))
																   OR  (fra.day_of_week ='MF' AND DATENAME(WEEKDAY, Tcg.work_start_date) IN ('Monday','Tuesday','Wednesday','Thursday','Friday'))
																   OR  (fra.day_of_week ='SS' AND DATENAME(WEEKDAY, Tcg.work_start_date) IN ('Saturday','Sunday')))
                                                                   AND fra.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Rule fr ON fr.fr_fringe_rule_id = fra.fr_fringe_rule_id
                                                       AND fr.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Line fl ON fr.fr_fringe_rule_id = fl.fr_fringe_rule_id
                                                       AND fl.is_deleted = 0 
          INNER JOIN      Capspay.Fr_Fringe_Line_Detail frd ON fl.fr_fringe_line_id = frd.fr_fringe_line_id
                                                               AND frd.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Type ft ON fl.fr_fringe_type_id = ft.fr_fringe_type_id
                                                       AND ft.is_deleted = 0
          INNER JOIN      Capspay.Hg_Scale_Rate sr ON sr.schedule_occupation_id = tcg.schedule_occupation_id
                                                      AND sr.is_deleted = 0
          WHERE           tcg.is_fringeable = 1
                          AND tcg.timecard_header_adjusted_from_id IS NULL
                          AND COALESCE(tcg.benefit_hourly_scale_rate, 0) = 0
                          AND COALESCE(tcg.hourly_scale_rate, 0) = 0
                          AND (frd.multiplier_code = 'SCHWG'
                                OR frd.multiplier_code = 'STSCHWG'
                                OR frd.multiplier_code = '1XSCHWG'
                                OR frd.multiplier_code = 'SCPTM')
                          AND COALESCE(sr.benefit_hourly_scale_rate, 0) = 0
                          AND COALESCE(sr.hourly_scale_rate, 0) = 0
                          AND tcg.timecard_expense_id IS NULL -- Exclude Expenses 
                          AND frd.fr_fringe_line_detail_id = (SELECT TOP(1) uc.fr_fringe_line_detail_id
                                                              FROM   Capspay.Fr_Fringe_Line_Detail uc
                                                              WHERE  uc.fr_fringe_line_id = fl.fr_fringe_line_id
                                                                     AND uc.is_deleted = 0
                                                                     AND uc.effective_date <= tcg.work_start_date
                                                              ORDER  BY
                                                               uc.effective_date DESC)
                          AND (sr.scale_rate_id = (SELECT          TOP(1) scale_rate_id
                                                   FROM            Capspay.Hg_Scale_Rate dr
                                                   LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = dr.contract_type_id
                                                   WHERE           dr.schedule_occupation_id = tcg.schedule_occupation_id
                                                                   AND (dr.contract_type_id = proj.contract_type_id
                                                                         OR dr.contract_type_id IS NULL)
                                                                   AND tcg.work_start_date >= dr.effective_date
                                                                   AND dr.is_deleted = 0
                                                   ORDER           BY
                                                    COALESCE(cont_type.contract_type, '') DESC,
                                                    dr.effective_date DESC))
          GROUP           BY
            emp.eor_employee_id,
            tcg.timecard_header_id

          -- Check for Expired Fringe rows
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          @P_Invoice_Group_Id,
                          0,
       tcg.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          CONCAT(' has expired Fringe ', fr.fringe_code, '-', fl.pay_type_code)
          FROM            #tmp_gross_lines tcg
          INNER JOIN      Capspay.Cl_Project proj ON tcg.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON tcg.eor_employee_id = emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                                AND occ.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Work_Status ws ON tcg.work_status = ws.work_status_desc
                                                       AND proj.contract_type_id = ws.contract_type_id
                                                       AND (tcg.union_local_id = ws.union_local_id
                                                             OR ws.union_local_id = 0)
                                                       AND ws.is_deleted = 0
          INNER JOIN      Capspay.Hg_Contract hc ON tcg.contract_id = hc.contract_id
                                                    AND hc.is_deleted = 0
          INNER JOIN      Capspay.Ax_Union_Local ul ON tcg.union_local_id = ul.union_local_id
                                                       AND ul.is_non_union = 0
          INNER JOIN      Capspay.Hg_Union_Contract uc ON tcg.contract_id = uc.contract_id
                                                          AND ul.union_local_id = uc.union_local_id
          INNER JOIN      Capspay.Fr_Fringe_Rule_Assignment fra ON tcg.contract_id = fra.contract_id
                                                                   AND (fra.union_contract_id = uc.union_contract_id
                                                                         OR fra.union_contract_id IS NULL)
                                                                   AND (fra.schedule_id = occ.schedule_id
                                                                         OR fra.schedule_id IS NULL)
                                                                   AND (fra.schedule_occupation_id = tcg.schedule_occupation_id
                                                                         OR fra.schedule_occupation_id IS NULL)
                                                                   AND (fra.project_category_id = proj.project_category_id
                                                                         OR fra.project_category_id IS NULL)
                                                                   AND (fra.project_special_rule_id = proj.project_special_rule_id
                                                                         OR fra.project_special_rule_id IS NULL)
                                                                   AND (fra.budget_type_id = proj.budget_type_id
                                                                         OR fra.budget_type_id IS NULL)
                                                                   AND fra.work_zone IN(tcg.work_zone, '')
                                                                   AND fra.is_prod IN(tcg.is_on_prod, '')
                                                                   AND COALESCE(fra.day_type, '') IN(COALESCE(ws.work_status, tcg.work_status), '')
                                                                   AND COALESCE(fra.work_status_desc, '') IN(COALESCE(ws.work_status_desc, '*' + tcg.work_status), '')
 AND fra.day_number IN(tcg.work_day_num, '')
                                                                   AND ((Fra.day_of_week IN ( CONVERT(VARCHAR(10),Datepart(WEEKDAY, Tcg.work_start_date)), '' ) AND fra.Day_Of_Week NOT IN ('MF','SS'))
																   OR  (fra.day_of_week ='MF' AND DATENAME(WEEKDAY, Tcg.work_start_date) IN ('Monday','Tuesday','Wednesday','Thursday','Friday'))
																   OR  (fra.day_of_week ='SS' AND DATENAME(WEEKDAY, Tcg.work_start_date) IN ('Saturday','Sunday')))
                                                                   AND fra.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Rule fr ON fr.fr_fringe_rule_id = fra.fr_fringe_rule_id
                                                       AND fr.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Line fl ON fr.fr_fringe_rule_id = fl.fr_fringe_rule_id
                                                       AND fl.is_deleted = 0 
          INNER JOIN      Capspay.Fr_Fringe_Line_Detail frd ON fl.fr_fringe_line_id = frd.fr_fringe_line_id
                                                               AND tcg.work_end_date > COALESCE(frd.expiry_date, '2099-12-31')
                                                               AND frd.is_deleted = 0
          INNER JOIN      Capspay.Fr_Fringe_Type ft ON fl.fr_fringe_type_id = ft.fr_fringe_type_id
                                                       AND ft.is_deleted = 0
          WHERE           tcg.is_fringeable = 1
                          AND tcg.timecard_header_adjusted_from_id IS NULL
                          AND frd.fr_fringe_line_detail_id = (SELECT TOP(1) uc.fr_fringe_line_detail_id
                                                              FROM   Capspay.Fr_Fringe_Line_Detail uc
                                                              WHERE  uc.fr_fringe_line_id = fl.fr_fringe_line_id
                                                                     AND uc.is_deleted = 0
                                                                     AND uc.effective_date <= tcg.work_start_date
                                                              ORDER  BY
                                                               uc.effective_date DESC)
                          AND frd.fr_fringe_line_detail_id = (SELECT TOP(1) uc.fr_fringe_line_detail_id
                                                              FROM   Capspay.Fr_Fringe_Line_Detail uc
                                                              WHERE  uc.fr_fringe_line_id = fl.fr_fringe_line_id
                                                                     AND uc.is_deleted = 0
                                                                     AND COALESCE(uc.expiry_date, '2099-12-31') < tcg.work_end_date
                                                              ORDER  BY
                                                               uc.expiry_date DESC)
                          AND COALESCE(frd.expiry_date, '2099-12-31') < tcg.work_end_date
          GROUP           BY
            emp.eor_employee_id,
            tcg.timecard_header_id,
            fl.fr_fringe_line_id,
            fr.fringe_code,
            fl.pay_type_code

						
				DROP TABLE IF EXISTS #tmp_Wc_sui_state

                CREATE TABLE #tmp_Wc_sui_state
                  (
                     eor_employee_id INT,
                     sui_state       VARCHAR(10),
					 Is_Specify_Sui_State BIT  
                  );
			  INSERT INTO #tmp_Wc_sui_state
                SELECT     DISTINCT
                           w4fed.eor_employee_id,
                           w4fed.sui_state,
						   w4fed.Is_Specify_Sui_State

                FROM       Capspay.Eo_Eor_Employee_W4_Fed w4fed
                INNER JOIN (SELECT     w4fed.eor_employee_id,
                                       MAX(w4fed.effective_date) AS w4fed_effective_date
                            FROM       #tmp_gross_lines tcg
                            INNER JOIN Capspay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tch.is_deleted = 0
                            INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                            INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Ps.eor_employee_id
                                                                      AND Emp.is_deleted = 0
                            INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON Emp.eor_employee_id = Emp_addr.eor_employee_id
                                                                                   AND Emp_addr.eor_employee_address_id = Ps.eor_employee_address_res_id
                                                                                   AND Emp_addr.is_deleted = 0
                            INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4fed ON w4fed.eor_employee_w4_fed_id = ps.eor_employee_w4_fed_id
                                                                               AND w4fed.is_deleted = 0
                            WHERE      isnull(emp_addr.country, '') != 'USA'
									   AND ISNULL(w4fed.Sui_State,'')!=''
									   --AND w4fed.Is_Sui_Res_State=1
									   AND w4fed.Is_Specify_Sui_State=1
 

                            GROUP      BY
                             w4fed.eor_employee_id) AS max_w4fed ON max_w4fed.eor_employee_id = w4fed.eor_employee_id
                                                                    AND w4fed.is_deleted = 0
                                                                    AND max_w4fed.w4fed_effective_date = w4fed.effective_date;     


		       UPDATE
							tcg
						SET
							tcg.Is_Wc_Setup_Misssing = 0
						FROM
							#tmp_gross_lines tcg
						WHERE
							(ISNULL(tcg.wc_group_id, 0) = 0 OR ISNULL(is_compable,0)=0 )

						UPDATE
								tcg
						SET
								tcg.Is_Wc_Setup_Misssing = 0
						FROM
								#tmp_gross_lines                tcg
							INNER JOIN
								CapsPay.Eo_Eor_Employee_Address emp_addr
									ON tcg.eor_employee_id = emp_addr.Eor_Employee_Id
									   AND emp_addr.Eor_Employee_Address_Id = tcg.Eor_Employee_Address_Res_Id
									   AND emp_addr.Is_Deleted = 0
							INNER JOIN
								CapsPay.Cf_Wc_Group             wcg
									ON wcg.Wc_Group_Id = tcg.wc_group_id
									   AND wcg.Is_Exclude_Corp = 0
									   AND wcg.Is_Active = 1
									   AND wcg.Is_Deleted = 0
							INNER JOIN
								CapsPay.Cf_Wc_State             wcstate
									ON wcg.Wc_Group_Id = wcstate.Wc_Group_Id
									   --AND tcg.Work_State = wcstate.State
									   AND wcstate.Is_Deleted = 0
									   AND COALESCE(wcstate.Is_Employee_Workers_Comp, 0) = 0
							INNER JOIN
								CapsPay.Cf_Wc_Code              wccode
									ON wccode.Wc_Code_Id = wcstate.Wc_Code_Id
									   AND wccode.Is_Deleted = 0
							INNER JOIN
								CapsPay.Ax_Work_Comp_Def        wcdef
									ON tcg.Contract_Type_Id = wcdef.Contract_Type_Id
									   AND tcg.Wcomp_Type_Code = wcdef.Work_Comp_Type
									   AND wcdef.Is_Deleted = 0
							INNER JOIN
								CapsPay.Ax_Work_Comp_Mapping    wcmap
									ON wcmap.Am_Wcomp_Code = CONCAT(wccode.Wc_Code, ISNULL(wcstate.sub_wc_code, ''))
									   AND wcdef.Ax_Work_Comp_Def_Id = wcmap.Ax_Work_Comp_Def_Id
									   --AND tcg.Work_State = wcmap.State
									   AND wcmap.Is_Deleted = 0
							LEFT JOIN
								#tmp_Wc_sui_state               sui_state
									ON sui_state.eor_employee_id = tcg.eor_employee_id
						WHERE
								tcg.is_compable = 1
								--AND tcg.Employee_Type_Id != 2
								AND tcg.Is_Wc_Setup_Misssing = 1
								AND wcstate.State =CASE
                                                                          WHEN tcg.work_state = 'WA' THEN
                                                                            'WA' -- Can't opt out or in of WA
                                                                          WHEN tcg.is_force_wc_on_res = 1
                                                                               AND COALESCE(sui_state.Is_Specify_Sui_State, 0) = 1
                                                                               AND sui_state.sui_state != 'WA' THEN
                                                                            sui_state.sui_state
                                                                          WHEN tcg.is_force_wc_on_res = 1
                                                                               AND emp_addr.country = 'US'
                                                                               AND emp_addr.State != 'WA' THEN
                                                                            emp_addr.State
                                                                          WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                               AND COALESCE(sui_state.Is_Specify_Sui_State, 0) = 1
                                                                               AND sui_state.sui_state!= 'WA' THEN
                                                                            sui_state.sui_state
                                                                          WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                               AND emp_addr.country = 'US'
                                                                               AND emp_addr.State != 'WA' THEN
                                                                           emp_addr.State
                                                                          WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                               AND emp_addr.country != 'US' THEN
                                                                            'XX'
                                                                          /*if work state doesn't exist in tax states, check with resident state*/
                                                                          WHEN not exists(Select 1 From CapsPay.Pr_Tax_States
                                      where state_code=tcg.work_state) THEN
                                                                            emp_addr.State
                                                                          ELSE
                                                                            tcg.work_state
                                                                        END							

						INSERT INTO @tmp_invalid_timecards
							(
								invoice_group_id,
								batch_id,
								timecard_header_id,
								eor_employee_id,
								process_type,
								severity,
								err_message
							)
									SELECT DISTINCT
											@P_Invoice_Group_Id,
											0,
											0,
											tcg.eor_employee_id,
											'GTN',
											'E',
											CONCAT(
													  ' Workers compensation rate setup is missing for this state ',												

									CASE
                                                                          WHEN tcg.work_state = 'WA' THEN
                                                                            'WA' -- Can't opt out or in of WA
                                                                          WHEN tcg.is_force_wc_on_res = 1
                                                                               AND COALESCE(sui_state.Is_Specify_Sui_State, 0) = 1
                                                                               AND sui_state.sui_state != 'WA' THEN
                                                                            sui_state.sui_state
                                                                          WHEN tcg.is_force_wc_on_res = 1
                                                                               AND emp_addr.country = 'US'
                                                                               AND emp_addr.State != 'WA' THEN
                                                                            emp_addr.State
                                                                          WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                               AND COALESCE(sui_state.Is_Specify_Sui_State, 0) = 1
                                                                               AND sui_state.sui_state!= 'WA' THEN
                                                                            sui_state.sui_state
                                                                          WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                               AND emp_addr.country = 'US'
                                                                               AND emp_addr.State != 'WA' THEN
                                                                           emp_addr.State
                                                                          WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                               AND emp_addr.country != 'US' THEN
                                                                            'XX'
                                                                          /*if work state doesn't exist in tax states, check with resident state*/
                                                                          WHEN not exists(Select 1 From CapsPay.Pr_Tax_States
                                      where state_code=tcg.work_state) THEN
                                                                            emp_addr.State
                                                                          ELSE
                                                                            tcg.work_state
                                                                        END	

												  )
									FROM
											#tmp_gross_lines                tcg
										INNER JOIN
											CapsPay.Eo_Eor_Employee_Address emp_addr
												ON tcg.eor_employee_id = emp_addr.Eor_Employee_Id
												   AND emp_addr.Eor_Employee_Address_Id = tcg.Eor_Employee_Address_Res_Id
												   AND emp_addr.Is_Deleted = 0
										LEFT JOIN
											#tmp_Wc_sui_state               sui_state
												ON sui_state.eor_employee_id = tcg.eor_employee_id
									WHERE
											tcg.Is_Wc_Setup_Misssing = 1;


          -- Check Workers Comp for each Employee's WC Code / State 
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          DISTINCT
                          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          CASE
                            WHEN (cl.is_force_wc_on_res = 1
                                   OR COALESCE(tcg.geocode, '') <= ' ')
                                 AND paddr.country != 'US'
                                 AND COALESCE(w4fed.is_specify_sui_state, 0) = 0
                                 AND COALESCE(defst.state_code, '') < ' ' THEN
                              ' specify SUI State is not set up'
                            WHEN wcmap.state IS NULL THEN
                              CONCAT( ' does not have a valid WC Mapping for ', COALESCE(occ.wcomp_type_code, 'null'),
                              ' (' + COALESCE(wccode.wc_code, 'null')
                              + ') in State ',
                              COALESCE(st.state_code, 'null'), ' on ',
                                                              COALESCE(tcg.work_start_date, pb.work_start_date, 'null'))
                            WHEN wcg.wc_group_id IS NOT NULL
                                 AND wcg.is_active = 0 THEN
                              CONCAT(' is not Active for ', COALESCE(occ.wcomp_type_code, 'null'), ' (', COALESCE(wccode.wc_code, 'null'), ') in State ',
                              COALESCE(st.state_code, 'null'), ' on ',
                                                                COALESCE(tcg.work_start_date, pb.work_start_date, 'null'))
                            WHEN wcg.wc_group_id IS NULL THEN
                              CONCAT(' does not have a valid/active WC Group for ', COALESCE(occ.wcomp_type_code, 'null'), ' (',
                              COALESCE(wccode.wc_code, 'null'),
                              ') in State ',
                                                                  COALESCE(st.state_code, 'null'), ' on ', COALESCE(tcg.work_start_date, pb.work_start_date, 'null'))
                            ELSE
                              CONCAT(' does not have a valid/effective WC Rate on ', COALESCE(tcg.work_start_date, pb.work_start_date, 'null'), ' for ',
                                     COALESCE(occ.wcomp_type_code, 'null'), ' (' + COALESCE(wccode.wc_code, 'null'), ') in State ', COALESCE(st.state_code, 'null'))
                          END
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
                                                     AND ig.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                                                        AND (tch.timecard_header_adjusted_from_id IS NULL
                                                                              OR tcha.is_adjust_billing = 1)
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                  AND tcg.is_compable = 1
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                     AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Address paddr ON emp.eor_employee_id = paddr.eor_employee_id
                                                                   AND paddr.is_deleted = 0
                                                                   AND paddr.eor_employee_address_id = ps.eor_employee_address_res_id
          INNER JOIN      Capspay.Aa_Employee_Type etype ON emp.employee_type_id = etype.employee_type_id
                                                            AND etype.is_deleted = 0
          INNER JOIN      Capspay.Su_Lookup lkup ON lkup.lookup_name = 'OVERSEAS_EMPLOYEE_DEFAULT_RESIDENT_GEOCODE'
                                                    AND lkup.is_deleted = 0
          INNER JOIN      Capspay.Pr_Tax_States defst ON defst.state_num = SUBSTRING(lkup.value, 1, 2)
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4fed ON ps.eor_employee_id = w4fed.eor_employee_id
                                                                  AND w4fed.is_deleted = 0
                                                                  AND w4fed.eor_employee_w4_fed_id = ps.eor_employee_w4_fed_id
          LEFT OUTER JOIN Capspay.Pr_Tax_States st ON st.state_code = CASE
                                                                        WHEN cl.is_force_wc_on_res = 1
                                                                             AND paddr.country = 'US'
                                                                             AND COALESCE(w4fed.is_specify_sui_state, 0) = 1 THEN
                                                                          w4fed.sui_state
                                                                        WHEN cl.is_force_wc_on_res = 1
                                                                             AND paddr.country = 'US'
                                                                             AND COALESCE(w4fed.is_specify_sui_state, 0) = 0 THEN
                                                                          paddr.state
                                                                        WHEN cl.is_force_wc_on_res = 1
                                                                             AND paddr.country != 'US'
                                                                             AND COALESCE(w4fed.is_specify_sui_state, 0) = 0 THEN
                                                                          defst.state_code
                                                                        WHEN (cl.is_force_wc_on_res = 1
                                                                               OR COALESCE(tcg.geocode, '') <= ' ')
                                                                             AND paddr.country != 'US'
                                                                             AND COALESCE(w4fed.is_specify_sui_state, 0) = 1 THEN
                                                                          w4fed.sui_state
                                                                        WHEN COALESCE(tcg.geocode, '') <= ' '
                                                                             AND paddr.country = 'US' THEN
                                                                          paddr.state
                                                                        ELSE
                                                                          tcg.work_state
                                                                      END
          INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                                AND occ.is_deleted = 0
LEFT OUTER JOIN Capspay.Ax_Work_Comp_Def wcdef ON proj.contract_type_id = wcdef.contract_type_id
                                                            AND occ.wcomp_type_code = wcdef.work_comp_type
                                                            AND wcdef.is_deleted = 0
          LEFT OUTER JOIN Capspay.Ax_Work_Comp_Mapping wcmap ON st.state_code = wcmap.state
                                                                AND wcdef.ax_work_comp_def_id = wcmap.ax_work_comp_def_id
                                                                AND wcmap.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cf_Wc_Group wcg ON COALESCE(proj.wc_group_id, cl.wc_group_id) = wcg.wc_group_id
                                                     AND (etype.employee_type != 'CORP'
                                                           OR wcg.is_exclude_corp = 0)
                                                     AND wcg.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cf_Wc_State wcstate ON wcg.wc_group_id = wcstate.wc_group_id
                                                         AND st.state_code = wcstate.state
                                                         --AND wccode.wc_code_id = wcstate.wc_code_id
                                                         AND COALESCE(wcstate.effective_date, '2099-12-31') <= COALESCE(tcg.work_start_date, pb.work_start_date)
                                                         AND wcstate.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cf_Wc_Code wccode ON --wcmap.wc_code_id = wccode.wc_code_id
          wcmap.am_wcomp_code = CONCAT(wccode.wc_code, ISNULL(wcstate.sub_wc_code, ''))
          AND wccode.is_deleted = 0
          WHERE           ig.is_sent_to_accounting = 0
                          AND tcg.work_state != 'WA' -- Don't raise errors for WA work, WAII will be calculated instead  
                          AND COALESCE(wcstate.rate, 0.00) > 0.00
                          AND ig.is_deleted = 0
                          AND (wcdef.work_comp_type IS NULL
                                OR wcmap.ax_work_comp_def_id IS NULL
                                OR wcg.wc_group_id IS NULL
                                OR wcstate.wc_group_id IS NULL
                                OR ((cl.is_force_wc_on_res = 1
                                      OR COALESCE(tcg.geocode, '') <= ' ')
                                    AND paddr.country != 'US'
                                    AND COALESCE(w4fed.is_specify_sui_state, 0) = 0
                                    AND st.state_code IS NULL))

          -- Check Cost Code values 
		  DROP TABLE IF EXISTS #tbl_cc
          CREATE TABLE #tbl_cc
            (
               id            INT IDENTITY PRIMARY KEY,
               cost_group_id INT,
               tk1_val       VARCHAR(20),
               eor_id        INT
            )

          CREATE INDEX Ix_cost_group_id_tbl_cc
            ON #tbl_cc(cost_group_id)

          CREATE INDEX Ix_tk1_val_tbl_cc
            ON #tbl_cc(tk1_val)

          CREATE INDEX Ix_eor_id_tbl_cc
            ON #tbl_cc(eor_id)

          INSERT INTO #tbl_cc
          SELECT     DISTINCT
                     cgd.cost_group_id,
                     cc.tk1_val,
                     cc.eor_id
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                             AND cl.cost_group_id IS NOT NULL
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Cc_Cost_Group_Detail cgd ON cgd.cost_group_id = COALESCE(proj.cost_group_id, cl.cost_group_id)
          INNER JOIN Capspay.Cc_Cost_Code cc ON cgd.cost_code_id = cc.cost_code_id
                                                AND cc.eor_id = cl.eor_id
                                                AND cc.is_deleted = 0
                                                AND cgd.is_deleted = 0
          WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                     AND ig.is_deleted = 0

          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          ps.eor_employee_id,
                          'GTN',
                          'E',
                          CONCAT('Batch ', MAX(pb.batch_id), ' has an invalid cost code value ', ISNULL(MAX(COALESCE(tcga.tk1_val, tcg.tk1_val)), 'null'), ' on ', MAX(tcg.work_start_date))
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                            AND ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
                                                  AND cl.cost_group_id IS NOT NULL
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                            AND cl_type.is_deleted = 0
          INNER JOIN      Capspay.Su_Tracking_Key_Set tkset ON ISNULL(proj.tracking_key_set_id, cl.tracking_key_set_id) = tkset.tracking_key_set_id
                                                               AND tkset.is_deleted = 0
                                                               AND tkset.set_name != 'None'
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                  AND tcg.pay_amount > 0
          LEFT JOIN       CapsPay.tc_timecard_gross_Alloc tcga ON tcga.timecard_gross_id = tcg.timecard_gross_id
                                                                  AND tcga.is_deleted = 0
          LEFT OUTER JOIN #tbl_cc cc ON cc.cost_group_id = ISNULL(proj.cost_group_id, cl.cost_group_id)
                                        AND (cc.tk1_val = COALESCE(tcga.tk1_val, tcg.tk1_val)
                                              OR (tcg.tk1_val <= ' '
                                                  AND tkset.is_tk1_req = 0)
                                              OR (cl_type.client_type = 'COMMERCIAL'
                                                  AND RIGHT('0000000000' + cc.tk1_val, 10) = RIGHT('0000000000' + tcg.tk1_val, 10)))
                                        AND cc.eor_id = cl.eor_id
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND cc.tk1_val IS NULL
                          AND (tcg.tk1_val > ' '
                                OR tkset.is_tk1_req = 1)
                          AND ps.ssn IS NOT NULL
          GROUP           BY
            ps.eor_employee_id,
            tcg.work_start_date,
            tcg.tk1_val,
            ig.invoice_group_id,
            tch.timecard_header_id

          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT          NULL AS Invoice_id,
                          NULL AS Invoice_sheet_id,
                          'GTN' AS Message_type,
                          CONCAT('Batch ', pb.batch_id, ' has a Fee with an invalid cost code value ', bb.tk1_val) AS [Message],
                          0 AS Deleted,
                          GETDATE() AS Created_on,
                          @P_User_Id AS Created_by,
                          @P_Invoice_Group_Id,
                          'E' AS Severity
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.cost_group_id IS NOT NULL
                                                  --AND cl.is_use_show_maint = 0 -- Temp. code to exclude Kodak 
                                                  AND cl.is_deleted = 0
                                                  AND ig.invoice_group_id = @P_Invoice_Group_Id
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                            AND cl.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch_Fee bb ON pb.batch_id = bb.batch_id
                                                     AND bb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Su_Tracking_Key_Set tkset ON COALESCE(proj.tracking_key_set_id, cl.tracking_key_set_id, 0) = tkset.tracking_key_set_id
                                                               AND tkset.set_name != 'None'
                                                               AND tkset.is_deleted = 0
          LEFT JOIN       #tbl_cc cc ON cc.cost_group_id = COALESCE(proj.cost_group_id, cl.cost_group_id)
                                        AND (cc.tk1_val = bb.tk1_val
                                              OR (bb.tk1_val <= ' '
                                                  AND tkset.is_tk1_req = 0)
                                              OR (cl_type.client_type = 'COMMERCIAL'
                                                  AND RIGHT('0000000000' + cc.tk1_val, 10) = RIGHT('0000000000' + bb.tk1_val, 10)))
                                        AND cc.eor_id = cl.eor_id
          WHERE           ig.is_deleted = 0
                          AND cc.tk1_val IS NULL
          GROUP           BY
            bb.batch_id,
            bb.tk1_val,
            ig.invoice_group_id,
            pb.batch_id

          -- Check for invalid Non Resident Certificates 
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          CONCAT(' has an invalid Non-Resident Certificate for State "', st.state_code, '" , remove and re-run')
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN      Capspay.Pr_Tax_States st ON (COALESCE(tcg.geocode, '') > ''
                                                       AND SUBSTRING(tcg.geocode, 1, 2) = st.state_num)
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Address paddr ON paddr.eor_employee_id = emp.eor_employee_id
                                                                   AND paddr.addr_type = 'P'
                                                                   AND paddr.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_W4_State w4 ON emp.eor_employee_id = w4.eor_employee_id
                                                                 AND w4.internal_param_name = 'NONRESCERTIFICATE'
                                                                 AND w4.value = 'TRUE'
                                                                 AND w4.state = st.state_code
                                                                 AND w4.is_deleted = 0
          INNER JOIN      CapsPay.Symmetry_Taxes_State_Parms sym ON sym.internalparmname = 'NONRESCERTIFICATE'
                                                            AND sym.stateabbrev = st.state_code
          LEFT OUTER JOIN Capspay.Pr_Tax_States_Non_Res_Cert nonres ON nonres.work_state = st.state_code
                                                                       AND (nonres.res_state = paddr.state
                                                                             OR nonres.res_state = '*')
                                                                       AND nonres.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type etype ON emp.employee_type_id = etype.employee_type_id
                                                            AND etype.employee_type != 'CORP'
                                                            AND etype.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND (nonres.res_state IS NULL
                                OR st.state_code = paddr.state) -- Should never have Non Res Cert for Res State  
                          AND paddr.eor_employee_address_id = (SELECT TOP(1) eor_employee_address_id
                                                               FROM   Capspay.Eo_Eor_Employee_Address t2
                                                               WHERE  t2.eor_employee_id = emp.eor_employee_id
                                                                      AND t2.addr_type = 'P'
                                                                      AND t2.is_deleted = 0
                                                                      AND CONVERT(DATE, t2.effective_date) <= @V_Pay_Date
                                                               ORDER  BY
                                                                t2.effective_date DESC)
                          AND w4.eor_employee_w4_state_id = (SELECT TOP(1) eor_employee_w4_state_id
                                                             FROM   Capspay.Eo_Eor_Employee_W4_State t3
                                                             WHERE  t3.eor_employee_id = emp.eor_employee_id
                                                                    AND t3.internal_param_name = 'NONRESCERTIFICATE'
                                                                    AND t3.is_deleted = 0
                                                                    AND CONVERT(DATE, t3.effective_date) <= @V_Pay_Date
                                                             ORDER  BY
                                                              t3.effective_date DESC)
          GROUP           BY
            emp.eor_employee_id,
            st.state_code,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for invalid Exempt Status 
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'E',
                     CONCAT(' Exempt Status for State "', w4.state, '" , is only valid when employee is also Exempt from Federal')
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN Capspay.Pr_Tax_States st ON (COALESCE(tcg.geocode, '') > ''
                                                  AND SUBSTRING(tcg.geocode, 1, 2) = st.state_num)
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed fed ON emp.eor_employee_id = fed.eor_employee_id
                                                           AND fed.is_fwt_exempt = 0
                                                           AND fed.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_W4_State w4 ON emp.eor_employee_id = w4.eor_employee_id
                                                            AND w4.internal_param_name = 'EXEMPT'
                                                            AND w4.value = 'TRUE'
                                                            AND w4.state = 'IL'
                                                            AND w4.is_deleted = 0
          INNER JOIN Capspay.Aa_Employee_Type etype ON emp.employee_type_id = etype.employee_type_id
                                                       AND etype.employee_type != 'CORP'
                                                       AND etype.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                     AND EXISTS (SELECT 1 FROM @emp_fed_id AS emp_fed Where fed.eor_employee_w4_fed_id = emp_fed.Eor_Employee_W4_Fed_Id )
                     AND w4.eor_employee_w4_state_id = (SELECT TOP(1) eor_employee_w4_state_id
                                                        FROM   Capspay.Eo_Eor_Employee_W4_State t3
                                                        WHERE  t3.eor_employee_id = emp.eor_employee_id
                                                               AND t3.internal_param_name = 'EXEMPT'
                                                               AND t3.is_deleted = 0
                                                               AND CAST(t3.effective_date AS DATE) <= @V_Pay_Date
                                                        ORDER  BY
                                                         t3.effective_date DESC)
          GROUP      BY
            emp.eor_employee_id,
            w4.state,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Test for Report Group without Check Report
          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT          NULL AS Invoice_id,
                          NULL AS Invoice_sheet_id,
                          'GTN' AS Message_type,
                          CONCAT('Client - ', cl.client_name, ' does not have a Check Report defined in its Report Group') AS [Message],
                          0 AS Deleted,
                          GETDATE() AS Created_on,
                          @P_User_Id AS Created_by,
                          @P_Invoice_Group_Id,
                          'E' AS Severity
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          LEFT OUTER JOIN Capspay.Rp_Report_Group_Detail_Project projrd ON proj.report_group_id = projrd.report_group_id
                                                                           AND proj.project_id = projrd.project_id
                                                                           AND projrd.is_deleted = 0
          LEFT OUTER JOIN Capspay.Rp_Report projrpt ON projrd.report_id = projrpt.report_id
                                                       AND projrpt.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Rp_Report_Group_Detail clrd ON cl.report_group_id = clrd.report_group_id
                                                                 AND clrd.is_deleted = 0
          LEFT OUTER JOIN Capspay.Rp_Report clrpt ON clrd.report_id = clrpt.report_id
                                                     AND clrpt.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP           BY
            cl.client_id,
            cl.client_name,
            ig.invoice_group_id
          HAVING
            MAX(COALESCE(projrpt.is_check, 0)) = 0
            AND MAX(COALESCE(clrpt.is_check, 0)) = 0

          -- Check for changed Scale Rates
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'E',
                          ' Scale Rate has changed since last Compute, re-compute Batch or individual TC/HRCs'
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                            AND cl_type.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                           AND tch.timecard_header_adjusted_from_id IS NULL
          LEFT OUTER JOIN Capspay.Tc_Timecard_Type tc_type ON tc_type.timecard_type_id = tch.timecard_type_id
                                                              AND tc_type.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN      Capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                                                                AND occ.is_deleted = 0
          INNER JOIN      Capspay.Hg_Scale_Rate scaler ON occ.schedule_occupation_id = scaler.schedule_occupation_id
                                                          AND scaler.is_deleted = 0
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
                          AND tc_type.timecard_type != '1DSAG'
                          AND tc_type.timecard_type != 'HRC'
                          AND scaler.scale_rate_id = (SELECT TOP(1) t2.scale_rate_id
                                                      FROM   Capspay.Hg_Scale_Rate t2
                                                      WHERE  t2.schedule_occupation_id = scaler.schedule_occupation_id
                                                             AND t2.is_deleted = 0
                                                             AND t2.effective_date <= tcg.work_start_date
                                                      ORDER  BY
                                                       t2.effective_date DESC,
                                                       t2.updated_on DESC,
                                                       t2.scale_rate_id DESC)
                          AND ((tcg.work_zone = 'DISTANT'
                                AND tcg.hourly_scale_rate != scaler.distant_hourly_scale_rate
                                AND tcg.hourly_scale_rate != 0
                                AND scaler.distant_hourly_scale_rate != 0)
                                OR (tcg.work_zone = 'DISTANT'
                                    AND cl_type.client_type = 'COMMERCIAL'
                                    AND scaler.distant_hourly_scale_rate = 0
                                    AND tcg.hourly_scale_rate != scaler.hourly_scale_rate
                                    AND tcg.hourly_scale_rate != 0
                                    AND scaler.hourly_scale_rate != 0)
                                OR (tcg.work_zone != 'DISTANT'
                                    AND tcg.hourly_scale_rate != scaler.hourly_scale_rate
                                    AND tcg.hourly_scale_rate != 0)
                                OR (tcg.benefit_hourly_scale_rate != scaler.benefit_hourly_scale_rate
                                    AND scaler.benefit_hourly_scale_rate != 0
                                    AND tcg.benefit_hourly_scale_rate != tcg.hourly_scale_rate))
          GROUP           BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for Non Citizen based and working in Canada
          --INSERT INTO @tmp_invalid_timecards
          --            (invoice_group_id,
          --             batch_id,
          --             timecard_header_id,
          --             eor_employee_id,
          --             process_type,
          --             severity,
          --             err_message)
          --SELECT     ig.invoice_group_id,
          --           0,
          --           tch.timecard_header_id,
          --           emp.eor_employee_id,
          --           'GTN',
          --           'E',
          --           ' is a Non US employee based and working in Canada. CAPSPayroll does not process this type of employee/work combination'
          --FROM       Capspay.Pr_Invoice_Group ig
          --INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
          --                                   AND cl.is_deleted = 0
          --INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
          --                                      AND ps.is_deleted = 0
          --INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
          --                                     AND inv.is_deleted = 0
          --INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
          --                                             AND tch.is_deleted = 0
          --                                             AND tch.timecard_header_adjusted_from_id IS NULL
          --INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
          --                                  AND pb.is_deleted = 0
          --INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          --INNER JOIN Capspay.Cl_Project_Location ploc ON tcg.project_location_id = ploc.project_location_id
          --                                               AND ploc.country = 'CA'
          --                                               AND ploc.is_deleted = 0
          --INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
          --                                                   AND proj_emp.is_deleted = 0
          --INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
          --                                         AND cl_emp.is_deleted = 0
          --INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
          --                                          AND @V_Ig_Eor = emp.eor_id
          --                                          AND emp.is_deleted = 0
          --INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
          --                                                   AND emp_m.is_deleted = 0
          --                                                   AND (emp_m.citizen_status = 'N'
          --                                                         OR emp_m.citizen_status = 'A') -- Non Citizen or NRAs 
          --                                                   AND emp_m.is_deleted = 0
          --INNER JOIN Capspay.Eo_Eor_Employee_Address paddr ON paddr.eor_employee_id = emp.eor_employee_id
          --                                                    AND paddr.addr_type = 'P'
          --                                                    AND paddr.country = 'CA'
          --                                                    AND paddr.is_deleted = 0
          --WHERE      ig.is_deleted = 0
          --           AND ig.invoice_group_id = @P_Invoice_Group_Id
          --           AND paddr.eor_employee_address_id = (SELECT TOP(1) eor_employee_address_id
          --                                                FROM   Capspay.Eo_Eor_Employee_Address t2
          --                                    WHERE  t2.eor_employee_id = emp.eor_employee_id
          --                                                       AND t2.addr_type = 'P'
          --                                                       AND t2.is_deleted = 0
          --                                                       AND CONVERT(DATE, t2.effective_date) <= @V_Pay_Date
          --                                                ORDER  BY
          --                                                 t2.effective_date DESC)
          --GROUP      BY
          --  emp.eor_employee_id,
          --  ig.invoice_group_id,
          --  tch.timecard_header_id

          -- Issue Warnings, if any 
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'W',
                     emp.warning_message
          FROM       Capspay.Pr_Invoice_Group IG
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                     AND COALESCE(emp.warning_message, '') > ' '
          GROUP      BY
            emp.eor_employee_id,
            emp.warning_message,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for Employees with inactive Recoup Deduction(s) 
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'W',
                     'has one or more Recoup Deduction(s) that have not been activated'
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Deduction ded ON emp.eor_employee_id = ded.eor_employee_id
                                                              AND isNull(ded.invoice_group_id,0)!= @P_Invoice_Group_Id
                                                              AND ded.is_active = 0
                                                              AND ded.is_deleted = 0															  
															  AND isNull(ded.inactive_reason,'')NOT IN('FULLYRECOUPED','CANCELLED')
          INNER JOIN Capspay.Pr_Deduction_Type pr ON ded.deduction_type_id = pr.deduction_type_id
                                                     AND pr.Is_Active = 1
													 AND pr.is_deleted = 0
          INNER JOIN Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                             AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_RECOUP'
                                             AND su.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP      BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id

          -- Check for Non Citizen working outside of US rows
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     ig.invoice_group_id,
                     0,
                     tch.timecard_header_id,
                     emp.eor_employee_id,
                     'GTN',
                     'W',
                     ' is a Non-Citizen working outside the U.S. No US Taxes will be processed'
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                         AND tch.is_deleted = 0
                                                       AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN Capspay.Cl_Project_Location ploc ON tcg.project_location_id = ploc.project_location_id
                                                         AND ploc.country != 'US'
                                                         AND ploc.is_deleted = 0
          INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                             AND proj_emp.is_deleted = 0
          INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                   AND cl_emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                    AND @V_Ig_Eor = emp.eor_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
                                                             AND (emp_m.citizen_status = 'N'
                                                                   OR emp_m.citizen_status = 'A') -- Non Citizen or NRAs
          WHERE      ig.is_deleted = 0
                     AND ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP      BY
            emp.eor_employee_id,
            ig.invoice_group_id,
            tch.timecard_header_id


          -- Check for missing Garnishment for employee's Pay Frequency
          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT          ig.invoice_group_id,
                          0,
                          tch.timecard_header_id,
                          emp.eor_employee_id,
                          'GTN',
                          'W',
                          CONCAT(' has a Garnishment that does not match their Pay Frequency (', MAX(COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '')), ')')
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.timecard_header_adjusted_from_id IS NULL
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
          INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                  AND proj_emp.is_deleted = 0
          INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                        AND cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                         AND @V_Ig_Eor = emp.eor_id
                                                         AND emp.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Garnishment gar ON emp.eor_employee_id = gar.eor_employee_id
                                                                     AND COALESCE(gar.effective_date, '2000-01-01') <= @V_Pay_Date
                                                                     AND COALESCE(gar.expiry_date, '2099-01-01') >= @V_Pay_Date
                                                                     AND gar.is_active = 1
																	 AND gar.is_deleted = 0
           WHERE           ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id 
						  and COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '')
							 IN ('D','Q','SA')
						
          GROUP           BY
            gar.eor_employee_id,
            gar.garnishment_type_id,
            COALESCE(gar.state, ''),
            COALESCE(gar.identifier, ''),
            COALESCE(gar.order_identifier, ''),
            COALESCE(gar.case_identifier, ''),
            ig.invoice_group_id,
            tch.timecard_header_id,
            emp.eor_employee_id

          -- Check for Employee being paid as more than 1 Employee Type within a Project when Client Flag set (Just Smuggler initially) 
          IF OBJECT_ID('tempdb..#zz_employee_types') IS NOT NULL
            DROP TABLE #zz_employee_types

          SELECT     ps.eor_employee_id,
                     emp_m.ssn,
                     emp.employee_type_id,
                     emp_m.first_name,
                     emp_m.last_name,
                     emp_m.middle_initial,
                     ig.invoice_group_id,
                     ig.project_id
          INTO       #zz_employee_types
          FROM       Capspay.Ps_Pay_Sheet ps
          INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                    AND emp.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                             AND cl.is_deleted = 0
          WHERE      ps.is_deleted = 0
                     AND ps.invoice_group_id = @P_Invoice_Group_Id

          INSERT INTO @tmp_invalid_timecards
                      (invoice_group_id,
                       batch_id,
                       timecard_header_id,
                       eor_employee_id,
                       process_type,
                       severity,
                       err_message)
          SELECT     thisType.invoice_group_id,
                     0,
                     0,
                     thisType.eor_employee_id,
                     'GTN',
                     'W',
                     CONCAT(' was paid as a different Employee Type in Invoice Group - ', ps.invoice_group_id)
          FROM       #zz_employee_types thisType
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON thisType.ssn = ps.ssn
                                                AND thisType.employee_type_id != ps.employee_type_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                    AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                    AND thisType.project_id = ig.project_id
                                                    AND ig.is_finalized = 1
                                                    AND ig.is_deleted = 0
          GROUP      BY
            ps.eor_employee_id,
            thisType.employee_type_id,
            thisType.invoice_group_id,
            ps.employee_type_id,
            ps.invoice_group_id,
            thisType.eor_employee_id
          HAVING
            SUM(tch.total_gross) > 0.00
          ORDER      BY
            thisType.employee_type_id,
            thisType.invoice_group_id,
            ps.employee_type_id,
            ps.invoice_group_id

          -- Check for Employee being paid as more than 1 Employee Type within a Project when Client Flag set (Just Smuggler initially) 
          IF OBJECT_ID('tempdb..#tmp_project_ssn_emptype') IS NOT NULL
            DROP TABLE #tmp_project_ssn_emptype;

          SELECT     DISTINCT
                     proj_emp.project_id,
                     ps.ssn,
                     ps.employee_type_id
          INTO       #tmp_project_ssn_emptype
          FROM       CapsPay.Tc_Timecard_Header tch
          INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                      AND tcg.is_deleted = 0
          INNER JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = ISNULL(tcg.project_employee_id, tch.project_employee_id)
          INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND ps.is_deleted = 0
          WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                     AND tch.is_deleted = 0;

          INSERT INTO CapsPay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT     DISTINCT
                     NULL,
                     NULL,
                     'GTN',
                     CONCAT(t.ssn, ' was paid as a different Employee Type in Invoice Group - ', ps.invoice_group_id),
                     0,
                     GETDATE(),
                     @P_User_Id,
                     @P_Invoice_Group_Id,
                     'W'
          FROM       #tmp_project_ssn_emptype t
          INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.ssn = t.ssn
          INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                      AND tcg.is_deleted = 0
          INNER JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = ISNULL(tcg.project_employee_id, tch.project_employee_id)
    INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                    AND ig.is_deleted = 0
          WHERE      ps.pay_year = YEAR(GETDATE())
                     AND ISNULL(t.employee_type_id, '') != ISNULL(ps.employee_type_id, '')
                     AND t.project_id = proj_emp.project_id;

          IF OBJECT_ID('tempdb..#zz_employee_types') IS NOT NULL
            DROP TABLE #zz_employee_types

          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT    DISTINCT
                    inv.invoice_id,
                    invs.invoice_sheet_id,
                    process_type,
                    CONCAT(emp_m.ssn, ' - ', emp_m.first_name, ' ', emp_m.last_name, t1.err_message) AS compute_msg,
                    0 AS Deleted,
                    GETDATE() AS created_on,
                    @P_User_Id AS created_by,
                    t1.invoice_group_id,
                    t1.severity
          FROM      @tmp_invalid_timecards t1
          LEFT JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = t1.invoice_group_id
                                              AND inv.is_deleted = 0
          LEFT JOIN Capspay.Pr_Invoice_Sheet invs ON invs.invoice_id = inv.invoice_id
                                                     AND invs.eor_employee_id = t1.eor_employee_id
                                                     AND invs.is_deleted = 0
          LEFT JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_id = t1.eor_employee_id
                                                  AND eo.is_deleted = 0
          LEFT JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = eo.eor_employee_master_id
                                                            AND emp_m.is_deleted = 0

          -- Check For inActive Contracts
          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
          SELECT NULL,
                 NULL,
                 'GTN',
                 CONCAT('Timecard(s) - ', a.tcs, ' has inactive contracts') AS message,
                 0,
                 GETDATE(),
                 @P_User_Id,
                 @P_Invoice_Group_Id,
                 'E'
          FROM   (SELECT STUFF((SELECT     DISTINCT
                                           CONCAT(',', tcg.timecard_header_id)
                                FROM       CapsPay.tc_timecard_gross tcg
                                INNER JOIN CapsPay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                                             AND tcg.is_deleted = 0
                                INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                                  AND pb.is_deleted = 0
                                INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                     AND inv.is_deleted = 0
                                INNER JOIN CapsPay.Hg_Contract con ON con.contract_id = tcg.contract_id
                                                                      AND con.is_deleted = 0
                                WHERE      inv.invoice_group_id = @P_Invoice_Group_Id
                                           AND con.is_active = 0
                                           AND tch.is_deleted = 0
                                ORDER      BY
                                 CONCAT(',', tcg.timecard_header_id)
                                FOR XML PATH('')), 1, 1, '') AS tcs) AS a
          WHERE  a.tcs IS NOT NULL;

		  -- Check For TC Work Dates is in range of Client COI
          INSERT INTO Capspay.Pr_Invoice_Messages
                      (invoice_id,
                       invoice_sheet_id,
                       message_type,-- AS Process_Type,
                       [message],-- AS compute_msg,
                       is_deleted,-- AS Deleted,
                       created_on,
                       created_by,
                       invoice_group_id,
                       severity)
		  SELECT DISTINCT
                 *
          FROM   (SELECT     DISTINCT
                             NULL AS Invoice_id,
                             NULL AS Invoice_sheet_id,
                             'GTN' AS Message_type,
                             'Client COI is expired, Please Contact COI_Escalations@CastandCrew.com' AS [Message],
                             0 AS Deleted,
                             GETDATE() AS Created_on,
                             @P_User_Id AS Created_by,
                             ig.invoice_group_id,
                             'E' AS Severity
                  FROM       Capspay.Pr_Invoice_Group ig
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                        AND ps.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                        AND proj.is_deleted = 0
                  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                     AND cl.is_deleted = 0
                  INNER JOIN CapsPay.Cl_Client_Coi coi ON coi.client_id = cl.client_id
                                                          AND coi.is_deleted = 0
                  INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                  WHERE      ig.is_deleted = 0
                             AND ig.invoice_group_id = @P_Invoice_Group_Id
                             AND (coi.is_gl_expiration = 1)
                             AND NOT EXISTS (SELECT 1
                                             FROM   CapsPay.Cl_Client_Coi icoi
                                             WHERE  icoi.client_id = cl.client_id
                                                    AND icoi.is_deleted = 0
                                                    AND (icoi.is_gl_expiration = 1
                                                         AND (tcg.work_start_date BETWEEN COALESCE(icoi.gl_expiration_start_date, '1900-01-01') AND COALESCE(icoi.gl_expiration_date, '2099-12-31')
                                                               AND tcg.work_end_date BETWEEN COALESCE(icoi.gl_expiration_start_date, '1900-01-01') AND COALESCE(icoi.gl_expiration_date, '2099-12-31'))))
                  UNION ALL
                  SELECT     DISTINCT
                             NULL AS Invoice_id,
                             NULL AS Invoice_sheet_id,
                             'GTN' AS Message_type,
                             'Client COI is expired, Please Contact COI_Escalations@CastandCrew.com' AS [Message],
                             0 AS Deleted,
                             GETDATE() AS Created_on,
                             @P_User_Id AS Created_by,
                             ig.invoice_group_id,
                             'E' AS Severity
                  FROM       Capspay.Pr_Invoice_Group ig
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                        AND ps.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                        AND proj.is_deleted = 0
                  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                     AND cl.is_deleted = 0
                  INNER JOIN CapsPay.Cl_Client_Coi coi ON coi.client_id = cl.client_id
                                                          AND coi.is_deleted = 0
                  INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                  WHERE      ig.is_deleted = 0
                             AND ig.invoice_group_id = @P_Invoice_Group_Id
                             AND (coi.is_auto_expiration = 1)
                             AND NOT EXISTS (SELECT 1
                                             FROM   CapsPay.Cl_Client_Coi icoi
                                             WHERE  icoi.client_id = cl.client_id
                                                    AND icoi.is_deleted = 0
                                                    AND (icoi.is_auto_expiration = 1
                                                         AND (tcg.work_start_date BETWEEN COALESCE(icoi.auto_expiration_start_date, '1900-01-01') AND COALESCE(icoi.auto_expiration_date, '2099-12-31')
                                                               AND tcg.work_end_date BETWEEN COALESCE(icoi.auto_expiration_start_date, '1900-01-01') AND COALESCE(icoi.auto_expiration_date, '2099-12-31'))))
                  UNION ALL
                  SELECT     DISTINCT
                             NULL AS Invoice_id,
                             NULL AS Invoice_sheet_id,
                             'GTN' AS Message_type,
                             'Client COI is expired, Please Contact COI_Escalations@CastandCrew.com' AS [Message],
                             0 AS Deleted,
                             GETDATE() AS Created_on,
                             @P_User_Id AS Created_by,
                             ig.invoice_group_id,
                             'E' AS Severity
                  FROM       Capspay.Pr_Invoice_Group ig
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                        AND ps.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                        AND proj.is_deleted = 0
                  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                     AND cl.is_deleted = 0
                  INNER JOIN CapsPay.Cl_Client_Coi coi ON coi.client_id = cl.client_id
                                                          AND coi.is_deleted = 0
                  INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                  WHERE      ig.is_deleted = 0
                             AND ig.invoice_group_id = @P_Invoice_Group_Id
                             AND (coi.is_umbrella_expiration = 1)
                             AND NOT EXISTS (SELECT 1
                                             FROM   CapsPay.Cl_Client_Coi icoi
                                             WHERE  icoi.client_id = cl.client_id
                                                    AND icoi.is_deleted = 0
                                                    AND (icoi.is_umbrella_expiration = 1
                                                         AND (tcg.work_start_date BETWEEN COALESCE(icoi.umbrella_expiration_start_date, '1900-01-01') AND COALESCE(icoi.umbrella_expiration_date, '2099-12-31')
                                                               AND tcg.work_end_date BETWEEN COALESCE(icoi.umbrella_expiration_start_date, '1900-01-01') AND COALESCE(icoi.umbrella_expiration_date, '2099-12-31'))))
				  UNION ALL
				  SELECT     DISTINCT
                             NULL AS Invoice_id,
                             NULL AS Invoice_sheet_id,
                             'GTN' AS Message_type,
                             'Client COI is expired, Please Contact COI_Escalations@CastandCrew.com' AS [Message],
                             0 AS Deleted,
                             GETDATE() AS Created_on,
                             @P_User_Id AS Created_by,
                             ig.invoice_group_id,
                             'E' AS Severity
                  FROM       Capspay.Pr_Invoice_Group ig
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                        AND ps.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                    AND pb.is_deleted = 0
                  INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                        AND proj.is_deleted = 0
                  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                     AND cl.is_deleted = 0
                  INNER JOIN CapsPay.Cl_Client_Coi coi ON coi.client_id = cl.client_id
                                                          AND coi.is_deleted = 0
                  INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                  WHERE      ig.is_deleted = 0
                             AND ig.invoice_group_id = @P_Invoice_Group_Id
                             AND (coi.is_wcomp_expiration = 1)
                             AND NOT EXISTS (SELECT 1
                                             FROM   CapsPay.Cl_Client_Coi icoi
                                             WHERE  icoi.client_id = cl.client_id
                                                    AND icoi.is_deleted = 0
                                                    AND (icoi.is_wcomp_expiration = 1
                                                         AND (tcg.work_start_date BETWEEN COALESCE(icoi.wcomp_expiration_start_date, '1900-01-01') AND COALESCE(icoi.wcomp_expiration_end_date, '2099-12-31')
                                                               AND tcg.work_end_date BETWEEN COALESCE(icoi.wcomp_expiration_start_date, '1900-01-01') AND COALESCE(icoi.wcomp_expiration_end_date, '2099-12-31'))
                                    ))) AS a
          
		  SELECT @V_Bad_Rows = COUNT(invoice_group_id)
          FROM   Capspay.Pr_Invoice_Messages
          WHERE  message_type = 'GTN'
                 AND severity = 'E'
                 AND invoice_group_id = @P_Invoice_Group_Id
                 AND is_deleted = 0

          BAD_ROWS:

          IF @V_Bad_Rows > 0
            BEGIN
                SET @P_Proc_Return_Code = -1
                SET @V_Message = 'Pre GTN Validation Error.';

				UPDATE CapsPay.Pr_Invoice_Group
				SET Is_Finalized=0,Finalized_Date=NULL
				WHERE Invoice_Group_Id=@P_Invoice_Group_Id
				AND Is_Finalized=1;

                RETURN
            END

          /*If all OK perform updates
            Delete System Generated 1-Time Deductions*/
          DROP TABLE IF EXISTS #zz_timecard_deduction 

          SELECT          t1.timecard_deduction_id
          INTO            #zz_timecard_deduction
          FROM            Capspay.Pa_Batch bat
          INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_id = bat.invoice_id
                                                    AND inv.is_deleted = 0
                                                    AND bat.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = bat.batch_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Deduction t1 ON t1.timecard_header_id = tch.timecard_header_id
                                                              AND (ISNULL(tcha.is_negative_adjustment, 0) = 0
                                                                    OR t1.note LIKE 'System Generated 1-Time Offsetting Deduction for previously Cashed amount%')
          INNER JOIN      Capspay.Pr_Deduction_Type pr ON t1.deduction_type_id = pr.deduction_type_id
                                                          AND pr.Is_Active = 1
														  AND pr.is_deleted = 0
          INNER JOIN      Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                                  AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_OFFSET'
                                                  AND su.value = 'OSET'
                                                  AND su.is_deleted = 0
          WHERE           inv.invoice_group_id = @P_Invoice_Group_Id

          UPDATE Capspay.Tc_Timecard_Deduction
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Deduction ded,
                 #zz_timecard_deduction zz
          WHERE  ded.timecard_deduction_id = zz.timecard_deduction_id

          IF OBJECT_ID('tempdb..#zz_timecard_deduction') IS NOT NULL
            DROP TABLE #zz_timecard_deduction

          -- Delete Recoup Deductions
          UPDATE Capspay.Eo_Eor_Employee_Deduction
          SET    is_deleted = 2
          FROM   Capspay.Eo_Eor_Employee_Deduction ded,
                 (SELECT     ig.invoice_group_id,
                             inv.invoice_id,
                             bat.batch_id,
                             tch.timecard_header_id,
                             ded.eor_employee_deduction_id
                  FROM       Capspay.Pr_Invoice_Group ig
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch bat ON bat.invoice_id = inv.invoice_id
                                                     AND bat.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = bat.batch_id
                                                         AND tch.is_deleted = 0
                  LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                           AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                                                           AND tcha.is_deleted = 0
                  INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                     AND proj_emp.is_deleted = 0
                  INNER JOIN Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id -- AND emp.is_deleted = 0
                  INNER JOIN Capspay.Eo_Eor_Employee_Deduction ded ON cl_emp.eor_employee_id = ded.eor_employee_id
                                                                      AND ded.invoice_group_id = @P_Invoice_Group_Id -- AND ded.is_deleted = 0
                  INNER JOIN Capspay.Pr_Deduction_Type pr ON ded.deduction_type_id = pr.deduction_type_id
                                                             AND pr.Is_Active = 1
															 AND pr.is_deleted = 0
                  INNER JOIN Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                                     AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_RECOUP'
                                                     AND su.is_deleted = 0
                  WHERE      ig.invoice_group_id = @P_Invoice_Group_Id) tk
          WHERE  ded.eor_employee_deduction_id = tk.eor_employee_deduction_id

          -- Delete 1-Time Correction Deductions
          UPDATE Capspay.Tc_Timecard_Deduction
          SET    is_deleted = 1
          FROM   Capspay.Tc_Timecard_Deduction ded,
                 (SELECT     ig.invoice_group_id,
                             inv.invoice_id,
                             bat.batch_id,
                             tch.timecard_header_id,
                             ded2.timecard_deduction_id
                  FROM       Capspay.Pr_Invoice_Group ig
                  INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                       AND inv.is_deleted = 0
                  INNER JOIN Capspay.Pa_Batch bat ON bat.invoice_id = inv.invoice_id
                                                     AND bat.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = bat.batch_id
                                                               AND tch.is_deleted = 0
                  LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                           AND ISNULL(tcha.is_negative_adjustment, 0) = 0
                                                                           AND tcha.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Deduction ded2 ON tch.timecard_header_id = ded2.timecard_header_id -- AND ded2.is_deleted = 0
                  INNER JOIN Capspay.Pr_Deduction_Type pr ON ded2.deduction_type_id = pr.deduction_type_id
                                                             AND pr.Is_Active = 1
															 AND pr.is_deleted = 0
                  INNER JOIN Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                                     AND (su.lookup_name = 'DEDUCTION_TYPE_GARN_CORRECTION'
                                                           OR su.lookup_name = 'DEDUCTION_TYPE_MTF_CORRECTION')
                                                     AND su.is_deleted = 0
                  WHERE      ig.invoice_group_id = @P_Invoice_Group_Id) tk
          WHERE  ded.timecard_deduction_id = tk.timecard_deduction_id

          -- Delete Positive (being created in this IG) and Negative (being used in this IG) Garnishment Credits
   UPDATE Capspay.Eo_Eor_Employee_Garnishment_Credit
          SET    is_deleted = 1
          WHERE  invoice_group_id = @P_Invoice_Group_Id
                 AND pay_sheet_id IS NOT NULL

          -- Delete Positive (being created in this IG) and Negative (being used in this IG) MTF Credits
          UPDATE Capspay.Eo_Eor_Employee_Minor_Trust_Fund_Credit
          SET    is_deleted = 1
          WHERE  invoice_group_id = @P_Invoice_Group_Id

          UPDATE Capspay.Ps_Deduction
          SET    is_deleted = 1
          FROM   Capspay.Ps_Pay_Sheet ps
                 INNER JOIN Capspay.Ps_Deduction pd ON pd.pay_sheet_id = ps.pay_sheet_id
                                                       AND pd.is_deleted = 0
                                                       AND ps.is_deleted = 0
                                                       AND pd.eor_employee_garnishment_id IS NULL
                                                       AND pd.eor_employee_minor_trust_fund_id IS NULL
          WHERE  ps.invoice_group_id = @P_Invoice_Group_Id

		  /* copied from SP:  [CapsPay].[usp_update_invoice_group_on_hold], update credit_terms at preinvoice in addition to invoicing Hold from GL  */
 		  UPDATE  capspay.Pr_Invoice
		  SET     pr_invoice.credit_terms = COALESCE(CASE WHEN LEN(LTRIM(RTRIM(ISNULL(proj.credit_terms,
																'')))) = 0
														THEN NULL
														ELSE proj.credit_terms
													END, cli.credit_terms),
				pr_invoice.payment_due_on = DATEADD(DAY,
													CASE WHEN TRY_PARSE( LEFT(SUBSTRING(value, PATINDEX('%[0-9.-]%', value), 8000), PATINDEX('%[^0-9.-]%', SUBSTRING(value, PATINDEX('%[0-9.-]%', value), 8000)
																																							+ 'X') - 1) AS INT) IS NULL
															THEN 0
															ELSE
															TRY_PARSE( LEFT(SUBSTRING(value, PATINDEX('%[0-9.-]%', value), 8000), PATINDEX('%[^0-9.-]%', SUBSTRING(value, PATINDEX('%[0-9.-]%', value), 8000)
																																						+ 'X') - 1) AS INT)
													END, Ig.pay_date)
		  FROM    Capspay.Pr_Invoice Inv
				JOIN Capspay.Pr_Invoice_Group Ig ON Ig.invoice_group_id = Inv.invoice_group_id
													AND Ig.is_deleted = 0
													AND Inv.is_deleted = 0
				JOIN [Capspay].Pa_Batch ba ON inv.invoice_id = ba.invoice_id
												AND ba.is_deleted = 0
				JOIN [Capspay].Cl_Project proj ON ba.project_id = proj.project_id
													AND proj.is_deleted = 0
				JOIN [capspay].Cl_Client cli ON proj.client_id = cli.client_id
												AND cli.is_deleted = 0
				JOIN [CapsPay].[Su_Lookup] Terms ON Terms.value = COALESCE(CASE
																WHEN LEN(LTRIM(RTRIM(ISNULL(proj.credit_terms,
																'')))) = 0
																THEN NULL
																ELSE proj.credit_terms
																END,
																cli.credit_terms)
													AND Terms.is_deleted = 0
		  WHERE   ig.invoice_group_id = @P_Invoice_Group_Id; 
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END
  GO  


