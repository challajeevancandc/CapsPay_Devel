DROP PROCEDURE [CapsPay].[usp_copy_costcode]
GO
CREATE PROCEDURE [CapsPay].[usp_copy_costcode] @P_Contract_Group_Id_Old INT,
                                              @P_Contract_Group_Id_New INT,
                                              @P_User_Id       INT
AS
  BEGIN
      INSERT INTO CapsPay.Cc_Cost_Group_Detail
              ( Cost_Group_Id ,
                Cost_Code_Id ,
                [Description] ,
                Cat_Type_Id ,
                Is_Deleted ,
                Update_Count ,
                Updated_On ,
                Updated_By
              )
      SELECT @P_Contract_Group_Id_New cost_group_id,
             cost_code_id,
             [description],
             cat_type_id,
             0 isDeleted,
             0 updateCount,
             GETDATE() AS updatedOn,
             @P_User_Id updatedBy
      FROM   CapsPay.cc_cost_group_detail
      WHERE  cost_group_id = @P_Contract_Group_Id_Old
             AND is_deleted = 0;

      INSERT INTO CapsPay.Cc_Cost_Group_Overhead
              ( Cost_Group_Id ,
                Eor_Id ,
                Cat_Type_Id ,
                Overhead_Type_Id ,
                Tk1_Val ,
                Tk2_Val ,
                Tk3_Val ,
                Tk4_Val ,
                Tk5_Val ,
                Tk6_Val ,
                Tk7_Val ,
                Tk8_Val ,
                Tk9_Val ,
                Tk10_Val ,
                Is_Deleted ,
                Update_Count ,
                Updated_On ,
                Updated_By
              )
      SELECT @P_Contract_Group_Id_New cost_group_id,
             eor_id,
             cat_type_id,
             overhead_type_id,
             tk1_val,
             tk2_val,
             tk3_val,
             tk4_val,
             tk5_val,
             tk6_val,
             tk7_val,
             tk8_val,
             tk9_val,
             tk10_val,
             0 isDeleted,
             0 update_count,
             GETDATE() updatedOn,
             @P_User_Id updatedBy
      FROM   CapsPay.Cc_Cost_Group_Overhead
      WHERE  cost_group_id = @P_Contract_Group_Id_Old
             AND is_deleted = 0;
  END;


GO


