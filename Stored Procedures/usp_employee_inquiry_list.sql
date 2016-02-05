DROP PROCEDURE [CapsPay].[usp_employee_inquiry_list]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_employee_inquiry_list] (@P_Ssn             VARCHAR(10),
                                                    @P_Client_Id       INT,
                                                    @P_Project_Id      INT,
                                                    @P_Union_Id        INT,
                                                    @P_Occ_Id          INT,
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
SET Nocount ON;
SET TRANSACTION Isolation Level READ Uncommitted;
BEGIN
    DECLARE @Sql NVARCHAR(4000);

    IF OBJECT_ID('tempdb..#tmp_result') IS NOT NULL
      DROP TABLE #tmp_result

    IF OBJECT_ID('tempdb..#tmp_pre_result') IS NOT NULL
      DROP TABLE #tmp_pre_result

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
           g_calc_pay_rate AS payRate,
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
           payment_status AS paymentStatus,	
           iif(@P_Consolidated_By = 0, timecard_day_id, @P_Consolidated_By) AS consolidatedBy
    INTO   #tmp_pre_result
    FROM   (SELECT          Emp_m.ssn,
                            concat(Emp_m.last_name, ' ', Emp_m.first_name) AS Emp_name,
                            Proj.proj_name,
                            Pb.batch_id,
                            Tcd.work_start_date AS Work_start_date,
                            Tcd.work_end_date AS Work_end_date,
                            concat(Loc.loc_code, '-', Loc.zip) AS Location,
                            Cl.client_name,
                            Sched_occ.occ_code,
                            Tcg.pay_type,
                            Tcg.g_hours AS G_hours,
                            Tcg.g_gross AS G_gross,
                            Tcg.hourly_scale_rate,
                            Tcg.g_calc_pay_rate,
                            Tcd.union_id,
                            Cont_type.contract_type,
                            Agent.agent_num AS Agent,
                            Inv.invoice_num,
                            Ps.check_number,
                            Ps.pay_date AS Check_date,
                            tcg.rev_mask AS Rev_mask,
                            tcg.exp_mask AS Exp_mask,
                            Tch.voucher_number,
                            Job_num.prod_job_num AS Job_number,
                            Cl.am_customer_num,
                            Tcg.g_pension_hours,
                            iif((Ps.check_number IS NOT NULL
                                  OR Tcha.is_negative_adjustment = 1)
                                AND Ig.is_sent_to_accounting = 1, 'Paid', 'Unpaid') AS Payment_status,
                            Tcd.timecard_day_id
            FROM            Capspay.Tc_Timecard_Header tch
            INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                           AND Tcd.is_deleted = 0
            INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                   AND Pb.is_deleted = 0
            INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                       AND Proj.is_deleted = 0
            INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                    AND Cl.is_deleted = 0
            INNER JOIN      Capspay.Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Tch.project_employee_id
                                                                    AND Proj_emp.is_deleted = 0
            INNER JOIN      Capspay.Em_Employee cl_emp ON Cl_emp.employee_id = Proj_emp.employee_id
                                                          AND Cl_emp.is_deleted = 0
            INNER JOIN      Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Cl_emp.eor_employee_id
                                                           AND Emp.is_deleted = 0
            INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                    AND Emp_m.is_deleted = 0
            INNER JOIN      Capspay.Su_Location loc ON Loc.location_id = Tcd.location_id
                                                       AND Loc.is_deleted = 0
            INNER JOIN      Capspay.Em_Occupation occ ON Occ.occupation_id = Tcd.occupation_id
                                                         AND Occ.is_deleted = 0
            INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                        AND Sched_occ.is_deleted = 0
            INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                             AND Tcg.is_deleted = 0
                                                             AND Tcg.timecard_day_id = Tcd.timecard_day_id
            LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                       AND Ps.is_deleted = 0
            LEFT OUTER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_id = Pb.invoice_id
                                                      AND Inv.is_deleted = 0
            LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Inv.invoice_group_id
                                                           AND Ig.is_deleted = 0
            LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_adjustment_id
                                                                          AND Tcha.is_deleted = 0
            LEFT OUTER JOIN Capspay.Hg_Contract cont ON Cont.contract_id = Tcd.contract_id
                                                        AND Cont.is_deleted = 0
            LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Cont.contract_type_id
                                                                  AND Cont_type.is_deleted = 0
            LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num job_num ON Tcd.client_prod_job_num_id = Job_num.client_prod_job_num_id
                                                                      AND Job_num.is_deleted = 0
            LEFT OUTER JOIN Capspay.Ax_Agent agent ON Agent.agent_id = Ps.agent_id
                                                      AND Agent.is_deleted = 0
            WHERE           (@P_Ssn IS NULL
                              OR Emp_m.ssn = @P_Ssn)
                            AND (@P_Client_Id IS NULL
                                  OR Cl.client_id = @P_Client_Id)
                            AND (@P_Project_Id IS NULL
                                  OR Proj.project_id = @P_Project_Id)
                            AND (@P_Union_Id IS NULL
                                  OR Tcd.union_local_id = @P_Union_Id)
                            AND (@P_Occ_Id IS NULL
                                  OR Occ.occupation_id = @P_Occ_Id)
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
                                        OR Tcd.work_start_date >= @P_Work_Start_Date)
                                      AND (@P_Work_End_Date IS NULL
                                            OR Tcd.work_end_date <= @P_Work_End_Date)))
                            AND (@P_Payment_Status = 1
                                  OR (@P_Payment_Status = 3
                                      AND (Ps.check_number IS NULL
                                            OR Ig.is_sent_to_accounting = 0))
                                  OR (@P_Payment_Status = 2
                                      AND ((Ps.check_number IS NOT NULL
                                             OR Tcha.is_negative_adjustment = 1)
                                           AND Ig.is_sent_to_accounting = 1)))) AS A
    GROUP  BY
      ssn,
      emp_name,
      proj_name,
      batch_id,
      location,
      client_name,
      occ_code,
      pay_type,
      hourly_scale_rate,
      g_calc_pay_rate,
      union_id,
      contract_type,
      agent,
      invoice_num,
      check_number,
      check_date,
      rev_mask,
      exp_mask,
      voucher_number,
      job_number,
      am_customer_num,
      payment_status,
      iif(@P_Consolidated_By = 0, timecard_day_id, @P_Consolidated_By)

    SELECT TOP 0 *,
                 '01-details' AS Detail_type
    INTO   #tmp_result
    FROM   #tmp_pre_result

    ALTER TABLE #tmp_result ADD id INT IDENTITY
    
    SET @P_Order_By = isnull(@P_Order_By, 'checkDate')
    SET @Sql = 'Insert Into #tmp_result Select *, ''01-details'' AS detail_type From #tmp_pre_result ORDER BY '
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
           '' AS location,
           '' AS Client_name,
           '' AS Occ_code,
           '' AS Pay_type,
           SUM(payUnits) AS G_hours,
           SUM(payAmount) AS G_gross,
           0 AS Hourly_scale_rate,
           0 AS G_calc_pay_rate,
           '' AS Union_id,
           '' AS Contract_type,
           '' AS Agent,
           0 AS Invoice_num,
           0 AS Check_number,
           '' AS Check_date,
           '' AS rev_mask,
           '' AS exp_mask,
           '' AS Voucher_number,
           '' AS Job_number,
           '' AS Am_customer_num,
           SUM(pensionHours) AS G_pension_hours,
           '' AS Payment_status,
           '' AS Consolidated_by,
           '02-Totals' AS Detail_type
    FROM   #tmp_pre_result

    SELECT *
    FROM   #tmp_result ORDER BY id

    IF OBJECT_ID('tempdb..#tmp_result') IS NOT NULL
      DROP TABLE #tmp_result

    IF OBJECT_ID('tempdb..#tmp_pre_result') IS NOT NULL
      DROP TABLE #tmp_pre_result
END


GO