SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_consecutive_day_grouping]
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      DECLARE @Var_Sets_Count INT =(SELECT COUNT(DISTINCT consecutive_sets_id)
        FROM   #working_table)
      DECLARE @Var_Consecutive_Sets_Id INT=1
      DECLARE @Var_Iteration_consecutive_Subset_Id INT
      DECLARE @Var_consecutive_Subset_Id INT=1
      DECLARE @Max_Id INT
      DECLARE @Prev_Max_Id INT

      IF @Var_Sets_Count = 1
        BEGIN
            SET @Var_Sets_Count = (SELECT DISTINCT
                                          consecutive_sets_Id
                                   FROM   #working_table)
            SET @Var_Consecutive_Sets_Id = (SELECT DISTINCT
                                                   consecutive_sets_Id
                                            FROM   #working_table)
        END

      WHILE @Var_Consecutive_Sets_Id <= @Var_Sets_Count
        BEGIN
            SET @Var_Iteration_consecutive_Subset_Id = (SELECT COUNT(*)
                                                       FROM   #working_table
                                                       WHERE  consecutive_sets_Id = @Var_Consecutive_Sets_Id)
            SET @Var_consecutive_Subset_Id=1

            WHILE @Var_Iteration_consecutive_Subset_Id >= 0
              BEGIN
                  SET @Max_Id = (SELECT MAX(consecutive_group_calc_Id)
                                FROM   #working_table
                                WHERE  consecutive_sets_Id = @Var_Consecutive_Sets_Id)
                  SET @Prev_Max_Id =(SELECT MAX(consecutive_group_calc_Id)
                                   FROM   #working_table
                                   WHERE  consecutive_sets_Id = @Var_Consecutive_Sets_Id - 1)
                  SET @Max_Id = iif(@Max_Id <= @Prev_Max_Id, @Prev_Max_Id + 1, @Max_Id)

                  UPDATE #working_table
                  SET    consecutive_group_calc_Id = iif(((prev_work_end_date IS NULL
                                                           OR work_start_date = DATEADD(Day, 1, prev_work_end_date))
                                                         AND is_exempt = 1), @Max_Id, @Max_Id + 1)
                  WHERE  consecutive_sets_Id = @Var_Consecutive_Sets_Id
                         AND consecutive_subset_id = @Var_consecutive_Subset_Id

                  SET @Var_Iteration_consecutive_Subset_Id=@Var_Iteration_consecutive_Subset_Id - 1
                  SET @Var_consecutive_Subset_Id=@Var_consecutive_Subset_Id + 1
              END

            SET @Var_Consecutive_Sets_Id=@Var_Consecutive_Sets_Id + 1
        END
  END

GO
