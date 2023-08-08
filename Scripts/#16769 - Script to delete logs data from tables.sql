SET NOCOUNT ON;
SET TRAN ISOLATION LEVEL READ UNCOMMITTED;
DECLARE @i INT = 0;
DECLARE @rowcount INT = 0;
DECLARE @apilog INT = 0;
DECLARE @gtninvoicelog INT = 0;
DECLARE @schedulerrrorlog INT = 0;
DECLARE @schedulecheckstublog INT = 0;
DECLARE @apierrorlog INT = 0;
DECLARE @schedulejoblog INT = 0;
DECLARE @rpsubmitreportaudit INT = 0;
DECLARE @rpreportaudit INT = 0;
DECLARE @EndDate DATETIME = DATEADD(HOUR, 1, GETDATE());
WHILE (GETDATE() <= @EndDate)
BEGIN
    BEGIN TRY
        BEGIN TRAN API_Log;
        DROP TABLE IF EXISTS #apilog;
        SELECT TOP 10000
               API_Log_Id
        INTO #apilog
        FROM CapsPay.API_Log WITH (NOLOCK)
        WHERE Created_On < DATEADD(MONTH, -1, GETDATE())
        ORDER BY API_Log_Id;
        SET @rowcount = @rowcount + ISNULL(
                                    (
                                        SELECT COUNT(*)FROM #apilog
                                    ),
                                    0
                                          );
        DELETE FROM CapsPay.API_Log
        WHERE API_Log_Id IN
              (
                  SELECT * FROM #apilog
              );
        SET @apilog = @apilog + ISNULL((@@ROWCOUNT), 0);
        COMMIT TRAN API_Log;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN API_Log;
        THROW;
    END CATCH;

    --- CapsPay.Pr_Gtn_Invoice_Log---
    BEGIN TRY
        BEGIN TRAN Pr_Gtn_Invoice_Log;
        DROP TABLE IF EXISTS #prgtninvoicelog;
        SELECT TOP 10000
               Gtn_Invoice_Log_Id
        INTO #prgtninvoicelog
        FROM CapsPay.Pr_Gtn_Invoice_Log WITH (NOLOCK)
        WHERE Process_Start_Time < DATEADD(MONTH, -1, GETDATE())
        ORDER BY Gtn_Invoice_Log_Id;
        SET @rowcount = @rowcount + ISNULL(
                                    (
                                        SELECT COUNT(*)FROM #prgtninvoicelog
                                    ),
                                    0
                                          );
        DELETE FROM CapsPay.Pr_Gtn_Invoice_Log
        WHERE Gtn_Invoice_Log_Id IN
              (
                  SELECT * FROM #prgtninvoicelog
              );
        SET @gtninvoicelog = @gtninvoicelog + ISNULL((@@ROWCOUNT), 0);
        COMMIT TRAN Pr_Gtn_Invoice_Log;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN Pr_Gtn_Invoice_Log;
        THROW;
    END CATCH;

    --- CapsPay.Schedule_Error_Log---
    BEGIN TRY
        BEGIN TRAN Schedule_Error_Log;
        DROP TABLE IF EXISTS #schedulerrrorlog;
        SELECT TOP 10000
               Schedule_Error_Log_Id
        INTO #schedulerrrorlog
        FROM CapsPay.Schedule_Error_Log WITH (NOLOCK)
        WHERE Created_On < DATEADD(MONTH, -1, GETDATE())
        ORDER BY Schedule_Error_Log_Id;
        SET @rowcount = @rowcount + ISNULL(
                                    (
                                        SELECT COUNT(*)FROM #schedulerrrorlog
                                    ),
                                    0
                                          );
        DELETE FROM CapsPay.Schedule_Error_Log
        WHERE Schedule_Error_Log_Id IN
              (
                  SELECT * FROM #schedulerrrorlog
              );
        SET @schedulerrrorlog = @schedulerrrorlog + ISNULL((@@ROWCOUNT), 0);
        COMMIT TRAN Schedule_Error_Log;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN Schedule_Error_Log;
        THROW;
    END CATCH;

    --- CapsPay.API_Error_Log---
    BEGIN TRY
        BEGIN TRAN API_Error_Log;
        DROP TABLE IF EXISTS #apierrorlog;
        SELECT TOP 10000
               API_Error_Log_Id
        INTO #apierrorlog
        FROM CapsPay.API_Error_Log WITH (NOLOCK)
        WHERE Created_On < DATEADD(MONTH, -1, GETDATE())
        ORDER BY API_Error_Log_Id;
        SET @rowcount = @rowcount + ISNULL(
                                    (
                                        SELECT COUNT(*)FROM #apierrorlog
                                    ),
                                    0
                                          );
        DELETE FROM CapsPay.API_Error_Log
        WHERE API_Error_Log_Id IN
              (
                  SELECT * FROM #apierrorlog
              );
        SET @apierrorlog = @apierrorlog + ISNULL((@@ROWCOUNT), 0);
        COMMIT TRAN API_Error_Log;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN API_Error_Log;
        THROW;
    END CATCH;

    --- CapsPay.Schedule_Job_Log---
    BEGIN TRY
        BEGIN TRAN Schedule_Job_Log;
        DROP TABLE IF EXISTS #schedulejoblog;
        SELECT TOP 10000
               Schedule_Job_Log_Id
        INTO #schedulejoblog
        FROM CapsPay.Schedule_Job_Log WITH (NOLOCK)
        WHERE Creation_Time < DATEADD(MONTH, -1, GETDATE())
        ORDER BY Schedule_Job_Log_Id ASC;
        SET @rowcount = @rowcount + ISNULL(
                                    (
                                        SELECT COUNT(*)FROM #schedulejoblog
                                    ),
                                    0
                                          );
        DELETE FROM CapsPay.Schedule_Job_Log
        WHERE Schedule_Job_Log_Id IN
              (
                  SELECT * FROM #schedulejoblog
              );
        SET @schedulejoblog = @schedulejoblog + ISNULL((@@ROWCOUNT), 0);
        COMMIT TRAN Schedule_Job_Log;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN Schedule_Job_Log;
        THROW;
    END CATCH;

    --- CapsPay.Schedule_Checkstub_Log---
    BEGIN TRY
        BEGIN TRAN Schedule_Checkstub_Log;
        DROP TABLE IF EXISTS #schedulecheckstublog;
        SELECT TOP 10000
               Audit_Id
        INTO #schedulecheckstublog
        FROM CapsPay.Schedule_Checkstub_Log WITH (NOLOCK)
        WHERE Updated_On < DATEADD(MONTH, -1, GETDATE())
        ORDER BY Audit_Id;
        SET @rowcount = @rowcount + ISNULL(
                                    (
                                        SELECT COUNT(*)FROM #schedulecheckstublog
                                    ),
                                    0
                                          );
        DELETE FROM CapsPay.Schedule_Checkstub_Log
        WHERE Audit_Id IN
              (
                  SELECT * FROM #schedulecheckstublog
              );
        SET @schedulecheckstublog = @schedulecheckstublog + ISNULL((@@ROWCOUNT), 0);
        COMMIT TRAN Schedule_Checkstub_Log;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN Schedule_Checkstub_Log;
        THROW;
    END CATCH;

    --- CapsPay.Rp_Submit_Report_Audit---
    BEGIN TRY
        BEGIN TRAN Rp_Submit_Report_Audit;
        DROP TABLE IF EXISTS #rpsubmitreportaudit;
        SELECT TOP 10000
               Report_Audit_Id
        INTO #rpsubmitreportaudit
        FROM CapsPay.Rp_Submit_Report_Audit WITH (NOLOCK)
        WHERE Created_On < DATEADD(MONTH, -3, GETDATE())
        ORDER BY Report_Audit_Id;
        SET @rowcount = @rowcount + ISNULL(
                                    (
                                        SELECT COUNT(*)FROM #rpsubmitreportaudit
                                    ),
                                    0
                                          );
        DELETE FROM CapsPay.Rp_Submit_Report_Audit
        WHERE Report_Audit_Id IN
              (
                  SELECT * FROM #rpsubmitreportaudit
              );
        SET @rpsubmitreportaudit = @rpsubmitreportaudit + ISNULL((@@ROWCOUNT), 0);
        COMMIT TRAN Rp_Submit_Report_Audit;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN Rp_Submit_Report_Audit;
        THROW;
    END CATCH;

    --- CapsPay.Rp_Report_Audit---
    BEGIN TRY
        BEGIN TRAN Rp_Report_Audit;
        DROP TABLE IF EXISTS #rpreportaudit;
        SELECT TOP 10000
               Report_Audit_Id
        INTO #rpreportaudit
        FROM CapsPay.Rp_Report_Audit WITH (NOLOCK)
        WHERE Created_On < DATEADD(MONTH, -3, GETDATE())
        ORDER BY Report_Audit_Id;
        SET @rowcount = @rowcount + ISNULL(
                                    (
                                        SELECT COUNT(*)FROM #rpreportaudit
                                    ),
                                    0
                                          );
        DELETE FROM CapsPay.Rp_Report_Audit
        WHERE Report_Audit_Id IN
              (
                  SELECT * FROM #rpreportaudit
              );
        SET @rpreportaudit = @rpreportaudit + ISNULL((@@ROWCOUNT), 0);
        COMMIT TRAN Rp_Report_Audit;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN Rp_Report_Audit;
        THROW;
    END CATCH;

    DROP TABLE IF EXISTS #apilog;
    DROP TABLE IF EXISTS #prgtninvoicelog;
    DROP TABLE IF EXISTS #schedulecheckstublog;
    DROP TABLE IF EXISTS #scheduleschedulerrrorlog;
    DROP TABLE IF EXISTS #apierrorlog;
    DROP TABLE IF EXISTS #schedulejoblog;
    DROP TABLE IF EXISTS #rpsubmitreportaudit;
    DROP TABLE IF EXISTS #rpreportaudit;

    SET @i = @i + 1;

END;
PRINT 'number of iterations run ' + CONVERT(VARCHAR(10), @i);
PRINT 'total rows deleted ' + CONVERT(VARCHAR(100), @rowcount);
PRINT 'apilog rows deleted ' + CONVERT(VARCHAR(100), @apilog);
PRINT 'gtninvoicelog rows deleted ' + CONVERT(VARCHAR(100), @gtninvoicelog);
PRINT 'schedulecheckstublog log rows deleted ' + CONVERT(VARCHAR(100), @schedulecheckstublog);
PRINT 'schedulerrrorlog log rows deleted ' + CONVERT(VARCHAR(100), @schedulerrrorlog);
PRINT 'apierrorlog  rows deleted ' + CONVERT(VARCHAR(100), @apierrorlog);
PRINT 'schedulejoblog  rows deleted ' + CONVERT(VARCHAR(100), @schedulejoblog);
PRINT 'rpsubmitreportaudit log rows deleted ' + CONVERT(VARCHAR(100), @rpsubmitreportaudit);
PRINT 'rpreportaudit log rows deleted ' + CONVERT(VARCHAR(100), @rpreportaudit);