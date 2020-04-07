SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_security_user_list] (@P_Is_Show_Client_User BIT,
                                                         @P_Filter              VARCHAR(250),
                                                         @P_Order_By            VARCHAR(100),
                                                         @P_Offset              INT,
                                                         @P_Pagelimit           INT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      DECLARE @Sql NVARCHAR(4000);

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      SELECT          t1.security_user_id AS securityUserId,
                      t1.user_id AS userId,
                      t1.last_name AS lastName,
                      t1.first_name AS firstName,
                      t1.email AS email,
                      COALESCE(t1.office_id, 0) AS officeId,
                      COALESCE(t1.client_id, 0) AS clientId,
                      COALESCE(Cl.client_name, '') AS clientName,
                      t1.is_active AS isActive,
                      COALESCE(t1.project_id, 0) AS projectId,
                      COALESCE(Proj.proj_name, '') AS projectName,
                      t1.is_supervisor_flag AS isSupervisorFlag,
                      t1.supervisor_user_key AS supervisorUserKey,
                      t1.is_client_coordinator AS isClientCoordinator,
                      t1.is_deleted AS deleted,
                      COALESCE(t1.update_count, 0) AS updateCount,
                      t2.user_id AS updatedUserId,
                      t1.updated_on AS updateDatetime,
                      t1.is_enforce_password_expire AS isEnforcePasswordExpire,
                      t1.updated_by AS updateUser,
                      NULL AS totalCount,
                      '01-details' AS detailType
      INTO            #tmp_pre_results
      FROM            Capspay.Sys_Security_User t1
      LEFT OUTER JOIN Capspay.Cl_Client cl ON Cl.client_id = t1.client_id
      LEFT OUTER JOIN Capspay.Cl_Project proj ON Proj.project_id = t1.project_id
      LEFT OUTER JOIN Capspay.Sys_Security_User t2 ON T2.security_user_id = t1.updated_by
      WHERE           t1.is_deleted = 0
                      AND ((@P_Is_Show_Client_User = 0)
                            OR (COALESCE(t1.client_id, 0) > 0));

      SELECT TOP 0 *
      INTO   #tmp_results
      FROM   #tmp_pre_results;

      ALTER TABLE #tmp_results
        ADD id INT IDENTITY;

      --Results Insert
      SET @Sql = 'Insert INTO #tmp_results SELECT * FROM   #tmp_pre_results WHERE 1 = 1'
                 + @P_Filter + ' ORDER BY '
                 + isnull(@P_Order_By, 'userId') + ' Offset '
                 + CONVERT(VARCHAR, @P_Offset)
                 + ' Rows FETCH Next '
                 + CONVERT(VARCHAR, @P_Pagelimit)
                 + ' Rows Only';

      EXECUTE sp_executesql
        @Sql;

      --Total Records Insert
      SET @Sql = 'INSERT INTO #tmp_results SELECT '''' AS securityUserId, 0 AS userId,'''' AS lastName,'''' AS firstName,'''' AS email,0 AS officeId,0 AS clientId,'''' AS clientName,0 AS isActive,0 AS projectId,'''' AS projectName,
	   0 AS isSupervisorFlag,0 AS Supervisoruserkey,0 AS isClientCoordinator,0 AS deleted,0 AS updateCount,0 AS updatedUserId,NULL AS updateDatetime,0 AS isEnforcePasswordExpire, '''' AS updateUser, COUNT(*) AS totalCount,
	   ''02-Totals'' AS Detail_type FROM   #tmp_pre_results WHERE 1 = 1'
                 + @P_Filter;

      EXECUTE sp_executesql
        @Sql;

      SELECT *
      FROM   #tmp_results
      ORDER  BY
        id;

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;
  END;

GO
