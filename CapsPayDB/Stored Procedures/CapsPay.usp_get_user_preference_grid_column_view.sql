SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO 

CREATE PROCEDURE [CapsPay].[usp_get_user_preference_grid_column_view]
 (@P_Eor_Id BIGINT, @P_Is_Default BIT, @P_Update_User NVARCHAR(50), @P_Page_View_Type NVARCHAR(50) )
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
	  ;WITH latest_record_timestamp
AS (   SELECT
           pv.Updated_By   AS updateUser,
           pv.Eor_Id      AS eorId,
           MAX(Updated_On) AS latest_updated_on
       FROM
           CapsPay.User_Preference_Page_View pv
       WHERE
           pv.Eor_Id = @P_Eor_Id
           AND pv.Is_Default = @P_Is_Default
           AND pv.Updated_By = @P_Update_User
           AND pv.Page_View_Type = @P_Page_View_Type
           AND pv.Is_Deleted = 0
       GROUP BY
           pv.Updated_By,
           pv.Eor_Id)
SELECT
        pv.User_Preference_Page_View_Id AS userPreferencePageViewId,
        pv.Eor_Id                       AS eorId,
        pv.Updated_By                   AS updateUser,
        pv.Is_Default                   AS isDefault,
        pv.View_Name                    AS viewName,
        pv.Page_View_Type               AS pageViewType,
        pv.Page_View_Columns            AS pageViewColumns,
        pv.Update_Count                 AS updateCount
FROM
        latest_record_timestamp           lrt
    JOIN
        CapsPay.User_Preference_Page_View pv
            ON pv.Eor_Id = lrt.eorId
               AND lrt.updateUser = pv.Updated_By
               AND lrt.latest_updated_on = pv.Updated_On;
     
  END

GO 

