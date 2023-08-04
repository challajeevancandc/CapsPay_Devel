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
               tks.Set_Name AS setName,
               tks.Tk1_Name AS tk1Name,
               tks.Tk2_Name AS tk2Name,
               tks.Tk3_Name AS tk3Name,
               tks.Tk4_Name AS tk4Name,
               tks.Tk5_Name AS tk5Name,
               tks.Tk6_Name AS tk6Name,
               tks.Tk7_Name AS tk7Name,
               tks.Tk8_Name AS tk8Name,
               tks.Tk9_Name AS tk9Name,
               tks.Tk10_Name AS tk10Name,
               tks.Is_Tk1_Allow AS isTk1Allow,
               tks.Is_Tk2_Allow AS isTk2Allow,
               tks.Is_Tk3_Allow AS isTk3Allow,
               tks.Is_Tk4_Allow AS isTk4Allow,
               tks.Is_Tk5_Allow AS isTk5Allow,
               tks.Is_Tk6_Allow AS isTk6Allow,
               tks.Is_Tk7_Allow AS isTk7Allow,
               tks.Is_Tk8_Allow AS isTk8Allow,
               tks.Is_Tk9_Allow AS isTk9Allow,
               tks.Is_Tk10_Allow AS isTk10Allow,
               tks.Is_Tk1_Req AS isTk1Req,
               tks.Is_Tk2_Req AS isTk2Req,
               tks.Is_Tk3_Req AS isTk3Req,
               tks.Is_Tk4_Req AS isTk4Req,
               tks.Is_Tk5_Req AS isTk5Req,
               tks.Is_Tk6_Req AS isTk6Req,
               tks.Is_Tk7_Req AS isTk7Req,
               tks.Is_Tk8_Req AS isTk8Req,
               tks.Is_Tk9_Req AS isTk9Req,
               tks.Is_Tk10_Req AS isTk10Req
        FROM CapsPay.Cl_Project proj
            JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = proj.Client_Id
                   AND cl.Is_Deleted = 0
            JOIN CapsPay.Su_Tracking_Key_Set tks
                ON tks.Tracking_Key_Set_Id = ISNULL(proj.Tracking_Key_Set_Id, cl.Tracking_Key_Set_Id)
                   AND tks.Is_Deleted = 0
        WHERE proj.Project_Id = @P_Project_Id
              AND proj.Is_Deleted = 0
        ORDER BY projectId;

    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;

GO

