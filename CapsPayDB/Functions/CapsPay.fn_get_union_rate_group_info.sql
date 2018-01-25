SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [CapsPay].[fn_get_union_rate_group_info] (
	@P_Schedule_Occupation_Id BIGINT,
	@P_Contract_Id            BIGINT,
	@P_Union_Local_Id         BIGINT,
	@P_Work_Date              DATE)
Returns @Table_Var TABLE (
  schedule_occupation_id BIGINT,
  contract_id            BIGINT,
  union_local_id         BIGINT,
  work_date              DATE,
  benefit_group          VARCHAR(10),
  effective_date         DATE,
  union_code             VARCHAR(20),
  rate_group             VARCHAR(20),
  production_code        VARCHAR(20),
  row_id                 INT )
AS
  BEGIN
      DECLARE
        @Max_Effective_Date        DATETIME,
        @Number_Of_Effective_Dates BIGINT;

      /*

      select * from [CapsPay].fn_get_union_rate_group_info(71539, 703, 669, '2016-08-16') where row_id = 1;
      select * from [CapsPay].fn_get_union_rate_group_info(71539, 703, 669, '2016-07-31') where row_id = 1;
      select * from [CapsPay].fn_get_union_rate_group_info(71539, 703, 669, '2016-07-30') where row_id = 1;
      select * from [CapsPay].fn_get_union_rate_group_info(71539, 703, 669, '2011-10-16');
      select * from [CapsPay].fn_get_union_rate_group_info(71539, 703, 669, '2011-10-02');
      select * from [CapsPay].fn_get_union_rate_group_info(71539, 703, 669, '2011-10-01');
      
      */
      SELECT @Number_Of_Effective_Dates = COUNT(*)
      FROM   Capspay.Vw_Union_Contract_Benefit_Group
      WHERE  schedule_occupation_id = @P_Schedule_Occupation_Id
             AND contract_id = @P_Contract_Id
             AND union_local_id = @P_Union_Local_Id;

      IF (@Number_Of_Effective_Dates <= 1)
        BEGIN
            INSERT INTO @Table_Var
                        (schedule_occupation_id,
                         contract_id,
                         union_local_id,
                         work_date,
                         benefit_group,
                         effective_date,
                         union_code,
                         rate_group,
                         production_code)
            SELECT schedule_occupation_id,
                   contract_id,
                   union_local_id,
                   @P_Work_Date,
                   benefit_group,
                   effective_date,
                   union_code,
                   rate_group,
                   production_code
            FROM   Capspay.Vw_Union_Contract_Benefit_Group
            WHERE  schedule_occupation_id = @P_Schedule_Occupation_Id
                   AND contract_id = @P_Contract_Id
                   AND union_local_id = @P_Union_Local_Id;
        END;
      ELSE
        BEGIN
            INSERT INTO @Table_Var
                        (schedule_occupation_id,
                         contract_id,
                         union_local_id,
                         work_date,
                         benefit_group,
                         effective_date,
                         union_code,
                         rate_group,
                         production_code,
                         row_id)
            SELECT schedule_occupation_id,
                   contract_id,
                   union_local_id,
                   @P_Work_Date,
                   benefit_group,
                   effective_date,
                   union_code,
                   rate_group,
                   production_code,
                   row_number()
                     OVER (
                       ORDER BY effective_date DESC) AS row_id
            FROM   Capspay.Vw_Union_Contract_Benefit_Group
            WHERE  schedule_occupation_id = @P_Schedule_Occupation_Id
                   AND contract_id = @P_Contract_Id
                   AND union_local_id = @P_Union_Local_Id
                   AND effective_date <= @P_Work_Date
            ORDER  BY
              effective_date DESC
        END;

      RETURN;
  END





GO
