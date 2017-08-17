CREATE TRIGGER Capspay.utrig_cc_project
ON Capspay.Cl_Project
After INSERT
AS
  BEGIN
      DECLARE @V_Cc_Project BIGINT

      SELECT     @V_Cc_Project = MAX(isnull(proj.cc_project, 0)) + 1
      FROM       Capspay.Cl_Client cl
      INNER JOIN Inserted p ON cl.client_id = p.client_id
                                AND p.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON proj.client_id = cl.client_id
                                            AND proj.is_deleted = 0
      WHERE      cl.is_deleted = 0

      UPDATE proj
      SET    Proj.CC_Project = @V_Cc_Project
      FROM   Capspay.Cl_Project proj
             JOIN Inserted i ON i.project_id = proj.project_id
      WHERE  proj.is_deleted = 0
  END