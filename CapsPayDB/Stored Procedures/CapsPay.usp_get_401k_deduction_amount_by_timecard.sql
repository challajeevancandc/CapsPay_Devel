
SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

create PROCEDURE [CapsPay].[usp_get_401k_deduction_amount_by_timecard] @P_Timecard_Header_Id BIGINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        IF ISNULL(@P_Timecard_Header_Id, 0) = 0
            RETURN;

        SELECT  ISNULL(tc_ded.Amount_Calculated_On,0) gGross,
                ISNULL(tc_ded.Amount,0) AS deductionAmount,
				emded.Calc_By AS calcBy,
				ISNULL(emded.Calc_Rate,0) AS calcRate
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
			JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tc_ded.Timecard_Header_Id
				 AND tch.Is_Deleted=0
			JOIN CapsPay.Eo_Eor_Employee_Deduction emded ON emded.Eor_Employee_Id=tch.Eor_Employee_Id
				 AND emded.Is_Deleted=0
        WHERE
                tc_ded.Timecard_Header_Id = @P_Timecard_Header_Id
                AND tc_ded.Is_Deleted = 0
                AND ISNULL(tc_ded.Is_Not_Taken, 0) = 0
				--AND emded.DESCRIPTION LIKE '%401K%'
    END;