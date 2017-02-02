SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_recoup_deduction]
    (
      @P_Invoice_Group_Id BIGINT,
      @P_User_Id INT
    )
AS
    SET NOCOUNT ON;

    BEGIN
    -- Delete Invoice Messages
        UPDATE  CapsPay.Pr_Invoice_Messages
        SET     Is_Deleted = 1
        WHERE   Invoice_Group_Id = @P_Invoice_Group_Id
                AND Is_Deleted = 0
                AND Severity = 'W';

	-- Undelete Recoup Deduction

        IF OBJECT_ID('tempdb..#tmp_eor_employee_deduction') IS NOT NULL
            DROP TABLE #tmp_eor_employee_deduction;

        SELECT     DISTINCT
                eor_ded.eor_employee_id,
                eor_ded.eor_employee_deduction_id AS Eor_Employee_Deduction_Id
        INTO    #tmp_eor_employee_deduction
        FROM    Capspay.Pr_Invoice_Group ig WITH ( NOLOCK )
                INNER JOIN Capspay.Ps_Pay_Sheet ps WITH ( NOLOCK ) ON ps.invoice_group_id = ig.invoice_group_id
                                                              AND ps.is_deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                             AND tch.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header_Adjustment tch_adj WITH ( NOLOCK ) ON tch_adj.Timecard_Header_Id = tch.Timecard_Header_Id
                                                              AND tch_adj.Is_Deleted = 0
                INNER JOIN Capspay.Eo_Eor_Employee_Deduction eor_ded WITH ( NOLOCK ) ON eor_ded.eor_employee_id = ps.eor_employee_id
                                                              AND eor_ded.invoice_group_id = @P_Invoice_Group_Id
                                                              AND eor_ded.is_deleted = 1
                INNER JOIN Capspay.Pr_Deduction_Type pr WITH ( NOLOCK ) ON eor_ded.deduction_type_id = pr.deduction_type_id
                                                              AND pr.is_deleted = 0
                INNER JOIN Capspay.Su_Lookup su WITH ( NOLOCK ) ON pr.deduction_type = su.value
                                                              AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_RECOUP'
                                                              AND su.is_deleted = 0
        WHERE   ig.invoice_group_id = @P_Invoice_Group_Id
                AND tch_adj.Void_Type = 'ChkCashed'
                AND ig.Is_Finalized = 1;   

        UPDATE  Capspay.Eo_Eor_Employee_Deduction
        SET     is_deleted = 0,
                updated_on = GETDATE(),
                updated_by = @P_User_Id
        FROM    Capspay.Eo_Eor_Employee_Deduction eor_ded,
                #tmp_eor_employee_deduction zz
        WHERE   eor_ded.eor_employee_deduction_id = zz.eor_employee_deduction_id
                AND eor_ded.is_deleted = 1; 

    END;
    GO 
