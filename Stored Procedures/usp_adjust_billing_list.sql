DROP PROCEDURE [CapsPay].[usp_adjust_billing_list]

Go

CREATE PROCEDURE [CapsPay].[usp_adjust_billing_list] @P_Invoice_Group_Id BIGINT,
                                                     @P_Eor_Employee_Id  INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      --  --------------------------
      SELECT     tcb.timecard_billing_id AS timecardBillingId,
                 tcb.timecard_header_id AS timecardHeaderId,
                 iif(tcb.line_type = 'F', tcb.line_type_id, NULL) AS feeTypeId,
                 iif(tcb.line_type = 'T', tcb.line_type_id, NULL) AS taxTypeId,
                 iif(tcb.line_type = 'W', tcb.line_type_id, NULL) AS wcCodeId,
                 iif(tcb.line_type = 'R', tcb.line_type_id, NULL) AS fringeLineId,
                 iif(tcb.line_type = 'D', tcb.line_type_id, NULL) AS deductionTypeId,
                 tcb.schedule_occupation_id AS contractUnionScheduleOccupationId,
                 tcb.work_date AS workDate,
                 tcb.work_state AS workState,
                 tcb.line_type AS lineType,
                 iif(tcb.line_type = 'T', 'Tax', iif(tcb.line_type = 'F', 'Fee', iif(tcb.line_type = 'R', 'Fringe', iif(tcb.line_type = 'D', 'Deduction', iif(tcb.line_type = 'W', 'WComp', NULL))))) AS
                 lineTypeDescription,
                 tcb.is_flat AS isFlat,
                 tcb.amount_billed_on AS amountBilledOn,
                 tcb.taxable_amount AS taxableAmount,
                 COALESCE(tcb.tax_rate, 0.00) AS taxRate,
                 tcb.calc_by AS calculateBy,
                 tcb.amount AS amount,
                 tcb.[description] AS [description],
                 tcb.country AS country,
                 tcb.[state] AS [state],
                 tcb.client_prod_job_num_id AS clientProductionJobNumberId,
                 tcb.tk1_val_fringe AS tk1ValueFringe,
                 tcb.tk1_val AS tk1Value,
                 tcb.tk2_val AS tk2Value,
                 tcb.tk3_val AS tk3Value,
                 tcb.tk4_val AS tk4Value,
                 tcb.tk5_val AS tk5Value,
                 tcb.tk6_val AS tk6Value,
                 tcb.tk7_val AS tk7Value,
                 tcb.tk8_val AS tk8Value,
                 tcb.tk9_val AS tk9Value,
                 tcb.tk10_val AS tk10Value,
                 tcb.tk_work_state AS tkWorkState,
                 tcb.is_deleted AS deleted,
                 tcb.update_count AS updateCount,
                 tcb.created_on AS createDatetime,
                 tcb.updated_on AS updateDatetime,
                 tcb.updated_by AS updateUser,
                 tcb.temp_id AS tempId,
                 usr.[user_id] AS userId,
                 ps.first_name AS firstName,
                 ps.last_name AS lastName,
                 ps.ssn AS ssn,
                 COALESCE(sched_occ.[description], '') AS scheduleOccupation,
                 COALESCE(tax_type.[description], '') AS taxTypeDescription,
                 tax_type.tax_type AS taxType,
                 proj.project_id AS projectId,
                 proj.client_id AS clientId,
                 fee_type.fee_type AS feeType,
                 sched_occ.schedule_id AS contractUnionScheduleId,
                 cpjn.prod_job_num AS productionJobNumber,
                 sched_occ.occ_code AS occupationCode,
                 frl.fr_fringe_rule_id AS fringeRuleId,
                 frt.fringe_type AS fringeType,
                 wc.wc_code AS wcCode,
                 ded_type.deduction_type AS deductionType
      FROM       Capspay.Vw_Timecard_Billing tcb
      LEFT JOIN  Capspay.Sys_Security_User usr ON usr.security_user_id = tcb.updated_by
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcb.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
      INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
      LEFT JOIN  Capspay.Cf_Fee_Type fee_type ON fee_type.fee_type_id = tcb.line_type_id
                                                 AND tcb.line_type = 'F'
      LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcb.schedule_occupation_id
                                                             AND sched_occ.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Tax_Type tax_type ON tax_type.tax_type_id = tcb.line_type_id
                                                 AND tcb.line_type = 'T'
                                                 AND tax_type.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tcb.client_prod_job_num_id
      LEFT JOIN  Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcb.line_type_id
                                               AND tcb.line_type = 'R'
                                               AND frl.is_deleted = 0
      LEFT JOIN  Capspay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id
                                               AND frt.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Wc_Code wc ON wc.wc_code_id = tcb.line_type_id
                                          AND tcb.line_type = 'W'
                                          AND wc.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tcb.line_type_id
                                                       AND tcb.line_type = 'D'
                                                       AND ded_type.is_deleted = 0
      WHERE      tcb.is_deleted = 0
                 AND ps.invoice_group_id = @P_Invoice_Group_Id
                 AND (@P_Eor_Employee_Id IS NULL
                       OR ps.eor_employee_id = @P_Eor_Employee_Id)
      ORDER      BY
        ps.last_name,
        ps.first_name,
        ps.ssn
  END

Go 
