SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_Get_Schedule_Occupations]
(
      @clientId        INT
    , @projectId       INT
    , @unionId         VARCHAR(50)  
    , @locationId      INT
    , @contractType    VARCHAR(50)
    , @isHRCSchedules  BIT
)
AS
BEGIN
    SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    SELECT DISTINCT
           so.Occ_Code              AS occupationCode,
           so.Description           AS description,
           s.Is_Hide_Drive_Time     AS isHideDriveTime,
           s.Is_Hide_Unpaid_Travel  AS isHideUnpaidTravel,
           s.Is_Exempt_Ind          AS isExemptIndicator,
           hmp.Is_111_MP_Approved    AS is111MpApproved
    FROM CapsPay.Hg_Schedule_Occupation so WITH (NOLOCK)
         INNER JOIN CapsPay.Hg_Schedule s WITH (NOLOCK)
                ON so.Schedule_Id = s.Schedule_Id
               AND s.Is_Deleted = 0
         INNER JOIN CapsPay.Hg_Union_Contract uc WITH (NOLOCK)
                ON s.Union_Contract_Id = uc.Union_Contract_Id
               AND uc.Is_Deleted = 0
         INNER JOIN CapsPay.Ax_Union_Local ul WITH (NOLOCK)
                ON uc.Union_Local_Id = ul.Union_Local_Id
               AND ul.Is_Deleted = 0
         INNER JOIN CapsPay.Hg_Contract c WITH (NOLOCK)
                ON c.Contract_Id = uc.Contract_Id
               AND c.Is_Deleted = 0
               AND c.is_active = 1
         INNER JOIN CapsPay.Hg_Contract_Work_Location cwl WITH (NOLOCK)
                ON cwl.Contract_Id = c.Contract_Id
               AND cwl.Is_Deleted = 0
         LEFT OUTER JOIN CapsPay.Cl_Client_Contract cc WITH (NOLOCK)
                ON cc.Contract_Id = c.Contract_Id
               AND cc.Is_Deleted = 0
               AND cc.Client_Id = @clientId
         LEFT OUTER JOIN CapsPay.Cl_Project_Contract prc WITH (NOLOCK)
                ON prc.Contract_Id = c.Contract_Id
               AND prc.Is_Deleted = 0
               AND prc.Project_Id = @projectId
         INNER JOIN CapsPay.Hg_Contract_Type cont_type WITH (NOLOCK)
                ON cont_type.Contract_Type_Id = c.Contract_Type_Id
         INNER JOIN CapsPay.Tc_Timecard_Type tc_type WITH (NOLOCK)
                ON tc_type.Timecard_Type_Id = s.Timecard_Type_Id
		 LEFT JOIN (
    SELECT
        Contract_Id,
        MAX(CAST(Is_111_MP_Approved AS INT)) AS Is_111_MP_Approved
    FROM CapsPay.Hg_Meal_Penalty_Assignment
    WHERE Is_Deleted = 0
    GROUP BY Contract_Id
) hmp
ON hmp.Contract_Id = c.Contract_Id
    WHERE ul.Union_Id = @unionId
      AND cwl.Location_Id = @locationId
      AND cont_type.Contract_Type = @contractType
      AND so.Is_Deleted = 0
      AND so.Is_Active = 1
      AND (cc.Contract_Id IS NOT NULL OR prc.Contract_Id IS NOT NULL)
      AND (tc_type.Timecard_Type <> 'HRC' OR @isHRCSchedules = 1)
    ORDER BY so.Description;

END;
GO
