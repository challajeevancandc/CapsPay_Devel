SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_copy_report_group] @P_Report_Group_Id_Old SMALLINT,
                                                   @P_Report_Group_Id_New SMALLINT,
                                                   @P_User_Id             INT
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      BEGIN Try
          IF @P_Report_Group_Id_Old IS NULL
              OR @P_Report_Group_Id_New IS NULL
            RETURN;

          BEGIN TRANSACTION

          SET @P_Report_Group_Id_Old = @P_Report_Group_Id_Old
          SET @P_Report_Group_Id_New = @P_Report_Group_Id_New
          SET @P_User_Id = @P_User_Id

          INSERT INTO Capspay.Rp_Report_Group_Detail
                      (report_group_id,
                       report_id,
                       report_order,
                       is_break_cost_code,
                       is_edit_copies,
                       invoice_copies,
                       is_batch_copies,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by)
          SELECT @P_Report_Group_Id_New AS idReport_group,
                 report_id,
                 report_order,
                 is_break_cost_code,
                 is_edit_copies,
                 invoice_copies,
                 is_batch_copies,
                 0 AS Is_Deleted,
                 0 AS Update_Count,
                 GETDATE() AS Updated_On,
                 @P_User_Id AS Updated_By
          FROM   Capspay.Rp_Report_Group_Detail
          WHERE  report_group_id = @P_Report_Group_Id_Old
                 AND is_deleted = 0

          COMMIT;
      END Try

      BEGIN Catch
          ROLLBACK;
      END Catch
  END

GO
