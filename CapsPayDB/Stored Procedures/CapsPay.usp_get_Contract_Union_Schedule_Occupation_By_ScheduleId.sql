SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_Contract_Union_Schedule_Occupation_By_ScheduleId
@P_Contract_Union_Schedule_Id INT,
@P_Occupation_Code VARCHAR(50)

AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    		SELECT DISTINCT
		        hso.occ_code AS occupationCode ,
		        hso.description AS description ,
		        hso.schedule_occupation_id AS contractUnionScheduleOccupationId
		 FROM   capspay.hg_schedule_occupation hso WITH (NOLOCK) 
		        INNER JOIN capspay.hg_schedule s  WITH (NOLOCK) ON hso.schedule_id = s.schedule_id
		                                    AND s.is_deleted = 0
		        LEFT OUTER JOIN capspay.hg_scale_rate hsr WITH (NOLOCK)  ON hso.schedule_occupation_id = hsr.schedule_occupation_id
		                                            AND hsr.is_deleted = 0
		                                            AND hso.is_deleted = 0
		                                            AND hso.is_active = 1
		        LEFT OUTER JOIN ( SELECT    dr.schedule_occupation_id ,
		                                    MAX(effective_date) AS effective_date
		                          FROM      capspay.hg_scale_rate dr WITH (NOLOCK) 
		                                    INNER JOIN capspay.hg_schedule_occupation drso  WITH (NOLOCK) ON dr.schedule_occupation_id = drso.schedule_occupation_id
		                                                              AND drso.schedule_id = @P_Contract_Union_Schedule_Id
		                                                              AND drso.is_deleted = 0
		                                                              AND dr.is_deleted = 0
		                          WHERE     dr.effective_date < GETDATE()
		                          GROUP BY  dr.schedule_occupation_id
		                        ) srmax ON srmax.schedule_occupation_id = hso.schedule_occupation_id
		 WHERE  hso.schedule_id =@P_Contract_Union_Schedule_Id
		        AND ( srmax.effective_date IS NULL
		              OR hsr.effective_date = srmax.effective_date
		            )
		        AND hso.is_active = 1
		        AND hso.is_deleted = 0
				AND (@P_Occupation_Code IS NULL
		   			OR hso.occ_code like '%' + @P_Occupation_Code + '%'
			)
		 ORDER BY hso.OCC_CODE ,
		        hso.DESCRIPTION;
END;