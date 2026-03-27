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

        ;WITH  GrossDetails AS(
            select timecard_header_id ,sum(g_gross) as tcGrossTotal
                from capspay.tc_timecard_gross
                where Timecard_Header_Id = @P_Timecard_Header_Id
                and is_deleted=0
                group by timecard_header_id)

        SELECT  ISNULL(tc_ded.Amount_Calculated_On,tcg.tcGrossTotal) gGross,
                ISNULL(tc_ded.Amount,0) AS deductionAmount,
				tc_ded.Calc_By AS calcBy,
				ISNULL(tc_ded.Calc_Rate,0) AS calcRate
        FROM
                CapsPay.Tc_Timecard_Deduction tc_ded
            JOIN
                CapsPay.Pr_Deduction_Type     dedtype
                    ON dedtype.Deduction_Type_Id = tc_ded.Deduction_Type_Id
                       AND dedtype.Is_Active = 1
					   AND dedtype.Is_Deleted = 0
            JOIN
                CapsPay.Pr_Deduction_Class    dedclass
                    ON dedclass.Deduction_Class_Id = dedtype.Deduction_Class_Id
                       AND dedclass.Is_Deleted = 0
                       AND dedclass.Deduction_Class_Id IN (2, 5)
			JOIN GrossDetails tcg on tcg.Timecard_Header_Id = tc_ded.Timecard_Header_Id
			WHERE	
                tc_ded.Timecard_Header_Id = @P_Timecard_Header_Id
                AND tc_ded.Is_Deleted = 0
                AND ISNULL(tc_ded.Is_Not_Taken, 0) = 0
                AND  ISNULL(tc_ded.Amount,0) > 0
    END;