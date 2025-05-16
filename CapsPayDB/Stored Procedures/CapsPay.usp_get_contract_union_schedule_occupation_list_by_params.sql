SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_contract_union_schedule_occupation_list_by_params
(
    @P_Schedule_Code VARCHAR(20),
    @P_Project_Id INT,
    @P_Location_Code VARCHAR(20),
    @P_Zip_Code VARCHAR(20),
    @P_Eor_Employee_Id INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF(@P_Zip_Code LIKE '%-%')
	BEGIN
	SET @P_Zip_Code = LEFT(@P_Zip_Code,5)
	END


    DECLARE @home_zip_code VARCHAR(20);
    DECLARE @location_Id INT = 0;
    IF (@P_Zip_Code IS NULL AND @P_Eor_Employee_Id IS NOT NULL)
        SELECT @home_zip_code = LEFT(Zip,5)
        FROM CapsPay.Eo_Eor_Employee_Address
        WHERE Is_Deleted = 0
              AND Addr_Type = 'P'
              AND Eor_Employee_Id = @P_Eor_Employee_Id
			  AND Country='US'
        ORDER BY Effective_Date DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY;
    IF (@home_zip_code IS NOT NULL)
        SET @P_Zip_Code = @home_zip_code;

    SELECT @location_Id = Location_Id
    FROM CapsPay.Cl_Project_Location
    WHERE Is_Deleted = 0
          AND Project_Id = @P_Project_Id
          AND LEFT(Zip,5) = @P_Zip_Code
    ORDER BY Updated_On DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY;


    IF (@location_Id IS NULL)
    BEGIN
        SELECT @location_Id = Location_Id
        FROM CapsPay.Su_Location
        WHERE Is_Deleted = 0
              AND Loc_Code = @P_Location_Code;
    END;

    BEGIN TRY
        BEGIN
            SELECT DISTINCT
                   occ.Schedule_Occupation_Id AS occupationScheduleId,
                   occ.Occ_Code AS occupationCode,
                   occ.Description AS occupationDescription,
                   sc.Schedule_Id AS scheduleId,
                   sc.Schedule_Code AS scheduleCode,
                   sc.Description AS scheduleDescription,
                   un.union_local_id AS unionLocalId,
                   uni.Union_Id AS unionId,
                   uni.Description AS unionDescription,
                   cont.Contract_Id AS contractId,
                   cont.Contract_Name AS contractName,
                   cont.Description AS contractDescription
            FROM CapsPay.Hg_Schedule_Occupation occ
                JOIN CapsPay.Hg_Schedule sc
                    ON sc.Schedule_Id = occ.Schedule_Id
                       AND sc.Is_Deleted = 0
                JOIN CapsPay.Hg_Union_Contract un
                    ON un.Union_Contract_Id = sc.Union_Contract_Id
                       AND un.Is_Deleted = 0
                JOIN CapsPay.Ax_Union_Local uni
                    ON uni.Union_Local_Id = un.Union_Local_Id
                       AND uni.Is_Deleted = 0
                JOIN CapsPay.Hg_Contract cont
                    ON cont.Contract_Id = un.Contract_Id
                       AND cont.Is_Active = 1
                       AND cont.Is_Deleted = 0
            WHERE occ.Is_Deleted = 0
                  AND occ.Is_Active = 1
                  AND occ.Occ_Code = @P_Schedule_Code
                  AND
                  (
                      EXISTS
            (
                SELECT 1
                FROM CapsPay.Cl_Project proj
                    JOIN CapsPay.Cl_Client_Contract clcont
                        ON clcont.Client_Id = proj.Client_Id
                           AND clcont.Is_Deleted = 0
                    JOIN CapsPay.Cl_Client cl
                        ON cl.Client_Id = clcont.Client_Id
                           AND cl.Is_Deleted = 0
                WHERE proj.Project_Id = @P_Project_Id
                      AND proj.Is_Deleted = 0
                      AND cont.Contract_Id = clcont.Contract_Id
                      AND proj.Is_Active = 1
                      AND cl.Is_Active = 1
            )
                      OR EXISTS
            (
                SELECT 1
                FROM CapsPay.Cl_Project_Contract projcont
                    JOIN CapsPay.Cl_Project proj
                        ON proj.Project_Id = projcont.Project_Id
                           AND proj.Is_Deleted = 0
                    JOIN CapsPay.Cl_Client cl
                        ON cl.Client_Id = proj.Client_Id
                           AND cl.Is_Deleted = 0
                WHERE proj.Project_Id = @P_Project_Id
                      AND projcont.Is_Deleted = 0
                      AND cont.Contract_Id = projcont.Contract_Id
                      AND proj.Is_Active = 1
                      AND cl.Is_Active = 1
            )
                  )
                  AND EXISTS
            (
                SELECT 1
                FROM CapsPay.Hg_Contract_Work_Location wc
                WHERE wc.Contract_Id = cont.Contract_Id
                      AND Is_Deleted = 0
                      AND
                      (
                          ISNULL(@location_Id, '') = ''
                          OR wc.Location_Id = @location_Id
                      )
            );
        END;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000);
        DECLARE @ErrorSeverity INT;
        DECLARE @ErrorState INT;
        SET @ErrorMessage
            = CONCAT(
                        'Error occured in procedure ',
                        ISNULL(ERROR_PROCEDURE(), 'no sproc'),
                        ' at line number ',
                        ISNULL(ERROR_NUMBER(), '0'),
                        ' and error message is ',
                        ERROR_MESSAGE()
                    );
        SET @ErrorSeverity = ERROR_SEVERITY();
        SET @ErrorState = ERROR_STATE();
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH;
END;