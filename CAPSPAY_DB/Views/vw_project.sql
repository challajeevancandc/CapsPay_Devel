SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE VIEW [CapsPay].[vw_project]
AS
  SELECT proj.proj_name AS Proj_Name,
         proj.project_id AS Project_id,
         proj.client_id AS Client_od,
         proj.is_deleted AS Is_Deleted
  FROM   Capspay.Cl_Project proj
  WHERE  proj.is_deleted = 0
         AND proj.is_active = 1

Go 
