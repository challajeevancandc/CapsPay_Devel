SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [CapsPay].[fn_get_idcat_type] (@P_Tk1_Val      VARCHAR(20),
                                               @P_Ideor        BIGINT,
                                               @P_Idcost_Group BIGINT)
Returns BIGINT
AS
  BEGIN
      DECLARE @Return_Idcat_Type BIGINT

      SET @Return_Idcat_Type = (SELECT     TOP(1) cat.cat_type_id AS idcat_type
                                FROM       Capspay.Cc_Cost_Code cc
                                INNER JOIN Capspay.Cc_Cost_Group_Detail cdetail ON cdetail.cost_code_id = cc.cost_code_id
                                                                                   AND cdetail.is_deleted = 0
                                                                                   AND cc.is_deleted = 0
                                INNER JOIN Capspay.Cc_Cost_Group cgroup ON cgroup.cost_group_id = cdetail.cost_group_id
                                                                           AND cgroup.cost_group_id = @P_Idcost_Group
                                                                           AND cgroup.is_deleted = 0
                                INNER JOIN Capspay.Cc_Cat_Type cat ON cat.cat_type_id = cdetail.cat_type_id
                                                                      AND cat.eor_id = cc.eor_id
                                                                      AND cat.is_deleted = 0
                                WHERE      cc.tk1_val = @P_Tk1_Val
                                           AND cc.eor_id = @P_Ideor
                                ORDER      BY
                                 cat.cat_type_id);

      RETURN @Return_Idcat_Type;
  END 





GO
