DROP PROCEDURE Capspay.[usp_get_security_user_list]

Go

CREATE PROCEDURE Capspay.usp_get_security_user_list (@P_Is_Show_Client_User BIT,
                                                     @P_Filter              VARCHAR(250),
                                                     @P_Order_By            VARCHAR(100),
                                                     @P_Offset              INT,
                                                     @P_Pagelimit           INT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      DECLARE @Sql NVARCHAR(4000)

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results

      SELECT          T1.security_user_id AS Securityuserid,
                      T1.user_id AS Userid,
                      T1.last_name AS Lastname,
                      T1.first_name AS Firstname,
                      T1.email AS Email,
                      COALESCE(T1.office_id, 0) AS Officeid,
                      COALESCE(T1.client_id, 0) AS Clientid,
                      COALESCE(Cl.client_name, '') AS Clientname,
                      T1.is_active AS Isactive,
                      COALESCE(T1.project_id, 0) AS Projectid,
                      COALESCE(Proj.proj_name, '') AS Projectname,
                      T1.is_supervisor_flag AS Issupervisorflag,
                      T1.supervisor_user_key AS Supervisoruserkey,
                      T1.is_client_coordinator AS Isclientcoordinator,
                      T1.is_deleted AS Deleted,
                      T1.update_count AS Updatecount,
                      T2.user_id AS Updateduserid,
                      T1.updated_on AS Updatedatetime,
                      T1.is_enforce_password_expire AS Isenforcepasswordexpire,
                      NULL AS Offset_rec_count,
                      '01-details' AS Detail_type
      INTO            #tmp_pre_results
      FROM            Capspay.Sys_Security_User t1
      LEFT OUTER JOIN Capspay.Cl_Client cl ON Cl.client_id = T1.client_id
      LEFT OUTER JOIN Capspay.Cl_Project proj ON Proj.project_id = T1.project_id
      LEFT OUTER JOIN Capspay.Sys_Security_User t2 ON T2.security_user_id = T1.updated_by
      WHERE           T1.is_deleted = 0
                      AND ((@P_Is_Show_Client_User = 0)
                            OR (COALESCE(T1.client_id, 0) > 0))

      SELECT TOP 0 *
      INTO   #tmp_results
      FROM   #tmp_pre_results

      ALTER TABLE #tmp_results
        ADD id INT IDENTITY

      SET @Sql='Insert INTO #tmp_results SELECT * FROM   #tmp_pre_results ORDER BY '
               + isnull(@P_Order_By, 'Userid') + ' Offset '
               + CONVERT(VARCHAR, @P_Offset)
               + ' Rows FETCH Next '
               + CONVERT(VARCHAR, @P_Pagelimit)
               + ' Rows Only'

      EXECUTE sp_executesql
        @Sql

      INSERT INTO #tmp_results
      SELECT '' AS Securityuserid,
             0 AS Userid,
             '' AS Lastname,
             '' AS Firstname,
             '' AS Email,
             0 AS Officeid,
             0 AS Clientid,
             '' AS Clientname,
             0 AS Isactive,
             0 AS Projectid,
             '' AS Projectname,
             0 AS Issupervisorflag,
             0 AS Supervisoruserkey,
             0 AS Isclientcoordinator,
             0 AS Deleted,
             0 AS Updatecount,
             0 AS Updateduserid,
             NULL AS Updatedatetime,
             0 AS Isenforcepasswordexpire,
             COUNT(*) AS Offset_rec_count,
             '02-Totals' AS Detail_type
      FROM   #tmp_pre_results

      SELECT *
      FROM   #tmp_results
      ORDER  BY
        id

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results
  END

Go 
