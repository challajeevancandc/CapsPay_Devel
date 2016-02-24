DROP PROCEDURE [CapsPay].[rp_consecutive_day_grouping]
GO
CREATE PROCEDURE [CapsPay].[rp_consecutive_day_grouping]
AS
  BEGIN
      DECLARE @Var_Sets_Count INT =(SELECT COUNT(DISTINCT idconsecutive_sets)
        FROM   #working_table)
      DECLARE @Var_Idconsecutive_Sets INT=1
      DECLARE @Var_Iteration_Idconsecutive_Subset INT
      DECLARE @Var_Idconsecutive_Subset INT=1
      DECLARE @Maxid INT
      DECLARE @Prevmaxid INT

      IF @Var_Sets_Count = 1
        BEGIN
            SET @Var_Sets_Count = (SELECT DISTINCT
                                          idconsecutive_sets
                                   FROM   #working_table)
            SET @Var_Idconsecutive_Sets = (SELECT DISTINCT
                                                  idconsecutive_sets
                                           FROM   #working_table)
        END

      WHILE @Var_Idconsecutive_Sets <= @Var_Sets_Count
        BEGIN
            SET @Var_Iteration_Idconsecutive_Subset = (SELECT COUNT(*)
                                                       FROM   #working_table
                                                       WHERE  idconsecutive_sets = @Var_Idconsecutive_Sets)
            SET @Var_Idconsecutive_Subset=1

            WHILE @Var_Iteration_Idconsecutive_Subset >= 0
              BEGIN
                  SET @Maxid = (SELECT MAX(idconsecutive_group_calc)
                                FROM   #working_table
                                WHERE  idconsecutive_sets = @Var_Idconsecutive_Sets)
                  SET @Prevmaxid =(SELECT MAX(idconsecutive_group_calc)
                                   FROM   #working_table
                                   WHERE  idconsecutive_sets = @Var_Idconsecutive_Sets - 1)
                  SET @Maxid = iif(@Maxid <= @Prevmaxid, @Prevmaxid + 1, @Maxid)

                  UPDATE #working_table
                  SET    idconsecutive_group_calc = iif(((prev_work_end_date IS NULL
                                                           OR work_start_date = DATEADD(Day, 1, prev_work_end_date))
                                                         AND isexempt = 1), @Maxid, @Maxid + 1)
                  WHERE  idconsecutive_sets = @Var_Idconsecutive_Sets
                         AND idconsecutive_subset = @Var_Idconsecutive_Subset

                  SET @Var_Iteration_Idconsecutive_Subset=@Var_Iteration_Idconsecutive_Subset - 1
                  SET @Var_Idconsecutive_Subset=@Var_Idconsecutive_Subset + 1
              END

            SET @Var_Idconsecutive_Sets=@Var_Idconsecutive_Sets + 1
        END
  END

Go 
