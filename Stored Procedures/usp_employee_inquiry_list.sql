DROP PROCEDURE CapsPay.usp_employee_inquiry_list

GO

CREATE PROCEDURE CapsPay.usp_employee_inquiry_list (@p_ssn             VARCHAR(10),
                                               @p_client_id       INT,
                                               @p_project_id      INT,
                                               @p_union_id        INT,
                                               @p_occ_id          INT,
                                               @p_pay_type        INT,
                                               @p_batch_id        BIGINT,
                                               @p_voucher_num     VARCHAR(100),
                                               @p_check_num       VARCHAR(100),
                                               @p_all_work_dates  BIT,
                                               @p_work_start_date DATE,
                                               @p_work_end_date   DATE,
                                               @p_all_ck_dates    BIT,
                                               @p_ck_From_Date    DATE,
                                               @p_ck_End_Date     DATE,
                                               @p_consolidated_By VARCHAR(10),--1 None, 2 batch, 3 check
                                               @p_payment_Status  TINYINT,--1 both, 2 paid, 3 unpaid
                                               @p_pageOffset      SMALLINT,
                                               @p_pageLimit       SMALLINT)
AS
  BEGIN
      --IF @p_ssn IS NULL RETURN
      SELECT          proj.proj_name,
                      pb.batch_id,
                      MIN(tcd.work_start_date) AS work_start_date,
                      MAX(tcd.work_end_date) AS work_end_date,
                      concat(loc.loc_code, '-', loc.zip) AS Location,
                      cl.client_name,
                      sched_occ.occ_code,
                      tcg.pay_type,
                      SUM(tcg.g_hours) AS G_Hours,
                      SUM(tcg.g_gross) AS g_gross,
                      tcg.g_calc_pay_rate
      FROM            CapsPay.tc_timecard_header tch
      INNER JOIN      CapsPay.tc_timecard_day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                     AND tcd.is_deleted = 0
      INNER JOIN      CapsPay.pa_batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
      INNER JOIN      CapsPay.cl_project proj ON proj.project_id = pb.project_id
                                                 AND proj.is_deleted = 0
      INNER JOIN      CapsPay.cl_client cl ON cl.client_id = proj.client_id
                                              AND cl.is_deleted = 0
      INNER JOIN      CapsPay.em_project_employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                              AND proj_emp.is_deleted = 0
      INNER JOIN      CapsPay.em_employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                    AND cl_emp.is_deleted = 0
      INNER JOIN      CapsPay.eo_eor_employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                     AND emp.is_deleted = 0
      INNER JOIN      CapsPay.eo_eor_employee_master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
      INNER JOIN      CapsPay.su_location loc ON loc.location_id = tcd.location_id
                                                 AND loc.is_deleted = 0
      INNER JOIN      CapsPay.em_occupation occ ON occ.occupation_id = tcd.occupation_id
                                                   AND occ.is_deleted = 0
      INNER JOIN      CapsPay.hg_schedule_occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                  AND sched_occ.is_deleted = 0
      INNER JOIN      CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                       AND tcg.is_deleted = 0
                                                       AND tcg.timecard_day_id = tcd.timecard_day_id
      LEFT OUTER JOIN CapsPay.ps_pay_sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                 AND ps.is_deleted = 0
      LEFT OUTER JOIN CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                                AND inv.is_deleted = 0
      LEFT OUTER JOIN CapsPay.pr_invoice_group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                     AND ig.is_deleted = 0
      LEFT OUTER JOIN CapsPay.tc_timecard_header_adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_adjustment_id
                                                                    AND tcha.is_deleted = 0
      WHERE           (@p_ssn IS NULL
                        OR emp_m.ssn = @p_ssn)
                      AND (@p_client_id IS NULL
                            OR cl.client_id = @p_client_id)
                      AND (@p_project_id IS NULL
                            OR proj.project_id = @p_project_id)
                      AND (@p_union_id IS NULL
                            OR tcd.union_local_id = @p_union_id)
                      AND (@p_occ_id IS NULL
                            OR occ.occupation_id = @p_occ_id)
                      AND (@p_pay_type IS NULL
                            OR tcg.pay_type_id = @p_pay_type)
                      AND (@p_batch_id IS NULL
                            OR pb.batch_id = @p_batch_id)
                      AND (@p_voucher_num IS NULL
                            OR tch.voucher_number = @p_voucher_num)
                      AND (@p_check_num IS NULL
                            OR ps.check_number = @p_check_num)
                      AND (@p_all_ck_dates = 1
                            OR (@p_ck_From_Date IS NULL
                                 OR (ps.pay_date BETWEEN @p_ck_From_Date AND @p_ck_End_Date)))
                      AND (@p_all_work_dates = 1
                            OR ((@p_work_start_date IS NULL
                                  OR tcd.work_start_date = @p_work_start_date)
                                AND (@p_work_end_date IS NULL
                                      OR tcd.work_end_date = @p_work_end_date)))
                      AND (@p_payment_Status = 1
                            OR (@p_payment_Status = 3
                                AND ((COALESCE(ps.check_number, 0) = 0)
                                      OR (COALESCE(ig.is_sent_to_accounting, 0) = 0)))
                            OR (@p_payment_Status = 2
                                AND (((COALESCE(ps.check_number, 0) > 0)
                                       OR (tcha.is_negative_adjustment = 1))
                                     AND (COALESCE(ig.is_sent_to_accounting, 0) = 1))))
      GROUP           BY
        proj.proj_name,
        pb.batch_id,
        iif(@p_consolidated_By = 1, tcd.timecard_day_id, iif(@p_consolidated_By = 3, ps.check_number, NULL)),
        concat(loc.loc_code, '-', loc.zip),
        cl.client_name,
        sched_occ.occ_code,
        tcg.pay_type,
        tch.timecard_header_id,
        tcg.g_calc_pay_rate
      ORDER BY proj_name,batch_id, work_start_date, pay_type OFFSET @p_pageOffset ROWS FETCH NEXT @p_pageLimit ROWS ONLY
  END

GO