SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE TRIGGER [CapsPay].[utrig_cc_project]
ON [CapsPay].[Cl_Project]
After INSERT
AS
  BEGIN
      DECLARE @V_Cc_Project BIGINT

      SELECT @V_Cc_Project = Max(Isnull(cp.cc_project, 0)) + 1
      FROM   CapsPay.Cl_Project cp
             INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = cp.Client_Id
                                                AND cp.Is_Deleted = 0
                                                AND cl.Is_Deleted = 0
      WHERE  cl.CC_ProdCo = (SELECT TOP(1) cl.CC_ProdCo
                             FROM   Capspay.Cl_Client cl
                                    INNER JOIN Inserted p ON cl.client_id = p.client_id
                                                             AND p.is_deleted = 0
                                    INNER JOIN Capspay.Cl_Project proj ON proj.client_id = cl.client_id
                                                                          AND proj.is_deleted = 0
                             WHERE  cl.is_deleted = 0)

      UPDATE proj
      SET    Proj.CC_Project = @V_Cc_Project
      FROM   Capspay.Cl_Project proj
             JOIN Inserted i ON i.project_id = proj.project_id
      WHERE  proj.is_deleted = 0
  END 