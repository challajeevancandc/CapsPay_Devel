DROP TABLE IF EXISTS #payrollinput;
CREATE TABLE #payrollinput
    (
        id                 INT IDENTITY(1, 1),
        Payroll_Input_Id   BIGINT,
        Payroll_Input      VARCHAR(MAX),
        Payroll_Input_Sent VARCHAR(MAX),
        Payroll_Input_Type VARCHAR(200)
    );


INSERT INTO #payrollinput
    (
        Payroll_Input_Id,
        Payroll_Input,
        Payroll_Input_Type,
        Payroll_Input_Sent
    )
            SELECT
                pinp.Payroll_Input_Id,
                pinp.Payroll_Input,
                pinp.Payroll_Input_Type,
                Payroll_Input_Sent
            FROM
                CapsPay.Payroll_Input pinp
            WHERE
                (
                    pinp.Payroll_Input_Type LIKE '%Projectlocation%'
                    OR pinp.Payroll_Input_Type IN (
                                                      'CreateProject', 'UpdateProject'
                                                  )
                )
                AND pinp.Payroll_Input_Source = 'capspayone'
                AND pinp.Is_Deleted = 0;

DROP TABLE IF EXISTS #results;
CREATE TABLE #results
    (
        clientId       INT,
        projectId      INT,
        projectName    VARCHAR(500),
        source         VARCHAR(100),
        updateUser     INT,
        isExternalUser INT,
        locationId     INT,
        address1       VARCHAR(200),
        city           VARCHAR(200),
        state          VARCHAR(200),
        zip            VARCHAR(50),
        country        VARCHAR(100),
        deleted        INT,
        isSuccess      INT
    );

DECLARE @i INT = 1;
DECLARE @count INT =
            (
                SELECT
                    COUNT(*)
                FROM
                    #payrollinput
            );
DECLARE @json NVARCHAR(MAX);
DECLARE @resjson NVARCHAR(MAX);
DECLARE @payrollinputtype VARCHAR(200);

WHILE (@i <= @count)
    BEGIN
        SELECT
            @json             = Payroll_Input,
            @resjson          = Payroll_Input_Sent,
            @payrollinputtype = Payroll_Input_Type
        FROM
            #payrollinput
        WHERE
            id = @i;

        IF (@payrollinputtype LIKE '%Projectlocation%')
            BEGIN
                INSERT INTO #results
                    (
                        projectId,
                        source,
                        updateUser,
                        isExternalUser,
                        locationId,
                        address1,
                        city,
                        state,
                        zip,
                        country,
                        deleted
                    )
                            SELECT
                                projectId,
                                source,
                                updateUser,
                                isExternalUser,
                                locationId,
                                address1,
                                city,
                                state,
                                zip,
                                country,
                                deleted
                            FROM
                                OPENJSON(@json)
                                    WITH
                                        (
                                            projectId INT '$.projectId',
                                            source VARCHAR(200) '$.source',
                                            updateUser INT '$.updateUser',
                                            isExternalUser INT '$.isExternalUser',
                                            locationList NVARCHAR(MAX) '$.locationList' AS JSON
                                        )
                                CROSS APPLY
                                OPENJSON(locationList)
                                    WITH
                                        (
                                            locationId INT '$.locationId',
                                            address1 VARCHAR(200) '$.address1',
                                            city VARCHAR(200) '$.city',
                                            state VARCHAR(200) '$.state',
                                            zip VARCHAR(50) '$.zip',
                                            country VARCHAR(50) '$.country',
                                            deleted INT '$.deleted'
                                        );
            END;

        IF (@payrollinputtype = 'UpdateProject')
            BEGIN
                INSERT INTO #results
                    (
                        clientId,
                        projectId,
                        projectName,
                        source,
                        updateUser,
                        isExternalUser,
                        locationId,
                        address1,
                        city,
                        state,
                        zip,
                        country,
                        deleted
                    )
                            SELECT
                                clientId,
                                projectId,
                                projectName,
                                source,
                                updateUser,
                                isExternalUser,
                                locationId,
                                address1,
                                city,
                                state,
                                zip,
                                country,
                                deleted
                            FROM
                                OPENJSON(@json)
                                    WITH
                                        (
                                            clientId INT '$.clientId',
                                            projectId INT '$.projectId',
                                            projectName VARCHAR(500) '$.projectName',
                                            source VARCHAR(200) '$.source',
                                            updateUser INT '$.updateUser',
                                            isExternalUser INT '$.isExternalUser',
                                            locationList NVARCHAR(MAX) '$.projectLocationList' AS JSON
                                        )
                                CROSS APPLY
                                OPENJSON(locationList)
                                    WITH
                                        (
                                            locationId INT '$.locationId',
                                            address1 VARCHAR(200) '$.address1',
                                            city VARCHAR(200) '$.city',
                                            state VARCHAR(200) '$.state',
                                            zip VARCHAR(50) '$.zip',
                                            country VARCHAR(50) '$.country',
                                            deleted INT '$.deleted'
                                        );
            END;

        IF (@payrollinputtype = 'createProject')
            BEGIN
                INSERT INTO #results
                    (
                        projectId,
                        isSuccess,
                        locationId,
                        address1,
                        city,
                        state,
                        zip,
                        country
                    )
                        SELECT
                            projectId,
                            isSuccess,
                            locationId,
                            address1,
                            city,
                            state,
                            zip,
                            country
                        FROM
                            OPENJSON(@resjson)
                                WITH
                                        (
                                            projectId INT '$.projectId',
                                            isSuccess INT '$.isSuccess',
                                            locationList NVARCHAR(MAX) '$.projectLocationResponseList' AS JSON
                                        )
                            CROSS APPLY
                                OPENJSON(locationList)
                                    WITH
                                        (
                                            locationId INT '$.locationId',
                                            address1 VARCHAR(200) '$.address1',
                                            city VARCHAR(200) '$.city',
                                            state VARCHAR(200) '$.state',
                                            zip VARCHAR(50) '$.zip',
                                            country VARCHAR(50) '$.country'
                                        );
            END;
        SET @i = @i + 1;
    END;

DROP TABLE IF EXISTS #projectLocationIds;
CREATE TABLE #projectLocationIds
    (
        Project_Location_Id   BIGINT
    );


    INSERT INTO #projectLocationIds
    (
        Project_Location_Id
    )
  

SELECT
       
        projloc.Project_Location_Id
FROM
        #results                    r
    JOIN
        CapsPay.Cl_Project_Location projloc
            ON r.projectId = projloc.Project_Id
               AND projloc.Is_Deleted = 0
    JOIN
        CapsPay.Cl_Project          proj
            ON proj.Project_Id = projloc.Project_Id
    JOIN
        CapsPay.Cl_Client           cl
            ON cl.Client_Id = proj.Client_Id
WHERE
        r.deleted = 0
UNION ALL
SELECT
        projloc.Project_Location_Id
FROM
        #results                    r
    JOIN
        CapsPay.Cl_Client           cl
            ON r.clientId = cl.Client_Id
               AND cl.Is_Deleted = 0
    JOIN
        CapsPay.Cl_Project          proj
            ON proj.Client_Id = cl.Client_Id
               AND proj.Is_Deleted = 0
               AND r.projectName = proj.Proj_Name
    JOIN
        CapsPay.Cl_Project_Location projloc
            ON proj.Project_Id = projloc.Project_Id
               AND projloc.Is_Deleted = 0
               
WHERE
        r.deleted = 0
        AND r.projectId IS NULL
UNION ALL
SELECT
        projloc.Project_Location_Id
FROM
        #results                    r
    JOIN
        CapsPay.Cl_Project_Location projloc
            ON r.projectId = projloc.Project_Id
               AND projloc.Is_Deleted = 0
               

UPDATE pl SET pl.Source = 'CapsPayOne' 
FROM CapsPay.Cl_project_location pl
JOIN #projectLocationIds pli ON pl.Project_Location_Id = pli.Project_Location_Id
