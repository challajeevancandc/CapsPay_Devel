SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_get_batches_list] (@p_client_id    INT,
                                               @p_proj_id      INT,
                                               @p_Batch_Status VARCHAR(15),
                                               @p_Is_Client_User BIT)
AS
  BEGIN
      WITH batch_Notes_Count(batchid, notes)
           AS (SELECT     txt.parent_key AS batchId,
                          COUNT(*) AS notes
               FROM       capspay.su_text txt
               INNER JOIN (SELECT DISTINCT
                                  batch_id,
                                  is_deleted,
                                  project_id
                           FROM   CapsPay.pa_batch
					  ORDER BY Batch_Id OFFSET 0 ROWS FETCH NEXT 1000 ROWS ONLY
					  ) pb ON pb.batch_id = txt.parent_key
                                                          AND pb.is_deleted = 0
               JOIN       CapsPay.cl_project proj ON proj.project_id = pb.project_id
                                                     AND proj.is_deleted = 0
               WHERE      txt.is_deleted = 0
                          AND txt.parent_table = 'BAT'
                          AND proj.client_id = @p_client_id
               GROUP      BY
                txt.parent_key),
           batch_tc_count(batch_id, num_cards)
           AS (SELECT     tch.batch_id,
                          COUNT(*) AS num_cards
               FROM       capspay.tc_timecard_header tch
               WHERE      tch.is_deleted = 0
               GROUP      BY
                tch.batch_id)
      SELECT          pb.batch_id AS batchId,
                      pb.batch_type AS batchType,
                      pb.batch_description AS batchDescription,
                      CASE
                        WHEN 0 = 1
                             AND pb.is_rxd_from_client = 1
                             AND pb.batch_status = 'Open' THEN
                          'Submitted'
                        WHEN ig.is_finalized IS NULL THEN
                          pb.batch_status
                        WHEN ig.is_finalized = 0 THEN
                          'Pre-Invoiced'
                        WHEN ig.is_sent_to_accounting = 1 THEN
                          'Sent to GL'
                        WHEN ig.is_check_numbers_assigned = 1 THEN
                          'Invoiced-cp'
                        WHEN ig.is_finalized = 1 THEN
                          'Invoiced'
                        ELSE
                          ig.status
                      END AS batchStatus,
                      format(pb.work_start_date, 'yyyy-MM-dd') AS workStartDate,
                      format(pb.due_date, 'yyyy-MM-dd') AS dueDate,
                      format(isnull(pb.created_on, '2001-01-01'), 'yyyy-MM-dd') AS createDatetime,
                      pb.location_id AS locationId,
                      isnull(pb.project_location_id, -1) AS projectLocationId,
                      pb.pay_date AS payDate,
                      pb.office_id AS officeId,
                      pb.is_waive_mp AS isWaiveMp,
                      pb.is_use_french_hours AS isUseFrenchHours,
                      pb.french_hours_day_1 AS frenchHoursDay1,
                      pb.french_hours_day_2 AS frenchHoursDay2,
                      pb.french_hours_day_3 AS frenchHoursDay3,
                      pb.french_hours_day_4 AS frenchHoursDay4,
                      pb.french_hours_day_5 AS frenchHoursDay5,
                      pb.french_hours_day_6 AS frenchHoursDay6,
                      pb.french_hours_day_7 AS frenchHoursDay7,
                      isnull(pb.default_work_zone, '') AS defaultWorkZone,
                      isnull(pb.is_default_on_prod, '0') AS isDefaultOnProd,
                      pb.is_allow_premium_ot AS isAllowPremiumOT,
                      pb.is_ignore_premium_ot AS isIgnorePremiumOT,
                      pb.is_allow_walking_meals AS isAllowWalkingMeals,
                      pb.project_id AS projectId,
                      proj.proj_name AS projectName,
                      pb.is_deleted AS deleted,
                      pb.update_count AS updateCount,
                      pb.updated_by AS updateUser,
                      isnull(tc.num_cards, 0) AS numCards,
                      isnull(nt.notes, 0) AS notes,
                      psr.project_special_rule_id AS projectSpecialRuleId,
                      psr.project_special_rule AS projectSpecialRule,
                      pb.is_suppress_reg_pay AS isSuppressRegPay,
                      pb.is_ignore_producers_week AS isIgnoreProducersWeek,
                      pb.is_travel_at_ot_prem_rate AS isTravelAtOTPremRate,
                      isnull(pb.invoice_office_id, '') AS officeInvoiceId,
                      pb.check_memo AS checkMemo,
                      isnull(cpjn.client_prod_job_num_id, 0) AS clientProductionJobNumberId,
                      pb.signatory_number AS signatoryNumber,
                      pb.signatory_account AS signatoryAccount,
                      isnull(ig.is_check_numbers_assigned, 0) AS checkNumbersAssigned,
                      isnull(ig.is_checks_printed, 0) AS checksPrinted,
                      isnull(ig.is_sent_to_accounting, 0) AS sentToAccounting,
                      CASE
                        WHEN pb.batch_type = 'Adjustment'
                              OR pb.batch_type = 'Reissue-Checks' THEN
                          1
                        ELSE
                          0
                      END AS isAdjustment,
                      pb.is_internal_use AS isInternalUse,
                      isnull(ofc.office_abrev, '') AS officeAbbreviation,
                      isnull(pb.check_pay_period_override, '') AS checkPayPeriodOverride,
                      usr.[user_id] AS userId,
                      pb.updated_on AS updateDatetime,
                      pb.is_etc_batch AS isEtcBatch,
                      pb.is_reviewed AS isReviewed,
                      pb.is_cfwt_exempt AS isCfwtExempt
      FROM            capspay.pa_batch pb
      LEFT JOIN       capspay.cl_project_special_rule psr ON pb.project_special_rule_id = psr.project_special_rule_id
                                                             AND psr.is_deleted = 0
      INNER JOIN      capspay.cl_project proj ON pb.project_id = proj.project_id
                                                 AND proj.is_deleted = 0
	  LEFT OUTER JOIN CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.Client_Prod_Job_Num_Id = pb.Client_Prod_Job_Num_Id AND cpjn.Is_Deleted = 0
      INNER JOIN      capspay.sys_security_user usr ON usr.security_user_id = pb.updated_by
      LEFT OUTER JOIN batch_tc_count tc ON tc.batch_id = pb.batch_id
      LEFT OUTER JOIN batch_Notes_Count nt ON nt.batchid = pb.batch_id
      LEFT OUTER JOIN capspay.pr_invoice inv ON pb.invoice_id = inv.invoice_id
                                                AND inv.is_deleted = 0
      LEFT OUTER JOIN capspay.pr_invoice_group ig ON ig.invoice_group_id = inv.invoice_group_id
      LEFT OUTER JOIN capspay.ax_office ofc ON ofc.office_id = pb.office_id
      WHERE           pb.is_deleted = 0
                      AND proj.client_id = @p_client_id
                      AND (@p_proj_id IS NULL
                            OR pb.project_id = @p_proj_id)
                      AND (@p_Batch_Status IS NULL
                            OR @p_Batch_Status = CASE
                                                   WHEN ig.is_finalized IS NULL THEN
                                                     pb.batch_status
                                                   WHEN ig.is_finalized = 0 THEN
                                                     'Pre-Invoiced'
                                                   WHEN ig.is_sent_to_accounting = 1 THEN
                                                     'Sent to GL'
                                                   WHEN ig.is_check_numbers_assigned = 1 THEN
                                                     'Invoiced-cp'
                                                   WHEN ig.is_finalized = 1 THEN
                                                     'Invoiced'
                                                   ELSE
                                                     ig.status
                                                 END)
                      AND (@p_Is_Client_User =0 OR pb.is_internal_use = 0)
      ORDER           BY
        pb.batch_id DESC OFFSET 0 ROWS FETCH NEXT 1000 ROWS ONLY
  END
GO
