SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_htg_get_all_deduction_list_by_batch] @P_Batch_Id           BIGINT,
                                                                     @P_Timecard_Header_Id BIGINT,
                                                                     @P_Pay_Date           DATE
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      BEGIN TRY
          IF @P_Batch_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN

          DECLARE @V_Invalid_Hrc_Deductions INT = 0;

		  drop table if exists tempdb.dbo.#tmp;

		  Select tch.Timecard_Header_Id,
				 tcd.Timecard_Day_Id,
				 tcg.Timecard_Gross_Id,
				 tch.timecard_type_id,
				 COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency) as pay_frequency,
				 cl.client_parent_id, cl.client_id,
				 tch.Eor_Employee_Id,
				 ISNULL(tcg.project_employee_id, tch.project_employee_id) as project_employee_id,
				 tcg.Work_Start_Date,
				 tcg.Work_End_Date,
				 ISNULL(tcg.contract_id, tch.contract_id) as contract_id,
				 ISNULL(tcg.union_local_id, tch.union_local_id) as union_local_id,
				 tcg.union_id,
				 convert(Int, NULL) as Union_Contract_Id,
				 tch.Updated_By,
				 emp.Employee_Type_Id,
				 pb.invoice_id,
				 convert(INT,NULL) As is_finalized,
				 convert(bigint, null) as Invoice_Group_Id,
				 tch.batch_id,
				 tch.Start_Of_Week,
				 empm.SSN,
				 pb.Pay_Date,
				 empm.birth_date,
                                CASE
                                  WHEN   COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency)  = 'W' THEN
                                    tch.work_period_w
                                  WHEN   COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency)  = 'D' THEN
                                    tch.work_period_d
                                  WHEN   COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency)  = 'W' THEN
                                    tch.work_period_w
                                  WHEN   COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency)  = 'BW' THEN
                                    tch.work_period_bw
                                  WHEN   COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency)  = 'SM' THEN
                                    tch.work_period_sm
                                  WHEN   COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency)  = 'M' THEN
                                    tch.work_period_m
                                  WHEN   COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency)  = 'Q' THEN
                                    tch.work_period_q
                                  WHEN   COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency)  = 'SA' THEN
                                    tch.work_period_sa
                                  WHEN   COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency)  = 'A' THEN
                                    tch.work_period_a
                                  ELSE
                                    work_period_w
                                END AS workPeriod,
								ISNULL(cl.Is_AICP_401K,0) AS Is_AICP_401K
				 Into #tmp
           FROM            Capspay.Tc_Timecard_Header tch
           INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                  AND tch.batch_id = @P_Batch_Id
                                                  AND pb.is_deleted = 0
           INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                      AND proj.is_deleted = 0
           INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                   AND cl.is_deleted = 0
           INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                          AND tcd.is_deleted = 0
           INNER JOIN      CapsPay.tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                            AND tcd.timecard_day_id = tcg.timecard_day_id
                                                            AND tcg.is_deleted = 0
           INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id
                                                          AND cl.eor_id = emp.eor_id
                                                          AND emp.is_deleted = 0
           INNER JOIN CapsPay.Eo_Eor_Employee_Master empm on empm.Eor_Employee_Master_Id=emp.Eor_Employee_Master_Id and empm.Is_Deleted=0
		   LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                         AND tcha.is_deleted = 0
           WHERE           pb.batch_id = @P_Batch_Id
                           AND tch.timecard_header_id = @P_Timecard_Header_Id
                           AND tch.is_deleted = 0
                           AND ISNULL(tcha.is_negative_adjustment, 0) = 0
		  Update t
		  Set is_finalized=1,Invoice_Group_Id=ig.Invoice_Group_Id
		  From #tmp t
		  INNER JOIN CapsPay.Pr_Invoice inv on inv.Invoice_id=t.Invoice_id and inv.is_deleted=0
		  INNER JOIN CapsPay.Pr_Invoice_Group ig on ig.Invoice_Group_Id = inv.Invoice_Group_Id and ig.is_deleted=0
		  Where ISNULL(ig.is_finalized,0)=1;

		  Update t
		  Set t.Union_Contract_Id=uncont.Union_Contract_Id
		  From #tmp t
		  INNER JOIN CapsPay.Hg_Union_Contract uncont on uncont.Contract_Id=t.contract_id
		  AND uncont.Union_Local_Id=t.union_local_id AND uncont.is_deleted=0
		  
		  CREATE NONCLUSTERED COLUMNSTORE INDEX IX_CS_#tmp_all on #tmp(Timecard_Header_Id,Timecard_Day_Id,Timecard_Gross_Id,
		  timecard_type_id,pay_frequency,client_parent_id, client_id,Eor_Employee_Id,project_employee_id,Work_Start_Date,Work_End_Date,
		  contract_id,union_local_id,union_id,Union_Contract_Id,Updated_By,Employee_Type_Id,invoice_id,is_finalized,Invoice_Group_Id,
				 batch_id,Start_Of_Week,SSN,Pay_Date,birth_date,workPeriod);

          INSERT INTO CapsPay.Tc_Timecard_Msgs
                      (batch_id,
                       timecard_header_id,
                       ssn,
                       created_on,
                       process_type,
                       severity,
                       compute_msg,
                       is_deleted,
                       updated_by)
          (SELECT          DISTINCT
                           @P_Batch_Id,-- Batch_Id - bigint
                           @P_Timecard_Header_Id,-- Timecard_Header_Id - bigint
                           NULL,-- SSN - varchar(10)
                           GETDATE(),-- Created_On - datetime
                           'HTG',-- Process_Type - varchar(10)
                           'E',-- Severity - varchar(3)
                           'Deduction calculation is aborted, union deductions have effective dates between the date range specified.',
                           0,-- Is_Deleted - smallint
                           MAX(t.updated_by) -- Updated_By - int
           FROM            #tmp t
           INNER JOIN      Capspay.Aa_Employee_Type emp_type ON t.employee_type_id = emp_type.employee_type_id
                                                                AND emp_type.is_deleted = 0
           INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON t.union_contract_id = un_ded.union_contract_id
                                                                         AND COALESCE(un_ded.effective_date, '2001-01-01') <= t.work_end_date
                                                                         AND COALESCE(un_ded.effective_date, '2001-01-01') > t.work_start_date
                                                                         AND (COALESCE(un_ded.pay_cycle, '') = ''
                                                                               OR COALESCE(un_ded.pay_cycle, '') = 'AP'
                                                                               OR COALESCE(un_ded.pay_cycle, '') = 'C'
                                                                               OR COALESCE(un_ded.pay_cycle, '') = 'PC'
                                                                               OR COALESCE(un_ded.pay_cycle, '') = t.pay_frequency)
                                                                         AND un_ded.is_deleted = 0
                                                                         AND un_ded.is_active = 1
           INNER JOIN      Capspay.Hg_Union_Contract un_cont ON un_ded.union_contract_id = un_cont.union_contract_id
                                                                AND t.contract_id = un_cont.contract_id
                                                                AND un_cont.is_deleted = 0
           INNER JOIN      Capspay.Ax_Union_Local un ON un_cont.union_local_id = un.union_local_id
                                                        AND un.is_deleted = 0
           WHERE t.Work_Start_Date!=t.Work_End_Date and t.Timecard_Type_Id=5
		   GROUP           BY
            t.eor_employee_id,
            t.timecard_header_id,
            un_cont.union_contract_id,
            un_ded.deduction_type_id,
            un_ded.union_contract_deduction_id,
            COALESCE(un_ded.effective_date, '2001-01-01'))

          SET @V_Invalid_Hrc_Deductions = @@ROWCOUNT

          IF @V_Invalid_Hrc_Deductions > 0
            BEGIN
                SELECT 'Deduction calculation is aborted, Union Deductions have effective dates between the date range specified.' AS errorMessage;

                -- Mark TC as Errored
                UPDATE CapsPay.Tc_Timecard_Header
                SET    is_calc_error = 1
                WHERE  timecard_header_id = @P_Timecard_Header_Id
            END
          ELSE
            BEGIN
                IF OBJECT_ID('tempdb..#tmp_eoremp_deds') IS NOT NULL
                  DROP TABLE #tmp_eoremp_deds;

                SELECT          t.eor_employee_id,
                                t.timecard_header_id,
                                un_cont.union_contract_id,
                                emp_ded.deduction_type_id,
                                emp_ded.[description],
                                MAX(COALESCE(emp_ded.effective_date, '2001-01-01')) AS effective_date,
                                emp_ded.client_id,
                                ISNULL(emp_ded.is_restrict_to_client_parent, 0) AS Is_Restrict_To_Client_Parent,
                                0 AS dup_child_ded,
                                emp_ded.eor_employee_deduction_id
                INTO            #tmp_eoremp_deds
                FROM            #tmp t
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON t.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON t.eor_employee_id = emp_ded.eor_employee_id
                                                                             AND (COALESCE(emp_ded.union_local_id, '') = ''
                                                                                   OR emp_ded.union_local_id = t.union_local_id)
                                                                             AND COALESCE(emp_ded.effective_date, '2001-01-01') <= @P_Pay_Date
                                                                             AND (COALESCE(emp_ded.pay_cycle, '') = ''
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'AP'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'C'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'PC'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = t.pay_frequency)
                                                                             AND ((COALESCE(emp_ded.client_id, 0) = 0
                                                                                    OR (emp_ded.client_id = t.client_id
                                                                                        AND emp_ded.is_restrict_to_client_parent = 0))
                                                                                   OR (ISNULL(emp_ded.client_id, 0) = 0
                                                                                        OR (emp_ded.client_id = ISNULL(t.client_parent_id, t.client_id)
                                                                                            AND emp_ded.is_restrict_to_client_parent = 1)))
                                                                             AND emp_ded.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND (ded_type.deduction_type != 'RECB'
                                                                            OR t.is_finalized = 1)
																	  AND ded_type.Is_Active = 1
                                                                      AND ded_type.is_deleted = 0
																	  	 AND (ISNULL(ded_type.Is_AICP_401K,0)=0 OR ( ISNULL(ded_type.Is_AICP_401K,0)=1 
																			 AND t.Is_AICP_401K=1))
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON t.Union_Contract_Id = un_cont.Union_Contract_Id
                                                                     --AND t.union_local_id = un_cont.union_local_id
                                                                     AND un_cont.is_deleted = 0
                --LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                --                                                              AND tcha.is_deleted = 0
                WHERE            ((ISNULL(emp_ded.pay_cycle, t.pay_frequency) = 'AP')
                                      OR t.timecard_header_id IS NOT NULL)
                GROUP           BY
                  t.eor_employee_id,
                  t.timecard_header_id,
                  un_cont.union_contract_id,
                  emp_ded.deduction_type_id,
                  emp_ded.[description],
                  emp_ded.client_id,
                  ISNULL(emp_ded.is_restrict_to_client_parent, 0),
                  emp_ded.eor_employee_deduction_id
                ORDER           BY
                  t.eor_employee_id,
                  t.timecard_header_id,
                  un_cont.union_contract_id,
                  emp_ded.deduction_type_id,
                  emp_ded.[description]

                UPDATE C
                SET    dup_child_ded = 1
                FROM   #tmp_eoremp_deds c
                       JOIN CapsPay.Cl_Client cl ON cl.client_id = c.client_id
                                                    AND cl.is_deleted = 0
                       JOIN #tmp_eoremp_deds p ON p.deduction_type_id = c.deduction_type_id
                                                  AND p.eor_employee_id = c.eor_employee_id
                                                  AND p.client_id = cl.client_parent_id
                WHERE  C.is_restrict_to_client_parent = 0
                       AND p.is_restrict_to_client_parent = 1

                /*remove duplicate deduction of child client*/
                DELETE FROM #tmp_eoremp_deds
                WHERE  dup_child_ded = 1

                IF OBJECT_ID('tempdb..#zz_union_deds') IS NOT NULL
                  DROP TABLE #zz_union_deds

                SELECT          t.eor_employee_id,
                                t.timecard_header_id,
                                un_cont.union_contract_id,
                                un_ded.deduction_type_id,
                                NULL AS work_start_date,
                                MAX(COALESCE(un_ded.effective_date, '2001-01-01')) AS effective_date
                INTO            #zz_union_deds
                FROM            #tmp t
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON t.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON t.union_contract_id = un_ded.union_contract_id
                                                                              AND COALESCE(un_ded.effective_date, '2001-01-01') <= t.work_start_date
                                                                              AND (COALESCE(un_ded.pay_cycle, '') = ''
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'AP'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'C'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'PC'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = t.pay_frequency)
                                                                              AND un_ded.is_deleted = 0
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON un_ded.union_contract_id = un_cont.union_contract_id
                                                                     AND un_cont.is_deleted = 0
                GROUP           BY
                  t.eor_employee_id,
                  t.timecard_header_id,
                  un_cont.union_contract_id,
                  un_ded.deduction_type_id,
                  t.work_start_date
                HAVING
                  MAX(COALESCE(un_ded.effective_date, '2001-01-01')) <= MIN(t.work_start_date)
                ORDER           BY
                  t.eor_employee_id,
                  t.timecard_header_id,
                  un_cont.union_contract_id,
                  un_ded.deduction_type_id

                IF OBJECT_ID('tempdb..#tmp_final_eor_deductions') IS NOT NULL
                  DROP TABLE #tmp_final_eor_deductions

                SELECT          'EOR' AS deductionType,
                                t.eor_employee_id AS eorEmployeeId,
                                t.timecard_header_id AS timecardHeaderId,
                                emp_ded.union_contract_id AS contractUnionId,
                                emp_ded.eor_employee_deduction_id AS eorEmployeeDeductionId,
                                NULL AS contractUnionDeductionId,
                                NULL AS batchDeductionId,
                                NULL AS timecardDeductionId,
                                0 AS isOneTimeDeduction,
                                t.batch_id AS batchId,
								t.ssn,
								t.pay_frequency as payFrequency,
								t.start_of_week,								
								t.pay_date,
								t.Birth_Date,
								t.employee_type_id,
								t.workPeriod,
                                '' AS unionId,
                                emp_ded.union_local_id AS unionLocalId,
                                SUM(CASE
                                      WHEN t.timecard_type_id = 5
                                           AND t.work_start_date != t.work_end_date THEN
                                        1
                                      ELSE
                                        0
                                    END) AS isDateRangeUsed,
									emp_ded.Wire_Template_Id As wireTemplateId
                INTO            #tmp_final_eor_deductions
                FROM            #tmp t
                INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON t.eor_employee_id = emp_ded.eor_employee_id
                                                                             AND (COALESCE(emp_ded.union_local_id, '') = ''
                                                                                   OR emp_ded.union_local_id = t.union_local_id)
                                                                             AND COALESCE(emp_ded.effective_date, '2001-01-01') <= @P_Pay_Date
                                                                             AND (COALESCE(emp_ded.pay_cycle, '') = ''
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'AP'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'C'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = 'PC'
                                                                                   OR COALESCE(emp_ded.pay_cycle, '') = t.pay_frequency)
                                                                             AND ((COALESCE(emp_ded.client_id, 0) = 0
                                                                                    OR (emp_ded.client_id = t.client_id
                                                                                        AND emp_ded.is_restrict_to_client_parent = 0))
                                                                                   OR (ISNULL(emp_ded.client_id, 0) = 0
                                                                                        OR (emp_ded.client_id = ISNULL(t.Client_Parent_Id, t.client_id)
                                                                                            AND emp_ded.is_restrict_to_client_parent = 1)))
                                                                             AND emp_ded.is_deleted = 0
                INNER JOIN      #tmp_eoremp_deds temp_ded ON temp_ded.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND (ded_type.deduction_type != 'RECB'
                                                                            OR COALESCE(t.is_finalized, 0) = 1)
                                                                      AND ded_type.Is_Active = 1
																	  AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                    LEFT JOIN (
                            SELECT
                            dl.Symmetry_Tax_Id,
                            dl.[Year],
                            dl.Ytd_Limit,
                            dl.Top_Up_Limit,
                            dl.Super_Catch_Up_Limit,
                            dl.Min_Age_For_Top_Up,
                            dl.Minimum_Age_For_Super_Catch_Up,
                            dl.Maximum_Age_For_Super_Catch_Up,
                            dl.Updated_On,
                            ROW_NUMBER() OVER (
                            PARTITION BY dl.Symmetry_Tax_Id, dl.[Year]
                            ORDER BY dl.Updated_On DESC
                            ) AS rn
                        FROM CapsPay.Pr_Deduction_Limit dl
                        WHERE dl.Is_Deleted = 0
                                AND dl.[Year] = YEAR(@P_Pay_Date)
                        ) ded_limit
                        ON ded_limit.Symmetry_Tax_Id =  
                        CASE
                    WHEN ded_class.Deduction_Class_Id IN (2, 3, 5, 6)
                        THEN 2
                        ELSE ded_class.Symmetry_Tax_Id
                    END
                        AND ded_limit.rn = 1
                LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON emp_ded.eor_employee_deduction_id = tc_ded.eor_employee_deduction_id
                                                                        AND t.timecard_header_id = tc_ded.timecard_header_id
                                                                        AND tc_ded.update_count != 0
                                                                        AND tc_ded.is_deleted = 0
                WHERE            emp_ded.is_active = 1
                                AND tc_ded.eor_employee_deduction_id IS NULL
								AND ((COALESCE(emp_ded.pay_cycle, t.pay_frequency) = 'AP')
                                      OR t.timecard_header_id IS NOT NULL)
                GROUP           BY
                  t.eor_employee_id,
                  t.batch_id,
                  t.timecard_header_id,
                  emp_ded.eor_employee_deduction_id,
                  emp_ded.union_local_id,
                  emp_ded.union_contract_id,
				  t.ssn,
				  t.pay_frequency,
				  t.start_of_week,								
				  t.pay_date,
				  t.Birth_Date,
				  t.employee_type_id,
				  t.workPeriod,
				  emp_ded.Wire_Template_Id

                IF OBJECT_ID('tempdb..#tmp_final_union_deductions') IS NOT NULL
                  DROP TABLE #tmp_final_union_deductions

                SELECT          'UNION' AS deductionType,
                                t.eor_employee_id AS eorEmployeeId,
                                t.timecard_header_id AS timecardHeaderId,
                                #zz_Union_Deds.union_contract_id AS contractUnionId,
                                NULL AS eorEmployeeDeductionId,
                                un_ded.union_contract_deduction_id AS contractUnionDeductionId,
                                NULL AS batchDeductionId,
                                NULL AS timecardDeductionId,
                                0 AS isOneTimeDeduction,
                                t.batch_id AS batchId,
                                t.union_id AS unionId,
                                t.union_local_id AS unionLocalId,
								t.ssn,
								t.employee_type_id,
								t.pay_frequency as payFrequency,
								t.Start_Of_Week,
								t.pay_date,
								t.birth_date,
								t.workPeriod,
                                SUM(CASE
                                      WHEN t.timecard_type_id = 5
                                           AND t.work_start_date != t.work_end_date THEN
                                        1
                                      ELSE
                                        0
                                    END) AS isDateRangeUsed,
                                #zz_Union_Deds.work_start_date,
                                MAX(#zz_Union_Deds.effective_date) AS effectiveDate
                INTO            #tmp_final_union_deductions
                FROM            #tmp t
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON t.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Hg_Union_Contract_Deduction un_ded ON t.union_contract_id = un_ded.union_contract_id
                                                                              -- AND COALESCE(un_ded.effective_date, '2001-01-01') <= @Pay_Date 
                                                                              AND (COALESCE(un_ded.pay_cycle, '') = ''
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'AP'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'C'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = 'PC'
                                                                                    OR COALESCE(un_ded.pay_cycle, '') = t.pay_frequency)
                                                                              AND un_ded.is_deleted = 0
                INNER JOIN      #zz_union_deds ON t.eor_employee_id = #zz_Union_Deds.eor_employee_id
                                                  AND t.timecard_header_id = #zz_Union_Deds.timecard_header_id
                                                  AND un_ded.union_contract_id = #zz_Union_Deds.union_contract_id
                                                  AND un_ded.deduction_type_id = #zz_Union_Deds.deduction_type_id
                                                  AND un_ded.effective_date = #zz_Union_Deds.effective_date
                INNER JOIN      Capspay.Hg_Union_Contract un_cont ON un_ded.union_contract_id = un_cont.union_contract_id
                                                                     AND un_cont.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON un_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND ded_type.Is_Active = 1
																	  AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                                                        LEFT JOIN (
                            SELECT
                            dl.Symmetry_Tax_Id,
                            dl.[Year],
                            dl.Ytd_Limit,
                            dl.Top_Up_Limit,
                            dl.Super_Catch_Up_Limit,
                            dl.Min_Age_For_Top_Up,
                            dl.Minimum_Age_For_Super_Catch_Up,
                            dl.Maximum_Age_For_Super_Catch_Up,
                            dl.Updated_On,
                            ROW_NUMBER() OVER (
                            PARTITION BY dl.Symmetry_Tax_Id, dl.[Year]
                            ORDER BY dl.Updated_On DESC
                            ) AS rn
                        FROM CapsPay.Pr_Deduction_Limit dl
                        WHERE dl.Is_Deleted = 0
                                AND dl.[Year] = YEAR(@P_Pay_Date)
                        ) ded_limit
                        ON ded_limit.Symmetry_Tax_Id =  
                        CASE
                    WHEN ded_class.Deduction_Class_Id IN (2, 3, 5, 6)
                        THEN 2
                        ELSE ded_class.Symmetry_Tax_Id
                    END
                        AND ded_limit.rn = 1
                LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON un_ded.union_contract_deduction_id = tc_ded.union_contract_deduction_id
                                                                        AND t.timecard_header_id = tc_ded.timecard_header_id
                                                                        AND tc_ded.update_count != 0
                                                                        AND tc_ded.is_deleted = 0
                WHERE           un_ded.is_active = 1
                                AND tc_ded.batch_deduction_id IS NULL
                GROUP           BY
                  t.eor_employee_id,
                  t.batch_id,
                  t.timecard_header_id,
                  #zz_Union_Deds.union_contract_id,
                  un_ded.union_contract_deduction_id,
                  t.union_id,
                  t.union_local_id,
                  #zz_Union_Deds.work_start_date,
				  t.ssn,
				  t.employee_type_id,
				  t.pay_frequency,
				  t.Start_Of_Week,
				  t.pay_date,
				  t.birth_date,
				  t.workPeriod

                IF OBJECT_ID('tempdb..#zz_final_batch_deductions') IS NOT NULL
                  DROP TABLE #zz_final_batch_deductions

                SELECT          'BATCH' AS deductionType,
                                t.eor_employee_id AS eorEmployeeId,
                                t.timecard_header_id AS timecardHeaderId,
                                0 AS contractUnionId,
                                NULL AS eorEmployeeDeductionId,
                                NULL AS contractUnionDeductionId,
                                pb_ded.batch_deduction_id AS batchDeductionId,
                                NULL AS timecardDeductionId,
                                0 AS isOneTimeDeduction,
                                t.batch_id AS batchId,
								t.ssn,
								t.pay_frequency as pay_frequency,
								t.start_of_week,
								t.pay_date,
								t.birth_date,
								t.workPeriod,
                                '' AS unionId,
                                SUM(CASE
                                      WHEN t.timecard_type_id = 5
                                           AND t.work_start_date != t.work_end_date THEN
                                        1
                                      ELSE
                                        0
                                    END) AS isDateRangeUsed,
									t.employee_type_id
                INTO            #zz_final_batch_deductions
                FROM            #tmp t
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON t.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Pa_Batch_Deduction pb_ded ON pb_ded.batch_id = t.batch_id
                                                                     AND pb_ded.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON pb_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND ded_type.Is_Active = 1
																	  AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                                                       LEFT JOIN (
                            SELECT
                            dl.Symmetry_Tax_Id,
                            dl.[Year],
                            dl.Ytd_Limit,
                            dl.Top_Up_Limit,
                            dl.Super_Catch_Up_Limit,
                            dl.Min_Age_For_Top_Up,
                            dl.Minimum_Age_For_Super_Catch_Up,
                            dl.Maximum_Age_For_Super_Catch_Up,
                            dl.Updated_On,
                            ROW_NUMBER() OVER (
                            PARTITION BY dl.Symmetry_Tax_Id, dl.[Year]
                            ORDER BY dl.Updated_On DESC
                            ) AS rn
                        FROM CapsPay.Pr_Deduction_Limit dl
                        WHERE dl.Is_Deleted = 0
                                AND dl.[Year] = YEAR(@P_Pay_Date)
                        ) ded_limit
                        ON ded_limit.Symmetry_Tax_Id =  
                        CASE
                    WHEN ded_class.Deduction_Class_Id IN (2, 3, 5, 6)
                        THEN 2
                        ELSE ded_class.Symmetry_Tax_Id
                    END
                        AND ded_limit.rn = 1
                LEFT OUTER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON pb_ded.batch_deduction_id = tc_ded.batch_deduction_id
                                                                        AND t.timecard_header_id = tc_ded.timecard_header_id
                                                                        AND tc_ded.update_count != 0
                                                                        AND tc_ded.is_deleted = 0
                WHERE           tc_ded.batch_deduction_id IS NULL
                GROUP           BY
                  t.eor_employee_id,
                  t.timecard_header_id,
                  t.batch_id,
                  pb_ded.batch_deduction_id,
				  t.ssn,
								t.pay_frequency,
								t.start_of_week,
								t.pay_date,
								t.birth_date,
								t.workPeriod,
								t.employee_type_id

                IF OBJECT_ID('tempdb..#zz_final_onetime_deductions') IS NOT NULL
                  DROP TABLE #zz_final_onetime_deductions

                SELECT          '1-TIME' AS deductionType,
                                t.eor_employee_id AS eorEmployeeId,
                                t.timecard_header_id AS timecardHeaderId,
                                0 AS contractUnionId,
                                tc_ded.eor_employee_deduction_id AS eorEmployeeDeductionId,
                                tc_ded.union_contract_deduction_id AS contractUnionDeductionId,
                                tc_ded.batch_deduction_id AS batchDeductionId,
                                tc_ded.timecard_deduction_id AS timecardDeductionId,
                                1 AS isOneTimeDeduction,
								t.ssn,
								t.pay_frequency as payFrequency,
								t.start_of_week,
								t.pay_date,
								t.birth_date,
								t.workPeriod,
                                '' AS unionId,
                                SUM(CASE
                                      WHEN t.timecard_type_id = 5
                                           AND t.work_start_date != t.work_end_date THEN
                                        1
                                      ELSE
                                        0
                                    END) AS isDateRangeUsed,
									t.Employee_Type_Id,
									t.batch_id as batchId,
									ISNULL(emp_ded.Wire_Template_Id,tc_ded.Wire_Template_Id) AS wireTemplateId
                INTO            #zz_final_onetime_deductions
                FROM            #tmp t
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON t.employee_type_id = emp_type.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                INNER JOIN      Capspay.Tc_Timecard_Deduction tc_ded ON t.timecard_header_id = tc_ded.timecard_header_id
                                                                        AND tc_ded.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND ded_type.Is_Active = 1
																	  AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                    LEFT JOIN (
                            SELECT
                            dl.Symmetry_Tax_Id,
                            dl.[Year],
                            dl.Ytd_Limit,
                            dl.Top_Up_Limit,
                            dl.Super_Catch_Up_Limit,
                            dl.Min_Age_For_Top_Up,
                            dl.Minimum_Age_For_Super_Catch_Up,
                            dl.Maximum_Age_For_Super_Catch_Up,
                            dl.Updated_On,
                            ROW_NUMBER() OVER (
                            PARTITION BY dl.Symmetry_Tax_Id, dl.[Year]
                            ORDER BY dl.Updated_On DESC
                            ) AS rn
                        FROM CapsPay.Pr_Deduction_Limit dl
                        WHERE dl.Is_Deleted = 0
                                AND dl.[Year] = YEAR(@P_Pay_Date)
                        ) ded_limit
                        ON ded_limit.Symmetry_Tax_Id =  
                        CASE
                    WHEN ded_class.Deduction_Class_Id IN (2, 3, 5, 6)
                        THEN 2
                        ELSE ded_class.Symmetry_Tax_Id
                    END
                        AND ded_limit.rn = 1
                LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Deduction emp_ded ON tc_ded.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
                                                                             AND emp_ded.is_deleted = 0
                LEFT OUTER JOIN Capspay.Hg_Union_Contract_Deduction un_ded ON tc_ded.union_contract_deduction_id = un_ded.union_contract_deduction_id
                                                                              AND un_ded.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pa_Batch_Deduction pb_ded ON pb_ded.batch_deduction_id = tc_ded.batch_deduction_id
                                                                     AND pb_ded.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = t.timecard_header_id
                WHERE           ((tc_ded.is_one_time_deduction = 1
                                      AND emp_ded.eor_employee_deduction_id IS NULL
                                      AND un_ded.union_contract_deduction_id IS NULL
                                      AND tc_ded.batch_deduction_id IS NULL)
                                      OR ((tc_ded.update_count > 0)
                                          AND ((emp_ded.eor_employee_deduction_id IS NOT NULL
                                                AND emp_ded.is_deleted = 0
                                                AND emp_ded.is_active = 1)
                                                OR (un_ded.union_contract_deduction_id IS NOT NULL
                                                    AND un_ded.is_deleted = 0
                                                    AND un_ded.is_active = 1)
                                                OR (tc_ded.batch_deduction_id IS NOT NULL
                                                    AND pb_ded.is_deleted = 0))))
                GROUP           BY
                  t.eor_employee_id,
                  t.batch_id,
                  t.timecard_header_id,
                  tc_ded.eor_employee_deduction_id,
                  tc_ded.union_contract_deduction_id,
                  tc_ded.batch_deduction_id,
                  tc_ded.timecard_deduction_id,
				  t.ssn,
				  t.pay_frequency,
				  t.start_of_week,
				  t.pay_date,
				  t.birth_date,
				  t.workPeriod,
				  t.Employee_Type_Id,
                  ISNULL(emp_ded.Wire_Template_Id,tc_ded.Wire_Template_Id)

                SELECT          t1.deductiontype AS deductionType,
                                t1.eoremployeeid AS eorEmployeeId,
                                t1.ssn AS ssn,
                                t1.employee_type_id AS employeeTypeId,
                                t1.timecardheaderid AS timecardHeaderId,
                                t1.contractunionid AS contractUnionId,
                                t1.eoremployeedeductionid AS eorEmployeeDeductionId,
                                t1.contractuniondeductionid AS contractUnionDeductionId,
                                t1.batchdeductionid AS batchDeductionId,
                                t1.timecarddeductionid AS timecardDeductionId,
                                t1.isonetimededuction AS isOneTimeDeduction,
                                CASE
                                  WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                    1
                                  ELSE
                                    0
                                END AS isPreTax,
                                COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                emp_ded.priority AS priority,
                                emp_ded.pr_vendor_id AS vendorId,
                               t1.payfrequency AS payFrequency,
                                emp_type.employee_type AS employeeType,
                                emp_type.is_symmetry_nra AS isSymmetryNRA,
                                t1.batchId AS batchId,
                                t1.Start_Of_Week AS startOfWeek,
                                t1.workPeriod AS workPeriod,
                                MONTH(t1.start_of_week) AS workMonth,
                                DATEPART(QUARTER, t1.start_of_week) AS workQuarter,
                                t1.workPeriod AS payPeriod,
                                MONTH(t1.pay_date) AS payMonth,
                                DATEPART(QUARTER, t1.pay_date) AS payQuarter,
                                COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                COALESCE(ded_type.[description], '') AS description,
                                COALESCE(emp_ded.calc_by, '') AS calculateBy,
                                COALESCE(emp_ded.calc_on, '') AS calcOn,
                                0.00 AS calculateOn,
                                COALESCE(emp_ded.calc_rate, 0) AS calculateRate,
                                CASE
                                  WHEN emp_ded.cap_lifetime_amt IS NOT NULL
                                       AND emp_ded.cap_lifetime_amt > 0
                                       AND emp_ded.cap_lifetime_amt < CASE
                                                                        WHEN ded_type.cap_lifetime_amt > 0 THEN
                                                                          ded_type.cap_lifetime_amt
                                                                        ELSE
                                                                          999999
                                                                      END THEN
                                    emp_ded.cap_lifetime_amt
                                  ELSE
                                    COALESCE(ded_type.cap_lifetime_amt, 0)
                                END AS capLifetimeAmount,
                                CASE
								            -- 401K special handling
                             WHEN
                            (
                                ded_class.Description  IN ('401K', '403B', 'Roth 401K', 'Roth 403B')
                                AND COALESCE(ded_limit.Ytd_Limit, 0) > 0
                            )
                        THEN
                        ded_limit.Ytd_Limit

                        WHEN
                        ded_class.Description NOT IN ('401K', '403B', 'Roth 401K', 'Roth 403B')
                        AND ded_type.cap_ytd_amt IS NOT NULL
                                       AND ded_type.cap_ytd_amt > 0
                                       AND ded_type.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                    ded_type.cap_ytd_amt
                                  WHEN emp_ded.cap_ytd_amt IS NOT NULL
                                       AND emp_ded.cap_ytd_amt > 0
                                       AND emp_ded.cap_ytd_amt <= CASE
                                                                    WHEN ded_type.cap_ytd_amt > 0 THEN
                                                                      ded_type.cap_ytd_amt
                                                                    ELSE
                                                                      999999
                                                                  END
                                       AND emp_ded.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                    emp_ded.cap_ytd_amt
                                  ELSE
                                    COALESCE(ded_limit.ytd_limit, 0)
                                END AS capYtdAmount,
                                CASE
                                  WHEN emp_ded.cap_work_period_amt IS NOT NULL
                                       AND emp_ded.cap_work_period_amt > 0
                                       AND emp_ded.cap_work_period_amt < CASE
                                                                           WHEN ded_type.cap_work_period_amt > 0 THEN
                                                                             ded_type.cap_work_period_amt
                                                                           ELSE
                                                                             999999
                                                                         END THEN
                                    emp_ded.cap_work_period_amt
                                  ELSE
                                    COALESCE(ded_type.cap_work_period_amt, 0)
                                END AS capWorkPeriodAmount,
                                CASE
                                  WHEN ded_type.cap_month_amt IS NOT NULL
                                                   AND ded_type.cap_month_amt > 0 THEN
                                                ded_type.cap_month_amt
                                  ELSE
                                    COALESCE(emp_ded.cap_month_amt, 0)
                                END AS capMonthAmount,
                                CASE
                                  WHEN emp_ded.cap_check_amt IS NOT NULL
                                       AND emp_ded.cap_check_amt > 0
                                       AND emp_ded.cap_check_amt < CASE
                                                                     WHEN ded_type.cap_check_amt > 0 THEN
                                                                       ded_type.cap_check_amt
                                                                     ELSE
                                                                       999999
                                                                   END THEN
                                    emp_ded.cap_check_amt
                                  ELSE
                                    COALESCE(ded_type.cap_check_amt, 0)
                                END AS capCheckAmount,
                                COALESCE(emp_ded.is_zero_net, 0) AS isZeroNet,
                                0 AS isNotTaken,
                                COALESCE(emp_ded.emp_match_pct, 0) AS employeeMatchPercent,
                                COALESCE(emp_ded.emp_match_amt, 0) AS employeeMatchAmount,
                                emp_ded.is_active AS isActive,
                                COALESCE(emp_ded.inactive_reason, '') AS inActiveReason,
                               CASE
    -- SUPER CATCH-UP (Age between 60 - 63) 
    WHEN YEAR(@P_Pay_Date) - YEAR(COALESCE(t1.birth_date, GETDATE()))
         BETWEEN COALESCE(ded_limit.Minimum_Age_For_Super_Catch_Up, 0)
             AND COALESCE(ded_limit.Maximum_Age_For_Super_Catch_Up, 0)
    THEN
        COALESCE(
            ded_limit.Super_Catch_Up_Limit,
            ded_limit.Top_Up_Limit,
            0
        )

    -- STANDARD CATCH-UP with employee override 
    WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(t1.birth_date, GETDATE())))
         >= COALESCE(ded_limit.Min_Age_For_Top_Up, 999)
         AND emp_ded.cap_ytd_catchup_amt IS NOT NULL
         AND emp_ded.cap_ytd_catchup_amt > 0
         AND emp_ded.cap_ytd_catchup_amt <= COALESCE(ded_limit.Top_Up_Limit, 999999)
    THEN
        emp_ded.cap_ytd_catchup_amt

    -- STANDARD CATCH-UP (limit level) 
    WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(t1.birth_date, GETDATE())))
         >= COALESCE(ded_limit.Min_Age_For_Top_Up, 999)
    THEN
        COALESCE(ded_limit.Top_Up_Limit, 0)

    ELSE
        0
END AS topUpLimit,
                                COALESCE(emp_ded.net_check_min, 0) AS netCheckMinimum,
								  
                                COALESCE(emp_ded.pay_cycle, t1.payfrequency) AS payCycle,
                                t1.unionid AS unionId,
                                t1.unionlocalid AS unionLocalId,
                                emp_ded.tk1_val AS tk1Value,
                                emp_ded.tk2_val AS tk2Value,
                                emp_ded.tk3_val AS tk3Value,
                                emp_ded.tk4_val AS tk4Value,
                                emp_ded.tk5_val AS tk5Value,
                                emp_ded.tk6_val AS tk6Value,
                                emp_ded.tk7_val AS tk7Value,
                                emp_ded.tk8_val AS tk8Value,
                                emp_ded.tk9_val AS tk9Value,
                                emp_ded.tk10_val AS tk10Value,
                                0 AS isExcludeVacation,
                                0 AS isExcludeHoliday,
                                t1.isdaterangeused AS isDateRangeUsed,
                                NULL AS note,
                                NULL AS workStartDate,
                                NULL AS effectiveDate,
								t1.wireTemplateId 
                FROM            #tmp_final_eor_deductions t1
                INNER JOIN      Capspay.Eo_Eor_Employee_Deduction emp_ded ON emp_ded.eor_employee_deduction_id = t1.eoremployeedeductionid
                                                                             AND emp_ded.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
																	  AND ded_type.Is_Active = 1
                                                                      AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                    LEFT JOIN (
                            SELECT
                            dl.Symmetry_Tax_Id,
                            dl.[Year],
                            dl.Ytd_Limit,
                            dl.Top_Up_Limit,
                            dl.Super_Catch_Up_Limit,
                            dl.Min_Age_For_Top_Up,
                            dl.Minimum_Age_For_Super_Catch_Up,
                            dl.Maximum_Age_For_Super_Catch_Up,
                            dl.Updated_On,
                            ROW_NUMBER() OVER (
                            PARTITION BY dl.Symmetry_Tax_Id, dl.[Year]
                            ORDER BY dl.Updated_On DESC
                            ) AS rn
                        FROM CapsPay.Pr_Deduction_Limit dl
                        WHERE dl.Is_Deleted = 0
                                AND dl.[Year] = YEAR(@P_Pay_Date)
                        ) ded_limit
                        ON ded_limit.Symmetry_Tax_Id =  
                        CASE
                    WHEN ded_class.Deduction_Class_Id IN (2, 3, 5, 6)
                        THEN 2
                        ELSE ded_class.Symmetry_Tax_Id
                    END
                        AND ded_limit.rn = 1
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = t1.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                UNION ALL
                SELECT          t1.deductiontype,
                                t1.eoremployeeid,
                                t1.ssn,
                                t1.employee_type_id AS employeeTypeId,
                                t1.timecardheaderid,
                                t1.contractunionid,
                                t1.eoremployeedeductionid,
                                t1.contractuniondeductionid,
                                t1.batchdeductionid,
                                t1.timecarddeductionid,
                                t1.isonetimededuction,
                                CASE
                                  WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                    1
                                  ELSE
                                    0
                                END AS isPreTax,
                                COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                emp_ded.priority,
                                emp_ded.pr_vendor_id AS vendorId,
                               t1.payFrequency AS payFrequency,
                                emp_type.employee_type AS employeeType,
                                emp_type.is_symmetry_nra AS isSymmetryNRA,
                                t1.batchId,
                                t1.start_of_week AS startOfWeek,
                                t1.workPeriod AS workPeriod,
                                MONTH(t1.start_of_week) AS workMonth,
                                DATEPART(QUARTER, t1.start_of_week) AS workQuarter,
                                t1.workPeriod AS payPeriod,
                                MONTH(t1.pay_date) AS payMonth,
                                DATEPART(QUARTER, t1.pay_date) AS payQuarter,
                                COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                COALESCE(ded_type.description, '') AS description,
                                COALESCE(emp_ded.calc_by, '') AS calculateBy,
                                COALESCE(emp_ded.calc_on, '') AS calcOn,
                                0.00 AS calculateOn,
                                COALESCE(emp_ded.calc_rate, 0) AS calculateRate,
                                CASE
                                  WHEN emp_ded.cap_lifetime_amt IS NOT NULL
                                       AND emp_ded.cap_lifetime_amt > 0
                                       AND emp_ded.cap_lifetime_amt < CASE
                                                                        WHEN ded_type.cap_lifetime_amt > 0 THEN
                                                                          ded_type.cap_lifetime_amt
                                                                        ELSE
                                                                          999999
                                                                      END THEN
                                    emp_ded.cap_lifetime_amt
                                  ELSE
                                    COALESCE(ded_type.cap_lifetime_amt, 0)
                                END AS capLifetimeAmt,
                                CASE
								 -- 401K special handling
                             WHEN
                            (
                                ded_class.Description  IN ('401K', '403B', 'Roth 401K', 'Roth 403B')
                                AND COALESCE(ded_limit.Ytd_Limit, 0) > 0
                            )
                        THEN
                        ded_limit.Ytd_Limit

                        WHEN
                        ded_class.Description NOT IN ('401K', '403B', 'Roth 401K', 'Roth 403B')
                        AND ded_type.cap_ytd_amt IS NOT NULL
                                       AND ded_type.cap_ytd_amt > 0
                                       AND ded_type.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                    ded_type.cap_ytd_amt
                                  WHEN emp_ded.cap_ytd_amt IS NOT NULL
                                       AND emp_ded.cap_ytd_amt > 0
                                       AND emp_ded.cap_ytd_amt <= CASE
                                                                    WHEN ded_type.cap_ytd_amt > 0 THEN
                                                                      ded_type.cap_ytd_amt
                                                                    ELSE
                                                                      999999
                                                                  END
                                       AND emp_ded.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                    emp_ded.cap_ytd_amt
                                  ELSE
                                    COALESCE(ded_limit.ytd_limit, 0)
                                END AS capYtdAmt,
                                CASE
                                  WHEN emp_ded.cap_work_period_amt IS NOT NULL
                                       AND emp_ded.cap_work_period_amt > 0
                                       AND emp_ded.cap_work_period_amt < CASE
                                                                           WHEN ded_type.cap_work_period_amt > 0 THEN
                                                                             ded_type.cap_work_period_amt
                                                                           ELSE
                                                                             999999
                                                                         END THEN
                                    emp_ded.cap_work_period_amt
                                  ELSE
                                    COALESCE(ded_type.cap_work_period_amt, 0)
                                END AS capWorkPeriodAmt,
                                CASE
                                  WHEN ded_type.cap_month_amt IS NOT NULL
                                                   AND ded_type.cap_month_amt > 0 THEN
                                                ded_type.cap_month_amt
                                  ELSE
                                    COALESCE(emp_ded.cap_month_amt, 0)
                                END AS capMonthAmt,
                                CASE
                                  WHEN emp_ded.cap_check_amt IS NOT NULL
                                       AND emp_ded.cap_check_amt > 0
                                       AND emp_ded.cap_check_amt < CASE
                                                                     WHEN ded_type.cap_check_amt > 0 THEN
                                                                       ded_type.cap_check_amt
                                                                     ELSE
                                                                       999999
                                                                   END THEN
                                    emp_ded.cap_check_amt
                                  ELSE
                                    COALESCE(ded_type.cap_check_amt, 0)
                                END AS capCheckAmt,
                                COALESCE(emp_ded.is_zero_net, 0) AS isZeroNet,
                                0 AS isNotTaken,
                                COALESCE(emp_ded.emp_match_pct, 0) AS employeeMatchPercent,
                                COALESCE(emp_ded.emp_match_amt, 0) AS employeeMatchAmount,
                                emp_ded.is_active AS isActive,
                                COALESCE(emp_ded.inactive_reason, '') AS inactiveReason,
                                CASE
    -- SUPER CATCH-UP (Age between 60 - 63) 
    WHEN YEAR(@P_Pay_Date) - YEAR(COALESCE(t1.birth_date, GETDATE()))
         BETWEEN COALESCE(ded_limit.Minimum_Age_For_Super_Catch_Up, 0)
             AND COALESCE(ded_limit.Maximum_Age_For_Super_Catch_Up, 0)
    THEN
        COALESCE(
            ded_limit.Super_Catch_Up_Limit,
            ded_limit.Top_Up_Limit,
            0
        )

    -- STANDARD CATCH-UP with employee override 
    WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(t1.birth_date, GETDATE())))
         >= COALESCE(ded_limit.Min_Age_For_Top_Up, 999)
         AND emp_ded.cap_ytd_catchup_amt IS NOT NULL
         AND emp_ded.cap_ytd_catchup_amt > 0
         AND emp_ded.cap_ytd_catchup_amt <= COALESCE(ded_limit.Top_Up_Limit, 999999)
    THEN
        emp_ded.cap_ytd_catchup_amt

    -- STANDARD CATCH-UP (limit level) 
    WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(t1.birth_date, GETDATE())))
         >= COALESCE(ded_limit.Min_Age_For_Top_Up, 999)
    THEN
        COALESCE(ded_limit.Top_Up_Limit, 0)

    ELSE
        0
END AS topUpLimit,
                                COALESCE(emp_ded.net_check_min, 0) AS netCheckMin,
								COALESCE(emp_ded.pay_cycle, t1.payfrequency) AS payCycle,
                                t1.unionid AS unionId,
                                t1.unionlocalid AS unionLocalId,
                                NULL AS tk1Value,
                                NULL AS tk2Value,
                                NULL AS tk3Value,
                                NULL AS tk4Value,
                                NULL AS tk5Value,
                                NULL AS tk6Value,
                                NULL AS tk7Value,
                                NULL AS tk8Value,
                                NULL AS tk9Value,
                                NULL AS tk10Value,
                                COALESCE(emp_ded.is_exclude_vac, 0) AS isExcludeVacation,
                                COALESCE(emp_ded.is_exclude_hol, 0) AS isExcludeHoliday,
                                t1.isdaterangeused,
                                NULL AS note,
                                t1.work_start_date AS workStartDate,
                                (t1.effectivedate) AS effectiveDate,
								NULL AS wireTemplateId
                FROM            #tmp_final_union_deductions t1
                INNER JOIN      Capspay.Hg_Union_Contract_Deduction emp_ded ON emp_ded.union_contract_deduction_id = t1.contractuniondeductionid
                                                                               AND emp_ded.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND ded_type.Is_Active = 1
																	  AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                    LEFT JOIN (
                            SELECT
                            dl.Symmetry_Tax_Id,
                            dl.[Year],
                            dl.Ytd_Limit,
                            dl.Top_Up_Limit,
                            dl.Super_Catch_Up_Limit,
                            dl.Min_Age_For_Top_Up,
                            dl.Minimum_Age_For_Super_Catch_Up,
                            dl.Maximum_Age_For_Super_Catch_Up,
                            dl.Updated_On,
                            ROW_NUMBER() OVER (
                            PARTITION BY dl.Symmetry_Tax_Id, dl.[Year]
                            ORDER BY dl.Updated_On DESC
                            ) AS rn
                        FROM CapsPay.Pr_Deduction_Limit dl
                        WHERE dl.Is_Deleted = 0
                                AND dl.[Year] = YEAR(@P_Pay_Date)
                        ) ded_limit
                        ON ded_limit.Symmetry_Tax_Id =  
                        CASE
                    WHEN ded_class.Deduction_Class_Id IN (2, 3, 5, 6)
                        THEN 2
                        ELSE ded_class.Symmetry_Tax_Id
                    END
                        AND ded_limit.rn = 1
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = t1.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                UNION ALL
                SELECT          t1.deductiontype,
                                t1.eoremployeeid,
                                t1.ssn,
                                emp_type.employee_type_id AS employeeTypeId,
                                t1.timecardheaderid,
                                t1.contractunionid,
                                t1.eoremployeedeductionid,
                                t1.contractuniondeductionid,
                                t1.batchdeductionid,
                                t1.timecarddeductionid,
                                t1.isonetimededuction,
                                CASE
                                  WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                    1
                                  ELSE
                                    0
                                END AS isPreTax,
                                COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                100 AS priority,
                                emp_ded.pr_vendor_id AS vendorId,
							   t1.pay_Frequency AS payFrequency,
                                emp_type.employee_type AS employeeType,
                                emp_type.is_symmetry_nra AS isSymmetryNRA,
                                t1.batchId,
                                t1.start_of_week AS startOfWeek,
                                t1.workPeriod AS workPeriod,
                                MONTH(t1.start_of_week) AS workMonth,
                                DATEPART(QUARTER, t1.start_of_week) AS workQuarter,
                                t1.workPeriod AS payPeriod,
                                MONTH(t1.pay_date) AS payMonth,
                                DATEPART(QUARTER, t1.pay_date) AS payQuarter,
                                COALESCE(ded_type.deduction_type_id, -2) AS idDeductionType,
                                COALESCE(ded_type.description, '') AS description,
                                COALESCE(emp_ded.calc_by, '') AS calcBy,
                                ISNULL(ded_type.calc_on, '') AS calcOn,
                                0.00 AS calculateOn,
                                COALESCE(emp_ded.calc_rate, 0) AS calcRate,
                                COALESCE(ded_type.cap_lifetime_amt, 0) AS capLifetimeAmt,
                                CASE
                                  -- 401K special handling
                             WHEN
                            (
                                ded_class.Description  IN ('401K', '403B', 'Roth 401K', 'Roth 403B')
                                AND COALESCE(ded_limit.Ytd_Limit, 0) > 0
                            )
                        THEN
                        ded_limit.Ytd_Limit

                        WHEN
                        ded_class.Description NOT IN ('401K', '403B', 'Roth 401K', 'Roth 403B')
                        AND ded_type.cap_ytd_amt IS NOT NULL
                                       AND ded_type.cap_ytd_amt > 0
                                       AND ded_type.cap_ytd_amt <= COALESCE(ded_limit.ytd_limit, 999999) THEN
                                    ded_type.cap_ytd_amt
                                  ELSE
                                    COALESCE(ded_limit.ytd_limit, 0)
                                END AS capYtdAmt,
                                COALESCE(ded_type.cap_work_period_amt, 0) AS capWorkPeriodAmt,
                                COALESCE(ded_type.cap_month_amt, 0) AS capMonthAmt,
                                COALESCE(ded_type.cap_check_amt, 0) AS capCheckAmt,
                                0 AS isZeroNet,
                                0 AS isNotTaken,
                                0 AS employeeMatchPercent,
                                0 AS employeeMatchAmount,
                                1 AS isActive,
                                '' AS inactiveReason,
                                CASE
                                 -- SUPER CATCH-UP (Age between configured Super Catch-Up range)
    WHEN YEAR(@P_Pay_Date) - YEAR(COALESCE(t1.birth_date, GETDATE()))
         BETWEEN COALESCE(ded_limit.Minimum_Age_For_Super_Catch_Up, 0)
             AND COALESCE(ded_limit.Maximum_Age_For_Super_Catch_Up, 0)
    THEN
        COALESCE(
            ded_limit.Super_Catch_Up_Limit,
            ded_limit.Top_Up_Limit,
            0
        )
                                -- STANDARD CATCH-UP
                                  WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(t1.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999) THEN
                                    COALESCE(ded_limit.top_up_limit, 0)
                                  ELSE
                                    0
                                END AS topUpLimit,
                                0 AS netCheckMin,
                                '' AS payCycle,
                                '' AS unionId,
                                NULL AS unionLocalId,
                                NULL AS tk1Value,
                                NULL AS tk2Value,
                                NULL AS tk3Value,
                                NULL AS tk4Value,
                                NULL AS tk5Value,
                                NULL AS tk6Value,
                                NULL AS tk7Value,
                                NULL AS tk8Value,
                                NULL AS tk9Value,
                                NULL AS tk10Value,
                                0 AS isExcludeVacation,
                                0 AS isExcludeHoliday,
                                t1.isdaterangeused,
                                NULL AS note,
                                NULL AS workStartDate,
                                NULL AS effectiveDate,
								NULL AS wireTemplateId
                FROM            #zz_final_batch_deductions t1
                INNER JOIN      Capspay.Pa_Batch_Deduction emp_ded ON emp_ded.batch_deduction_id = t1.batchdeductionid
                                                                      AND emp_ded.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND ded_type.Is_Active = 1
																	  AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                    LEFT JOIN (
                            SELECT
                            dl.Symmetry_Tax_Id,
                            dl.[Year],
                            dl.Ytd_Limit,
                            dl.Top_Up_Limit,
                            dl.Super_Catch_Up_Limit,
                            dl.Min_Age_For_Top_Up,
                            dl.Minimum_Age_For_Super_Catch_Up,
                            dl.Maximum_Age_For_Super_Catch_Up,
                            dl.Updated_On,
                            ROW_NUMBER() OVER (
                            PARTITION BY dl.Symmetry_Tax_Id, dl.[Year]
                            ORDER BY dl.Updated_On DESC
                            ) AS rn
                        FROM CapsPay.Pr_Deduction_Limit dl
                        WHERE dl.Is_Deleted = 0
                                AND dl.[Year] = YEAR(@P_Pay_Date)
                        ) ded_limit
                        ON ded_limit.Symmetry_Tax_Id =  
                        CASE
                    WHEN ded_class.Deduction_Class_Id IN (2, 3, 5, 6)
                        THEN 2
                        ELSE ded_class.Symmetry_Tax_Id
                    END
                        AND ded_limit.rn = 1
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = t1.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                UNION ALL
                SELECT          t1.deductiontype,
                                t1.eoremployeeid,
                                t1.ssn,
                                emp_type.employee_type_id AS employeeTypeId,
                                t1.timecardheaderid,
                                t1.contractunionid,
                                t1.eoremployeedeductionid,
                                t1.contractuniondeductionid,
                                t1.batchdeductionid,
                                t1.timecarddeductionid,
                                t1.isonetimededuction,
                                CASE
                                  WHEN COALESCE(ded_class.symmetry_tax_id, 0) > 0 THEN
                                    1
                                  ELSE
                                    0
                                END AS isPreTax,
                                COALESCE(ded_class.symmetry_tax_id, 0) AS symmetryTaxId,
                                CASE
                                  WHEN emp_ded.is_zero_net = 0 THEN
                                    1
                                  ELSE
                                    99
                                END AS priority,
                                emp_ded.pr_vendor_id AS vendorId,
                                t1.payFrequency AS payFrequency,
                                emp_type.employee_type AS employeeType,
                                emp_type.is_symmetry_nra AS isSymmetryNRA,
                                t1.batchid,
                                t1.start_of_week AS startOfWeek,
                                t1.workPeriod AS workPeriod,
                                MONTH(t1.start_of_week) AS workMonth,
                                DATEPART(QUARTER, t1.start_of_week) AS workQuarter,
                                t1.workPeriod AS payPeriod,
                                MONTH(t1.pay_date) AS payMonth,
                                DATEPART(QUARTER, t1.pay_date) AS payQuarter,
                                COALESCE(ded_type.deduction_type_id, -2) AS deductionTypeId,
                                COALESCE(ded_type.description, '') AS description,
                                COALESCE(ded_type.calc_by, '') AS calcBy,
                                COALESCE(ded_type.calc_on, '') AS calcOn,
                                0.00 AS calculateOn,
                                COALESCE(emp_ded.calc_rate, 0) AS calcRate,
                                COALESCE(ded_type.cap_lifetime_amt, 0) AS capLifetimeAmt,
                                COALESCE(ded_limit.ytd_limit, 0) AS capYtdAmt,
                                COALESCE(ded_type.cap_work_period_amt, 0) AS capWorkPeriodAmt,
                                COALESCE(ded_type.cap_month_amt, 0) AS capMonthAmt,
                                COALESCE(ded_type.cap_check_amt, 0) AS capCheckAmt,
                                COALESCE(emp_ded.is_zero_net, 0) AS isZeroNet,
                                emp_ded.is_not_taken AS isNotTaken,
                                0 AS employeeMatchPercent,
                                0 AS employeeMatchAmount,
                                1 AS isActive,
                                '' AS inactiveReason,
                                CASE
                                -- SUPER CATCH-UP (Age between configured Super Catch-Up range)
    WHEN YEAR(@P_Pay_Date) - YEAR(COALESCE(t1.birth_date, GETDATE()))
         BETWEEN COALESCE(ded_limit.Minimum_Age_For_Super_Catch_Up, 0)
             AND COALESCE(ded_limit.Maximum_Age_For_Super_Catch_Up, 0)
    THEN
        COALESCE(
            ded_limit.Super_Catch_Up_Limit,
            ded_limit.Top_Up_Limit,
            0
        )
                                -- STANDARD CATCH-UP
                                  WHEN DATEDIFF(DAY, @P_Pay_Date, CONVERT(DATE, COALESCE(t1.birth_date, GETDATE()))) >= COALESCE(ded_limit.min_age_for_top_up, 999) THEN
                                    COALESCE(ded_limit.top_up_limit, 0)
                                  ELSE
                                    0
                                END AS topUpLimit,
                                0 AS netCheckMin,
                                '' AS payCycle,
                                t1.unionid AS unionId,
                                NULL AS unionLocalId,
                                emp_ded.tk1_val AS tk1Value,
                                emp_ded.tk2_val AS tk2Value,
                                emp_ded.tk3_val AS tk3Value,
                                emp_ded.tk4_val AS tk4Value,
                                emp_ded.tk5_val AS tk5Value,
                                emp_ded.tk6_val AS tk6Value,
                                emp_ded.tk7_val AS tk7Value,
                                emp_ded.tk8_val AS tk8Value,
                                emp_ded.tk9_val AS tk9Value,
                                emp_ded.tk10_val AS tk10Value,
                                0 AS isExcludeVacation,
                                0 AS isExcludeHoliday,
                                t1.isdaterangeused,
                                emp_ded.note AS note,
                                NULL AS workStartDate,
                                NULL AS effectiveDate,
								t1.wireTemplateId
                FROM            #zz_final_onetime_deductions t1
                INNER JOIN      Capspay.Tc_Timecard_Deduction emp_ded ON emp_ded.timecard_deduction_id = t1.timecarddeductionid
                                                                         AND emp_ded.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
                                                                      AND ded_type.Is_Active = 1
																	  AND ded_type.is_deleted = 0
                INNER JOIN      Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                                        AND ded_class.is_deleted = 0
                    LEFT JOIN (
                            SELECT
                            dl.Symmetry_Tax_Id,
                            dl.[Year],
                            dl.Ytd_Limit,
                            dl.Top_Up_Limit,
                            dl.Super_Catch_Up_Limit,
                            dl.Min_Age_For_Top_Up,
                            dl.Minimum_Age_For_Super_Catch_Up,
                            dl.Maximum_Age_For_Super_Catch_Up,
                            dl.Updated_On,
                            ROW_NUMBER() OVER (
                            PARTITION BY dl.Symmetry_Tax_Id, dl.[Year]
                            ORDER BY dl.Updated_On DESC
                            ) AS rn
                        FROM CapsPay.Pr_Deduction_Limit dl
                        WHERE dl.Is_Deleted = 0
                                AND dl.[Year] = YEAR(@P_Pay_Date)
                        ) ded_limit
                        ON ded_limit.Symmetry_Tax_Id =  
                        CASE
                    WHEN ded_class.Deduction_Class_Id IN (2, 3, 5, 6)
                        THEN 2
                        ELSE ded_class.Symmetry_Tax_Id
                    END
                        AND ded_limit.rn = 1
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = t1.employee_type_id
                                                                     AND emp_type.is_deleted = 0
                ORDER           BY
                  eoremployeeid,
                  [priority],
                  payFrequency,
                  employee_type,
                  t1.batchid,
                  t1.start_of_week,
                  timecardheaderid
            END
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
