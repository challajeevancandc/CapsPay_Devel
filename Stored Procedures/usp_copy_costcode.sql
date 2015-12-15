/****** Object:  StoredProcedure [CapsPay].[usp_copy_costcode]    Script Date: 12/15/2015 12:51:09 PM ******/
DROP PROCEDURE [CapsPay].[usp_copy_costcode]
GO

/****** Object:  StoredProcedure [CapsPay].[usp_copy_costcode]    Script Date: 12/15/2015 12:51:09 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_copy_costcode] @p_oldContractGroupId INT,
                                              @p_newContractGroupId INT,
                                              @p_updateUserId       INT
AS
  BEGIN
      INSERT INTO cc_cost_group_detail
                  (cost_group_id,
                   cost_code_id,
                   description,
                   cat_type_id,
                   --zz_ccostgrp,
                   --zz_ccostcode,
                   --zz_ccattype,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      SELECT @p_newContractGroupId cost_group_id,
             cost_code_id,
             description,
             cat_type_id,
             --zz_ccostgrp,
             --zz_ccostcode,
             --zz_ccattype,
             0 isDeleted,
             0 updateCount,
             GETDATE() AS updatedOn,
             @p_updateUserId updatedBy
      FROM   cc_cost_group_detail
      WHERE  cost_group_id = @p_oldContractGroupId
             AND is_deleted = 0;

      INSERT INTO cc_cost_group_overhead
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
                   --zz_cost_group,
                   --zz_cat_type,
                   --zz_overhead_type,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      SELECT @p_newContractGroupId cost_group_id,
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
             --zz_cost_group,
             --zz_cat_type,
             --zz_overhead_type,
             0 isDeleted,
             0 update_count,
             GETDATE() updatedOn,
             @p_updateUserId updatedBy
      FROM   cc_cost_group_overhead
      WHERE  cost_group_id = @p_oldContractGroupId
             AND is_deleted = 0;
  END;


GO


