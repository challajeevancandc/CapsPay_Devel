CREATE PROCEDURE [CapsPay].[usp_get_day_fringe_data] @P_Timecard_Header_Id BIGINT,
                                                     @P_WorkDate           DATE,
                                                     @P_Client_Id          INT,
                                                     @P_Fringe_Line_Id     INT
AS
  BEGIN
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      SET NOCOUNT ON;

    DECLARE @V_Eor_Employee_Id INT;
    DECLARE @V_Batch_Id BIGINT;
    DECLARE @V_Client_Id INT;

    SELECT
        @V_Eor_Employee_Id = tch.Eor_Employee_Id,
        @V_Batch_Id        = tch.Batch_Id
    FROM
        CapsPay.Tc_Timecard_Header tch
    WHERE
        tch.Timecard_Header_Id = @P_Timecard_Header_Id;


    SELECT
            @V_Client_Id = proj.Client_Id
    FROM
            CapsPay.Pa_Batch   pb
        JOIN
            CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
    WHERE
            pb.Batch_Id = @V_Batch_Id;

    SELECT
            SUM(tcf.Fringe_Amount) AS fringeAmount
    FROM
            CapsPay.Ps_Pay_Sheet                  ps
        JOIN
            CapsPay.Pr_Invoice_Group              ig
                ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
        JOIN
            CapsPay.Tc_Timecard_Header            tch
                ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                   AND tch.Is_Deleted = 0
        JOIN
            CapsPay.Tc_Fringe                     tcf
                ON tcf.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcf.Is_Deleted = 0
        JOIN
            CapsPay.Tc_Timecard_Day               tcd
                ON tcd.Timecard_Day_Id = tcf.Timecard_Day_Id
                   AND tcd.Is_Deleted = 0
        LEFT JOIN
            CapsPay.Tc_Timecard_Header_Adjustment tcha
                ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcha.Is_Deleted = 0
    WHERE
            ps.Eor_Employee_Id = @V_Eor_Employee_Id
            AND ig.Client_Id = @V_Client_Id
            AND tch.Timecard_Header_Id != @P_Timecard_Header_Id
            AND ps.Is_Deleted = 0
            AND ISNULL(ig.Is_Checks_Printed, 0) = 1
            AND tcd.G_Date = @P_WorkDate
            AND tcf.Fr_Fringe_Line_Id = @P_Fringe_Line_Id
            AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
            AND NOT EXISTS
        (
            SELECT
                1
            FROM
                CapsPay.Tc_Timecard_Header tchadj
            WHERE
                tchadj.Is_Deleted = 0
                AND tchadj.Timecard_Header_Adjusted_From_Id = tch.Timecard_Header_Id
        );
END;

GO