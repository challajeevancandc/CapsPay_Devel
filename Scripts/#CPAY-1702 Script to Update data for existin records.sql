DROP TABLE IF EXISTS #tmp;
CREATE TABLE #tmp
    (
        id                 INT IDENTITY(1, 1),
        Payroll_Input_Type VARCHAR(50),
        Payroll_Input_Id   BIGINT
    );

INSERT INTO #tmp
    (
        Payroll_Input_Type,
        Payroll_Input_Id
    )
            SELECT DISTINCT
                   pinp.Payroll_Input_Type,
                   pinp.Payroll_Input_Id
            FROM
                   CapsPay.Payroll_Input pinp
            WHERE
                   pinp.Payroll_Input IS NOT NULL
                   AND
                       (
                           pinp.Payroll_Input LIKE '%project%'
                           OR pinp.Payroll_Input LIKE '%client%'
                           OR pinp.Payroll_Input LIKE '%batch%'
                           OR pinp.Payroll_Input LIKE '%ssn%'
                       )
                   AND pinp.Payroll_Input_Source = 'IPCP';

DROP TABLE IF EXISTS #details;
CREATE TABLE #details
    (
        Payroll_Input_Id       BIGINT,
        Client_Id              INT,
        Project_Id             INT,
        Batch_Id               BIGINT,
        ssn                    VARCHAR(20),
        Eor_Employee_Id        INT,
        Eor_Employee_Master_Id INT
    );

DECLARE
    @i                 INT = 1,
    @count             INT = 0,
    @json              NVARCHAR(MAX),
    @payrroll_input_id BIGINT;



SET @count =
    (
        SELECT
            COUNT(*)
        FROM
            #tmp
    );

WHILE (@i <= @count)
    BEGIN
        SELECT
                @json              = pinp.Payroll_Input,
                @payrroll_input_id = pinp.Payroll_Input_Id
        FROM
                #tmp                  t
            JOIN
                CapsPay.Payroll_Input pinp
                    ON pinp.Payroll_Input_Id = t.Payroll_Input_Id
        WHERE
                t.id = @i;

        INSERT INTO #details
            (
                Payroll_Input_Id,
                Client_Id,
                Project_Id,
                Batch_Id,
                ssn,
                Eor_Employee_Id,
                Eor_Employee_Master_Id
            )
                    SELECT
                        @payrroll_input_id AS Payroll_Input_Id,
                        clp.clientId       AS Client_Id,
                        clp.projectId      AS Project_Id,
                        capspayTrackingId  AS Batch_Id,
                        NULL,
                        NULL,
                        NULL
                    FROM
                        OPENJSON(@json)
                            WITH
                                (
                                    packageTrackingDetailsDto NVARCHAR(MAX) '$.packageTrackingDetailsDto' AS JSON
                                )
                        CROSS APPLY
                        OPENJSON(packageTrackingDetailsDto)
                            WITH
                                (
                                    clientId INT '$.clientId',
                                    projectId INT '$.projectId',
                                    capspayTrackingId VARCHAR(250) '$.capspayTrackingId'
                                ) AS clp;

        INSERT INTO #details
            (
                Payroll_Input_Id,
                Client_Id,
                Project_Id,
                Batch_Id,
                ssn,
                Eor_Employee_Id,
                Eor_Employee_Master_Id
            )
                    SELECT
                        @payrroll_input_id,
                        NULL,
                        NULL,
                        NULL,
                        NULL,
                        NULL,
                        NULL
                    WHERE
                        NOT EXISTS
                        (
                            SELECT
                                1
                            FROM
                                #details
                            WHERE
                                Payroll_Input_Id = @payrroll_input_id
                        );
        WITH i9
        AS (   SELECT
                   @payrroll_input_id     AS Payroll_Input_Id,
                   i9.ssn                 AS SSN,
                   i9.eorEmployeeId       AS Eor_Employee_Id,
                   i9.eorEmployeeMasterId AS Eor_Employee_Master_Id
               FROM
                   OPENJSON(@json)
                       WITH
                           (
                               i9FormDto NVARCHAR(MAX) '$.i9FormDto' AS JSON
                           )
                   CROSS APPLY
                   OPENJSON(i9FormDto)
                       WITH
                           (
                               ssn VARCHAR(20) '$.ssn',
                               eorEmployeeId INT '$.eorEmployeeId',
                               eorEmployeeMasterId INT '$.eorEmployeeMasterId'
                           ) AS i9)
        UPDATE
                t
        SET
                t.ssn = i9.SSN,
                t.Eor_Employee_Id = i9.Eor_Employee_Id,
                t.Eor_Employee_Master_Id = i9.Eor_Employee_Master_Id
        FROM
                #details t
            JOIN
                i9
                    ON i9.Payroll_Input_Id = t.Payroll_Input_Id;
        WITH w4
        AS (   SELECT
                   @payrroll_input_id     AS Payroll_Input_Id,
                   i9.ssn                 AS SSN,
                   i9.eorEmployeeId       AS Eor_Employee_Id,
                   i9.eorEmployeeMasterId AS Eor_Employee_Master_Id
               FROM
                   OPENJSON(@json)
                       WITH
                           (
                               w4FormDto NVARCHAR(MAX) '$.w4FormDto' AS JSON
                           )
                   CROSS APPLY
                   OPENJSON(w4FormDto)
                       WITH
                           (
                               ssn VARCHAR(20) '$.ssn',
                               eorEmployeeId INT '$.eorEmployeeId',
                               eorEmployeeMasterId INT '$.eorEmployeeMasterId'
                           ) AS i9)
        UPDATE
                t
        SET
                t.ssn = ISNULL(t.ssn, i9.SSN),
                t.Eor_Employee_Id = ISNULL(t.Eor_Employee_Id, i9.Eor_Employee_Id),
                t.Eor_Employee_Master_Id = ISNULL(t.Eor_Employee_Master_Id, i9.Eor_Employee_Master_Id)
        FROM
                #details t
            JOIN
                w4       AS i9
                    ON i9.Payroll_Input_Id = t.Payroll_Input_Id;
        WITH w9
        AS (   SELECT
                   @payrroll_input_id     AS Payroll_Input_Id,
                   i9.ssn                 AS SSN,
                   i9.eorEmployeeId       AS Eor_Employee_Id,
                   i9.eorEmployeeMasterId AS Eor_Employee_Master_Id
               FROM
                   OPENJSON(@json)
                       WITH
                           (
                               w9FormDto NVARCHAR(MAX) '$.w9FormDto' AS JSON
                           )
                   CROSS APPLY
                   OPENJSON(w9FormDto)
                       WITH
                           (
                               ssn VARCHAR(20) '$.ssn',
                               eorEmployeeId INT '$.eorEmployeeId',
                               eorEmployeeMasterId INT '$.eorEmployeeMasterId'
                           ) AS i9)
        UPDATE
                t
        SET
                t.ssn = ISNULL(t.ssn, i9.SSN),
                t.Eor_Employee_Id = ISNULL(t.Eor_Employee_Id, i9.Eor_Employee_Id),
                t.Eor_Employee_Master_Id = ISNULL(t.Eor_Employee_Master_Id, i9.Eor_Employee_Master_Id)
        FROM
                #details t
            JOIN
                w9       AS i9
                    ON i9.Payroll_Input_Id = t.Payroll_Input_Id;
        WITH dd
        AS (   SELECT
                   @payrroll_input_id     AS Payroll_Input_Id,
                   i9.ssn                 AS SSN,
                   i9.eorEmployeeId       AS Eor_Employee_Id,
                   i9.eorEmployeeMasterId AS Eor_Employee_Master_Id
               FROM
                   OPENJSON(@json)
                       WITH
                           (
                               ddFormDto NVARCHAR(MAX) '$.ddFormDto' AS JSON
                           )
                   CROSS APPLY
                   OPENJSON(ddFormDto)
                       WITH
                           (
                               ssn VARCHAR(20) '$.ssn',
                               eorEmployeeId INT '$.eorEmployeeId',
                               eorEmployeeMasterId INT '$.eorEmployeeMasterId'
                           ) AS i9)
        UPDATE
                t
        SET
                t.ssn = ISNULL(t.ssn, i9.SSN),
                t.Eor_Employee_Id = ISNULL(t.Eor_Employee_Id, i9.Eor_Employee_Id),
                t.Eor_Employee_Master_Id = ISNULL(t.Eor_Employee_Master_Id, i9.Eor_Employee_Master_Id)
        FROM
                #details t
            JOIN
                dd       AS i9
                    ON i9.Payroll_Input_Id = t.Payroll_Input_Id;
        WITH batchstatus
        AS (   SELECT
                   @payrroll_input_id AS Payroll_Input_Id,
                   batchId            AS Batch_Id
               FROM
                   OPENJSON(@json)
                       WITH
                           (
                               batchId BIGINT '$.batchId'
                           ))
        UPDATE
                t
        SET
                t.Batch_Id = ISNULL(t.Batch_Id, i9.Batch_Id)
        FROM
                #details    t
            JOIN
                batchstatus AS i9
                    ON i9.Payroll_Input_Id = t.Payroll_Input_Id;


        SET @i = @i + 1;
    END;

UPDATE
        t
SET
        t.Project_Id = proj.Project_Id,
        t.Client_Id = proj.Client_Id
FROM
        #details           t
    JOIN
        CapsPay.Pa_Batch   pb
            ON pb.Batch_Id = t.Batch_Id
    JOIN
        CapsPay.Cl_Project proj
            ON proj.Project_Id = pb.Project_Id
WHERE
        (
            t.Client_Id IS NULL
            OR t.Project_Id IS NULL
        );


UPDATE
        t
SET
        t.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
FROM
        #details                       t
    JOIN
        CapsPay.Eo_Eor_Employee_Master empm
            ON empm.SSN = t.ssn
WHERE
        t.Eor_Employee_Master_Id IS NULL;

UPDATE
        pinp
SET
        pinp.Client_Id = d.Client_Id,
        pinp.Project_Id = d.Project_Id,
        pinp.Batch_Id = d.Batch_Id,
        pinp.SSN = d.ssn,
        pinp.Eor_Employee_Master_Id = d.Eor_Employee_Master_Id,
        pinp.Eor_Employee_Id = d.Eor_Employee_Id
FROM
        #details              d
    JOIN
        CapsPay.Payroll_Input pinp
            ON pinp.Payroll_Input_Id = d.Payroll_Input_Id;