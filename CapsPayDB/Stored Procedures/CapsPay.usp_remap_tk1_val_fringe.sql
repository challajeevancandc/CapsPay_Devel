SET Quoted_identifier ON;

Go

SET Ansi_nulls ON;

GO

CREATE PROCEDURE [CapsPay].[usp_remap_tk1_val_fringe] @P_Invoice_Group_Id BIGINT,
                                                     @P_User_Id          INT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Cost_Group_Id INT;
      DECLARE @V_Rows INT = 0;
      DECLARE @V_Msg VARCHAR(255)= 'Updated Sucessfully';

      BEGIN Try
          IF @P_User_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
            RETURN;

          --now check if the client has a cost-group
          SELECT     DISTINCT
                     @V_Cost_Group_Id = COALESCE(proj.cost_group_id, cl.cost_group_id)
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Cl_Project proj ON proj.project_id = ig.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl ON cl.client_id = ig.client_id
                                             AND cl.is_deleted = 0
          WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                     AND ig.is_deleted = 0;

          IF @V_Cost_Group_Id IS NULL
            BEGIN
                SET @V_Rows = -1;
                SET @V_Msg = 'No cost group match Found';
            -- RETURN
            END;
          ELSE
            BEGIN
                IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
                  DROP TABLE #tmp_gross_lines

                --Update tk1_val from tcg If Tk1_val is null in timecard billing tax
                SELECT DISTINCT
                       tcg.timecard_header_id,
                       tcg.work_start_date,
                       tcg.schedule_occupation_id,
                       tcg.work_state,
                       tcg.tk1_val
                INTO   #tmp_gross_lines
                FROM   Capspay.Pr_Invoice inv
                JOIN   Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                              AND pb.is_deleted = 0
                JOIN   Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                         AND tch.is_deleted = 0
                JOIN   CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                        AND tcg.is_deleted = 0
                WHERE  inv.invoice_group_id = @P_Invoice_Group_Id
                       AND tcg.is_taxable = 1

                CREATE INDEX Ix_#tmp_gross_lines
                  ON #tmp_gross_lines(timecard_header_id, work_start_date, schedule_occupation_id, work_state)
                  Include(Tk1_val)

                UPDATE tcbt
                SET    Tcbt.Tk1_Val = tcg.tk1_val
                FROM   Capspay.Tc_Timecard_Billing_Tax tcbt
                       INNER JOIN #tmp_gross_lines tcg ON tcg.timecard_header_id = tcbt.timecard_header_id
                                                          AND tcg.schedule_occupation_id = isnull(tcbt.schedule_occupation_id, tcg.schedule_occupation_id)
                                                          AND tcg.work_state = isnull(tcbt.work_state, tcg.work_state)
                                                          AND tcg.work_start_date = isnull(tcbt.work_date, tcg.work_start_date)
                WHERE  tcbt.tk1_val IS NULL AND tcbt.Is_Deleted = 0

                -------------------------------------------------------------------------------------------------------
                --create a temp table of the timecards in the batch
                IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
                  DROP TABLE #tmp_keys;

                SELECT     tch.timecard_header_id,
                           pb.batch_id,
                           proj.project_id,
                           proj.client_id
                INTO       #tmp_keys
                FROM       Capspay.Pr_Invoice inv
                INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
                INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                             AND tch.is_deleted = 0
                LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                         AND tcha.is_deleted = 0
                                                                         AND isnull(tcha.is_negative_adjustment, 0) = 0
                INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                      AND proj.is_deleted = 0
                WHERE      inv.invoice_group_id = @P_Invoice_Group_Id
                           AND inv.is_deleted = 0;

                CREATE INDEX Ix_zz_work_billing1_timecard_header_id
                  ON #tmp_keys (timecard_header_id);

                --now re-map TK1 (costcode) on the billing - from the cost-group
                IF OBJECT_ID('tempdb..#tmp_work_billing1') IS NOT NULL
                  DROP TABLE #tmp_work_billing1;

                SELECT          DISTINCT
                                tcb.timecard_billing_id,
                                tcb.line_type,
                                COALESCE(cgo.tk1_val, '') AS tk1_val,
                                cgo.cost_group_id,
                                cgo.cat_type_id,
                                cc.cost_code_id
                INTO            #tmp_work_billing1
                FROM            #tmp_keys zz
                INNER JOIN      Capspay.Vw_Timecard_Billing tcb ON tcb.timecard_header_id = zz.timecard_header_id
                                                                   AND tcb.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = zz.project_id
                INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = zz.client_id
                LEFT OUTER JOIN Capspay.Pr_Tax_Type tt ON tcb.tax_type_id = tt.tax_type_id
                INNER JOIN      Capspay.Cc_Overhead_Type coh ON coh.eor_id = cl.eor_id
                                                                AND ((tcb.line_type = 'T'
                                                                      AND coh.overhead_type = COALESCE(tt.overhead_type, 'other'))
                                                                      OR (tcb.line_type = 'W'
                                                                          AND coh.overhead_type = 'WC')
                                                                      OR (tcb.line_type IN ('F', 'R')
                                                                          AND coh.overhead_type = 'HAND')
                                                                      OR (tcb.line_type = 'D'
                                                                          AND coh.overhead_type = 'OTHER'))
                                                                AND coh.is_deleted = 0
                INNER JOIN      Capspay.Cc_Cost_Group_Overhead cgo ON cgo.eor_id = cl.eor_id
                                                                      AND cgo.cost_group_id = COALESCE(proj.cost_group_id, cl.cost_group_id)
                                                                      AND coh.overhead_type_id = cgo.overhead_type_id
                                                                      AND cgo.is_deleted = 0
                INNER JOIN      Capspay.Cc_Cost_Code cc ON cl.eor_id = cc.eor_id
                                                           AND cc.is_deleted = 0
                                                           AND cc.tk1_val = COALESCE(tcb.tk1_val, '')
                WHERE           tcb.is_deleted = 0;

                CREATE INDEX Ix_#tmp_work_billing1
                  ON #tmp_work_billing1(cost_group_id, cat_type_id, cost_code_id)

                IF OBJECT_ID('tempdb..#tmp_work_billing') IS NOT NULL
                  DROP TABLE #tmp_work_billing;			   

                SELECT     DISTINCT
                           cgo.timecard_billing_id,
                           cgo.line_type,
                           COALESCE(cgo.tk1_val, '') AS tk1_val
                INTO       #tmp_work_billing
                FROM       #tmp_work_billing1 cgo
                INNER JOIN Capspay.Cc_Cost_Group_Detail cgd ON cgd.cost_group_id = cgo.cost_group_id
                                                               AND cgd.is_deleted = 0
                                                               AND cgo.cat_type_id = cgd.cat_type_id
                                                               AND cgo.cost_code_id = cgd.cost_code_id

                CREATE INDEX Ix_#tmp_work_billing_idtimecard_billing
                  ON #tmp_work_billing(timecard_billing_id, tk1_val, line_type);

                UPDATE Capspay.Tc_Timecard_Billing_Deduction
                SET    tk1_val_fringe = COALESCE(x.tk1_val,y.tk1_val,tcb.Tk1_Val),
                       updated_on = GETDATE(),
                       updated_by = @P_User_Id
                FROM   Capspay.Tc_Timecard_Billing_Deduction tcb
			 INNER JOIN #tmp_gross_lines tcg ON tcg.Timecard_Header_Id = tcb.Timecard_Header_Id
                       LEFT JOIN #tmp_work_billing x ON tcb.timecard_billing_deduction_id = x.timecard_billing_id
                                                         AND isnull(tcb.tk1_val_fringe, '') != isnull(x.tk1_val, '')
                                                         AND x.line_type = 'D'
                       /*Below join is when running remap fringes second time, not to reset. Above join fails for second time, because of not equalto join*/
				   LEFT JOIN #tmp_work_billing y ON tcb.timecard_billing_deduction_id = y.timecard_billing_id
                                                         AND isnull(tcb.tk1_val_fringe, '') = isnull(y.tk1_val, '')
                                                         AND y.line_type = 'D'
														 WHERE tcb.is_deleted = 0;

                UPDATE Capspay.Tc_Timecard_Billing_Fee
                SET    tk1_val_fringe = COALESCE(x.tk1_val,y.tk1_val,tcb.Tk1_Val),
                       updated_on = GETDATE(),
                       updated_by = @P_User_Id
                FROM   Capspay.Tc_Timecard_Billing_Fee tcb
			 INNER JOIN #tmp_gross_lines tcg ON tcg.Timecard_Header_Id = tcb.Timecard_Header_Id
                       LEFT JOIN #tmp_work_billing x ON tcb.timecard_billing_fee_id = x.timecard_billing_id
                                                         AND isnull(tcb.tk1_val_fringe, '') != isnull(x.tk1_val, '')
                                                         AND x.line_type IN ('F', 'R')
                       /*Below join is when running remap fringes second time, not to reset. Above join fails for second time, because of not equalto join*/
				   LEFT JOIN #tmp_work_billing y ON tcb.timecard_billing_fee_id = y.timecard_billing_id
                                                         AND isnull(tcb.tk1_val_fringe, '') = isnull(y.tk1_val, '')
                                                         AND y.line_type IN ('F', 'R')
														 WHERE tcb.Is_Deleted = 0;

                UPDATE Capspay.Tc_Timecard_Billing_Tax
                SET    tk1_val_fringe = COALESCE(x.tk1_val,y.tk1_val,tcb.Tk1_Val),
                       updated_on = GETDATE(),
                       updated_by = @P_User_Id
                FROM   Capspay.Tc_Timecard_Billing_Tax tcb
			 INNER JOIN #tmp_gross_lines tcg ON tcg.Timecard_Header_Id = tcb.Timecard_Header_Id
                       LEFT JOIN #tmp_work_billing x ON tcb.timecard_billing_tax_id = x.timecard_billing_id
                                                         AND isnull(tcb.tk1_val_fringe, '') != isnull(x.tk1_val, '')
                                                         AND x.line_type = 'T'
                       /*Below join is when running remap fringes second time, not to reset. Above join fails for second time, because of not equalto join*/
				   LEFT JOIN #tmp_work_billing y ON tcb.timecard_billing_tax_id = y.timecard_billing_id
                                                         AND isnull(tcb.tk1_val_fringe, '') = isnull(y.tk1_val, '')
                                                         AND y.line_type = 'T'
														 WHERE tcb.Is_Deleted = 0;

                UPDATE Capspay.Tc_Timecard_Billing_Workers_Comp
                SET    tk1_val_fringe = COALESCE(x.tk1_val,y.tk1_val,tcb.Tk1_Val),
                       updated_on = GETDATE(),
                       updated_by = @P_User_Id
                FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcb
			 INNER JOIN #tmp_gross_lines tcg ON tcg.Timecard_Header_Id = tcb.Timecard_Header_Id
                       LEFT JOIN #tmp_work_billing x ON tcb.timecard_billing_workers_comp_id = x.timecard_billing_id
                                                         AND isnull(tcb.tk1_val_fringe, '') != isnull(x.tk1_val, '')
                                                         AND x.line_type = 'W'
                       /*Below join is when running remap fringes second time, not to reset. Above join fails for second time, because of not equalto join*/
				   LEFT JOIN #tmp_work_billing y ON tcb.timecard_billing_workers_comp_id = y.timecard_billing_id
                                                         AND isnull(tcb.tk1_val_fringe, '') = isnull(y.tk1_val, '')
                                                         AND y.line_type = 'W'
														 WHERE tcb.Is_Deleted = 0;

                IF OBJECT_ID('tempdb..#tmp_work_fringes') IS NOT NULL
                  DROP TABLE #tmp_work_fringes;

                SELECT     tcb.tc_fringe_id,
                           tcb.timecard_header_id,
                           tcb.fr_fringe_line_id,
                           tcb.timecard_day_id,
                           tcb.schedule_occupation_id,
                           tcb.multiplier_code,
                           tcb.calc_by,
                           tcb.fringe_rate,
                           COALESCE(cgo.tk1_val, '') AS tk1_val,
                           tcb.tk1_val AS orig_tk1_val,
                           coh.overhead_type
                INTO       #tmp_work_fringes
                FROM       #tmp_keys zz
                INNER JOIN Capspay.Tc_Fringe tcb ON tcb.timecard_header_id = zz.timecard_header_id
				INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.Fr_Fringe_Line_Id = tcb.Fr_Fringe_Line_Id
		        AND frl.Is_Deleted=0 AND frl.Is_Info_Only=0
                                                    AND tcb.is_deleted = 0
                INNER JOIN Capspay.Cl_Project proj ON proj.project_id = zz.project_id
                INNER JOIN Capspay.Cl_Client cl ON cl.client_id = zz.client_id
                INNER JOIN Capspay.Cc_Overhead_Type coh ON coh.eor_id = cl.eor_id
                                                           AND coh.overhead_type IN ('FRINGE', 'PEN', 'OTHER')
                                                           AND coh.is_deleted = 0
                INNER JOIN Capspay.Cc_Cost_Group_Overhead cgo ON cgo.eor_id = cl.eor_id
                                                                 AND cgo.cost_group_id = COALESCE(proj.cost_group_id, cl.cost_group_id)
                                                                 AND coh.overhead_type_id = cgo.overhead_type_id
                                                                 AND cgo.is_deleted = 0
                INNER JOIN Capspay.Cc_Cost_Code cc ON cl.eor_id = cc.eor_id
                                                      AND cc.is_deleted = 0
                                                      AND cc.tk1_val = COALESCE(tcb.tk1_val, '')
                INNER JOIN Capspay.Cc_Cost_Group_Detail cgd ON cgd.cost_group_id = cgo.cost_group_id
                                                               AND cgd.is_deleted = 0
                                                               AND cgo.cat_type_id = cgd.cat_type_id
                                                               AND cgo.is_deleted = 0
                                                               AND cc.cost_code_id = cgd.cost_code_id
                WHERE      tcb.is_deleted = 0;

                CREATE INDEX Ix_#tmp_work_fringes_idtc_fringe
                  ON #tmp_work_fringes (tc_fringe_id, tk1_val);

                --now re-map TK1 (costcode) on the fringes - from the cost-group
                UPDATE Capspay.Tc_Fringe
                SET    tk1_val_fringe = COALESCE(x.tk1_val,y.tk1_val,tcb.Tk1_Val),
                       updated_on = GETDATE(),
                       updated_by = @P_User_Id
                FROM   Capspay.Tc_Fringe tcb
			 INNER JOIN #tmp_gross_lines tcg ON tcg.Timecard_Header_Id = tcb.Timecard_Header_Id
                       LEFT JOIN #tmp_work_fringes x ON tcb.tc_fringe_id = x.tc_fringe_id
                                                         AND isnull(tcb.tk1_val_fringe, '') != isnull(x.tk1_val, '')
				   /*Below join is when running remap fringes second time, not to reset. Above join fails for second time, because of not equalto join*/
                       LEFT JOIN #tmp_work_fringes y ON tcb.tc_fringe_id = y.tc_fringe_id
                                                         AND isnull(tcb.tk1_val_fringe, '') = isnull(y.tk1_val, '')
														 WHERE tcb.Is_Deleted = 0;

                IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
                  DROP TABLE #tmp_keys;

                IF OBJECT_ID('tempdb..#tmp_work_billing') IS NOT NULL
                  DROP TABLE #tmp_work_billing;

                IF OBJECT_ID('tempdb..#tmp_work_fringes') IS NOT NULL
                  DROP TABLE #tmp_work_fringes;

                IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
                  DROP TABLE #tmp_gross_lines
            END;

          SELECT @V_Rows AS procedureReturnCode,
                 @V_Msg AS errorMessage;
      END Try

      BEGIN Catch
          THROW;
      END Catch;
  END;

Go 
