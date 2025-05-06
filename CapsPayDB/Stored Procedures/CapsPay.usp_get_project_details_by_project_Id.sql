SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_project_details_by_project_Id @P_Project_Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @V_Unclaimed_Batch_Id BIGINT;
	SET @V_Unclaimed_Batch_Id= (SELECT TOP 1 pb.Batch_Id
	FROM CapsPay.Pa_Batch pb
	WHERE pb.Project_Id=@P_Project_Id
	AND pb.Is_Deleted=0
	AND pb.Batch_Status='Unclaimed')
    
    SELECT DISTINCT
           cl.client_id AS clientId,
           cl.client_name AS clientName,
           clt.client_type AS clientType,
           proj.Proj_Name AS projectName,
           proj.Job_Number AS projectNumber,
           proj.Description AS projectDescription,
           proj.Contract_Type_Id AS projectTypeId,
           ct.Contract_Type AS projectType,
           proj.Is_Tax_Incentive_Project AS isTaxIncentiveProject,
           proj.Is_Deleted AS isDeleted,
		   proj.start_date AS startDate,
		   proj.estimated_wrap_date AS estimatedWrapDate,
		   @V_Unclaimed_Batch_Id AS unclaimedBatchId
    FROM CapsPay.Cl_Project proj
        JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        JOIN CapsPay.Cl_Client_Type clt
            ON clt.Client_Type_Id = cl.Client_Type_Id
               AND clt.Is_Deleted = 0
        JOIN CapsPay.Hg_Contract_type ct
            ON ct.Contract_Type_Id = proj.Contract_Type_Id
               AND ct.Is_Deleted = 0
    WHERE proj.Project_Id = @P_Project_Id
	   AND proj.Is_Deleted=0;
END;