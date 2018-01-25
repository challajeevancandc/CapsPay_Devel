SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [CapsPay].[Vw_Tch_To_Client_Keys]
AS
  SELECT     DISTINCT
             tch.timecard_header_id,
             pb.batch_id,
             proj.project_id,
             cl.client_id,
             tch.project_employee_id
  FROM       Capspay.Tc_Timecard_Header tch
  INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                    AND pb.is_deleted = 0
  INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                        AND proj.is_deleted = 0
  INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                     AND cl.is_deleted = 0






GO
