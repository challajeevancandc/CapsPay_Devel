SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
 
CREATE PROCEDURE CapsPay.usp_get_client_coord_details
@P_Client_Id  VARCHAR(max)
 
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DROP TABLE IF EXISTS #tmp_client_id;
    CREATE TABLE #tmp_client_id
        (
            Client_Id INT
        );
    DECLARE @sql NVARCHAR(MAX);
    SET @sql = 'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');
    EXEC sp_executesql
        @sql;


    SELECT
            usr.Security_User_Id AS securityUserId,
            cl.Client_Name       AS clientName,
            cl.Client_Id         AS clientId
    FROM
            #tmp_client_id                 tcl
        JOIN
            CapsPay.Cl_Client_Coordinators clco WITH (NOLOCK)
                ON clco.Client_Id = tcl.Client_Id
                   AND clco.Is_Deleted = 0
        JOIN
            CapsPay.Cl_Client              cl WITH (NOLOCK)
                ON cl.Client_Id = clco.Client_Id
                   AND cl.Is_Deleted = 0
        JOIN
            CapsPay.Sys_Security_User      usr WITH (NOLOCK)
                ON usr.Security_User_Id = clco.Coordinator_User_Id
                   AND usr.Is_Deleted = 0
                   AND cl.Is_Active = 1
                   AND usr.Is_Active = 1;
    
END;
