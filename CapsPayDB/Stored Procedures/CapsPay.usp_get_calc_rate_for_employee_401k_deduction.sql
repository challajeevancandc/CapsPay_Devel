SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_calc_rate_for_employee_401k_deduction]  @P_Timecard_Header_Id BIGINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        IF ISNULL(@P_Timecard_Header_Id, 0) = 0
            RETURN;
			DROP TABLE IF EXISTS #tmp_ded
        SELECT  DISTINCT tc_ded.Timecard_Deduction_Id,
                ISNULL(tc_ded.Calc_Rate,emp_ded.Calc_Rate) AS calculateRate,
                ISNULL(tc_ded.Calc_By,emp_ded.Calc_By)   AS calculateBy
				INTO #tmp_ded
        FROM
                CapsPay.Tc_Timecard_Header        tch
            INNER JOIN
                CapsPay.Pa_Batch                  pb
                    ON tch.Batch_Id = pb.Batch_Id
                       AND pb.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Project                proj
                    ON pb.Project_Id = proj.Project_Id
                       AND proj.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Client                 cl
                    ON proj.Client_Id = cl.Client_Id
                       AND cl.Is_Deleted = 0
            INNER JOIN
                CapsPay.Tc_Timecard_Gross         tcg
                    ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
            INNER JOIN
                CapsPay.Eo_Eor_Employee_Deduction emp_ded
                    ON tch.Eor_Employee_Id = emp_ded.Eor_Employee_Id
                       AND emp_ded.Is_Deleted = 0
                       AND emp_ded.Is_Active = 1
                       AND
                           (
                               COALESCE(emp_ded.Union_Local_Id, 0) = 0
                               OR emp_ded.Union_Local_Id = ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id)
                           )
                       AND
                           (
                               COALESCE(emp_ded.Client_Id, 0) = 0
                               OR
                                   (
                                       (
                                           emp_ded.Client_Id = cl.Client_Id
                                           AND emp_ded.Is_Restrict_To_Client_Parent = 0
                                       )
                                       OR
                                           (
                                               emp_ded.Client_Id = ISNULL(cl.Client_Parent_Id, cl.Client_Id)
                                               AND emp_ded.Is_Restrict_To_Client_Parent = 1
                                           )
                                   )
                           )
            JOIN
                CapsPay.Pr_Deduction_Type         ded_type
                    ON ded_type.Deduction_Type_Id = emp_ded.Deduction_Type_Id
                       AND ded_type.Is_Deleted = 0
					   AND (ISNULL(ded_type.Is_AICP_401K,0)=0 OR ( ISNULL(ded_type.Is_AICP_401K,0)=1 
																			 AND ISNULL(cl.Is_AICP_401K,0)=1))
            JOIN
                CapsPay.Pr_Deduction_Class        ded_class
                    ON ded_class.Deduction_Class_Id = ded_type.Deduction_Class_Id
                       AND ded_class.Is_Deleted = 0
                       AND ded_class.Symmetry_Tax_Id IN (
                                                            2, 5
                                                        )
			LEFT JOIN CapsPay.Tc_Timecard_Deduction tc_ded 
					ON  tc_ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
					AND tc_ded.Eor_Employee_Deduction_Id = emp_ded.Eor_Employee_Deduction_Id
					AND tc_ded.Timecard_Header_Id = tch.Timecard_Header_Id
					AND tc_ded.Is_Deleted=0 
        WHERE
                tch.Timecard_Header_Id = @P_Timecard_Header_Id
                AND tch.Is_Deleted = 0
				AND ISNULL(tc_ded.Is_Not_Taken,0)=0
				AND EXISTS(SELECT 1
				FROM CapsPay.Tc_Timecard_Deduction tcd
				JOIN CapsPay.Pr_Deduction_Type dedtype ON dedtype.Deduction_Type_Id = tcd.Deduction_Type_Id AND dedtype.Is_Deleted=0
				JOIN CapsPay.Pr_Deduction_Class dedclass ON dedclass.Deduction_Class_Id = dedtype.Deduction_Class_Id AND dedclass.Is_Deleted=0
				WHERE tcd.Timecard_Header_Id=tch.Timecard_Header_Id AND tcd.Is_Deleted=0
				AND dedclass.Symmetry_Tax_Id IN (2,5)
				AND tcd.Amount>0);

				SELECT calculateRate,
				calculateBy
				FROM #tmp_ded
    END
