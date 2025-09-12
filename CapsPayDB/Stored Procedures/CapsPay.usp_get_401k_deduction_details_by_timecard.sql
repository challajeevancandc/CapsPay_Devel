SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_401k_deduction_details_by_timecard] @P_Timecard_Header_Id BIGINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        IF ISNULL(@P_Timecard_Header_Id, 0) = 0
            RETURN;

        SELECT  ISNULL(tc_ded.Amount_Calculated_On,0) gGross,
                ISNULL(tc_ded.Amount,0) AS deductionAmount,
				tc_ded.Calc_By AS calcBy,
				ISNULL(tc_ded.Calc_Rate,0) AS calcRate
        FROM
                CapsPay.Tc_Timecard_Deduction tc_ded
            JOIN
                CapsPay.Pr_Deduction_Type     dedtype
                    ON dedtype.Deduction_Type_Id = tc_ded.Deduction_Type_Id
                       AND dedtype.Is_Deleted = 0
            JOIN
                CapsPay.Pr_Deduction_Class    dedclass
                    ON dedclass.Deduction_Class_Id = dedtype.Deduction_Class_Id
                       AND dedclass.Is_Deleted = 0
                       AND dedclass.Deduction_Class_Id IN (2, 5)
			WHERE
                tc_ded.Timecard_Header_Id = @P_Timecard_Header_Id
                AND tc_ded.Is_Deleted = 0
                AND ISNULL(tc_ded.Is_Not_Taken, 0) = 0
    END;