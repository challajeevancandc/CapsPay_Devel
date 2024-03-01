SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_return_tk1val_by_project_id
    @P_Project_Id INT,
    @P_Tk1_Val VARCHAR(20),
	@P_Search_String VARCHAR(20)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
    SELECT DISTINCT
           ISNULL(cc.Tk1_Val, '') AS tk1Value,
           ISNULL(cgd.Description, '') AS description
    FROM CapsPay.Cl_Project proj
        INNER JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group cg
            ON cg.Cost_Group_Id = ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id)
               AND cg.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Group_Detail cgd
            ON cgd.Cost_Group_Id = cg.Cost_Group_Id
               AND cgd.Is_Deleted = 0
        INNER JOIN CapsPay.Cc_Cost_Code cc
            ON cc.Cost_Code_Id = cgd.Cost_Code_Id
               AND cc.Is_Deleted = 0
    WHERE proj.Is_Deleted = 0
          AND proj.Project_Id = @P_Project_Id
          AND
          (
              cc.Tk1_Val = @P_Tk1_Val
              OR @P_Tk1_Val IS NULL
          )
		  AND (@P_Search_String IS NULL OR ISNULL(cc.Tk1_Val,'') LIKE @P_Search_String);
END;

