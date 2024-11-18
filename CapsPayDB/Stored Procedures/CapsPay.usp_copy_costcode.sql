SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_copy_costcode] @P_Contract_Group_Id_Old INT,
                                               @P_Contract_Group_Id_New INT,
                                               @P_User_Id               INT
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      INSERT INTO Capspay.Cc_Cost_Group_Detail
                  (cost_group_id,
                   cost_code_id,
                   [description],
                   cat_type_id,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      SELECT @P_Contract_Group_Id_New cost_group_id,
             cost_code_id,
             [description],
             cat_type_id,
             0 isDeleted,
             0 updateCount,
             GETDATE() AS updatedOn,
             @P_User_Id updatedBy
      FROM   Capspay.Cc_Cost_Group_Detail
      WHERE  cost_group_id = @P_Contract_Group_Id_Old
             AND is_deleted = 0;

      INSERT INTO Capspay.Cc_Cost_Group_Overhead
                  (cost_group_id,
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
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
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
      FROM   Capspay.Cc_Cost_Group_Overhead
      WHERE  cost_group_id = @P_Contract_Group_Id_Old
             AND is_deleted = 0;
  END;

GO
