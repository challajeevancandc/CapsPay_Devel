CREATE PROCEDURE CapsPay.usp_get_payroll_input_ids_by_tracking_id
    @P_Package_Tracking_Id VARCHAR(250),
    @P_Batch_Id            BIGINT
AS
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SET NOCOUNT ON;
    BEGIN
        BEGIN TRY

            DROP TABLE IF EXISTS #tmp;
            CREATE TABLE #tmp
                (
                    Payroll_Input_Id          BIGINT,
                    Package_Tracking_Id       VARCHAR(250),
                    Child_Package_Tracking_Id VARCHAR(250),
                    Payroll_Input_Type        VARCHAR(100),
                    Payroll_Input_Source      VARCHAR(50),
                    Payroll_Input             VARCHAR(MAX)
                );

            IF (@P_Package_Tracking_Id IS NOT NULL)
                BEGIN
                    INSERT INTO #tmp
                        (
                            Payroll_Input_Id,
                            Package_Tracking_Id,
                            Child_Package_Tracking_Id,
                            Payroll_Input_Type,
                            Payroll_Input_Source,
                            Payroll_Input
                        )
                                SELECT
                                    pinp.Payroll_Input_Id,
                                    pinp.Package_Tracking_Id,
                                    pinp.Child_Package_Tracking_Id,
                                    pinp.Payroll_Input_Type,
                                    pinp.Payroll_Input_Source,
                                    pinp.Payroll_Input
                                FROM
                                    CapsPay.Payroll_Input pinp
                                WHERE
                                    Package_Tracking_Id = @P_Package_Tracking_Id --'3d63c8ec-2624-422a-06e8-08dd3140388f'
                                    AND pinp.Is_Deleted = 0
                                    AND Is_Processed = 0
                                    AND Is_Errored = 0;
                END;
            ELSE
                BEGIN
                    INSERT INTO #tmp
                        (
                            Payroll_Input_Id,
                            Package_Tracking_Id,
                            Child_Package_Tracking_Id,
                            Payroll_Input_Type,
                            Payroll_Input_Source,
                            Payroll_Input
                        )
                                SELECT
                                        cpinp.Payroll_Input_Id,
                                        cpinp.Package_Tracking_Id,
                                        cpinp.Child_Package_Tracking_Id,
                                        cpinp.Payroll_Input_Type,
                                        cpinp.Payroll_Input_Source,
                                        cpinp.Payroll_Input
                                FROM
                                         CapsPay.Pa_Batch pb
								JOIN CapsPay.Payroll_Input pinp
										ON pinp.Payroll_Input_Id = pb.Payroll_Input_Id
										AND pinp.Is_Deleted = 0
								JOIN CapsPay.Payroll_Input cpinp
										ON cpinp.Package_Tracking_Id = pinp.Package_Tracking_Id
                                WHERE
                                        pb.Batch_Id = @P_Batch_Id
                                        AND cpinp.Is_Deleted = 0
                                        AND cpinp.Is_Processed = 0
                                        AND cpinp.Is_Errored = 0;

                END;

            SELECT  DISTINCT
                    t.Payroll_Input_Id          AS payrollInputId,
                    t.Package_Tracking_Id       AS packageTrackingId,
                    t.Child_Package_Tracking_Id AS childPackageTrackingId,
                    t.Payroll_Input_Type        AS payrollInputType,
                    t.Payroll_Input_Source      AS payrollInputSource,
                    t.Payroll_Input             payrollInput,
                    cl.Eor_Id                   AS eorId,
                    emp.ssn                     AS ssn,
                    NULL                        AS lastName,
                    NULL                        AS firstName,
                    emp.fullName                AS fullName,
                    NULL                        AS eorEmployeeId
            FROM
                    #tmp t
                CROSS APPLY
                    OPENJSON(t.Payroll_Input)
                        WITH
                            (
                                capspayTimecards NVARCHAR(MAX) '$.capspayTimecards' AS JSON
                            )
                CROSS APPLY
                    OPENJSON(capspayTimecards)
                        WITH
                            (
                                capspayTimecardHeader NVARCHAR(MAX) '$.capspayTimecardHeader' AS JSON,
                                clientId INT
                            ) tc
                CROSS APPLY
                    OPENJSON(capspayTimecardHeader)
                        WITH
                            (
                                employee NVARCHAR(MAX) '$.employee' AS JSON
                            )
                CROSS APPLY
                    OPENJSON(employee)
                        WITH
                            (
                                ssn VARCHAR(20) '$.code',
                                fullName VARCHAR(100) '$.name'
                            ) emp
                JOIN
                    CapsPay.Cl_Client cl
                        ON cl.Client_Id = tc.clientId
            WHERE
                    t.Payroll_Input_Type = 'TIMECARD_REVIEW'
            UNION ALL
            SELECT DISTINCT
                   t.Payroll_Input_Id          AS payrollInputId,
                   t.Package_Tracking_Id       AS packageTrackingId,
                   t.Child_Package_Tracking_Id AS childPackageTrackingId,
                   t.Payroll_Input_Type        AS payrollInputType,
                   t.Payroll_Input_Source      AS payrollInputSource,
                   t.Payroll_Input             payrollInput,
                   emp.eorId                   AS eorId,
                   emp.ssn                     AS ssn,
                   emp.lastName                AS lastName,
                   emp.firstName               AS firstName,
                   NULL                        AS fullName,
                   emp.eorEmployeeId           AS eorEmployeeId
            FROM
                   #tmp t
                CROSS APPLY
                   OPENJSON(t.Payroll_Input)
                       WITH
                           (
                               w9FormDto NVARCHAR(MAX) '$.w9FormDto' AS JSON
                           )
                CROSS APPLY
                   OPENJSON(w9FormDto)
                       WITH
                           (
                               eorId TINYINT '$.eorId',
                               ssn VARCHAR(20) '$.ssn',
                               lastName VARCHAR(100) '$.lastName',
                               firstName VARCHAR(100) '$.firstName',
                               eorEmployeeId BIGINT '$.eorEmployeeId'
                           ) emp
            WHERE
                   t.Payroll_Input_Type IN (
                                               'CREATE_W9_EMPLOYEE', 'UPDATE_W9_EMPLOYEE'
                                           )
            UNION ALL
            SELECT DISTINCT
                   t.Payroll_Input_Id          AS payrollInputId,
                   t.Package_Tracking_Id       AS packageTrackingId,
                   t.Child_Package_Tracking_Id AS childPackageTrackingId,
                   t.Payroll_Input_Type        AS payrollInputType,
                   t.Payroll_Input_Source      AS payrollInputSource,
                   t.Payroll_Input             payrollInput,
                   emp.eorId                   AS eorId,
                   emp.ssn                     AS ssn,
                   emp.lastName                AS lastName,
                   emp.firstName               AS firstName,
                   NULL                        AS fullName,
                   emp.eorEmployeeId           AS eorEmployeeId
            FROM
                   #tmp t
                CROSS APPLY
                   OPENJSON(t.Payroll_Input)
                       WITH
                           (
                               i9FormDto NVARCHAR(MAX) '$.i9FormDto' AS JSON
                           )
                CROSS APPLY
                   OPENJSON(i9FormDto)
                       WITH
                           (
                               eorId TINYINT '$.eorId',
                               ssn VARCHAR(20) '$.ssn',
                               lastName VARCHAR(100) '$.lastName',
                               firstName VARCHAR(100) '$.firstName',
                               eorEmployeeId BIGINT '$.eorEmployeeId'
                           ) AS emp
            WHERE
                   t.Payroll_Input_Type IN (
                                               'CREATE_I9_EMPLOYEE', 'UPDATE_I9_EMPLOYEE'
                                           )
            UNION ALL
            SELECT DISTINCT
                   t.Payroll_Input_Id          AS payrollInputId,
                   t.Package_Tracking_Id       AS packageTrackingId,
                   t.Child_Package_Tracking_Id AS childPackageTrackingId,
                   t.Payroll_Input_Type        AS payrollInputType,
                   t.Payroll_Input_Source      AS payrollInputSource,
                   t.Payroll_Input             payrollInput,
                   emp.eorId                   AS eorId,
                   emp.ssn                     AS ssn,
                   emp.lastName                AS lastName,
                   emp.firstName               AS firstName,
                   NULL                        AS fullName,
                   emp.eorEmployeeId           AS eorEmployeeId
            FROM
                   #tmp t
                CROSS APPLY
                   OPENJSON(t.Payroll_Input)
                       WITH
                           (
                               w4FormDto NVARCHAR(MAX) '$.w4FormDto' AS JSON
                           )
                CROSS APPLY
                   OPENJSON(w4FormDto)
                       WITH
                           (
                               eorId TINYINT '$.eorId',
                               ssn VARCHAR(20) '$.ssn',
                               lastName VARCHAR(100) '$.lastName',
                               firstName VARCHAR(100) '$.firstName',
                               eorEmployeeId BIGINT '$.eorEmployeeId'
                           ) AS emp
            WHERE
                   t.Payroll_Input_Type IN (
                                               'CREATE_W4_EMPLOYEE', 'UPDATE_W4_EMPLOYEE'
                                           )
            UNION ALL
            SELECT
                    t.Payroll_Input_Id                                                        AS payrollInputId,
                    t.Package_Tracking_Id                                                     AS packageTrackingId,
                    t.Child_Package_Tracking_Id                                               AS childPackageTrackingId,
                    t.Payroll_Input_Type                                                      AS payrollInputType,
                    t.Payroll_Input_Source                                                    AS payrollInputSource,
                    t.Payroll_Input                                                           payrollInput,
                    cl.Eor_Id                                                                 AS eorId,
                    IIF(ISNULL(emp.ssn, '') = '', ISNULL(emp.fedId, ''), ISNULL(emp.ssn, '')) AS ssn,
                    emp.lastName                                                              AS lastName,
                    emp.firstName                                                             AS firstName,
                    NULL                                                                      AS fullName,
                    NULL                                                                      AS eorEmployeeId
            FROM
                    #tmp t
                CROSS APPLY
                    OPENJSON(t.Payroll_Input)
                        WITH
                            (
                                ddFormDto NVARCHAR(MAX) '$.ddFormDto' AS JSON,
                                packageTrackingDetailsDto NVARCHAR(MAX) '$.packageTrackingDetailsDto' AS JSON
                            )
                CROSS APPLY
                    OPENJSON(packageTrackingDetailsDto)
                        WITH
                            (
                                clientId INT '$.clientId'
                            ) AS cli
                JOIN
                    CapsPay.Cl_Client cl
                        ON cl.Client_Id = cli.clientId
                CROSS APPLY
                    OPENJSON(ddFormDto)
                        WITH
                            (
                                eorId TINYINT '$.eorId',
                                ssn VARCHAR(20) '$.ssn',
                                lastName VARCHAR(100) '$.lastName',
                                firstName VARCHAR(100) '$.firstName',
                                fedId VARCHAR(10) '$.fedId'
                            )         AS emp
            WHERE
                    t.Payroll_Input_Type = 'DD_BY_FORM'
            ORDER BY
                emp.ssn,
                firstName,
                lastName;
        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;
    END;