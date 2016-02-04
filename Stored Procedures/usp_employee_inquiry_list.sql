DROP PROCEDURE Capspay.Usp_employee_inquiry_list

Go

CREATE PROCEDURE Capspay.usp_employee_inquiry_list (@P_Ssn             VARCHAR(10),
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

      SELECT ssn,
             emp_name,
             proj_name,
             batch_id,
             MIN(work_start_date) AS work_start_date,
             MAX(work_end_date) AS work_end_date,
             location,
             client_name,
             occ_code,
             pay_type,
             SUM(g_hours) AS g_hours,
             SUM(g_gross) AS g_gross,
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
             SUM(g_pension_hours) AS g_pension_hours,
             payment_status,
             iif(@P_Consolidated_By = 0, timecard_day_id, @P_Consolidated_By) AS Consolidated_By
      INTO   #tmp_pre_result
      FROM   (SELECT          emp_m.ssn,
                              concat(emp_m.last_name, ' ', emp_m.first_name) AS emp_name,
                              proj.proj_name,
                              pb.batch_id,
                              tcd.work_start_date AS work_start_date,
                              tcd.work_end_date AS work_end_date,
                              concat(loc.loc_code, '-', loc.zip) AS Location,
                              cl.client_name,
                              sched_occ.occ_code,
                              tcg.pay_type,
                              tcg.g_hours AS G_Hours,
                              tcg.g_gross AS g_gross,
                              tcg.hourly_scale_rate,
                              tcg.g_calc_pay_rate,
                              tcd.union_id,
                              cont_type.contract_type,
                              agent.agent_num AS agent,
                              inv.invoice_num,
                              ps.check_number,
                              ps.pay_date AS check_date,
                              NULL AS rev_mask,
                              NULL AS exp_mask,
                              tch.voucher_number,
                              job_num.prod_job_num AS job_number,
                              cl.am_customer_num,
                              tcg.g_pension_hours,
                              iif((ps.check_number IS NOT NULL
                                    OR tcha.is_negative_adjustment = 1)
                                  AND ig.is_sent_to_accounting = 1, 'Paid', 'Unpaid') AS Payment_Status,
                              tcd.timecard_day_id
              FROM            Capspay.Tc_Timecard_Header tch
              INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                             AND tcd.is_deleted = 0
              INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
              INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                      AND cl.is_deleted = 0
              INNER JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                      AND proj_emp.is_deleted = 0
              INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                            AND cl_emp.is_deleted = 0
              INNER JOIN      Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                             AND emp.is_deleted = 0
              INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
              INNER JOIN      Capspay.Su_Location loc ON loc.location_id = tcd.location_id
                                                         AND loc.is_deleted = 0
              INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tcd.occupation_id
                                                           AND occ.is_deleted = 0
              INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                          AND sched_occ.is_deleted = 0
              INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.is_deleted = 0
                                                               AND tcg.timecard_day_id = tcd.timecard_day_id
              LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND ps.is_deleted = 0
              LEFT OUTER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                        AND inv.is_deleted = 0
              LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                             AND ig.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_adjustment_id
                                                                            AND tcha.is_deleted = 0
              LEFT OUTER JOIN Capspay.Hg_Contract cont ON cont.contract_id = tcd.contract_id
                                                          AND cont.is_deleted = 0
              LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                                    AND cont_type.is_deleted = 0
              LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num job_num ON tcd.client_prod_job_num_id = job_num.client_prod_job_num_id
                                                                        AND job_num.is_deleted = 0
              LEFT OUTER JOIN Capspay.Ax_Agent agent ON agent.agent_id = ps.agent_id
                                                        AND agent.is_deleted = 0
              WHERE           (@P_Ssn IS NULL
                                OR emp_m.ssn = @P_Ssn)
                              AND (@P_Client_Id IS NULL
                                    OR cl.client_id = @P_Client_Id)
                              AND (@P_Project_Id IS NULL
                                    OR proj.project_id = @P_Project_Id)
                              AND (@P_Union_Id IS NULL
                                    OR tcd.union_local_id = @P_Union_Id)
                              AND (@P_Occ_Id IS NULL
                                    OR occ.occupation_id = @P_Occ_Id)
                              AND (@P_Pay_Type IS NULL
                                    OR tcg.pay_type_id = @P_Pay_Type)
                              AND (@P_Batch_Id IS NULL
                                    OR pb.batch_id = @P_Batch_Id)
                              AND (@P_Voucher_Num IS NULL
                                    OR tch.voucher_number = @P_Voucher_Num)
                              AND (@P_Check_Num IS NULL
                                    OR ps.check_number = @P_Check_Num)
                              AND (@P_All_Ck_Dates = 1
                                    OR (@P_Ck_From_Date IS NULL
                                         OR (ps.pay_date BETWEEN @P_Ck_From_Date AND @P_Ck_End_Date)))
                              AND (@P_All_Work_Dates = 1
                                    OR ((@P_Work_Start_Date IS NULL
                                          OR tcd.work_start_date = @P_Work_Start_Date)
                                        AND (@P_Work_End_Date IS NULL
                                              OR tcd.work_end_date = @P_Work_End_Date)))
                              AND (@P_Payment_Status = 1
                                    OR (@P_Payment_Status = 3
                                        AND (ps.check_number IS NULL
                                              OR ig.is_sent_to_accounting = 0))
                                    OR (@P_Payment_Status = 2
                                        AND ((ps.check_number IS NOT NULL
                                               OR tcha.is_negative_adjustment = 1)
                                             AND ig.is_sent_to_accounting = 1)))) AS a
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

      SET @P_Order_By = isnull(@P_Order_By, 'check_date')
      SET @Sql = 'Select *, ''01-details'' AS detail_type Into #tmp_result From #tmp_pre_result ORDER BY '
                 + @P_Order_By + ' OFFSET '
                 + CONVERT(VARCHAR, @P_Pageoffset)
                 + ' ROWS FETCH NEXT '
                 + CONVERT(VARCHAR, @P_Pagelimit)
                 + ' ROWS ONLY'

      EXEC sp_executesql
        @Sql

      INSERT INTO #tmp_result
      SELECT '' AS SSN,
             '' AS Proj_Name,
             0 AS Batch_Id,
             '' AS Client_Name,
             '' AS Occ_Code,
             '' AS Pay_Type,
             SUM(g_hours) AS g_hours,
             SUM(g_gross) AS g_gross,
             NULL AS Hourly_Scale_Rate,
             NULL AS G_Calc_Pay_Rate,
             '' AS Union_Id,
             '' AS Contract_Type,
             '' AS agent,
             0 AS Invoice_Num,
             0 AS Check_Number,
             '' AS check_date,
             '' AS Voucher_Number,
             '' AS job_number,
             '' AS Am_Customer_Num,
             SUM(g_pension_hours) AS g_pension_hours,
             '02-Totals' AS detail_type
      FROM   #tmp_pre_result

      SELECT *
      FROM   #tmp_result
  END

Go