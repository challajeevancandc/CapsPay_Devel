SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_caps_tc_expense_alloc]
    @P_Timecard_Header_Id BIGINT
AS
    BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        SELECT  tce.timecard_expense_id AS expense_id,
                tce.expense_date AS g_date,
                tce.expense_rate AS pay_rate,
                tce.tk1_val AS exptk1_val,
                tce.tk2_val AS exptk2_val,
                tce.tk3_val AS exptk3_val,
                tce.tk4_val AS exptk4_val,
                tce.tk5_val AS exptk5_val,
                tce.tk6_val AS exptk6_val,
                tce.tk7_val AS exptk7_val,
                tce.tk8_val AS exptk8_val,
                tce.tk9_val AS exptk9_val,
                tce.tk10_val AS exptk10_val,
				ISNULL(tce.is_split, 0) AS is_split,
                exp_def.expense_name AS expense_name,
                ISNULL(tce_alloc.split_expense, tce.expense_amount) AS gross,
                tce_alloc.tk1_val AS tk1_val,
                tce_alloc.tk2_val AS tk2_val,
                tce_alloc.tk3_val AS tk3_val,
                tce_alloc.tk4_val AS tk4_val,
                tce_alloc.tk5_val AS tk5_val,
                tce_alloc.tk6_val AS tk6_val,
                tce_alloc.tk7_val AS tk7_val,
                tce_alloc.tk8_val AS tk8_val,
                tce_alloc.tk9_val AS tk9_val,
                tce_alloc.tk10_val AS tk10_val,
                IIF(tk_set.Is_Tk1_Allow = 1, tk_set.tk1_name, NULL) AS tk1_name,
                IIF(tk_set.Is_Tk2_Allow = 1, tk_set.tk2_name, NULL) AS tk2_name,
                IIF(tk_set.Is_Tk3_Allow= 1, tk_set.tk3_name, NULL) AS tk3_name,
                IIF(tk_set.Is_Tk4_Allow = 1, tk_set.tk4_name, NULL) AS tk4_name,
                IIF(tk_set.Is_Tk5_Allow= 1, tk_set.tk5_name, NULL) AS tk5_name,
                IIF(tk_set.Is_Tk6_Allow = 1, tk_set.tk6_name, NULL) AS tk6_name,
                IIF(tk_set.Is_Tk7_Allow = 1, tk_set.tk7_name, NULL) AS tk7_name,
                IIF(tk_set.Is_Tk8_Allow = 1, tk_set.tk8_name, NULL) AS tk8_name,
                IIF(tk_set.Is_Tk9_Allow = 1, tk_set.tk9_name, NULL) AS tk9_name,
                IIF(tk_set.Is_Tk10_Allow = 1, tk_set.tk10_name, NULL) AS tk10_name
        FROM    CapsPay.vw_tc_expense tce
                LEFT JOIN CapsPay.Tc_Timecard_Expense_Alloc tce_alloc ON tce_alloc.timecard_expense_id = tce.timecard_expense_id
                                                              AND tce_alloc.is_deleted = 0
                INNER JOIN CapsPay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                              AND exp_def.is_deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header AS tch ON tch.timecard_header_id = tce.timecard_header_id
                                                    AND tch.timecard_header_id = @P_Timecard_Header_Id
                                                    AND tch.is_deleted = 0
                INNER JOIN CapsPay.Pa_Batch AS pb ON tch.batch_id = pb.batch_id
                                                    AND pb.is_deleted = 0
                INNER JOIN CapsPay.Cl_Project AS proj ON pb.project_id = proj.project_id
                                                        AND proj.is_deleted = 0
                LEFT JOIN CapsPay.Su_Tracking_Key_Set AS tk_set ON tk_set.tracking_key_set_id = proj.tracking_key_set_id
                                                              AND tk_set.is_deleted = 0
        WHERE   tce.timecard_header_id = @P_Timecard_Header_Id
                AND tce.is_deleted = 0;
    END;
GO