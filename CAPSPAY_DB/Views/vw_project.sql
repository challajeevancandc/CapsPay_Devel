SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_project] AS
SELECT
   proj.Proj_Name  AS  Proj_Name ,
   proj.Project_Id  AS  idProject ,
   proj.Client_Id   AS  idClient ,
   proj.Is_Deleted    AS  Is_Deleted 
FROM  CapsPay.cl_project proj
WHERE proj.Is_Deleted  = 0
       AND proj.is_active  = 1
GO
