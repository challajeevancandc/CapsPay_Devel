SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [CapsPay].[vw_project]
AS
  SELECT proj.proj_name AS Proj_Name,
         proj.project_id AS Project_id,
         proj.client_id AS Client_id,
         proj.is_deleted AS Is_Deleted
  FROM   Capspay.Cl_Project proj
  WHERE  proj.is_deleted = 0
         AND proj.is_active = 1






GO
