SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_update_show_id] @p_project_id BIGINT , @p_project_show_id BIGINT 
AS sproc:
BEGIN 
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

   DECLARE @SWV_error INT
   DECLARE @SWV_error_msg NVARCHAR(4000)
   BEGIN  TRANSACTION T1 -- The COMMIT TRANSACTION request has no corresponding BEGIN TRANSACTION.

   -- EXEC usp_update_show_id 4562,8546
   BEGIN TRY
      INSERT INTO CapsPay.cl_project_show(project_id, project_show_id) VALUES(@p_project_id, @p_project_show_id)
	END TRY
BEGIN CATCH
      SET @SWV_error = ERROR_NUMBER()
      SET @SWV_error_msg = ERROR_MESSAGE()
      RAISERROR('Error Code: %d. %s',16,1,@SWV_error,@SWV_error_msg)
   END CATCH
   COMMIT TRANSACTION T1 -- The COMMIT TRANSACTION request has no corresponding BEGIN TRANSACTION.
   
END






GO
