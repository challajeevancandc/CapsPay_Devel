SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_project_location_union_occupation_list_by_project_id]
(@P_Project_Id INT)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


    --DECLARE @count INT;  
    --  DECLARE @i INT = 1;
    --  DECLARE @j INT = 1;
    DECLARE @projectlistlocationdetails NVARCHAR(MAX) = N'';
    DECLARE @projectlist NVARCHAR(MAX) = N'';


    DROP TABLE IF EXISTS #projectId;
    CREATE TABLE #projectId
    (
        id INT IDENTITY(1, 1),
        projectId BIGINT,
        projectName VARCHAR(45)
    );

    INSERT INTO #projectId
    (
        projectId,
        projectName
    )
    SELECT DISTINCT
           Project_Id,
           Proj_Name
    FROM CapsPay.Cl_Project
    WHERE Is_Deleted = 0
          AND Project_Id = @P_Project_Id;

    DROP TABLE IF EXISTS #projectlocationName;
    CREATE TABLE #projectlocationName
    (
        projectLocationId INT,
        locationCode VARCHAR(15),
        locationName VARCHAR(45),
        locationId SMALLINT,
        projectId INT,
        address1 VARCHAR(50),
        city VARCHAR(50),
        state VARCHAR(15),
        country VARCHAR(25),
        zip VARCHAR(10),
        geocode VARCHAR(40),
        municipalitycode VARCHAR(10),
        schoolDistrictCode VARCHAR(10),
        transitDistrictCode VARCHAR(10),
        deleted BIT,
        updateCount INT,
        userId VARCHAR(20),
        updateDatetime DATETIME,
        batchUse BIGINT
    );

    BEGIN
        INSERT INTO #projectlocationName
        (
            projectLocationId,
            locationCode,
            locationName,
            locationId,
            projectId,
            address1,
            city,
            state,
            country,
            zip,
            geocode,
            municipalitycode,
            schoolDistrictCode,
            transitDistrictCode,
            deleted,
            updateCount,
            userId,
            updateDatetime,
            batchUse
        )
        EXEC CapsPay.usp_get_project_location_list @P_Project_Location_Id = NULL, -- int
                                                   @P_Project_Id = @P_Project_Id, -- int
                                                   @P_Is_External_User = NULL;    -- bit
    END;
    --   SELECT @count = COUNT(*)
    --   FROM #projectId;
    --SELECT @count

    --WHILE (@i <= @count)
    BEGIN
        SET @projectlistlocationdetails =
        (
            SELECT DISTINCT
                   proj.projectId,
                   proj.projectName,
                   (
                       SELECT DISTINCT
                              proj_name.projectLocationId,
                              proj_name.locationCode,
                              proj_name.locationName,
                              proj_name.locationId,
                              proj_name.address1,
                              proj_name.city,
                              proj_name.state,
                              proj_name.country,
                              proj_name.zip,
                              proj_name.geocode,
                              proj_name.municipalitycode,
                              proj_name.schoolDistrictCode,
                              proj_name.transitDistrictCode,
                              proj_name.deleted,
                              proj_name.updateCount,
                              proj_name.userId,
                              proj_name.updateDatetime,
                              proj_name.batchUse
                       FROM #projectlocationName proj_name
                       WHERE proj_name.projectId = proj.projectId
                       FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER
                   ) AS projectlocation
            FROM #projectId proj
                JOIN #projectlocationName proj_name
                    ON proj_name.projectId = proj.projectId
            --WHERE proj.id = @i
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        );
    END;
    SELECT @projectlistlocationdetails
        = CONCAT(
                    '"projectdetails" : ',
                    --REPLACE(
                    REPLACE(
                               REPLACE(
                                          REPLACE(
                                                     REPLACE(REPLACE(@projectlistlocationdetails, '\', ''), '"{"', '{"'),
                                                     '"}"',
                                                     '"}'
                                                 ),
                                          '}"},"',
                                          '}},"'
                                      ),
                               '}"}',
                               '}}'
                           )
                );

    SELECT @projectlist = CONCAT(@projectlist, @projectlistlocationdetails);
    SET @projectlistlocationdetails = N'';
    --SET @i = @i + 1;
    SELECT CONCAT('{"listofallunionsandoccprojectwise": [{', @projectlist, '}], }');
END;


