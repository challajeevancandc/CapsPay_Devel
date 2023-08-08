SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_project_Tracking_Key_Set_list]
(@P_Project_Id INT)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    BEGIN TRY
        SELECT DISTINCT
               proj.Project_Id AS projectId,
               tk_set.Set_Name AS setName,
               ISNULL(tk_set.Tk1_Name, '') AS tk1Name,
               ISNULL(tk_set.Tk2_Name, '') AS tk2Name,
               ISNULL(tk_set.Tk3_Name, '') AS tk3Name,
               ISNULL(tk_set.Tk4_Name, '') AS tk4Name,
               ISNULL(tk_set.Tk5_Name, '') AS tk5Name,
               ISNULL(tk_set.Tk6_Name, '') AS tk6Name,
               ISNULL(tk_set.Tk7_Name, '') AS tk7Name,
               ISNULL(tk_set.Tk8_Name, '') AS tk8Name,
               ISNULL(tk_set.Tk9_Name, '') AS tk9Name,
               ISNULL(tk_set.Tk10_Name, '') AS tk10Name,
               ISNULL(tk_set.Is_Tk1_Allow, 0) AS isTk1Allow,
               ISNULL(tk_set.Is_Tk2_Allow, 0) AS isTk2Allow,
               ISNULL(tk_set.Is_Tk3_Allow, 0) AS isTk3Allow,
               ISNULL(tk_set.Is_Tk4_Allow, 0) AS isTk4Allow,
               ISNULL(tk_set.Is_Tk5_Allow, 0) AS isTk5Allow,
               ISNULL(tk_set.Is_Tk6_Allow, 0) AS isTk6Allow,
               ISNULL(tk_set.Is_Tk7_Allow, 0) AS isTk7Allow,
               ISNULL(tk_set.Is_Tk8_Allow, 0) AS isTk8Allow,
               ISNULL(tk_set.Is_Tk9_Allow, 0) AS isTk9Allow,
               ISNULL(tk_set.Is_Tk10_Allow, 0) AS isTk10Allow,
               ISNULL(tk_set.Is_Tk1_Req, 0) AS isTk1Req,
               ISNULL(tk_set.Is_Tk2_Req, 0) AS isTk2Req,
               ISNULL(tk_set.Is_Tk3_Req, 0) AS isTk3Req,
               ISNULL(tk_set.Is_Tk4_Req, 0) AS isTk4Req,
               ISNULL(tk_set.Is_Tk5_Req, 0) AS isTk5Req,
               ISNULL(tk_set.Is_Tk6_Req, 0) AS isTk6Req,
               ISNULL(tk_set.Is_Tk7_Req, 0) AS isTk7Req,
               ISNULL(tk_set.Is_Tk8_Req, 0) AS isTk8Req,
               ISNULL(tk_set.Is_Tk9_Req, 0) AS isTk9Req,
               ISNULL(tk_set.Is_Tk10_Req, 0) AS isTk10Req
        FROM CapsPay.Cl_Project proj
            JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = proj.Client_Id
                   AND cl.Is_Deleted = 0
            JOIN CapsPay.Su_Tracking_Key_Set tk_set
                ON tk_set.Tracking_Key_Set_Id = ISNULL(proj.Tracking_Key_Set_Id, cl.Tracking_Key_Set_Id)
                   AND tk_set.Is_Deleted = 0
        WHERE proj.Project_Id = @P_Project_Id
              AND proj.Is_Deleted = 0;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;

GO

