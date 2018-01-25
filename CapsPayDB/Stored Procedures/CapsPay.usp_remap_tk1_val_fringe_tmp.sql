SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_remap_tk1_val_fringe_tmp] @P_Invoice_Num BIGINT,
                                                      @P_User_Id     INT,
                                                      @P_Rows        INT Output,
                                                      @P_Msg         VARCHAR(255) Output
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
	  /*
SELECT * FROM	capspay.pr_invoice where invoice_num  = 100062
select * from capspay.pa_batch where invoice_id = 290003;
select b.* from 
capspay.tc_timecard_header tch
join capspay.tc_timecard_billing_tax b on tch.timecard_header_id = b.timecard_header_id
	and tch.is_deleted = 0
	and b.is_deleted = 0
where tch.batch_id = 435453;

DECLARE @RC int
DECLARE @P_Invoice_Num bigint = 1000635027
DECLARE @P_User_Id int = 707
DECLARE @P_Rows int
DECLARE @P_Msg varchar(255)

-- TODO: Set parameter values here.

EXECUTE @RC = [CapsPay].[usp_remap_tk1_val_fringe_tmp] 
   @P_Invoice_Num 
  ,@P_User_Id
  ,@P_Rows OUTPUT
  ,@P_Msg OUTPUT
GO

*/
      DECLARE @V_Invoice_Group_Id INT
      DECLARE @V_Cost_Group_Id INT
      DECLARE @V_Bill_Rows INT=0
      DECLARE @V_Fringe_Rows INT=0

          IF @P_User_Id IS NULL
              OR @P_Invoice_Num IS NULL
            RETURN;

          SET @P_Rows = 0
          SET @P_Msg = ''

          --fetch the invoice_group for an invoice
		  PRINT convert(varchar(max), format(getdate(), 'yyyy-MM-dd hh:mm:ss')) + ': #1'
          SELECT     DISTINCT TOP(1)
                     @V_Invoice_Group_Id = inv.invoice_group_id
          FROM       Capspay.Pr_Invoice inv (NOLOCK)
          INNER JOIN Capspay.Pr_Invoice_Group ig (NOLOCK) ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND ig.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb (NOLOCK) ON pb.invoice_id = inv.invoice_id
                                            AND pb.is_deleted = 0
          WHERE      inv.invoice_num = @P_Invoice_Num
                     AND inv.is_deleted = 0

          --check that we found an invoice group
          IF @V_Invoice_Group_Id IS NULL
            BEGIN
                SET @P_Rows = 0
                SET @P_Msg = 'invoice not found'

                RETURN
            END

          --now check if the client has a cost-group
		  PRINT convert(varchar(max), format(getdate(), 'yyyy-MM-dd hh:mm:ss')) + ': #2'
          SELECT     DISTINCT
                     @V_Cost_Group_Id = COALESCE(proj.cost_group_id, cl.cost_group_id)
          FROM       Capspay.Pr_Invoice_Group ig (NOLOCK)
          INNER JOIN Capspay.Cl_Project proj (NOLOCK) ON proj.project_id = ig.project_id
                                                AND proj.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl (NOLOCK) ON cl.client_id = ig.client_id
                                             AND cl.is_deleted = 0
          WHERE      ig.invoice_group_id = @V_Invoice_Group_Id
                     AND ig.is_deleted = 0

          IF @V_Cost_Group_Id IS NULL
            BEGIN
                SET @P_Rows = 0
                SET @P_Msg = 'no cost group'

                RETURN
            END

          --create a temp table of the timecards in the batch
          IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
            DROP TABLE #tmp_keys

		  PRINT convert(varchar(max), format(getdate(), 'yyyy-MM-dd hh:mm:ss')) + ': #3'
		  CREATE TABLE #tmp_keys(timecard_header_id BIGINT, batch_id BIGINT, project_id BIGINT, client_id BIGINT);
		  INSERT INTO  #tmp_keys(timecard_header_id, batch_id, project_id, client_id)
          SELECT     tch.timecard_header_id,
                     pb.batch_id,
                     proj.project_id,
                     proj.client_id
          FROM       Capspay.Pr_Invoice inv (NOLOCK)
          INNER JOIN Capspay.Pa_Batch pb (NOLOCK) ON pb.invoice_id = inv.invoice_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch (NOLOCK) ON tch.batch_id = pb.batch_id
                                                       AND tch.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha (NOLOCK) ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                                   AND tcha.is_deleted = 0
                                                                   AND isnull(tcha.is_negative_adjustment, 0) = 0
          INNER JOIN Capspay.Cl_Project proj (NOLOCK) ON pb.project_id = proj.project_id
                                                AND proj.is_deleted = 0
          WHERE      inv.invoice_group_id = @V_Invoice_Group_Id
                     AND inv.is_deleted = 0;

          CREATE INDEX Ix_zz_work_billing1_timecard_header_id
            ON #tmp_keys (timecard_header_id, project_id, client_id);

          --now re-map TK1 (costcode) on the billing - from the cost-group
          IF OBJECT_ID('tempdb..#tmp_work_billing') IS NOT NULL
            DROP TABLE #tmp_work_billing

		  PRINT convert(varchar(max), format(getdate(), 'yyyy-MM-dd hh:mm:ss')) + ': #5'
		  CREATE TABLE #tmp_work_billing (timecard_billing_id BIGINT, line_type VARCHAR(1), tk1_val VARCHAR(20));

		  INSERT INTO #tmp_work_billing (timecard_billing_id, line_type, tk1_val)
          SELECT          DISTINCT
                          tcb.timecard_billing_id,
                          tcb.line_type,
                          COALESCE(cgo.tk1_val, '') AS tk1_val
          FROM            #tmp_keys zz (NOLOCK)
          INNER JOIN      Capspay.Vw_Timecard_Billing tcb (NOLOCK) ON tcb.timecard_header_id = zz.timecard_header_id
                                                             AND tcb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj (NOLOCK) ON proj.project_id = zz.project_id
          INNER JOIN      Capspay.Cl_Client cl (NOLOCK) ON cl.client_id = zz.client_id
          LEFT OUTER JOIN Capspay.Pr_Tax_Type tt (NOLOCK) ON tcb.tax_type_id = tt.tax_type_id
          INNER JOIN      Capspay.Cc_Overhead_Type coh (NOLOCK) ON coh.eor_id = cl.eor_id
                                                          AND ((tcb.line_type = 'T'
                                                                AND coh.overhead_type = COALESCE(tt.overhead_type, 'other'))
                                                                OR (tcb.line_type = 'W'
                                                                    AND coh.overhead_type = 'WC')
                                                                OR (tcb.line_type IN('F', 'R')
                                                                    AND coh.overhead_type = 'HAND')
                                                                OR (tcb.line_type = 'D'
                                                                    AND coh.overhead_type = 'OTHER'))
                                                          AND coh.is_deleted = 0
          INNER JOIN      Capspay.Cc_Cost_Group_Overhead cgo (NOLOCK) ON cgo.eor_id = cl.eor_id
                                                                AND cgo.cost_group_id = COALESCE(proj.cost_group_id, cl.cost_group_id)
                                                                AND coh.overhead_type_id = cgo.overhead_type_id
                                                                AND cgo.is_deleted = 0
          INNER JOIN      Capspay.Cc_Cost_Code cc (NOLOCK) ON cl.eor_id = cc.eor_id
                                                     AND cc.is_deleted = 0
                                                     -- AND cc.tk1_val = COALESCE(tcb.tk1_val, '')
          INNER JOIN      Capspay.Cc_Cost_Group_Detail cgd (NOLOCK) ON cgd.cost_group_id = cgo.cost_group_id
                                                              AND cgd.is_deleted = 0
                                                              AND cgo.cat_type_id = cgd.cat_type_id
                                                              AND cgo.is_deleted = 0
                                                              AND cc.cost_code_id = cgd.cost_code_id
          WHERE           tcb.is_deleted = 0

		  PRINT convert(varchar(max), format(getdate(), 'yyyy-MM-dd hh:mm:ss')) + ': #6'
          CREATE INDEX Ix_#tmp_work_billing_idtimecard_billing
            ON #tmp_work_billing(timecard_billing_id, tk1_val, line_type);

		  PRINT convert(varchar(max), format(getdate(), 'yyyy-MM-dd hh:mm:ss')) + ': #7'
          UPDATE Capspay.Tc_Timecard_Billing_Deduction
          SET    tk1_val_fringe = x.tk1_val,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Billing_Deduction tcb (NOLOCK)
                 INNER JOIN #tmp_work_billing x (NOLOCK) ON tcb.timecard_billing_deduction_id = x.timecard_billing_id
                                                   -- AND isnull(tcb.tk1_val_fringe, '') != isnull(x.tk1_val, '') 
												   AND x.line_type = 'D'
		  PRINT convert(varchar(max), format(getdate(), 'yyyy-MM-dd hh:mm:ss')) + ': #8'
          UPDATE Capspay.Tc_Timecard_Billing_Fee
          SET    tk1_val_fringe = x.tk1_val,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Billing_Fee tcb (NOLOCK)
                 INNER JOIN #tmp_work_billing x (NOLOCK) ON tcb.timecard_billing_fee_id = x.timecard_billing_id
                                                  -- AND isnull(tcb.tk1_val_fringe, '') != isnull(x.tk1_val, '')    
												  AND x.line_type IN ('F', 'R')
		PRINT convert(varchar(max), format(getdate(), 'yyyy-MM-dd hh:mm:ss')) + ' : #9'
          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    tk1_val_fringe = x.tk1_val,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Billing_Tax tcb (NOLOCK)
                 INNER JOIN #tmp_work_billing x (NOLOCK) ON tcb.timecard_billing_tax_id = x.timecard_billing_id
                                                   -- AND isnull(tcb.tk1_val_fringe, '') != isnull(x.tk1_val, '') 
												   AND x.line_type = 'T'
		PRINT convert(varchar(max), format(getdate(), 'yyyy-MM-dd hh:mm:ss')) + ' : #10'
          UPDATE Capspay.Tc_Timecard_Billing_Workers_Comp
          SET    tk1_val_fringe = x.tk1_val,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcb (NOLOCK)
                 INNER JOIN #tmp_work_billing x (NOLOCK) ON tcb.timecard_billing_workers_comp_id = x.timecard_billing_id
                                                   -- AND isnull(tcb.tk1_val_fringe, '') != isnull(x.tk1_val, '') 
												   AND x.line_type = 'W'

          SET @V_Bill_Rows = @@ROWCOUNT

          IF OBJECT_ID('tempdb..#tmp_work_fringes') IS NOT NULL
            DROP TABLE #tmp_work_fringes
			PRINT convert(varchar(max), format(getdate(), 'yyyy-MM-dd hh:mm:ss')) + ' : #11'
			CREATE TABLE #tmp_work_fringes (tc_fringe_id BIGINT, timecard_header_id BIGINT, 
					fr_fringe_line_id BIGINT, timecard_day_id BIGINT, schedule_occupation_id BIGINT, 
					 multiplier_code VARCHAR(20),
                     calc_by VARCHAR(5),
                     fringe_rate DECIMAL(16, 6),
                     tk1_val VARCHAR(20),
                     orig_tk1_val VARCHAR(20),
                     overhead_type VARCHAR(10)
					 );


		INSERT INTO #tmp_work_fringes (tc_fringe_id,
					timecard_header_id, 
					fr_fringe_line_id, 
					timecard_day_id, 
					schedule_occupation_id, 
					 multiplier_code,
                     calc_by,
                     fringe_rate,
                     tk1_val,
                     orig_tk1_val,
                     overhead_type
					 )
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
--          INTO       #tmp_work_fringes 
          FROM       #tmp_keys zz (NOLOCK)
          INNER JOIN Capspay.Tc_Fringe tcb (NOLOCK) ON tcb.timecard_header_id = zz.timecard_header_id
                                              AND tcb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj (NOLOCK) ON proj.project_id = zz.project_id
          INNER JOIN Capspay.Cl_Client cl (NOLOCK) ON cl.client_id = zz.client_id
          INNER JOIN Capspay.Cc_Overhead_Type coh (NOLOCK) ON coh.eor_id = cl.eor_id
                                                     AND coh.overhead_type IN('FRINGE', 'PEN', 'OTHER')
                                                     AND coh.is_deleted = 0
          INNER JOIN Capspay.Cc_Cost_Group_Overhead cgo (NOLOCK) ON cgo.eor_id = cl.eor_id
                                                           AND cgo.cost_group_id = COALESCE(proj.cost_group_id, cl.cost_group_id)
                                                           AND coh.overhead_type_id = cgo.overhead_type_id
                                                           AND cgo.is_deleted = 0
          INNER JOIN Capspay.Cc_Cost_Code cc (NOLOCK) ON cl.eor_id = cc.eor_id
                                                AND cc.is_deleted = 0
                                                -- AND cc.tk1_val = COALESCE(tcb.tk1_val, '')
          INNER JOIN Capspay.Cc_Cost_Group_Detail cgd (NOLOCK) ON cgd.cost_group_id = cgo.cost_group_id
                                                         AND cgd.is_deleted = 0
                                                         AND cgo.cat_type_id = cgd.cat_type_id
                                                         AND cgo.is_deleted = 0
                                                         AND cc.cost_code_id = cgd.cost_code_id
          WHERE      tcb.is_deleted = 0

          CREATE INDEX Ix_#tmp_work_fringes_idtc_fringe
            ON #tmp_work_fringes (tc_fringe_id, tk1_val);

          --now re-map TK1 (costcode) on the fringes - from the cost-group
          UPDATE Capspay.Tc_Fringe
          SET    tk1_val_fringe = x.tk1_val,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Tc_Fringe tcb (NOLOCK)
                 INNER JOIN #tmp_work_fringes x (NOLOCK) ON tcb.tc_fringe_id = x.tc_fringe_id
                                                   -- AND isnull(tcb.tk1_val_fringe, '') != isnull(x.tk1_val, '')

          SET @V_Fringe_Rows = @@ROWCOUNT

          IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
            DROP TABLE #tmp_keys

          IF OBJECT_ID('tempdb..#tmp_work_billing') IS NOT NULL
            DROP TABLE #tmp_work_billing

          IF OBJECT_ID('tempdb..#tmp_work_fringes') IS NOT NULL
            DROP TABLE #tmp_work_fringes

          SET @P_Rows = @V_Fringe_Rows + @V_Bill_Rows
          SET @P_Msg = convert(varchar(max), format(getdate(), 'yyyy-MM-dd hh:mm:ss')) + ' : updated sucessfully'
  END

GO
