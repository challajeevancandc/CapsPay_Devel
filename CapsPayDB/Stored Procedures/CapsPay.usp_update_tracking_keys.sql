SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_update_tracking_keys
(@P_Timecard_Header_Id BIGINT)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @timecard_current_tk_json VARCHAR(MAX) =
            (
                SELECT Current_Tk_Json
                FROM CapsPay.Tc_Timecard_Modified_Tk WITH (NOLOCK)
                WHERE Timecard_Header_Id = @P_Timecard_Header_Id
                      AND Change_Type = 'Timecard'
                      AND Is_Deleted = 0
            );

    DECLARE @expense_current_tk_json VARCHAR(MAX) =
            (
                SELECT Current_Tk_Json
                FROM CapsPay.Tc_Timecard_Modified_Tk WITH (NOLOCK)
                WHERE Timecard_Header_Id = @P_Timecard_Header_Id
                      AND Change_Type = 'Expense'
                      AND Is_Deleted = 0
            );

    DECLARE @deduction_current_tk_json VARCHAR(MAX) =
            (
                SELECT Current_Tk_Json
                FROM CapsPay.Tc_Timecard_Modified_Tk WITH (NOLOCK)
                WHERE Timecard_Header_Id = @P_Timecard_Header_Id
                      AND Change_Type = 'Deduction'
                      AND Is_Deleted = 0
            );

    DECLARE @hourTc_current_tk_json VARCHAR(MAX) =
            (
                SELECT Current_Tk_Json
                FROM CapsPay.Tc_Timecard_Modified_Tk WITH (NOLOCK)
                WHERE Timecard_Header_Id = @P_Timecard_Header_Id
                      AND Change_Type = 'HourTc'
                      AND Is_Deleted = 0
            );

    DECLARE @userId INT =
            (
                SELECT Created_By
                FROM CapsPay.Tc_Timecard_Modified_Tk WITH (NOLOCK)
                WHERE Timecard_Header_Id = @P_Timecard_Header_Id
                      AND Change_Type = 'Timecard'
                      AND Is_Deleted = 0
            );

    DECLARE @expenseuserId INT =
            (
                SELECT Created_By
                FROM CapsPay.Tc_Timecard_Modified_Tk WITH (NOLOCK)
                WHERE Timecard_Header_Id = @P_Timecard_Header_Id
                      AND Change_Type = 'Expense'
                      AND Is_Deleted = 0
            );

    DECLARE @deductionuserId INT =
            (
                SELECT Created_By
                FROM CapsPay.Tc_Timecard_Modified_Tk WITH (NOLOCK)
                WHERE Timecard_Header_Id = @P_Timecard_Header_Id
                      AND Change_Type = 'Deduction'
                      AND Is_Deleted = 0
            );

    DECLARE @hourTCuserId INT =
            (
                SELECT Created_By
                FROM CapsPay.Tc_Timecard_Modified_Tk WITH (NOLOCK)
                WHERE Timecard_Header_Id = @P_Timecard_Header_Id
                      AND Change_Type = 'HourTc'
                      AND Is_Deleted = 0
            );



DROP TABLE IF EXISTS #tmp_Fringe_Mapping;
SELECT DISTINCT
       tcf.Tc_Fringe_Id,
       frm.Tk1_Val,
       frm.Tk2_Val,
       frm.Tk3_Val,
       frm.Tk4_Val,
       frm.Tk5_Val,
       frm.Tk6_Val,
       frm.Tk7_Val,
       frm.Tk8_Val,
       frm.Tk9_Val,
       frm.Tk10_Val,
       tcg.Timecard_Gross_Id
INTO #tmp_Fringe_Mapping
FROM CapsPay.Tc_Timecard_Header tch
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Tc_Fringe tcf
        ON tcf.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcf.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcf.Is_Deleted = 0
    JOIN CapsPay.Fr_Fringe_Line frl
        ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
           AND frl.Is_Deleted = 0 AND frl.Is_Info_Only=0
    JOIN CapsPay.Fr_Fringe_Mapping frm
        ON frm.Client_Id = proj.Client_Id
           AND frm.Fr_Fringe_Rule_Id = frl.Fr_Fringe_Rule_Id
           AND frm.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
           AND tcg.Pay_Type_Code = frl.Pay_Type_Code
WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
      AND tcg.Pay_Type_Code LIKE 'FR-%'
      AND tch.Is_Deleted = 0
      AND ISNULL(tcd.Tk1_Val, tcg.Tk1_Val)
      BETWEEN frm.Tk1_From AND frm.Tk1_To
UNION ALL
SELECT DISTINCT
       tcf.Tc_Fringe_Id,
       frm.Tk1_Val,
       frm.Tk2_Val,
       frm.Tk3_Val,
       frm.Tk4_Val,
       frm.Tk5_Val,
       frm.Tk6_Val,
       frm.Tk7_Val,
       frm.Tk8_Val,
       frm.Tk9_Val,
       frm.Tk10_Val,
       tcg.Timecard_Gross_Id
FROM CapsPay.Tc_Timecard_Header tch
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Tc_Fringe tcf
        ON tcf.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcf.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcf.Is_Deleted = 0
    JOIN CapsPay.Fr_Fringe_Line frl
        ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
           AND frl.Is_Deleted = 0 AND frl.Is_Info_Only=0
    JOIN CapsPay.Fr_Fringe_Mapping frm
        ON frm.Client_Id = proj.Client_Id
           AND frm.Fr_Fringe_Rule_Id = frl.Fr_Fringe_Rule_Id
           AND frm.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
           AND tcg.Pay_Type_Code = frl.Pay_Type_Code
WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
      AND tcg.Pay_Type_Code LIKE 'FR-%'
      AND tch.Is_Deleted = 0
      AND ISNULL(tcd.Tk2_Val, tcg.Tk2_Val)
      BETWEEN frm.Tk2_From AND frm.Tk2_To
UNION ALL
SELECT DISTINCT
       tcf.Tc_Fringe_Id,
       frm.Tk1_Val,
       frm.Tk2_Val,
       frm.Tk3_Val,
       frm.Tk4_Val,
       frm.Tk5_Val,
       frm.Tk6_Val,
       frm.Tk7_Val,
       frm.Tk8_Val,
       frm.Tk9_Val,
       frm.Tk10_Val,
       tcg.Timecard_Gross_Id
FROM CapsPay.Tc_Timecard_Header tch
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Tc_Fringe tcf
        ON tcf.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcf.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcf.Is_Deleted = 0
    JOIN CapsPay.Fr_Fringe_Line frl
        ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
           AND frl.Is_Deleted = 0 AND frl.Is_Info_Only=0
    JOIN CapsPay.Fr_Fringe_Mapping frm
        ON frm.Client_Id = proj.Client_Id
           AND frm.Fr_Fringe_Rule_Id = frl.Fr_Fringe_Rule_Id
           AND frm.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
           AND tcg.Pay_Type_Code = frl.Pay_Type_Code
WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
      AND tcg.Pay_Type_Code LIKE 'FR-%'
      AND tch.Is_Deleted = 0
      AND ISNULL(tcd.Tk3_Val, tcg.Tk3_Val)
      BETWEEN frm.Tk3_From AND frm.Tk3_To
UNION ALL
SELECT DISTINCT
       tcf.Tc_Fringe_Id,
       frm.Tk1_Val,
       frm.Tk2_Val,
       frm.Tk3_Val,
       frm.Tk4_Val,
       frm.Tk5_Val,
       frm.Tk6_Val,
       frm.Tk7_Val,
       frm.Tk8_Val,
       frm.Tk9_Val,
       frm.Tk10_Val,
       tcg.Timecard_Gross_Id
FROM CapsPay.Tc_Timecard_Header tch
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Tc_Fringe tcf
        ON tcf.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcf.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcf.Is_Deleted = 0
    JOIN CapsPay.Fr_Fringe_Line frl
        ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
           AND frl.Is_Deleted = 0 AND frl.Is_Info_Only=0
    JOIN CapsPay.Fr_Fringe_Mapping frm
        ON frm.Client_Id = proj.Client_Id
           AND frm.Fr_Fringe_Rule_Id = frl.Fr_Fringe_Rule_Id
           AND frm.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
           AND tcg.Pay_Type_Code = frl.Pay_Type_Code
WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
      AND tcg.Pay_Type_Code LIKE 'FR-%'
      AND tch.Is_Deleted = 0
      AND ISNULL(tcd.Tk4_Val, tcg.Tk4_Val)
      BETWEEN frm.Tk4_From AND frm.Tk4_To
UNION ALL
SELECT DISTINCT
       tcf.Tc_Fringe_Id,
       frm.Tk1_Val,
       frm.Tk2_Val,
       frm.Tk3_Val,
       frm.Tk4_Val,
       frm.Tk5_Val,
       frm.Tk6_Val,
       frm.Tk7_Val,
       frm.Tk8_Val,
       frm.Tk9_Val,
       frm.Tk10_Val,
       tcg.Timecard_Gross_Id
FROM CapsPay.Tc_Timecard_Header tch
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Tc_Fringe tcf
        ON tcf.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcf.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcf.Is_Deleted = 0
    JOIN CapsPay.Fr_Fringe_Line frl
        ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
           AND frl.Is_Deleted = 0 AND frl.Is_Info_Only=0
    JOIN CapsPay.Fr_Fringe_Mapping frm
        ON frm.Client_Id = proj.Client_Id
           AND frm.Fr_Fringe_Rule_Id = frl.Fr_Fringe_Rule_Id
           AND frm.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
           AND tcg.Pay_Type_Code = frl.Pay_Type_Code
WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
      AND tcg.Pay_Type_Code LIKE 'FR-%'
      AND tch.Is_Deleted = 0
      AND ISNULL(tcd.Tk5_Val, tcg.Tk5_Val)
      BETWEEN frm.Tk5_From AND frm.Tk5_To
UNION ALL
SELECT DISTINCT
       tcf.Tc_Fringe_Id,
       frm.Tk1_Val,
       frm.Tk2_Val,
       frm.Tk3_Val,
       frm.Tk4_Val,
       frm.Tk5_Val,
       frm.Tk6_Val,
       frm.Tk7_Val,
       frm.Tk8_Val,
       frm.Tk9_Val,
       frm.Tk10_Val,
       tcg.Timecard_Gross_Id
FROM CapsPay.Tc_Timecard_Header tch
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Tc_Fringe tcf
        ON tcf.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcf.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcf.Is_Deleted = 0
    JOIN CapsPay.Fr_Fringe_Line frl
        ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
           AND frl.Is_Deleted = 0 AND frl.Is_Info_Only=0
    JOIN CapsPay.Fr_Fringe_Mapping frm
        ON frm.Client_Id = proj.Client_Id
           AND frm.Fr_Fringe_Rule_Id = frl.Fr_Fringe_Rule_Id
           AND frm.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
           AND tcg.Pay_Type_Code = frl.Pay_Type_Code
WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
      AND tcg.Pay_Type_Code LIKE 'FR-%'
      AND tch.Is_Deleted = 0
      AND ISNULL(tcd.Tk6_Val, tcg.Tk6_Val)
      BETWEEN frm.Tk6_From AND frm.Tk6_To
UNION ALL
SELECT DISTINCT
       tcf.Tc_Fringe_Id,
       frm.Tk1_Val,
       frm.Tk2_Val,
       frm.Tk3_Val,
       frm.Tk4_Val,
       frm.Tk5_Val,
       frm.Tk6_Val,
       frm.Tk7_Val,
       frm.Tk8_Val,
       frm.Tk9_Val,
       frm.Tk10_Val,
       tcg.Timecard_Gross_Id
FROM CapsPay.Tc_Timecard_Header tch
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Tc_Fringe tcf
        ON tcf.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcf.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcf.Is_Deleted = 0
    JOIN CapsPay.Fr_Fringe_Line frl
        ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
           AND frl.Is_Deleted = 0 AND frl.Is_Info_Only=0
    JOIN CapsPay.Fr_Fringe_Mapping frm
        ON frm.Client_Id = proj.Client_Id
           AND frm.Fr_Fringe_Rule_Id = frl.Fr_Fringe_Rule_Id
           AND frm.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
           AND tcg.Pay_Type_Code = frl.Pay_Type_Code
WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
      AND tcg.Pay_Type_Code LIKE 'FR-%'
      AND tch.Is_Deleted = 0
      AND ISNULL(tcd.Tk7_Val, tcg.Tk7_Val)
      BETWEEN frm.Tk7_From AND frm.Tk7_To
UNION ALL
SELECT DISTINCT
       tcf.Tc_Fringe_Id,
       frm.Tk1_Val,
       frm.Tk2_Val,
       frm.Tk3_Val,
       frm.Tk4_Val,
       frm.Tk5_Val,
       frm.Tk6_Val,
       frm.Tk7_Val,
       frm.Tk8_Val,
       frm.Tk9_Val,
       frm.Tk10_Val,
       tcg.Timecard_Gross_Id
FROM CapsPay.Tc_Timecard_Header tch
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Tc_Fringe tcf
        ON tcf.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcf.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcf.Is_Deleted = 0
    JOIN CapsPay.Fr_Fringe_Line frl
        ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
           AND frl.Is_Deleted = 0 AND frl.Is_Info_Only=0
    JOIN CapsPay.Fr_Fringe_Mapping frm
        ON frm.Client_Id = proj.Client_Id
           AND frm.Fr_Fringe_Rule_Id = frl.Fr_Fringe_Rule_Id
           AND frm.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
           AND tcg.Pay_Type_Code = frl.Pay_Type_Code
WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
      AND tcg.Pay_Type_Code LIKE 'FR-%'
      AND tch.Is_Deleted = 0
      AND ISNULL(tcd.Tk8_Val, tcg.Tk8_Val)
      BETWEEN frm.Tk8_From AND frm.Tk8_To
UNION ALL
SELECT DISTINCT
       tcf.Tc_Fringe_Id,
       frm.Tk1_Val,
       frm.Tk2_Val,
       frm.Tk3_Val,
       frm.Tk4_Val,
       frm.Tk5_Val,
       frm.Tk6_Val,
       frm.Tk7_Val,
       frm.Tk8_Val,
       frm.Tk9_Val,
       frm.Tk10_Val,
       tcg.Timecard_Gross_Id
FROM CapsPay.Tc_Timecard_Header tch
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Tc_Fringe tcf
        ON tcf.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcf.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcf.Is_Deleted = 0
    JOIN CapsPay.Fr_Fringe_Line frl
        ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
           AND frl.Is_Deleted = 0 AND frl.Is_Info_Only=0
    JOIN CapsPay.Fr_Fringe_Mapping frm
        ON frm.Client_Id = proj.Client_Id
           AND frm.Fr_Fringe_Rule_Id = frl.Fr_Fringe_Rule_Id
           AND frm.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
           AND tcg.Pay_Type_Code = frl.Pay_Type_Code
WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
      AND tcg.Pay_Type_Code LIKE 'FR-%'
      AND tch.Is_Deleted = 0
      AND ISNULL(tcd.Tk9_Val, tcg.Tk9_Val)
      BETWEEN frm.Tk9_From AND frm.Tk9_To
UNION ALL
SELECT DISTINCT
       tcf.Tc_Fringe_Id,
       frm.Tk1_Val,
       frm.Tk2_Val,
       frm.Tk3_Val,
       frm.Tk4_Val,
       frm.Tk5_Val,
       frm.Tk6_Val,
       frm.Tk7_Val,
       frm.Tk8_Val,
       frm.Tk9_Val,
       frm.Tk10_Val,
       tcg.Timecard_Gross_Id
FROM CapsPay.Tc_Timecard_Header tch
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Tc_Fringe tcf
        ON tcf.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcf.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcf.Is_Deleted = 0
    JOIN CapsPay.Fr_Fringe_Line frl
        ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
           AND frl.Is_Deleted = 0 AND frl.Is_Info_Only=0
    JOIN CapsPay.Fr_Fringe_Mapping frm
        ON frm.Client_Id = proj.Client_Id
           AND frm.Fr_Fringe_Rule_Id = frl.Fr_Fringe_Rule_Id
           AND frm.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
           AND tcg.Pay_Type_Code = frl.Pay_Type_Code
WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
      AND tcg.Pay_Type_Code LIKE 'FR-%'
      AND tch.Is_Deleted = 0
      AND ISNULL(tcd.Tk10_Val, tcg.Tk10_Val)
      BETWEEN frm.Tk10_From AND frm.Tk10_To;






    DROP TABLE IF EXISTS #timecard_header_tracking_keys;
    CREATE TABLE #timecard_header_tracking_keys
    (
        Timecard_Header_Id BIGINT,
        tch_tk1_Value VARCHAR(20),
        tch_tk2_Value VARCHAR(20),
        tch_tk3_Value VARCHAR(20),
        tch_tk4_Value VARCHAR(20),
        tch_tk5_Value VARCHAR(20),
        tch_tk6_Value VARCHAR(20),
        tch_tk7_Value VARCHAR(20),
        tch_tk8_Value VARCHAR(20),
        tch_tk9_Value VARCHAR(20),
        tch_tk10_Value VARCHAR(20),
        Created_by INT
    );

    DROP TABLE IF EXISTS #timecard_day_tracking_keys;
    CREATE TABLE #timecard_day_tracking_keys
    (
        Timecard_Header_Id BIGINT,
        Timecard_Day_Id BIGINT,
        tcd_tk1_Value VARCHAR(20),
        tcd_tk2_Value VARCHAR(20),
        tcd_tk3_Value VARCHAR(20),
        tcd_tk4_Value VARCHAR(20),
        tcd_tk5_Value VARCHAR(20),
        tcd_tk6_Value VARCHAR(20),
        tcd_tk7_Value VARCHAR(20),
        tcd_tk8_Value VARCHAR(20),
        tcd_tk9_Value VARCHAR(20),
        tcd_tk10_Value VARCHAR(20),
        Created_by INT
    );
    DROP TABLE IF EXISTS #timecard_expense_tracking_keys;
    CREATE TABLE #timecard_expense_tracking_keys
    (
        Timecard_Expense_Id BIGINT,
        tce_tk1_Value VARCHAR(20),
        tce_tk2_Value VARCHAR(20),
        tce_tk3_Value VARCHAR(20),
        tce_tk4_Value VARCHAR(20),
        tce_tk5_Value VARCHAR(20),
        tce_tk6_Value VARCHAR(20),
        tce_tk7_Value VARCHAR(20),
        tce_tk8_Value VARCHAR(20),
        tce_tk9_Value VARCHAR(20),
        tce_tk10_Value VARCHAR(20),
        Created_by INT
    );
    DROP TABLE IF EXISTS #timecard_deduction_tracking_keys;
    CREATE TABLE #timecard_deduction_tracking_keys
    (
        Timecard_Header_Id BIGINT,
        Timecard_Deduction_Id BIGINT,
        tcded_tk1_Value VARCHAR(20),
        tcded_tk2_Value VARCHAR(20),
        tcded_tk3_Value VARCHAR(20),
        tcded_tk4_Value VARCHAR(20),
        tcded_tk5_Value VARCHAR(20),
        tcded_tk6_Value VARCHAR(20),
        tcded_tk7_Value VARCHAR(20),
        tcded_tk8_Value VARCHAR(20),
        tcded_tk9_Value VARCHAR(20),
        tcded_tk10_Value VARCHAR(20),
        Created_by INT
    );

    DROP TABLE IF EXISTS #timecard_hourTc_tracking_keys;
    CREATE TABLE #timecard_hourTc_tracking_keys
    (
        Timecard_Header_Id BIGINT,
        Timecard_Gross_Id BIGINT,
        htc_tk1_Value VARCHAR(20),
        htc_tk2_Value VARCHAR(20),
        htc_tk3_Value VARCHAR(20),
        htc_tk4_Value VARCHAR(20),
        htc_tk5_Value VARCHAR(20),
        htc_tk6_Value VARCHAR(20),
        htc_tk7_Value VARCHAR(20),
        htc_tk8_Value VARCHAR(20),
        htc_tk9_Value VARCHAR(20),
        htc_tk10_Value VARCHAR(20),
        Created_by INT
    );

    INSERT INTO #timecard_header_tracking_keys
    (
        Timecard_Header_Id,
        tch_tk1_Value,
        tch_tk2_Value,
        tch_tk3_Value,
        tch_tk4_Value,
        tch_tk5_Value,
        tch_tk6_Value,
        tch_tk7_Value,
        tch_tk8_Value,
        tch_tk9_Value,
        tch_tk10_Value,
        Created_by
    )
    SELECT DISTINCT
           Timecard_Header_Id,
           tch_tk1_Value,
           tch_tk2_Value,
           tch_tk3_Value,
           tch_tk4_Value,
           tch_tk5_Value,
           tch_tk6_Value,
           tch_tk7_Value,
           tch_tk8_Value,
           tch_tk9_Value,
           tch_tk10_Value,
           @userId
    FROM
        OPENJSON(@timecard_current_tk_json)
        WITH
        (
            Timecard_Header_Id BIGINT '$.timecardHeaderId',
            tch_tk1_Value VARCHAR(20) '$.tk1Value',
            tch_tk2_Value VARCHAR(20) '$.tk2Value',
            tch_tk3_Value VARCHAR(20) '$.tk3Value',
            tch_tk4_Value VARCHAR(20) '$.tk4Value',
            tch_tk5_Value VARCHAR(20) '$.tk5Value',
            tch_tk6_Value VARCHAR(20) '$.tk6Value',
            tch_tk7_Value VARCHAR(20) '$.tk7Value',
            tch_tk8_Value VARCHAR(20) '$.tk8Value',
            tch_tk9_Value VARCHAR(20) '$.tk9Value',
            tch_tk10_Value VARCHAR(20) '$.tk10Value'
        );
    INSERT INTO #timecard_day_tracking_keys
    (
        Timecard_Header_Id,
        Timecard_Day_Id,
        tcd_tk1_Value,
        tcd_tk2_Value,
        tcd_tk3_Value,
        tcd_tk4_Value,
        tcd_tk5_Value,
        tcd_tk6_Value,
        tcd_tk7_Value,
        tcd_tk8_Value,
        tcd_tk9_Value,
        tcd_tk10_Value,
        Created_by
    )
    SELECT DISTINCT
           Timecard_Header_Id,
           Timecard_Day_Id,
           tcd_tk1_Value,
           tcd_tk2_Value,
           tcd_tk3_Value,
           tcd_tk4_Value,
           tcd_tk5_Value,
           tcd_tk6_Value,
           tcd_tk7_Value,
           tcd_tk8_Value,
           tcd_tk9_Value,
           tcd_tk10_Value,
           @userId
    FROM
        OPENJSON(@timecard_current_tk_json)
        WITH
        (
            Timecard_Header_Id BIGINT '$.timecardHeaderId',
            timecardDayTrackingKeysList NVARCHAR(MAX) '$.timecardDayTrackingKeysList' AS JSON
        )
        CROSS APPLY
        OPENJSON(timecardDayTrackingKeysList)
        WITH
        (
            Timecard_Day_Id BIGINT '$.timecardDayId',
            tcd_tk1_Value VARCHAR(20) '$.tk1Value',
            tcd_tk2_Value VARCHAR(20) '$.tk2Value',
            tcd_tk3_Value VARCHAR(20) '$.tk3Value',
            tcd_tk4_Value VARCHAR(20) '$.tk4Value',
            tcd_tk5_Value VARCHAR(20) '$.tk5Value',
            tcd_tk6_Value VARCHAR(20) '$.tk6Value',
            tcd_tk7_Value VARCHAR(20) '$.tk7Value',
            tcd_tk8_Value VARCHAR(20) '$.tk8Value',
            tcd_tk9_Value VARCHAR(20) '$.tk9Value',
            tcd_tk10_Value VARCHAR(20) '$.tk10Value'
        );

    INSERT INTO #timecard_expense_tracking_keys
    (
        Timecard_Expense_Id,
        tce_tk1_Value,
        tce_tk2_Value,
        tce_tk3_Value,
        tce_tk4_Value,
        tce_tk5_Value,
        tce_tk6_Value,
        tce_tk7_Value,
        tce_tk8_Value,
        tce_tk9_Value,
        tce_tk10_Value,
        Created_by
    )
    SELECT DISTINCT
           Timecard_Expense_Id,
           tce_tk1_Value,
           tce_tk2_Value,
           tce_tk3_Value,
           tce_tk4_Value,
           tce_tk5_Value,
           tce_tk6_Value,
           tce_tk7_Value,
           tce_tk8_Value,
           tce_tk9_Value,
           tce_tk10_Value,
           @expenseuserId
    FROM
        OPENJSON(@expense_current_tk_json)
        WITH
        (
            Timecard_Header_Id BIGINT '$.timecardHeaderId',
            Timecard_Expense_Id BIGINT '$.timecardExpenseId',
            tce_tk1_Value VARCHAR(20) '$.tk1Value',
            tce_tk2_Value VARCHAR(20) '$.tk2Value',
            tce_tk3_Value VARCHAR(20) '$.tk3Value',
            tce_tk4_Value VARCHAR(20) '$.tk4Value',
            tce_tk5_Value VARCHAR(20) '$.tk5Value',
            tce_tk6_Value VARCHAR(20) '$.tk6Value',
            tce_tk7_Value VARCHAR(20) '$.tk7Value',
            tce_tk8_Value VARCHAR(20) '$.tk8Value',
            tce_tk9_Value VARCHAR(20) '$.tk9Value',
            tce_tk10_Value VARCHAR(20) '$.tk10Value'
        );

    INSERT INTO #timecard_deduction_tracking_keys
    (
        Timecard_Header_Id,
        Timecard_Deduction_Id,
        tcded_tk1_Value,
        tcded_tk2_Value,
        tcded_tk3_Value,
        tcded_tk4_Value,
        tcded_tk5_Value,
        tcded_tk6_Value,
        tcded_tk7_Value,
        tcded_tk8_Value,
        tcded_tk9_Value,
        tcded_tk10_Value,
        Created_by
    )
    SELECT DISTINCT
           Timecard_Header_Id,
           Timecard_Deduction_Id,
           tcded_tk1_Value,
           tcded_tk2_Value,
           tcded_tk3_Value,
           tcded_tk4_Value,
           tcded_tk5_Value,
           tcded_tk6_Value,
           tcded_tk7_Value,
           tcded_tk8_Value,
           tcded_tk9_Value,
           tcded_tk10_Value,
           @deductionuserId
    FROM
        OPENJSON(@deduction_current_tk_json)
        WITH
        (
            Timecard_Header_Id BIGINT '$.timecardHeaderId',
            Timecard_Deduction_Id BIGINT '$.timecardDeductionId',
            tcded_tk1_Value VARCHAR(20) '$.tk1Value',
            tcded_tk2_Value VARCHAR(20) '$.tk2Value',
            tcded_tk3_Value VARCHAR(20) '$.tk3Value',
            tcded_tk4_Value VARCHAR(20) '$.tk4Value',
            tcded_tk5_Value VARCHAR(20) '$.tk5Value',
            tcded_tk6_Value VARCHAR(20) '$.tk6Value',
            tcded_tk7_Value VARCHAR(20) '$.tk7Value',
            tcded_tk8_Value VARCHAR(20) '$.tk8Value',
            tcded_tk9_Value VARCHAR(20) '$.tk9Value',
            tcded_tk10_Value VARCHAR(20) '$.tk10Value'
        );
    INSERT INTO #timecard_hourTc_tracking_keys
    (
        Timecard_Header_Id,
        Timecard_Gross_Id,
        htc_tk1_Value,
        htc_tk2_Value,
        htc_tk3_Value,
        htc_tk4_Value,
        htc_tk5_Value,
        htc_tk6_Value,
        htc_tk7_Value,
        htc_tk8_Value,
        htc_tk9_Value,
        htc_tk10_Value,
        Created_by
    )
    SELECT DISTINCT
           Timecard_Header_Id,
           Timecard_Gross_Id,
           htc_tk1_Value,
           htc_tk2_Value,
           htc_tk3_Value,
           htc_tk4_Value,
           htc_tk5_Value,
           htc_tk6_Value,
           htc_tk7_Value,
           htc_tk8_Value,
           htc_tk9_Value,
           htc_tk10_Value,
           @hourTCuserId
    FROM
        OPENJSON(@hourTc_current_tk_json)
        WITH
        (
            hourTimecardTrackingKeys NVARCHAR(MAX) '$.hourTimecardTrackingKeys' AS JSON
        )
        CROSS APPLY
        OPENJSON(hourTimecardTrackingKeys)
        WITH
        (
            Timecard_Header_Id BIGINT '$.timecardHeaderId',
            Timecard_Gross_Id BIGINT '$.timecardGrossId',
            htc_tk1_Value VARCHAR(20) '$.tk1Value',
            htc_tk2_Value VARCHAR(20) '$.tk2Value',
            htc_tk3_Value VARCHAR(20) '$.tk3Value',
            htc_tk4_Value VARCHAR(20) '$.tk4Value',
            htc_tk5_Value VARCHAR(20) '$.tk5Value',
            htc_tk6_Value VARCHAR(20) '$.tk6Value',
            htc_tk7_Value VARCHAR(20) '$.tk7Value',
            htc_tk8_Value VARCHAR(20) '$.tk8Value',
            htc_tk9_Value VARCHAR(20) '$.tk9Value',
            htc_tk10_Value VARCHAR(20) '$.tk10Value'
        );

    --Updating Header Table  


    MERGE CapsPay.Tc_Timecard_Header_Tk AS tchtk
    USING #timecard_header_tracking_keys AS tk
    ON tk.Timecard_Header_Id = tchtk.Timecard_Header_Id
    WHEN MATCHED THEN
        UPDATE SET tchtk.Tk1_Val = tk.tch_tk1_Value,
                   tchtk.Tk2_Val = tk.tch_tk2_Value,
                   tchtk.Tk3_Val = tk.tch_tk3_Value,
                   tchtk.Tk4_Val = tk.tch_tk4_Value,
                   tchtk.Tk5_Val = tk.tch_tk5_Value,
                   tchtk.Tk6_Val = tk.tch_tk6_Value,
                   tchtk.Tk7_Val = tk.tch_tk7_Value,
                   tchtk.Tk8_Val = tk.tch_tk8_Value,
                   tchtk.Tk9_Val = tk.tch_tk9_Value,
                   tchtk.Tk10_Val = tk.tch_tk10_Value,
                   tchtk.Updated_By = tk.Created_by,
                   tchtk.Updated_On = GETDATE()
    WHEN NOT MATCHED BY TARGET THEN
        INSERT
        (
            Timecard_Header_Id,
            Tk1_Val,
            Tk2_Val,
            Tk3_Val,
            Tk4_Val,
            Tk5_Val,
            Tk6_Val,
            Tk7_Val,
            Tk8_Val,
            Tk9_Val,
            Tk10_Val,
            Updated_By,
            Updated_On
        )
        VALUES
        (tk.Timecard_Header_Id, tk.tch_tk1_Value, tk.tch_tk2_Value, tk.tch_tk3_Value, tk.tch_tk4_Value,
         tk.tch_tk5_Value, tk.tch_tk6_Value, tk.tch_tk7_Value, tk.tch_tk8_Value, tk.tch_tk9_Value, tk.tch_tk10_Value,
         tk.Created_by, GETDATE());


    --Updating Day Table  

    UPDATE tcd
    SET tcd.Tk1_Val = tk.tcd_tk1_Value,
        tcd.Tk2_Val = tk.tcd_tk2_Value,
        tcd.Tk3_Val = tk.tcd_tk3_Value,
        tcd.Tk4_Val = tk.tcd_tk4_Value,
        tcd.Tk5_Val = tk.tcd_tk5_Value,
        tcd.Tk6_Val = tk.tcd_tk6_Value,
        tcd.Tk7_Val = tk.tcd_tk7_Value,
        tcd.Tk8_Val = tk.tcd_tk8_Value,
        tcd.Tk9_Val = tk.tcd_tk9_Value,
        tcd.Tk10_Val = tk.tcd_tk10_Value,
        tcd.Updated_By = tk.Created_by,
        tcd.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Day tcd
        INNER JOIN #timecard_day_tracking_keys tk
            ON tk.Timecard_Day_Id = tcd.Timecard_Day_Id
               AND tcd.Is_Deleted = 0;

    --Updating Expense Table  

    UPDATE tce
    SET tce.Tk1_Val = tk.tce_tk1_Value,
        tce.Tk2_Val = tk.tce_tk2_Value,
        tce.Tk3_Val = tk.tce_tk3_Value,
        tce.Tk4_Val = tk.tce_tk4_Value,
        tce.Tk5_Val = tk.tce_tk5_Value,
        tce.Tk6_Val = tk.tce_tk6_Value,
        tce.Tk7_Val = tk.tce_tk7_Value,
        tce.Tk8_Val = tk.tce_tk8_Value,
        tce.Tk9_Val = tk.tce_tk9_Value,
        tce.Tk10_Val = tk.tce_tk10_Value,
        tce.Updated_By = tk.Created_by,
        tce.Updated_On = GETDATE()
    FROM CapsPay.Tc_Expense tce
        INNER JOIN #timecard_expense_tracking_keys tk
            ON tk.Timecard_Expense_Id = tce.Timecard_Expense_Id
               AND tce.Is_Deleted = 0;

    --Updating Gross Table  

    UPDATE tcg
    SET tcg.Tk1_Val = ISNULL(tdtk.tcd_tk1_Value, tk.tch_tk1_Value),
        tcg.Tk2_Val = ISNULL(tdtk.tcd_tk2_Value, tk.tch_tk2_Value),
        tcg.Tk3_Val = ISNULL(tdtk.tcd_tk3_Value, tk.tch_tk3_Value),
        tcg.Tk4_Val = ISNULL(tdtk.tcd_tk4_Value, tk.tch_tk4_Value),
        tcg.Tk5_Val = ISNULL(tdtk.tcd_tk5_Value, tk.tch_tk5_Value),
        tcg.Tk6_Val = ISNULL(tdtk.tcd_tk6_Value, tk.tch_tk6_Value),
        tcg.Tk7_Val = ISNULL(tdtk.tcd_tk7_Value, tk.tch_tk7_Value),
        tcg.Tk8_Val = ISNULL(tdtk.tcd_tk8_Value, tk.tch_tk8_Value),
        tcg.Tk9_Val = ISNULL(tdtk.tcd_tk9_Value, tk.tch_tk9_Value),
        tcg.Tk10_Val = ISNULL(tdtk.tcd_tk10_Value, tk.tch_tk10_Value),
        tcg.Updated_By = tk.Created_by,
        tcg.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Gross tcg
        INNER JOIN #timecard_day_tracking_keys tdtk
            ON tdtk.Timecard_Day_Id = tcg.Timecard_Day_Id
        LEFT JOIN #timecard_header_tracking_keys tk
            ON tk.Timecard_Header_Id = tcg.Timecard_Header_Id
    WHERE tcg.Is_Deleted = 0;

    --Updating Gross Table for hour card--

    UPDATE tcg
    SET tcg.Tk1_Val = tdtk.htc_tk1_Value,
        tcg.Tk2_Val = tdtk.htc_tk2_Value,
        tcg.Tk3_Val = tdtk.htc_tk3_Value,
        tcg.Tk4_Val = tdtk.htc_tk4_Value,
        tcg.Tk5_Val = tdtk.htc_tk5_Value,
        tcg.Tk6_Val = tdtk.htc_tk6_Value,
        tcg.Tk7_Val = tdtk.htc_tk7_Value,
        tcg.Tk8_Val = tdtk.htc_tk8_Value,
        tcg.Tk9_Val = tdtk.htc_tk9_Value,
        tcg.Tk10_Val = tdtk.htc_tk10_Value,
        tcg.Updated_By = tdtk.Created_by,
        tcg.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Gross tcg
        INNER JOIN #timecard_hourTc_tracking_keys tdtk
            ON tdtk.Timecard_Gross_Id = tcg.Timecard_Gross_Id
               AND tdtk.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tcg.Is_Deleted = 0;

    --Updating Gross Table fringes--

    UPDATE tcg
    SET tcg.Tk1_Val = IIF(ISNULL(tfm.Tk1_Val, '') = '', tcg.Tk1_Val, tfm.Tk1_Val),
        tcg.Tk2_Val = IIF(ISNULL(tfm.Tk2_Val, '') = '', tcg.Tk2_Val, tfm.Tk2_Val),
        tcg.Tk3_Val = IIF(ISNULL(tfm.Tk3_Val, '') = '', tcg.Tk3_Val, tfm.Tk3_Val),
        tcg.Tk4_Val = IIF(ISNULL(tfm.Tk4_Val, '') = '', tcg.Tk4_Val, tfm.Tk4_Val),
        tcg.Tk5_Val = IIF(ISNULL(tfm.Tk5_Val, '') = '', tcg.Tk5_Val, tfm.Tk5_Val),
        tcg.Tk6_Val = IIF(ISNULL(tfm.Tk6_Val, '') = '', tcg.Tk6_Val, tfm.Tk6_Val),
        tcg.Tk7_Val = IIF(ISNULL(tfm.Tk7_Val, '') = '', tcg.Tk7_Val, tfm.Tk7_Val),
        tcg.Tk8_Val = IIF(ISNULL(tfm.Tk8_Val, '') = '', tcg.Tk8_Val, tfm.Tk8_Val),
        tcg.Tk9_Val = IIF(ISNULL(tfm.Tk9_Val, '') = '', tcg.Tk9_Val, tfm.Tk9_Val),
        tcg.Tk10_Val = IIF(ISNULL(tfm.Tk10_Val, '') = '', tcg.Tk10_Val, tfm.Tk10_Val),
        tcg.Updated_By = @userId,
        tcg.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Gross tcg
        INNER JOIN #tmp_Fringe_Mapping tfm
            ON tfm.Timecard_Gross_Id = tcg.Timecard_Gross_Id
               AND tcg.Is_Deleted = 0;



    ---Updating Fringe Tables  
    UPDATE tcbt
    SET tcbt.Tk1_Val = ISNULL(tdtk.htc_tk1_Value, tcbt.Tk1_Val),
        tcbt.Tk2_Val = ISNULL(tdtk.htc_tk2_Value, tcbt.Tk2_Val),
        tcbt.Tk3_Val = ISNULL(tdtk.htc_tk3_Value, tcbt.Tk3_Val),
        tcbt.Tk4_Val = ISNULL(tdtk.htc_tk4_Value, tcbt.Tk4_Val),
        tcbt.Tk5_Val = ISNULL(tdtk.htc_tk5_Value, tcbt.Tk5_Val),
        tcbt.Tk6_Val = ISNULL(tdtk.htc_tk6_Value, tcbt.Tk6_Val),
        tcbt.Tk7_Val = ISNULL(tdtk.htc_tk7_Value, tcbt.Tk7_Val),
        tcbt.Tk8_Val = ISNULL(tdtk.htc_tk8_Value, tcbt.Tk8_Val),
        tcbt.Tk9_Val = ISNULL(tdtk.htc_tk9_Value, tcbt.Tk9_Val),
        tcbt.Tk10_Val = ISNULL(tdtk.htc_tk10_Value, tcbt.Tk10_Val),
        tcbt.Updated_By = tdtk.Created_by,
        tcbt.Updated_On = GETDATE()
    FROM CapsPay.Tc_Fringe tcbt
        INNER JOIN #timecard_hourTc_tracking_keys tdtk
            ON tdtk.Timecard_Header_Id = tcbt.Timecard_Header_Id
               AND tcbt.Is_Deleted = 0;




    UPDATE tcbt
    SET tcbt.Tk1_Val = COALESCE(tdk.tcd_tk1_Value, tk.tch_tk1_Value, tcbt.Tk1_Val),
        tcbt.Tk2_Val = COALESCE(tdk.tcd_tk2_Value, tk.tch_tk2_Value, tcbt.Tk2_Val),
        tcbt.Tk3_Val = COALESCE(tdk.tcd_tk3_Value, tk.tch_tk3_Value, tcbt.Tk3_Val),
        tcbt.Tk4_Val = COALESCE(tdk.tcd_tk4_Value, tk.tch_tk4_Value, tcbt.Tk4_Val),
        tcbt.Tk5_Val = COALESCE(tdk.tcd_tk5_Value, tk.tch_tk5_Value, tcbt.Tk5_Val),
        tcbt.Tk6_Val = COALESCE(tdk.tcd_tk6_Value, tk.tch_tk6_Value, tcbt.Tk6_Val),
        tcbt.Tk7_Val = COALESCE(tdk.tcd_tk7_Value, tk.tch_tk7_Value, tcbt.Tk7_Val),
        tcbt.Tk8_Val = COALESCE(tdk.tcd_tk8_Value, tk.tch_tk8_Value, tcbt.Tk8_Val),
        tcbt.Tk9_Val = COALESCE(tdk.tcd_tk9_Value, tk.tch_tk9_Value, tcbt.Tk9_Val),
        tcbt.Tk10_Val = COALESCE(tdk.tcd_tk10_Value, tk.tch_tk10_Value, tcbt.Tk10_Val),
        tcbt.Updated_By = tk.Created_by,
        tcbt.Updated_On = GETDATE()
    FROM CapsPay.Tc_Fringe tcbt
        INNER JOIN #timecard_header_tracking_keys tk
            ON tk.Timecard_Header_Id = tcbt.Timecard_Header_Id
        INNER JOIN #timecard_day_tracking_keys tdk
            ON tdk.Timecard_Header_Id = tcbt.Timecard_Header_Id
    WHERE tcbt.Is_Deleted = 0;

    UPDATE tcbt
    SET tcbt.Tk1_Val = IIF(ISNULL(tfm.Tk1_Val, '') = '', tcbt.Tk1_Val, tfm.Tk1_Val),
        tcbt.Tk2_Val = IIF(ISNULL(tfm.Tk2_Val, '') = '', tcbt.Tk2_Val, tfm.Tk2_Val),
        tcbt.Tk3_Val = IIF(ISNULL(tfm.Tk3_Val, '') = '', tcbt.Tk3_Val, tfm.Tk3_Val),
        tcbt.Tk4_Val = IIF(ISNULL(tfm.Tk4_Val, '') = '', tcbt.Tk4_Val, tfm.Tk4_Val),
        tcbt.Tk5_Val = IIF(ISNULL(tfm.Tk5_Val, '') = '', tcbt.Tk5_Val, tfm.Tk5_Val),
        tcbt.Tk6_Val = IIF(ISNULL(tfm.Tk6_Val, '') = '', tcbt.Tk6_Val, tfm.Tk6_Val),
        tcbt.Tk7_Val = IIF(ISNULL(tfm.Tk7_Val, '') = '', tcbt.Tk7_Val, tfm.Tk7_Val),
        tcbt.Tk8_Val = IIF(ISNULL(tfm.Tk8_Val, '') = '', tcbt.Tk8_Val, tfm.Tk8_Val),
        tcbt.Tk9_Val = IIF(ISNULL(tfm.Tk9_Val, '') = '', tcbt.Tk9_Val, tfm.Tk9_Val),
        tcbt.Tk10_Val = IIF(ISNULL(tfm.Tk10_Val, '') = '', tcbt.Tk10_Val, tfm.Tk10_Val),
        tcbt.Updated_By = @userId,
        tcbt.Updated_On = GETDATE()
    FROM CapsPay.Tc_Fringe tcbt
        INNER JOIN #tmp_Fringe_Mapping tfm
            ON tfm.Tc_Fringe_Id = tcbt.Tc_Fringe_Id
               AND tcbt.Is_Deleted = 0;


    --Updating Other Pay Table  

    UPDATE tco
    SET tco.Tk1_Val = ISNULL(tdtk.tcd_tk1_Value, tk.tch_tk1_Value),
        tco.Tk2_Val = ISNULL(tdtk.tcd_tk2_Value, tk.tch_tk2_Value),
        tco.Tk3_Val = ISNULL(tdtk.tcd_tk3_Value, tk.tch_tk3_Value),
        tco.Tk4_Val = ISNULL(tdtk.tcd_tk4_Value, tk.tch_tk4_Value),
        tco.Tk5_Val = ISNULL(tdtk.tcd_tk5_Value, tk.tch_tk5_Value),
        tco.Tk6_Val = ISNULL(tdtk.tcd_tk6_Value, tk.tch_tk6_Value),
        tco.Tk7_Val = ISNULL(tdtk.tcd_tk7_Value, tk.tch_tk7_Value),
        tco.Tk8_Val = ISNULL(tdtk.tcd_tk8_Value, tk.tch_tk8_Value),
        tco.Tk9_Val = ISNULL(tdtk.tcd_tk9_Value, tk.tch_tk9_Value),
        tco.Tk10_Val = ISNULL(tdtk.tcd_tk10_Value, tk.tch_tk10_Value),
        tco.Updated_By = tk.Created_by,
        tco.Updated_On = GETDATE()
    FROM CapsPay.Tc_Other_Pay tco
        INNER JOIN #timecard_day_tracking_keys tdtk
            ON tdtk.Timecard_Day_Id = tco.Timecard_Day_Id
        LEFT JOIN #timecard_header_tracking_keys tk
            ON tk.Timecard_Header_Id = tco.Timecard_Header_Id
    WHERE tco.Is_Deleted = 0;

    ---Updating Timecard Deduction Table  

    UPDATE tcded
    SET tcded.Tk1_Val = tk.tcded_tk1_Value,
        tcded.Tk2_Val = tk.tcded_tk2_Value,
        tcded.Tk3_Val = tk.tcded_tk3_Value,
        tcded.Tk4_Val = tk.tcded_tk4_Value,
        tcded.Tk5_Val = tk.tcded_tk5_Value,
        tcded.Tk6_Val = tk.tcded_tk6_Value,
        tcded.Tk7_Val = tk.tcded_tk7_Value,
        tcded.Tk8_Val = tk.tcded_tk8_Value,
        tcded.Tk9_Val = tk.tcded_tk9_Value,
        tcded.Tk10_Val = tk.tcded_tk10_Value,
        tcded.Updated_By = tk.Created_by,
        tcded.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Deduction tcded
        INNER JOIN #timecard_deduction_tracking_keys tk
            ON tk.Timecard_Deduction_Id = tcded.Timecard_Deduction_Id
               AND tcded.Is_Deleted = 0;
			   /*
    ---Updating Timecard billing Tables  

    UPDATE tcbt
    SET tcbt.Tk1_Val = ISNULL(tdtk.htc_tk1_Value, tcbt.Tk1_Val),
        tcbt.Tk2_Val = ISNULL(tdtk.htc_tk2_Value, tcbt.Tk2_Val),
        tcbt.Tk3_Val = ISNULL(tdtk.htc_tk3_Value, tcbt.Tk3_Val),
        tcbt.Tk4_Val = ISNULL(tdtk.htc_tk4_Value, tcbt.Tk4_Val),
        tcbt.Tk5_Val = ISNULL(tdtk.htc_tk5_Value, tcbt.Tk5_Val),
        tcbt.Tk6_Val = ISNULL(tdtk.htc_tk6_Value, tcbt.Tk6_Val),
        tcbt.Tk7_Val = ISNULL(tdtk.htc_tk7_Value, tcbt.Tk7_Val),
        tcbt.Tk8_Val = ISNULL(tdtk.htc_tk8_Value, tcbt.Tk8_Val),
        tcbt.Tk9_Val = ISNULL(tdtk.htc_tk9_Value, tcbt.Tk9_Val),
        tcbt.Tk10_Val = ISNULL(tdtk.htc_tk10_Value, tcbt.Tk10_Val),
        tcbt.Updated_By = tdtk.Created_by,
        tcbt.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Billing_Tax tcbt
        INNER JOIN #timecard_hourTc_tracking_keys tdtk
            ON tdtk.Timecard_Header_Id = tcbt.Timecard_Header_Id
               AND tcbt.Is_Deleted = 0;


    UPDATE tcbt
    SET tcbt.Tk1_Val = COALESCE(tdk.tcd_tk1_Value, tk.tch_tk1_Value, tcbt.Tk1_Val),
        tcbt.Tk2_Val = COALESCE(tdk.tcd_tk2_Value, tk.tch_tk2_Value, tcbt.Tk2_Val),
        tcbt.Tk3_Val = COALESCE(tdk.tcd_tk3_Value, tk.tch_tk3_Value, tcbt.Tk3_Val),
        tcbt.Tk4_Val = COALESCE(tdk.tcd_tk4_Value, tk.tch_tk4_Value, tcbt.Tk4_Val),
        tcbt.Tk5_Val = COALESCE(tdk.tcd_tk5_Value, tk.tch_tk5_Value, tcbt.Tk5_Val),
        tcbt.Tk6_Val = COALESCE(tdk.tcd_tk6_Value, tk.tch_tk6_Value, tcbt.Tk6_Val),
        tcbt.Tk7_Val = COALESCE(tdk.tcd_tk7_Value, tk.tch_tk7_Value, tcbt.Tk7_Val),
        tcbt.Tk8_Val = COALESCE(tdk.tcd_tk8_Value, tk.tch_tk8_Value, tcbt.Tk8_Val),
        tcbt.Tk9_Val = COALESCE(tdk.tcd_tk9_Value, tk.tch_tk9_Value, tcbt.Tk9_Val),
        tcbt.Tk10_Val = COALESCE(tdk.tcd_tk10_Value, tk.tch_tk10_Value, tcbt.Tk10_Val),
        tcbt.Updated_By = tk.Created_by,
        tcbt.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Billing_Tax tcbt
        INNER JOIN #timecard_header_tracking_keys tk
            ON tk.Timecard_Header_Id = tcbt.Timecard_Header_Id
        INNER JOIN #timecard_day_tracking_keys tdk
            ON tdk.Timecard_Header_Id = tcbt.Timecard_Header_Id
    WHERE tcbt.Is_Deleted = 0;

    UPDATE tcbt
    SET tcbt.Tk1_Val = COALESCE(tcd.tcded_tk1_Value, tdtk.htc_tk1_Value, tcbt.Tk1_Val),
        tcbt.Tk2_Val = COALESCE(tcd.tcded_tk2_Value, tdtk.htc_tk2_Value, tcbt.Tk2_Val),
        tcbt.Tk3_Val = COALESCE(tcd.tcded_tk3_Value, tdtk.htc_tk3_Value, tcbt.Tk3_Val),
        tcbt.Tk4_Val = COALESCE(tcd.tcded_tk4_Value, tdtk.htc_tk4_Value, tcbt.Tk4_Val),
        tcbt.Tk5_Val = COALESCE(tcd.tcded_tk5_Value, tdtk.htc_tk5_Value, tcbt.Tk5_Val),
        tcbt.Tk6_Val = COALESCE(tcd.tcded_tk6_Value, tdtk.htc_tk6_Value, tcbt.Tk6_Val),
        tcbt.Tk7_Val = COALESCE(tcd.tcded_tk7_Value, tdtk.htc_tk7_Value, tcbt.Tk7_Val),
        tcbt.Tk8_Val = COALESCE(tcd.tcded_tk8_Value, tdtk.htc_tk8_Value, tcbt.Tk8_Val),
        tcbt.Tk9_Val = COALESCE(tcd.tcded_tk9_Value, tdtk.htc_tk9_Value, tcbt.Tk9_Val),
        tcbt.Tk10_Val = COALESCE(tcd.tcded_tk10_Value, tdtk.htc_tk10_Value, tcbt.Tk10_Val),
        tcbt.Updated_By = tdtk.Created_by,
        tcbt.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Billing_Deduction tcbt
        INNER JOIN #timecard_hourTc_tracking_keys tdtk
            ON tdtk.Timecard_Header_Id = tcbt.Timecard_Header_Id
        INNER JOIN #timecard_deduction_tracking_keys tcd
            ON tcd.Timecard_Header_Id = tcbt.Timecard_Header_Id
    WHERE tcbt.Is_Deleted = 0;


    UPDATE tcbt
    SET tcbt.Tk1_Val = COALESCE(tcd.tcded_tk1_Value, tdk.tcd_tk1_Value, tk.tch_tk1_Value, tcbt.Tk1_Val),
        tcbt.Tk2_Val = COALESCE(tcd.tcded_tk2_Value, tdk.tcd_tk2_Value, tk.tch_tk2_Value, tcbt.Tk2_Val),
        tcbt.Tk3_Val = COALESCE(tcd.tcded_tk3_Value, tdk.tcd_tk3_Value, tk.tch_tk3_Value, tcbt.Tk3_Val),
        tcbt.Tk4_Val = COALESCE(tcd.tcded_tk4_Value, tdk.tcd_tk4_Value, tk.tch_tk4_Value, tcbt.Tk4_Val),
        tcbt.Tk5_Val = COALESCE(tcd.tcded_tk5_Value, tdk.tcd_tk5_Value, tk.tch_tk5_Value, tcbt.Tk5_Val),
        tcbt.Tk6_Val = COALESCE(tcd.tcded_tk6_Value, tdk.tcd_tk6_Value, tk.tch_tk6_Value, tcbt.Tk6_Val),
        tcbt.Tk7_Val = COALESCE(tcd.tcded_tk7_Value, tdk.tcd_tk7_Value, tk.tch_tk7_Value, tcbt.Tk7_Val),
        tcbt.Tk8_Val = COALESCE(tcd.tcded_tk8_Value, tdk.tcd_tk8_Value, tk.tch_tk8_Value, tcbt.Tk8_Val),
        tcbt.Tk9_Val = COALESCE(tcd.tcded_tk9_Value, tdk.tcd_tk9_Value, tk.tch_tk9_Value, tcbt.Tk9_Val),
        tcbt.Tk10_Val = COALESCE(tcd.tcded_tk10_Value, tdk.tcd_tk10_Value, tk.tch_tk10_Value, tcbt.Tk10_Val),
        tcbt.Updated_By = tk.Created_by,
        tcbt.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Billing_Deduction tcbt
        INNER JOIN #timecard_header_tracking_keys tk
            ON tk.Timecard_Header_Id = tcbt.Timecard_Header_Id
        INNER JOIN #timecard_day_tracking_keys tdk
            ON tdk.Timecard_Header_Id = tcbt.Timecard_Header_Id
        INNER JOIN #timecard_deduction_tracking_keys tcd
            ON tcd.Timecard_Header_Id = tcbt.Timecard_Header_Id
    WHERE tcbt.Is_Deleted = 0;

    UPDATE tcbt
    SET tcbt.Tk1_Val = ISNULL(tdtk.htc_tk1_Value, tcbt.Tk1_Val),
        tcbt.Tk2_Val = ISNULL(tdtk.htc_tk2_Value, tcbt.Tk2_Val),
        tcbt.Tk3_Val = ISNULL(tdtk.htc_tk3_Value, tcbt.Tk3_Val),
        tcbt.Tk4_Val = ISNULL(tdtk.htc_tk4_Value, tcbt.Tk4_Val),
        tcbt.Tk5_Val = ISNULL(tdtk.htc_tk5_Value, tcbt.Tk5_Val),
        tcbt.Tk6_Val = ISNULL(tdtk.htc_tk6_Value, tcbt.Tk6_Val),
        tcbt.Tk7_Val = ISNULL(tdtk.htc_tk7_Value, tcbt.Tk7_Val),
        tcbt.Tk8_Val = ISNULL(tdtk.htc_tk8_Value, tcbt.Tk8_Val),
        tcbt.Tk9_Val = ISNULL(tdtk.htc_tk9_Value, tcbt.Tk9_Val),
        tcbt.Tk10_Val = ISNULL(tdtk.htc_tk10_Value, tcbt.Tk10_Val),
        tcbt.Updated_By = tdtk.Created_by,
        tcbt.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Billing_Fee tcbt
        INNER JOIN #timecard_hourTc_tracking_keys tdtk
            ON tdtk.Timecard_Header_Id = tcbt.Timecard_Header_Id
               AND tcbt.Is_Deleted = 0;

    UPDATE tcbt
    SET tcbt.Tk1_Val = COALESCE(tdk.tcd_tk1_Value, tk.tch_tk1_Value, tcbt.Tk1_Val),
        tcbt.Tk2_Val = COALESCE(tdk.tcd_tk2_Value, tk.tch_tk2_Value, tcbt.Tk2_Val),
        tcbt.Tk3_Val = COALESCE(tdk.tcd_tk3_Value, tk.tch_tk3_Value, tcbt.Tk3_Val),
        tcbt.Tk4_Val = COALESCE(tdk.tcd_tk4_Value, tk.tch_tk4_Value, tcbt.Tk4_Val),
        tcbt.Tk5_Val = COALESCE(tdk.tcd_tk5_Value, tk.tch_tk5_Value, tcbt.Tk5_Val),
        tcbt.Tk6_Val = COALESCE(tdk.tcd_tk6_Value, tk.tch_tk6_Value, tcbt.Tk6_Val),
        tcbt.Tk7_Val = COALESCE(tdk.tcd_tk7_Value, tk.tch_tk7_Value, tcbt.Tk7_Val),
        tcbt.Tk8_Val = COALESCE(tdk.tcd_tk8_Value, tk.tch_tk8_Value, tcbt.Tk8_Val),
        tcbt.Tk9_Val = COALESCE(tdk.tcd_tk9_Value, tk.tch_tk9_Value, tcbt.Tk9_Val),
        tcbt.Tk10_Val = COALESCE(tdk.tcd_tk10_Value, tk.tch_tk10_Value, tcbt.Tk10_Val),
        tcbt.Updated_By = tk.Created_by,
        tcbt.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Billing_Fee tcbt
        INNER JOIN #timecard_header_tracking_keys tk
            ON tk.Timecard_Header_Id = tcbt.Timecard_Header_Id
        INNER JOIN #timecard_day_tracking_keys tdk
            ON tdk.Timecard_Header_Id = tcbt.Timecard_Header_Id
    WHERE tcbt.Is_Deleted = 0;




    UPDATE tcbt
    SET tcbt.Tk1_Val = ISNULL(tdtk.htc_tk1_Value, tcbt.Tk1_Val),
        tcbt.Tk2_Val = ISNULL(tdtk.htc_tk2_Value, tcbt.Tk2_Val),
        tcbt.Tk3_Val = ISNULL(tdtk.htc_tk3_Value, tcbt.Tk3_Val),
        tcbt.Tk4_Val = ISNULL(tdtk.htc_tk4_Value, tcbt.Tk4_Val),
        tcbt.Tk5_Val = ISNULL(tdtk.htc_tk5_Value, tcbt.Tk5_Val),
        tcbt.Tk6_Val = ISNULL(tdtk.htc_tk6_Value, tcbt.Tk6_Val),
        tcbt.Tk7_Val = ISNULL(tdtk.htc_tk7_Value, tcbt.Tk7_Val),
        tcbt.Tk8_Val = ISNULL(tdtk.htc_tk8_Value, tcbt.Tk8_Val),
        tcbt.Tk9_Val = ISNULL(tdtk.htc_tk9_Value, tcbt.Tk9_Val),
        tcbt.Tk10_Val = ISNULL(tdtk.htc_tk10_Value, tcbt.Tk10_Val),
        tcbt.Updated_By = tdtk.Created_by,
        tcbt.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Billing_Workers_Comp tcbt
        INNER JOIN #timecard_hourTc_tracking_keys tdtk
            ON tdtk.Timecard_Header_Id = tcbt.Timecard_Header_Id
               AND tcbt.Is_Deleted = 0;




    UPDATE tcbt
    SET tcbt.Tk1_Val = COALESCE(tdk.tcd_tk1_Value, tk.tch_tk1_Value, tcbt.Tk1_Val),
        tcbt.Tk2_Val = COALESCE(tdk.tcd_tk2_Value, tk.tch_tk2_Value, tcbt.Tk2_Val),
        tcbt.Tk3_Val = COALESCE(tdk.tcd_tk3_Value, tk.tch_tk3_Value, tcbt.Tk3_Val),
        tcbt.Tk4_Val = COALESCE(tdk.tcd_tk4_Value, tk.tch_tk4_Value, tcbt.Tk4_Val),
        tcbt.Tk5_Val = COALESCE(tdk.tcd_tk5_Value, tk.tch_tk5_Value, tcbt.Tk5_Val),
        tcbt.Tk6_Val = COALESCE(tdk.tcd_tk6_Value, tk.tch_tk6_Value, tcbt.Tk6_Val),
        tcbt.Tk7_Val = COALESCE(tdk.tcd_tk7_Value, tk.tch_tk7_Value, tcbt.Tk7_Val),
        tcbt.Tk8_Val = COALESCE(tdk.tcd_tk8_Value, tk.tch_tk8_Value, tcbt.Tk8_Val),
        tcbt.Tk9_Val = COALESCE(tdk.tcd_tk9_Value, tk.tch_tk9_Value, tcbt.Tk9_Val),
        tcbt.Tk10_Val = COALESCE(tdk.tcd_tk10_Value, tk.tch_tk10_Value, tcbt.Tk10_Val),
        tcbt.Updated_By = tk.Created_by,
        tcbt.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Billing_Workers_Comp tcbt
        INNER JOIN #timecard_header_tracking_keys tk
            ON tk.Timecard_Header_Id = tcbt.Timecard_Header_Id
        INNER JOIN #timecard_day_tracking_keys tdk
            ON tdk.Timecard_Header_Id = tcbt.Timecard_Header_Id
    WHERE tcbt.Is_Deleted = 0;
	*/


    DROP TABLE IF EXISTS #timecard_header_tracking_keys;
    DROP TABLE IF EXISTS #timecard_day_tracking_keys;
    DROP TABLE IF EXISTS #timecard_expense_tracking_keys;
    DROP TABLE IF EXISTS #timecard_deduction_tracking_keys;
    DROP TABLE IF EXISTS #timecard_hourTc_tracking_keys;
    DROP TABLE IF EXISTS #tmp_Fringe_Mapping;




END;

