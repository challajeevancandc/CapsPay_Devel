SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_employee_inquiry_list] (@P_Eor_Employee_Id INT,
                                                        @P_Client_Id       INT,
                                                        @P_Project_Id      INT,
                                                        @P_Union_Local_Id  INT,
                                                        @P_Occ_Code        VARCHAR(100),
                                                        @P_Pay_Type        INT,
                                                        @P_Batch_Id        BIGINT,
                                                        @P_Voucher_Num     VARCHAR(100),
                                                        @P_Check_Num       VARCHAR(100),
                                                        @P_All_Work_Dates  BIT,
                                                        @P_Work_Start_Date DATE,
                                                        @P_Work_End_Date   DATE,
                                                        @P_All_Ck_Dates    BIT,
                                                        @P_Ck_From_Date    DATE,
                                                        @P_Ck_End_Date     DATE,
                                                        @P_Consolidated_By TINYINT,--0 None, 1 batch, 2 check
                                                        @P_Payment_Status  TINYINT,--1 both, 2 paid, 3 unpaid
                                                        @P_Order_By        VARCHAR(100),
                                                        @P_Pageoffset      SMALLINT,
                                                        @P_Pagelimit       SMALLINT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      DECLARE @Sql NVARCHAR(4000);

      --IF @P_Eor_Employee_Id IS NULL
      --RETURN;
      IF OBJECT_ID('tempdb..#tmp_result') IS NOT NULL
        DROP TABLE #tmp_result;

      IF OBJECT_ID('tempdb..#tmp_pre_result') IS NOT NULL
        DROP TABLE #tmp_pre_result;

      SELECT     proj_emp.project_employee_id,
                 cl_emp.eor_employee_id
      INTO       #tmp_proj_emp
      FROM       Capspay.Em_Project_Employee proj_emp
      INNER JOIN Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                               AND cl_emp.employee_id = proj_emp.employee_id
                                               AND cl_emp.is_deleted = 0
      WHERE      proj_emp.is_deleted = 0
                 AND cl_emp.eor_employee_id = @P_Eor_Employee_Id

      CREATE INDEX Ix_#tmp_proj_emp
        ON #tmp_proj_emp(project_employee_id, eor_employee_id)

      CREATE TABLE #temp_tch
        (
           timecard_header_id BIGINT,
           eor_employee_id    BIGINT
        )

      INSERT INTO #temp_tch
                  (timecard_header_id,
                   eor_employee_id)
      SELECT tch.timecard_header_id,
             tch.eor_employee_id
      FROM   Capspay.Tc_Timecard_Header tch
      WHERE  tch.eor_employee_id = @P_Eor_Employee_Id
             AND tch.is_deleted = 0
      UNION ALL
      SELECT tch.timecard_header_id,
             proj_emp.eor_employee_id
      FROM   Capspay.Tc_Timecard_Header tch
      JOIN   Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                              AND tcg.is_deleted = 0
      JOIN   #tmp_proj_emp proj_emp ON proj_emp.project_employee_id = ISNULL(tcg.project_employee_id, tch.project_employee_id)
      WHERE  tch.eor_employee_id = @P_Eor_Employee_Id
             AND tch.is_deleted = 0
             AND tch.eor_employee_id IS NULL

      CREATE INDEX Ix_#temp_tch
        ON #temp_tch(timecard_header_id, eor_employee_id)

      CREATE TABLE #tmp_pre_result
        (
           ssn                    VARCHAR(20),
           employeename           VARCHAR(1000),
           projectname            VARCHAR(1000),
           batchid                BIGINT,
           workstartdate          DATE,
           workenddate            DATE,
           locationcode           VARCHAR(20),
           clientname             VARCHAR(1000),
           occupationcode         VARCHAR(100),
           paycode                VARCHAR(100),
           payunits               DECIMAL(9, 2),
           --SELECT TOP 10 * FROM CapsPay.Tc_Timecard_Gross
           payamount              DECIMAL(20, 6),
           hourlyscalerate        DECIMAL(16, 6),
           payrate                DECIMAL(16, 6),
           unionid                VARCHAR(20),
           contracttype           VARCHAR(100),
           agentnumber            VARCHAR(500),
           invoicenumber          BIGINT,
           checknumber            BIGINT,
           checkdate              DATE,
           revmaskcorp            VARCHAR(30),
           expmaskcorp            VARCHAR(30),
           vouchernumber          VARCHAR(15),
           jobnumber              VARCHAR(100),
           customernumber         VARCHAR(100),
           pensionhours           DECIMAL(20, 6),
           paidamount             DECIMAL(20, 6),
           paymentstatus          VARCHAR(100),
           ischecknumbersassigned BIT,
           isadjustment           BIT,
           consolidatedby         BIT
        )

      INSERT INTO #tmp_pre_result
      SELECT ssn AS ssn,
             emp_name AS employeeName,
             proj_name AS projectName,
             batch_id AS batchId,
             MIN(work_start_date) AS workStartDate,
             MAX(work_end_date) AS workEndDate,
             location AS locationCode,
             client_name AS clientName,
             occ_code AS occupationCode,
             pay_type AS PayCode,
             SUM(g_hours) AS payUnits,
             SUM(g_gross) AS payAmount,
             hourly_scale_rate AS hourlyScaleRate,
             pay_rate AS payRate,
             union_id AS unionId,
             contract_type AS contractType,
             agent AS agentNumber,
             invoice_num AS invoiceNumber,
             check_number AS checkNumber,
             check_date AS checkDate,
             rev_mask AS revMaskCorp,
             exp_mask AS expMaskCorp,
             voucher_number AS voucherNumber,
             job_number AS jobNumber,
             am_customer_num AS customerNumber,
             SUM(g_pension_hours) AS pensionHours,
             SUM(IIF(payment_status = 'Paid'
                     AND @P_Payment_Status IN (1, 2), g_gross, 0)) AS paidAmount,
             payment_status AS paymentStatus,
             ischecknumbersassigned AS IsCheckNumbersAssigned,
             isadjustment AS IsAdjustment,
             IIF(@P_Consolidated_By = 0, timecard_day_id, @P_Consolidated_By) AS consolidatedBy
      FROM   (SELECT          emp_m.ssn AS Ssn,
                              CONCAT(emp_m.last_name, ' ', emp_m.first_name) AS Emp_name,
                              Proj.proj_name,
                              Pb.batch_id,
                              ISNULL(Tcg.work_start_date, tcd.g_date) AS Work_start_date,
                              ISNULL(Tcg.work_end_date, tcd.g_date) AS Work_end_date,
                              CONCAT(Loc.loc_code, '-', proj_loc.zip) AS Location,
                              Cl.client_name,
                              Sched_occ.occ_code,
                              Tcg.pay_type,
                              Tcg.g_hours AS G_hours,
                              Tcg.g_gross AS G_gross,
                              ISNULL(Tcg.pay_rate, tcd.pay_rate) AS Pay_rate,
                              Tcg.g_calc_pay_rate AS Hourly_scale_rate,
                              un.union_id,
                              Cont.[contract_name] AS contract_type,
                              Agent.agent_num AS Agent,
                              Inv.invoice_num,
                              Ps.check_number,
                              Ps.pay_date AS Check_date,
                              Tcg.rev_mask AS Rev_mask,
                              Tcg.exp_mask AS Exp_mask,
                              Tch.voucher_number,
                              Job_num.prod_job_num AS Job_number,
                              Cl.am_customer_num,
                              Tcg.g_pension_hours,
                              IIF((Ps.check_number IS NOT NULL
                                    OR Tcha.is_negative_adjustment = 1)
                                  AND Ig.is_sent_to_accounting = 1, 'Paid', 'Unpaid') AS Payment_status,
                              IIF(Ps.check_number IS NOT NULL, 1, 0) AS IsCheckNumbersAssigned,
                              IIF(Tcha.timecard_header_id IS NOT NULL, 1, 0) AS IsAdjustment,
                              Tcd.timecard_day_id
              FROM            #temp_tch temptch
              INNER JOIN      Capspay.Tc_Timecard_Header tch WITH (INDEX(Ix_tc_timecard_header_is_deleted)) ON tch.timecard_header_id = temptch.timecard_header_id
                                                                AND tch.is_deleted = 0
              INNER JOIN      Capspay.Tc_Timecard_Day Tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                             AND Tcd.is_deleted = 0
              INNER JOIN      Capspay.Tc_Timecard_Gross Tcg ON Tcg.timecard_header_id = tch.timecard_header_id
                                                               AND Tcg.timecard_day_id = Tcd.timecard_day_id
              INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = temptch.eor_employee_id
                                                             AND emp.is_deleted = 0
              INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
                                                                      AND Tcg.is_deleted = 0
              INNER JOIN      Capspay.Pa_Batch Pb ON Pb.batch_id = Tch.batch_id
                                                     AND Pb.is_deleted = 0
              INNER JOIN      Capspay.Cl_Project Proj ON Proj.project_id = Pb.project_id
                                                         AND Proj.is_deleted = 0
              INNER JOIN      Capspay.Cl_Client Cl ON Cl.client_id = Proj.client_id
                                                      AND Cl.is_deleted = 0
              LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                                   AND proj_loc.is_deleted = 0
              INNER JOIN      Capspay.Su_Location Loc ON Loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                         AND Loc.is_deleted = 0
              INNER JOIN      Capspay.Em_Occupation Occ ON Occ.occupation_id = COALESCE(tcg.occupation_id, Tcd.occupation_id, tch.occupation_id)
              -- AND Occ.is_deleted = 0
              INNER JOIN      Capspay.Hg_Schedule_Occupation Sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                          AND Sched_occ.is_deleted = 0
              LEFT OUTER JOIN Capspay.Ps_Pay_Sheet Ps WITH (INDEX(Ix_ps_pay_sheet_eor_employee_id_is_deleted)) ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                                                                  AND Ps.eor_employee_id = temptch.eor_employee_id
                                                                                                                  AND Ps.is_deleted = 0
              LEFT OUTER JOIN Capspay.Pr_Invoice Inv ON Inv.invoice_id = Pb.invoice_id
                                                        AND Inv.is_deleted = 0
              LEFT OUTER JOIN Capspay.Pr_Invoice_Group Ig ON Ig.invoice_group_id = Inv.invoice_group_id
                                                             AND Ig.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment Tcha ON Tcha.timecard_header_id = temptch.timecard_header_id
                                                                            AND Tcha.is_deleted = 0
              LEFT OUTER JOIN Capspay.Hg_Contract Cont ON Cont.contract_id = ISNULL(tcg.contract_id, Tch.contract_id)
                                                          AND Cont.is_deleted = 0
              LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num Job_num ON ISNULL(tcg.client_prod_job_num_id, Tcd.client_prod_job_num_id) = Job_num.client_prod_job_num_id
                                                                        AND Job_num.is_deleted = 0
              LEFT OUTER JOIN Capspay.Ax_Agent Agent ON Agent.agent_id = Ps.agent_id
                                                        AND Agent.is_deleted = 0
              LEFT OUTER JOIN Capspay.Ax_Union_Local un ON ISNULL(tcg.union_local_id, Tch.union_local_id) = Un.union_local_id
                                                           AND Un.is_deleted = 0
              WHERE           tch.is_deleted = 0
                              AND (@P_Client_Id IS NULL
                                    OR Cl.client_id = @P_Client_Id)
                              AND (@P_Project_Id IS NULL
                                    OR Proj.project_id = @P_Project_Id)
                              AND (@P_Union_Local_Id IS NULL
                                    OR Un.union_local_id = @P_Union_Local_Id)
                              AND (@P_Occ_Code IS NULL
                                    OR Sched_occ.occ_code = @P_Occ_Code)
                              AND (@P_Pay_Type IS NULL
                                    OR Tcg.pay_type_id = @P_Pay_Type)
                              AND (@P_Batch_Id IS NULL
                                    OR Pb.batch_id = @P_Batch_Id)
                              AND (@P_Voucher_Num IS NULL
                                    OR Tch.voucher_number = @P_Voucher_Num)
                              AND (@P_Check_Num IS NULL
                                    OR Ps.check_number = @P_Check_Num)
                              AND (@P_All_Ck_Dates = 1
                                    OR (@P_Ck_From_Date IS NULL
                                         OR (Ps.pay_date BETWEEN @P_Ck_From_Date AND @P_Ck_End_Date)))
                              AND (@P_All_Work_Dates = 1
                                    OR ((@P_Work_Start_Date IS NULL
                                          OR ISNULL(Tcg.work_start_date, tcd.g_date) >= @P_Work_Start_Date)
                                        AND (@P_Work_End_Date IS NULL
                                              OR ISNULL(Tcg.work_end_date, tcd.g_date) <= @P_Work_End_Date)))
                              AND (@P_Payment_Status = 1
                                    OR (@P_Payment_Status = 3
                                        AND (Ps.check_number IS NULL
                                              OR Ig.is_sent_to_accounting = 0))
                                    OR (@P_Payment_Status = 2
                                        AND ((Ps.check_number IS NOT NULL
                                               OR Tcha.is_negative_adjustment = 1)
                                             AND Ig.is_sent_to_accounting = 1)))
              UNION ALL
              --Hour card expenses and fringe lines(for all gross lines which has timecard day id is null)
              SELECT          emp_m.ssn AS Ssn,
                              CONCAT(emp_m.last_name, ' ', emp_m.first_name) AS Emp_name,
                              Proj.proj_name,
                              Pb.batch_id,
                              Tcg.work_start_date AS Work_start_date,
                              Tcg.work_end_date AS Work_end_date,
                              CONCAT(Loc.loc_code, '-', proj_loc.zip) AS Location,
                              Cl.client_name,
                              Sched_occ.occ_code,
                              Tcg.pay_type,
                              Tcg.g_hours AS G_hours,
                              Tcg.g_gross AS G_gross,
                              Tcg.pay_rate AS Pay_rate,
                              Tcg.g_calc_pay_rate AS Hourly_scale_rate,
                              un.union_id,
                              Cont.[contract_name] AS contract_type,
                              Agent.agent_num AS Agent,
                              Inv.invoice_num,
                              Ps.check_number,
                              Ps.pay_date AS Check_date,
                              Tcg.rev_mask AS Rev_mask,
                              Tcg.exp_mask AS Exp_mask,
                              Tch.voucher_number,
                              Job_num.prod_job_num AS Job_number,
                              Cl.am_customer_num,
                              Tcg.g_pension_hours,

							  Tcg.pension_Amount,      
							IIF((Ps.check_number IS NOT NULL OR Ig.Is_Checks_Printed =1      
							        OR Tcha.is_negative_adjustment = 1)      
							      AND Ig.is_sent_to_accounting = 1, 'PAID', 'UNPAID') AS Payment_status,     
							  IIF(Ps.check_number IS NOT NULL, 1, IIF(pb.Batch_Description LIKE '%NY IAS RETRO BILLING%' AND ig.Is_Check_Numbers_Assigned=1,1,0)) AS IsCheckNumbersAssigned,      
							  IIF(Tcha.timecard_header_id IS NOT NULL, 1, 0) AS IsAdjustment,      
							  Tcd.timecard_day_id,    
								Pb.Batch_Type AS batchType    
			  INTO #tmp_pre_result_data
              FROM            #temp_tch temptch      
              INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = temptch.timecard_header_id      
                                                                AND tch.is_deleted = 0      
              INNER JOIN      Capspay.Tc_Timecard_Day Tcd ON Tcd.timecard_header_id = Tch.timecard_header_id      
                                                             AND Tcd.is_deleted = 0      
              INNER JOIN      CapsPay.vw_tc_timecard_gross Tcg ON Tcg.timecard_header_id = tch.timecard_header_id      
                                                               AND Tcg.timecard_day_id = Tcd.timecard_day_id      
              INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = temptch.eor_employee_id      
                                                             AND emp.is_deleted = 0      
              INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id      
                                                                      AND emp_m.is_deleted = 0      
                                                                      AND Tcg.is_deleted = 0      
              INNER JOIN      Capspay.Pa_Batch Pb ON Pb.batch_id = Tch.batch_id      
                                                     AND Pb.is_deleted = 0  
												AND	 (ISNULL(@P_Batch_type,'')='' Or 
															 EXISTS (SELECT Batch_Type FROM #tmp_Batch_Type t WHERE t.Batch_Type = pb.Batch_Type ))
              INNER JOIN      Capspay.Cl_Project Proj ON Proj.project_id = Pb.project_id      
                                                         AND Proj.is_deleted = 0      
              INNER JOIN      Capspay.Cl_Client Cl ON Cl.client_id = Proj.client_id      
                                                      AND Cl.is_deleted = 0      
              LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)      
                                                                   AND proj_loc.is_deleted = 0      
              INNER JOIN      Capspay.Su_Location Loc ON Loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)      
                                                         AND Loc.is_deleted = 0      
              INNER JOIN      Capspay.Em_Occupation Occ ON Occ.occupation_id = COALESCE(tcg.occupation_id, Tcd.occupation_id, tch.occupation_id)      
              -- AND Occ.is_deleted = 0      
              INNER JOIN      Capspay.Hg_Schedule_Occupation Sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id      
                                                                          AND Sched_occ.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ps_Pay_Sheet Ps  ON Ps.pay_sheet_id = Tch.pay_sheet_id  
                                             AND Ps.eor_employee_id = temptch.eor_employee_id      
                                             AND Ps.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice Inv ON Inv.invoice_id = Pb.invoice_id      
                                                        AND Inv.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice_Group Ig ON Ig.invoice_group_id = Inv.invoice_group_id      
                                                             AND Ig.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment Tcha ON Tcha.timecard_header_id = temptch.timecard_header_id      
                                                                            AND Tcha.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Hg_Contract Cont ON Cont.contract_id = ISNULL(tcg.contract_id, Tch.contract_id)      
                                                          AND Cont.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num Job_num ON ISNULL(tcg.client_prod_job_num_id, Tcd.client_prod_job_num_id) = Job_num.client_prod_job_num_id      
                                                                        AND Job_num.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Agent Agent ON Agent.agent_id = Ps.agent_id      
                                                        AND Agent.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Union_Local un ON ISNULL(tcg.union_local_id, Tch.union_local_id) = Un.union_local_id      
                                                           AND Un.is_deleted = 0      
              WHERE           tch.is_deleted = 0      
                              AND (@P_Client_Id IS NULL      
                                    OR Cl.client_id = @P_Client_Id)      
                              AND (@P_Project_Id IS NULL      
                                    OR Proj.project_id = @P_Project_Id)      
                              AND (@P_Union_Local_Id IS NULL      
                                    OR Un.union_local_id = @P_Union_Local_Id)      
                              AND (@P_Occ_Code IS NULL      
                                    OR Sched_occ.occ_code = @P_Occ_Code)      
                              AND (@P_Pay_Type IS NULL      
                                    OR Tcg.pay_type_id = @P_Pay_Type)      
                              AND (@P_Batch_Id IS NULL      
                                    OR Pb.batch_id = @P_Batch_Id)      
                              AND (@P_Voucher_Num IS NULL      
                                    OR Tch.voucher_number = @P_Voucher_Num)      
                              AND (@P_Check_Num IS NULL      
                                    OR Ps.check_number = @P_Check_Num)      
                              AND (@P_All_Ck_Dates = 1      
                                    OR (@P_Ck_From_Date IS NULL      
                                         OR (Ps.pay_date BETWEEN @P_Ck_From_Date AND @P_Ck_End_Date)))      
                              AND (@P_All_Work_Dates = 1      
                                    OR ((@P_Work_Start_Date IS NULL      
                                      OR ISNULL(Tcg.work_start_date, tcd.g_date) >= @P_Work_Start_Date)      
                                        AND (@P_Work_End_Date IS NULL      
                                              OR ISNULL(Tcg.work_end_date, tcd.g_date) <= @P_Work_End_Date)))      
                              AND (@P_Payment_Status = 1      
                                    OR (@P_Payment_Status = 3      
                                        AND (Ps.check_number IS NULL  AND ig.Is_Checks_Printed = 0     
                                              OR Ig.is_sent_to_accounting = 0))      
                                    OR (@P_Payment_Status = 2      
                                        AND ((Ps.check_number IS NOT NULL OR Ig.Is_Checks_Printed = 1     
                                               OR Tcha.is_negative_adjustment = 1)      
                                             AND Ig.is_sent_to_accounting = 1)))      
              UNION ALL      
              --Hour card expenses and fringe lines(for all gross lines which has timecard day id is null)      
              SELECT          emp_m.ssn AS Ssn,      
                            CONCAT(emp_m.last_name, ' ', emp_m.first_name) AS Emp_name,      
                              Proj.proj_name,      
                              Pb.batch_id,      
                              Tcg.work_start_date AS Work_start_date,      
                              Tcg.work_end_date AS Work_end_date,      
                              CONCAT(Loc.loc_code, '-', proj_loc.zip) AS Location,      
                              Cl.client_name,      
                              Sched_occ.occ_code,      
                              Tcg.pay_type,      
                              Tcg.g_hours AS G_hours,      
                              Tcg.g_gross AS G_gross,      
                              Tcg.pay_rate AS Pay_rate,      
                              Tcg.g_calc_pay_rate AS Hourly_scale_rate,      
                              un.union_id,      
                              Cont.[contract_name] AS contract_type,      
                              Agent.agent_num AS Agent,      
                              Inv.invoice_num,      
                              Ps.check_number,      
                              Ps.pay_date AS Check_date,      
                              Tcg.rev_mask AS Rev_mask,      
                              Tcg.exp_mask AS Exp_mask,      
                              Tch.voucher_number,      
                              Job_num.prod_job_num AS Job_number,      
                              Cl.am_customer_num,      
                              Tcg.g_pension_hours, 
							  Tcg.pension_Amount,     
                              IIF((Ps.check_number IS NOT NULL OR Ig.Is_Checks_Printed =1      
                                    OR Tcha.is_negative_adjustment = 1)      
                                  AND Ig.is_sent_to_accounting = 1, 'PAID', 'UNPAID') AS Payment_status,      
                              IIF(Ps.check_number IS NOT NULL, 1, IIF(pb.Batch_Description LIKE '%NY IAS RETRO BILLING%' AND ig.Is_Check_Numbers_Assigned=1,1,0)) AS IsCheckNumbersAssigned,      
                              IIF(Tcha.timecard_header_id IS NOT NULL, 1, 0) AS IsAdjustment,      
                              NULL AS timecard_day_id ,    
                              Pb.Batch_Type AS batchType
			  --INTO #tmp_pre_result_data				  
              FROM            #temp_tch temptch      
              INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = temptch.timecard_header_id      
                                                                AND tch.is_deleted = 0      
              INNER JOIN      CapsPay.vw_tc_timecard_gross Tcg ON Tcg.timecard_header_id = tch.timecard_header_id      
              INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = temptch.eor_employee_id      
                                                             AND emp.is_deleted = 0      
              INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id      
                                                                      AND emp_m.is_deleted = 0      
                                                                      AND Tcg.is_deleted = 0      
              INNER JOIN      Capspay.Pa_Batch Pb ON Pb.batch_id = Tch.batch_id      
                                                     AND Pb.is_deleted = 0      
													AND	 (ISNULL(@P_Batch_type,'')='' Or 
															 EXISTS (SELECT Batch_Type FROM #tmp_Batch_Type t WHERE t.Batch_Type = pb.Batch_Type ))
              INNER JOIN      Capspay.Cl_Project Proj ON Proj.project_id = Pb.project_id      
                                                         AND Proj.is_deleted = 0      
              INNER JOIN      Capspay.Cl_Client Cl ON Cl.client_id = Proj.client_id      
                                                      AND Cl.is_deleted = 0      
              LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = isnull(tcg.project_location_id, tch.project_location_id)      
                                                                   AND proj_loc.is_deleted = 0      
              INNER JOIN      Capspay.Su_Location Loc ON Loc.Location_Id = proj_loc.Location_Id      
                                                         AND Loc.is_deleted = 0      
              INNER JOIN      Capspay.Em_Occupation Occ ON Occ.occupation_id = COALESCE(tcg.occupation_id, tch.occupation_id)      
              -- AND Occ.is_deleted = 0      
              INNER JOIN      Capspay.Hg_Schedule_Occupation Sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id      
                                                                          AND Sched_occ.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ps_Pay_Sheet Ps ON Ps.pay_sheet_id = Tch.pay_sheet_id      
                                                                 AND Ps.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice Inv ON Inv.invoice_id = Pb.invoice_id      
                                                        AND Inv.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice_Group Ig ON Ig.invoice_group_id = Inv.invoice_group_id      
                                                             AND Ig.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment Tcha ON Tcha.timecard_header_id = temptch.timecard_header_id      
                                                                            AND Tcha.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Hg_Contract Cont ON Cont.contract_id = ISNULL(tcg.contract_id, Tch.contract_id)      
                                                          AND Cont.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num Job_num ON ISNULL(tcg.client_prod_job_num_id, tch.client_prod_job_num_id) = Job_num.client_prod_job_num_id      
                                                                        AND Job_num.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Agent Agent ON Agent.agent_id = Ps.agent_id      
                                                        AND Agent.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Union_Local un ON ISNULL(tcg.union_local_id, Tch.union_local_id) = Un.union_local_id      
                                                           AND Un.is_deleted = 0      
              WHERE           tch.is_deleted = 0      
                              AND tcg.timecard_day_id IS NULL      
                              AND (@P_Client_Id IS NULL      
                                    OR Cl.client_id = @P_Client_Id)      
                              AND (@P_Project_Id IS NULL      
                                    OR Proj.project_id = @P_Project_Id)      
                              AND (@P_Union_Local_Id IS NULL      
                                    OR Un.union_local_id = @P_Union_Local_Id)      
                              AND (@P_Occ_Code IS NULL      
                                    OR Sched_occ.occ_code = @P_Occ_Code)      
                              AND (@P_Pay_Type IS NULL      
                                    OR Tcg.pay_type_id = @P_Pay_Type)      
                              AND (@P_Batch_Id IS NULL      
                                    OR Pb.batch_id = @P_Batch_Id)      
                              AND (@P_Voucher_Num IS NULL      
                                    OR Tch.voucher_number = @P_Voucher_Num)      
                              AND (@P_Check_Num IS NULL      
                                    OR Ps.check_number = @P_Check_Num)      
                              AND (@P_All_Ck_Dates = 1      
                                    OR (@P_Ck_From_Date IS NULL      
                                         OR (Ps.pay_date BETWEEN @P_Ck_From_Date AND @P_Ck_End_Date)))      
                              AND (@P_All_Work_Dates = 1      
                                    OR ((@P_Work_Start_Date IS NULL      
                                          OR Tcg.work_start_date >= @P_Work_Start_Date)      
                                        AND (@P_Work_End_Date IS NULL      
                                              OR Tcg.work_end_date <= @P_Work_End_Date)))      
                              AND (@P_Payment_Status = 1      
                                     OR (@P_Payment_Status = 3      
                                        AND (Ps.check_number IS NULL  AND ig.Is_Checks_Printed = 0     
                                              OR Ig.is_sent_to_accounting = 0))      
                                    OR (@P_Payment_Status = 2      
                                        AND ((Ps.check_number IS NOT NULL OR Ig.Is_Checks_Printed = 1     
                                               OR Tcha.is_negative_adjustment = 1)      
                                             AND Ig.is_sent_to_accounting = 1)))       
              UNION ALL      
              --Expenses      
              SELECT          emp_m.ssn AS Ssn,      
                              CONCAT(emp_m.last_name, ' ', emp_m.first_name) AS Emp_name,      
                              Proj.proj_name,      
                              Pb.batch_id,      
                              Tce.expense_date AS Work_start_date,      
                              Tce.expense_date AS Work_end_date,      
                              CONCAT(Loc.loc_code, '-', proj_loc.zip) AS Location,      
                              Cl.client_name,      
                              Sched_occ.occ_code,      
                              Exp_def.am_pay_code,      
                              Tce.expense_quantity AS G_hours,      
                              Tce.expense_amount AS G_gross,      
                              ISNULL(tch.pay_rate, Tce.expense_rate) AS Pay_rate,      
                              Tce.expense_rate AS Hourly_scale_rate,      
                              Un.union_id,      
                              Cont.[contract_name] AS contract_type,      
                              Agent.agent_num AS Agent,      
                              Inv.invoice_num,      
                              Ps.check_number,      
                              Ps.pay_date AS Check_date,      
                              NULL AS Rev_mask,      
                              NULL AS Exp_mask,      
                              Tch.voucher_number,      
                              Job_num.prod_job_num AS Job_number,      
                              Cl.am_customer_num,      
                              0 AS G_pension_hours,
 							  0 AS pension_Amount,      
                                IIF((Ps.check_number IS NOT NULL OR Ig.Is_Checks_Printed =1      
                                    OR Tcha.is_negative_adjustment = 1)      
                                  AND Ig.is_sent_to_accounting = 1, 'PAID', 'UNPAID') AS Payment_status,      
                              IIF(Ps.check_number IS NOT NULL, 1, IIF(pb.Batch_Description LIKE '%NY IAS RETRO BILLING%' AND ig.Is_Check_Numbers_Assigned=1,1,0)) AS IsCheckNumbersAssigned,      
                              IIF(Tcha.timecard_header_id IS NOT NULL, 1, 0) AS IsAdjustment,      
                              Tce.timecard_expense_id ,    
                              Pb.Batch_Type AS batchType    
              FROM            #temp_tch temptch      
              INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = temptch.timecard_header_id      
                                                                AND tch.is_deleted = 0      
              INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id      
                                                     AND Pb.is_deleted = 0      
													 AND	 (ISNULL(@P_Batch_type,'')='' Or 
															 EXISTS (SELECT Batch_Type FROM #tmp_Batch_Type t WHERE t.Batch_Type = pb.Batch_Type ))              INNER JOIN      CapsPay.vw_tc_expense tce ON Tce.timecard_header_id = Tch.timecard_header_id      
                                                        AND Tce.is_deleted = 0      
                                                        AND tch.timecard_type_id != 5      
              INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = temptch.eor_employee_id      
                                     AND emp.is_deleted = 0      
              INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id      
                                                                      AND emp_m.is_deleted = 0      
              INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id      
                                                         AND Proj.is_deleted = 0      
              INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id      
                                                      AND Cl.is_deleted = 0      
              LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id)      
                                                                   AND proj_loc.is_deleted = 0      
              INNER JOIN      Capspay.Su_Location loc ON Loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)      
                                                         AND Loc.is_deleted = 0      
              INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id      
              --AND Occ.is_deleted = 0      
              INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id      
                                                                          AND Sched_occ.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id      
                                                                                                                  AND Ps.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id      
                                                        AND Inv.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Inv.invoice_group_id      
                                                             AND Ig.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = temptch.timecard_header_id      
                                                                            AND Tcha.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Hg_Contract cont ON Cont.contract_id = Tch.contract_id      
                                                          AND Cont.is_deleted = 0      
              --LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Cont.contract_type_id      
              --                                                      AND Cont_type.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num job_num ON Tch.client_prod_job_num_id = Job_num.client_prod_job_num_id      
                                                                        AND Job_num.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Agent agent ON Agent.agent_id = Ps.agent_id      
                                  AND Agent.is_deleted = 0      
              LEFT OUTER JOIN Capspay.As_Expense_Definition exp_def ON Exp_def.expense_definition_id = Tce.expense_definition_id      
                                                                       AND Exp_def.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Union_Local un ON Tch.union_local_id = Un.union_local_id      
                                                           AND Un.is_deleted = 0      
              WHERE           tch.is_deleted = 0      
                              /*AND (@P_Eor_Employee_Id IS NULL      
                                    OR tch.eor_employee_id = @P_Eor_Employee_Id)*/      
                              AND (@P_Client_Id IS NULL      
                                    OR Cl.client_id = @P_Client_Id)      
                              AND (@P_Project_Id IS NULL      
                                    OR Proj.project_id = @P_Project_Id)      
                              AND (@P_Union_Local_Id IS NULL      
                                    OR Un.union_local_id = @P_Union_Local_Id)      
                              AND (@P_Occ_Code IS NULL      
                                    OR sched_occ.occ_code = @P_Occ_Code)      
                              AND (@P_Pay_Type IS NULL      
                                    OR tce.pay_type_id = @P_Pay_Type)      
                              AND (@P_Batch_Id IS NULL      
                                    OR Pb.batch_id = @P_Batch_Id)      
                              AND (@P_Voucher_Num IS NULL      
                                    OR Tch.voucher_number = @P_Voucher_Num)      
                              AND (@P_Check_Num IS NULL      
                                    OR Ps.check_number = @P_Check_Num)      
                              AND (@P_All_Ck_Dates = 1      
                                    OR (@P_Ck_From_Date IS NULL      
                                         OR (Ps.pay_date BETWEEN @P_Ck_From_Date AND @P_Ck_End_Date)))      
                              AND (@P_All_Work_Dates = 1      
                                    OR (@P_Work_Start_Date IS NULL      
                                         OR Tce.expense_date BETWEEN @P_Work_Start_Date AND @P_Work_End_Date))      
                              AND (@P_Payment_Status = 1      
                                     OR (@P_Payment_Status = 3      
                                        AND (Ps.check_number IS NULL  AND ig.Is_Checks_Printed = 0     
                                              OR Ig.is_sent_to_accounting = 0))      
                                    OR (@P_Payment_Status = 2      
                                        AND ((Ps.check_number IS NOT NULL OR Ig.Is_Checks_Printed = 1     
                                               OR Tcha.is_negative_adjustment = 1)      
                                             AND Ig.is_sent_to_accounting = 1)))       
              UNION ALL      
              --Other Pay      
              SELECT          emp_m.ssn AS Ssn,      
                              CONCAT(emp_m.last_name, ' ', emp_m.first_name) AS Emp_name,      
                              Proj.proj_name,      
                              Pb.batch_id,      
                              Tco.other_pay_date AS Work_start_date,      
                              Tco.other_pay_date AS Work_end_date,      
                              CONCAT(Loc.loc_code, '-', proj_loc.zip) AS Location,      
                              Cl.client_name,      
                              Sched_occ.occ_code,      
                              Other_pay_def.am_pay_code,      
                              Tco.other_pay_quantity AS G_hours,      
                              Tco.other_pay_total_gross AS G_gross,      
                              ISNULL(tch.pay_rate, Tco.other_pay_rate) AS Pay_rate,      
                              Tco.other_pay_rate AS Hourly_scale_rate,      
                              Un.union_id,      
                              Cont.[contract_name] AS contract_type,      
                              Agent.agent_num AS Agent,      
                              Inv.invoice_num,      
                              Ps.check_number,      
                              Ps.pay_date AS Check_date,      
                              NULL AS Rev_mask,      
                              NULL AS Exp_mask,      
                              Tch.voucher_number,      
                              Job_num.prod_job_num AS Job_number,      
                              Cl.am_customer_num,      
                              0 AS G_pension_hours,
                              0 AS pension_Amount,      
                             IIF((Ps.check_number IS NOT NULL OR Ig.Is_Checks_Printed =1      
                                    OR Tcha.is_negative_adjustment = 1)      
                                  AND Ig.is_sent_to_accounting = 1, 'PAID', 'UNPAID') AS Payment_status,      
                              IIF(Ps.check_number IS NOT NULL, 1, IIF(pb.Batch_Description LIKE '%NY IAS RETRO BILLING%' AND ig.Is_Check_Numbers_Assigned=1,1,0)) AS IsCheckNumbersAssigned,      
          IIF(Tcha.timecard_header_id IS NOT NULL, 1, 0) AS IsAdjustment,      
                              Tco.timecard_other_pay_id  ,    
                             Pb.Batch_Type AS batchType    
              FROM            #temp_tch temptch      
              INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = temptch.timecard_header_id      
                                                                AND tch.is_deleted = 0      
              INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id      
                                                     AND Pb.is_deleted = 0      
													AND	 (ISNULL(@P_Batch_type,'')='' Or 
															 EXISTS (SELECT Batch_Type FROM #tmp_Batch_Type t WHERE t.Batch_Type = pb.Batch_Type ))
              INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ON Tco.timecard_header_id = Tch.timecard_header_id      
                                                          AND Tco.is_deleted = 0      
                                                          AND tch.timecard_type_id != 5      
              INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = temptch.eor_employee_id      
                                                             AND emp.is_deleted = 0      
              INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id      
                                                                      AND emp_m.is_deleted = 0      
              INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id      
                                                         AND Proj.is_deleted = 0      
              INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id      
                                                      AND Cl.is_deleted = 0      
              LEFT JOIN       Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id      
                                                                   AND proj_loc.is_deleted = 0      
              INNER JOIN      Capspay.Su_Location loc ON loc.Location_Id = proj_loc.Location_Id      
                                                         AND Loc.is_deleted = 0      
              INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id      
              --AND Occ.is_deleted = 0      
              INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id      
                                                                          AND Sched_occ.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id      
                                                                                                                  AND Ps.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id      
                                                        AND Inv.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Inv.invoice_group_id      
                                                             AND Ig.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = temptch.timecard_header_id      
                                                                            AND Tcha.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Hg_Contract cont ON Cont.contract_id = Tch.contract_id      
                                                          AND Cont.is_deleted = 0      
              --LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Cont.contract_type_id      
              --                                                      AND Cont_type.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num job_num ON Tch.client_prod_job_num_id = Job_num.client_prod_job_num_id      
                                                                        AND Job_num.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Agent agent ON Agent.agent_id = Ps.agent_id      
                                                        AND Agent.is_deleted = 0      
              LEFT OUTER JOIN Capspay.As_Other_Pay_Definition other_pay_def ON Other_pay_def.other_pay_definition_id = Tco.other_pay_definition_id      
                                                                               AND Other_pay_def.is_deleted = 0      
              LEFT OUTER JOIN Capspay.Ax_Union_Local un ON Tch.union_local_id = Un.union_local_id      
                                                           AND Un.is_deleted = 0      
              WHERE           tch.is_deleted = 0      
                              /*AND (@P_Eor_Employee_Id IS NULL      
                                    OR tch.eor_employee_id = @P_Eor_Employee_Id)*/      
                              AND (@P_Client_Id IS NULL      
                                    OR Cl.client_id = @P_Client_Id)      
                              AND (@P_Project_Id IS NULL      
                                    OR Proj.project_id = @P_Project_Id)      
                              AND (@P_Union_Local_Id IS NULL      
                                    OR Un.union_local_id = @P_Union_Local_Id)      
                              AND (@P_Occ_Code IS NULL      
                                    OR sched_occ.occ_code = @P_Occ_Code)      
                              AND (@P_Pay_Type IS NULL      
                                    OR tco.pay_type_id = @P_Pay_Type)      
                              AND (@P_Batch_Id IS NULL      
                                    OR Pb.batch_id = @P_Batch_Id)      
                              AND (@P_Voucher_Num IS NULL      
                                    OR Tch.voucher_number = @P_Voucher_Num)      
                              AND (@P_Check_Num IS NULL      
                                    OR Ps.check_number = @P_Check_Num)      
                              AND (@P_All_Ck_Dates = 1      
                                    OR (@P_Ck_From_Date IS NULL      
                                         OR (Ps.pay_date BETWEEN @P_Ck_From_Date AND @P_Ck_End_Date)))      
                              AND (@P_All_Work_Dates = 1      
                                    OR (@P_Work_Start_Date IS NULL      
                                         OR Tco.other_pay_date BETWEEN @P_Work_Start_Date AND @P_Work_End_Date))      
                              AND (@P_Payment_Status = 1      
                                    OR (@P_Payment_Status = 3      
                                        AND (Ps.check_number IS NULL  AND ig.Is_Checks_Printed = 0     
                                              OR Ig.is_sent_to_accounting = 0))      
                                    OR (@P_Payment_Status = 2      
                                        AND ((Ps.check_number IS NOT NULL OR Ig.Is_Checks_Printed = 1     
                                               OR Tcha.is_negative_adjustment = 1)      
                                             AND Ig.is_sent_to_accounting = 1))) 


      SELECT TOP 0 *,
                   NULL AS offsetRecordsCount,
                   '01-details' AS Detail_type
      INTO   #tmp_result
      FROM   #tmp_pre_result

      ALTER TABLE #tmp_result
        ADD id INT IDENTITY

      SET @P_Order_By = ISNULL(@P_Order_By, 'checkDate')
      SET @Sql = 'Insert Into #tmp_result Select *, null as offsetRecordsCount,''01-details'' AS detail_type From #tmp_pre_result ORDER BY '
                 + @P_Order_By + ' OFFSET '
                 + CONVERT(VARCHAR, @P_Pageoffset)
                 + ' ROWS FETCH NEXT '
                 + CONVERT(VARCHAR, @P_Pagelimit)
                 + ' ROWS ONLY'

      EXEC sp_executesql
        @Sql

      INSERT INTO #tmp_result
      SELECT '' AS Ssn,
             '' AS Emp_name,
             '' AS Proj_name,
             0 AS Batch_id,
             '' AS Work_start_date,
             '' AS Work_end_date,
             '' AS Location,
             '' AS Client_name,
             '' AS Occ_code,
             '' AS Pay_type,
             SUM(payunits) AS G_hours,
             SUM(payamount) AS G_gross,
             0 AS Hourly_scale_rate,
             0 AS G_calc_pay_rate,
             '' AS Union_id,
             '' AS Contract_type,
             '' AS Agent,
             0 AS Invoice_num,
             0 AS Check_number,
             '' AS Check_date,
             '' AS Rev_mask,
             '' AS Exp_mask,
             '' AS Voucher_number,
             '' AS Job_number,
             '' AS Am_customer_num,
             SUM(pensionhours) AS G_pension_hours,
             SUM(paidamount) AS paidAmount,
             '' AS Payment_status,
             0 AS IsCheckNumbersAssigned,
             0 AS IsAdjustment,
             '' AS Consolidated_by,
             COUNT(*) AS offsetRecordsCount,
             '02-Totals' AS Detail_type
      FROM   #tmp_pre_result

      SELECT *
      FROM   #tmp_result
      ORDER  BY
        id

      IF OBJECT_ID('tempdb..#tmp_result') IS NOT NULL
        DROP TABLE #tmp_result;

      IF OBJECT_ID('tempdb..#tmp_pre_result') IS NOT NULL
        DROP TABLE #tmp_pre_result;
  END 
GO
