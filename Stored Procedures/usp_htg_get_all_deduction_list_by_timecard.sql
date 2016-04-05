DROP PROCEDURE [CapsPay].[usp_htg_get_all_deduction_list_by_timecard]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [CapsPay].[usp_htg_get_all_deduction_list_by_timecard] (@p_Timecard_Header_Id BIGINT)
AS
  BEGIN
      BEGIN TRY
          SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

          SELECT          tc_ded.timecard_header_id AS timecardHeaderId,
                          CASE
                            WHEN ded_class.symmetry_tax_id > 0 THEN
                              1
                            ELSE
                              0
                          END AS preTax,
                          CASE
                            WHEN tc_ded.is_one_time_deduction = 1 THEN
                              'ONE TIME'
                            WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                              'EOR'
                            WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                              'UNION'
                            ELSE
                              'BATCH'
                          END AS timecardDeductionType,
                          CASE
                            WHEN tc_ded.is_zero_net = 1 THEN
                              99
                            WHEN tc_ded.is_one_time_deduction = 1
                                 AND eor_ded.priority IS NULL
                                 AND un_ded.priority IS NULL
                                 AND pb_ded.batch_deduction_id IS NULL THEN
                              0
                            WHEN COALESCE(eor_ded.priority, 0) > 0 THEN
                              eor_ded.priority
                            WHEN COALESCE(un_ded.priority, 0) > 0 THEN
                              un_ded.priority
                            WHEN pb_ded.batch_deduction_id IS NOT NULL THEN
                              80
                            ELSE
                              90
                          END AS priority,
                          tc_ded.timecard_deduction_id AS timecardDeductionId,
                          tc_ded.deduction_type_id AS deductionTypeId,
                          ded_type.short_description AS deductionType,
                          tc_ded.eor_employee_deduction_id AS eorEmployeeDeductionId,
                          tc_ded.union_contract_deduction_id AS contractUnionDeductionId,
                          tc_ded.batch_deduction_id AS batchDeductionId,
                          tc_ded.deduction_date AS deductionDate,
                          tc_ded.is_one_time_deduction AS isOneTimeDeduction,
                          CASE
                            WHEN eor_ded.eor_employee_deduction_id IS NOT NULL THEN
                              eor_ded.calc_on
                            WHEN un_ded.union_contract_deduction_id IS NOT NULL THEN
                              un_ded.calc_on
                            ELSE
                              ded_type.calc_on
                          END AS calculatedOn,
                          tc_ded.calc_by AS calculateBy,
                          tc_ded.calc_rate AS calculateRate,
                          tc_ded.amount_calculated_on AS amountCalculatedOn,
                          tc_ded.amount,
                          tc_ded.is_not_taken AS isNotTaken,
                          COALESCE(pb_ded.note, tc_ded.note) AS note,
                          tc_ded.pr_vendor_id AS vendorId,
                          ded_type.is_billable_deduction AS isBillableDeduction,
                          tc_ded.is_zero_net AS zeroNet,
                          tc_ded.tk1_val AS tk1Value,
                          tc_ded.tk2_val AS tk2Value,
                          tc_ded.tk3_val AS tk3Value,
                          tc_ded.tk4_val AS tk4Value,
                          tc_ded.tk5_val AS tk5Value,
                          tc_ded.tk6_val AS tk6Value,
                          tc_ded.tk7_val AS tk7Value,
                          tc_ded.tk8_val AS tk8Value,
                          tc_ded.tk9_val AS tk9Value,
                          tc_ded.tk10_val AS tk10Value,
                          tc_ded.is_deleted AS deleted,
                          tc_ded.update_count AS updateCount,
                          tc_ded.created_on AS createDatetime,
                          tc_ded.updated_on AS updateDatetime,
                          tc_ded.updated_by AS updateUser,
                          pb.batch_type AS batchType,
					 sysUser.User_Id AS userId
          FROM            CapsPay.tc_timecard_deduction tc_ded
          INNER JOIN      CapsPay.tc_timecard_header tch ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      CapsPay.pa_batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      CapsPay.pr_deduction_type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                                AND ded_type.is_deleted = 0
          INNER JOIN      CapsPay.pr_deduction_class ded_class ON ded_class.deduction_class_id = ded_type.deduction_class_id
                                                                  AND ded_class.is_deleted = 0
          LEFT OUTER JOIN CapsPay.eo_eor_employee_deduction eor_ded ON eor_ded.eor_employee_deduction_id = tc_ded.eor_employee_deduction_id
                                                                       AND eor_ded.is_deleted = 0
                                                                       AND eor_ded.is_active = 1
                                                                       AND tc_ded.is_one_time_deduction = 0
          LEFT OUTER JOIN CapsPay.hg_union_contract_deduction un_ded ON tc_ded.union_contract_deduction_id = un_ded.union_contract_deduction_id
                                                                        AND un_ded.is_deleted = 0
                                                                        AND un_ded.is_active = 1
                                                                        AND tc_ded.is_one_time_deduction = 0
          LEFT OUTER JOIN CapsPay.pa_batch_deduction pb_ded ON pb_ded.batch_deduction_id = tc_ded.batch_deduction_id
                                                               AND pb_ded.is_deleted = 0
                                                               AND tc_ded.is_one_time_deduction = 0
		LEFT OUTER JOIN CapsPay.Sys_Security_User sysUser ON tc_ded.Updated_By = sysUser.Security_User_Id
          WHERE           tc_ded.timecard_header_id = @p_Timecard_Header_Id
                          AND tc_ded.is_deleted = 0
          ORDER           BY
            pretax DESC,
            priority,
            ded_class.description
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END




GO


