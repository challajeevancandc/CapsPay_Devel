DROP PROCEDURE [CapsPay].[usp_adjust_billing_list]

Go

CREATE PROCEDURE [CapsPay].[usp_adjust_billing_list] @P_Invoice_Group_Id BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      --  --------------------------
      SELECT     tcb.timecard_billing_id AS idtimecardBilling,
                 tcb.timecard_header_id AS idTimecardHeader,
                 iif(tcb.line_type = 'F', tcb.line_type_id, NULL) AS idFeeType,
                 iif(tcb.line_type = 'T', tcb.line_type_id, NULL) AS idTaxType,
                 iif(tcb.line_type = 'W', tcb.line_type_id, NULL) AS idWcCode,
                 iif(tcb.line_type = 'R', tcb.line_type_id, NULL) AS idFrFringeLine,
                 iif(tcb.line_type = 'D', tcb.line_type_id, NULL) AS idDeductionType,
                 tcb.schedule_occupation_id AS idScheduleOccupation,
                 tcb.work_date AS workDate,
                 tcb.work_state AS workState,
                 tcb.line_type AS lineType,
                 tcb.is_flat AS isFlat,
                 tcb.amount_billed_on AS billedOn,
                 tcb.taxable_amount AS taxable,
                 COALESCE(tcb.tax_rate, 0.00) AS taxRate,
                 tcb.calc_by AS calcBy,
                 tcb.amount AS amount,
                 tcb.[description] AS [description],
                 tcb.country AS country,
                 tcb.[state] AS [state],
                 tcb.client_prod_job_num_id AS idclientProdJobNum,
                 tcb.tk1_val_fringe AS tk1ValFringe,
                 tcb.tk1_val AS tk1Val,
                 tcb.tk2_val AS tk2Val,
                 tcb.tk3_val AS tk3Val,
                 tcb.tk4_val AS tk4Val,
                 tcb.tk5_val AS tk5Val,
                 tcb.tk6_val AS tk6Val,
                 tcb.tk7_val AS tk7Val,
                 tcb.tk8_val AS tk8Val,
                 tcb.tk9_val AS tk9Val,
                 tcb.tk10_val AS tk10Val,
                 tcb.tk_work_state AS tkWorkState,
                 tcb.is_deleted AS deleted,
                 tcb.update_count AS updateCount,
                 tcb.created_on AS createDatetime,
                 tcb.updated_on AS updateDatetime,
                 tcb.updated_by AS updateUser,
                 tcb.temp_id AS idtemp,
                 usr.[user_id] AS updateUserid,
                 ps.first_name AS firstName,
                 ps.last_name AS lastName,
                 ps.ssn AS ssn,
                 COALESCE(sched_occ.[description], '') AS scheduleOccupation,
                 COALESCE(tax_type.[description], '') AS taxTypeDesc,
                 tax_type.tax_type AS taxType,
                 proj.project_id AS idProject,
                 proj.client_id AS idClient,
                 fee_type.fee_type AS feeType,
                 sched_occ.schedule_id AS idSchedule,
                 cpjn.prod_job_num AS clientProdJobNum,
                 sched_occ.occ_code AS occCode,
                 frl.fr_fringe_rule_id AS idFrFringeRule,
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
      LEFT JOIN  Capspay.Cf_Fee_Type fee_type ON fee_type.Fee_Type_Id = tcb.Line_Type_Id AND tcb.Line_Type='F'
      LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcb.schedule_occupation_id
                                                             AND sched_occ.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Tax_Type tax_type ON tax_type.tax_type_id = tcb.Line_Type_Id AND tcb.Line_Type='T'
                                                 AND tax_type.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tcb.client_prod_job_num_id
      LEFT JOIN  Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcb.Line_Type_Id AND tcb.Line_Type='R'
                                               AND frl.is_deleted = 0
      LEFT JOIN  Capspay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id
                                               AND frt.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Wc_Code wc ON wc.wc_code_id = tcb.Line_Type_Id AND tcb.Line_Type='W'
                                          AND wc.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tcb.Line_Type_Id AND tcb.Line_Type='D'
                                                       AND ded_type.is_deleted = 0
      WHERE      tcb.is_deleted = 0
                 AND ps.invoice_group_id = @P_Invoice_Group_Id
      ORDER      BY
        ps.last_name,
        ps.first_name,
        ps.ssn
  END
Go