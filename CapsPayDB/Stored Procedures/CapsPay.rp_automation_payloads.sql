SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.rp_automation_payloads
    (
        @P_Client_Id         VARCHAR(MAX),
        @P_Project_Id        VARCHAR(MAX),
        @P_Batch_Id_From     BIGINT,
        @P_Batch_Id_To       BIGINT,
        @P_SSN_From          VARCHAR(10),
        @P_SSN_To            VARCHAR(10),
        @P_Created_Date_From DATE,
        @P_Created_Date_To   DATE,
        @P_Is_Show_Full_SSN  BIT,
        @P_Payload_Type      TINYINT,
        @P_Report_Format     VARCHAR(10),
        @P_User_Id           INT,
        @P_Eor_Id            TINYINT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        BEGIN TRY

            SET @P_Report_Format = ISNULL(@P_Report_Format, 'XLSX');

            DECLARE @Sql NVARCHAR(MAX);

            IF @P_Batch_Id_To IS NULL
                SET @P_Batch_Id_To = @P_Batch_Id_From;

            IF @P_SSN_To IS NULL
                SET @P_SSN_To = @P_SSN_From;

            IF @P_Created_Date_To IS NULL
                SET @P_Created_Date_To = @P_Created_Date_From;

            IF (
                   @P_Batch_Id_From IS NULL
                   AND @P_Project_Id IS NULL
                   AND @P_Created_Date_From IS NULL
               )
                BEGIN
                    RAISERROR(
                                 'Either Batch id or "Project and Created Date" is mandatory, Please select required parameters and rerun the report.',
                                 16, 1
                             );
                END;

            IF (@P_Payload_Type IS NULL)
                BEGIN
                    RAISERROR('Payload Type is mandatory, Please select and Proceed to run the report.', 16, 1);
                END;

            IF DATEDIFF(DAY, @P_Created_Date_From, GETDATE()) > 90
                BEGIN
                    RAISERROR(
                                 'Date range should not be more than last 3 months, Please change the parameters and Proceed to run the report.',
                                 16, 1
                             );
                END;

            DROP TABLE IF EXISTS #tmp_client_id;
            CREATE TABLE #tmp_client_id
                (
                    client_id INT
                );

            SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

            EXEC sp_executesql
                @Sql;

            DROP TABLE IF EXISTS #tmp_project_id;
            CREATE TABLE #tmp_project_id
                (
                    project_id INT
                );

            SET @Sql = N'INSERT INTO #tmp_project_id Select ' + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ');

            EXEC sp_executesql
                @Sql;

            DROP TABLE IF EXISTS #tmp;
            IF @P_Payload_Type != 5
                BEGIN


                    SELECT
                        Payroll_Input_Id
                    INTO
                        #tmp
                    FROM
                        CapsPay.Payroll_Input pinp
                    WHERE
                        (
                            @P_Client_Id IS NULL
                            OR (pinp.Client_Id IN
                                    (
                                        SELECT
                                            *
                                        FROM
                                            #tmp_client_id
                                    )
                               )
                        )
                        AND
                            (
                                @P_Project_Id IS NULL
                                OR (pinp.Project_Id IN
                                        (
                                            SELECT
                                                *
                                            FROM
                                                #tmp_project_id
                                        )
                                   )
                            )
                        AND
                            (
                                @P_Batch_Id_From IS NULL
                                OR Batch_Id
                        BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To
                            )
                        AND
                            (
                                @P_SSN_From IS NULL
                                OR SSN
                        BETWEEN @P_SSN_From AND @P_SSN_To
                            )
                        AND
                            (
                                @P_Created_Date_From IS NULL
                                OR pinp.Created_On
                        BETWEEN @P_Created_Date_From AND @P_Created_Date_To
                            )
                        AND pinp.Payroll_Input_Type LIKE (CASE
                                                              WHEN @P_Payload_Type = 1
                                                                  THEN
                                                                  '%i9%'
                                                              WHEN @P_Payload_Type = 2
                                                                  THEN
                                                                  '%w4%'
                                                              WHEN @P_Payload_Type = 3
                                                                  THEN
                                                                  '%w9%'
                                                              WHEN @P_Payload_Type = 4
                                                                  THEN
                                                                  '%DD_By_Form%'
                                                          END
                                                         )
                        AND pinp.Payroll_Input_Type IN (
                                                           'UPDATE_I9_EMPLOYEE', 'updateBatchStatus',
                                                           'CREATE_I9_EMPLOYEE', 'UPDATE_W4_EMPLOYEE',
                                                           'UPDATE_W9_EMPLOYEE', 'CREATE_W4_EMPLOYEE', 'DD_BY_FORM',
                                                           'CREATE_W9_EMPLOYEE'
                                                       );

                END;

            DROP TABLE IF EXISTS #tmp1;
            IF @P_Payload_Type = 5
                BEGIN

                    SELECT
                        Payroll_Input_Id
                    INTO
                        #tmp1
                    FROM
                        CapsPay.Payroll_Input pinp
                    WHERE
                        (
                            @P_Client_Id IS NULL
                            OR (pinp.Client_Id IN
                                    (
                                        SELECT
                                            *
                                        FROM
                                            #tmp_client_id
                                    )
                               )
                        )
                        AND
                            (
                                @P_Project_Id IS NULL
                                OR (pinp.Project_Id IN
                                        (
                                            SELECT
                                                *
                                            FROM
                                                #tmp_project_id
                                        )
                                   )
                            )
                        AND
                            (
                                @P_Batch_Id_From IS NULL
                                OR Batch_Id
                        BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To
                            )
                        AND
                            (
                                @P_SSN_From IS NULL
                                OR SSN
                        BETWEEN @P_SSN_From AND @P_SSN_To
                            )
                        AND
                            (
                                @P_Created_Date_From IS NULL
                                OR pinp.Created_On
                        BETWEEN @P_Created_Date_From AND @P_Created_Date_To
                            )
                        AND pinp.Payroll_Input_Type IN (
                                                           'UPDATE_I9_EMPLOYEE', 'updateBatchStatus',
                                                           'CREATE_I9_EMPLOYEE', 'UPDATE_W4_EMPLOYEE',
                                                           'UPDATE_W9_EMPLOYEE', 'CREATE_W4_EMPLOYEE', 'DD_BY_FORM',
                                                           'CREATE_W9_EMPLOYEE'
                                                       );

                END;


            DROP TABLE IF EXISTS #details;

            CREATE TABLE #details
                (
                    id               INT IDENTITY(1, 1),
                    Payroll_Input_Id BIGINT,
                    Payroll_Input    VARCHAR(MAX)
                );


            DROP TABLE IF EXISTS #i9;

            CREATE TABLE #i9
                (
                    eorId                 TINYINT,
                    ssn                   VARCHAR(20),
                    employeeStatus        VARCHAR(5),
                    lastName              VARCHAR(200),
                    firstName             VARCHAR(200),
                    middleInitial         VARCHAR(5),
                    citizenStatus         VARCHAR(5),
                    employeeTypeId        TINYINT,
                    employeeType          VARCHAR(5),
                    nraExpiryDate         DATE,
                    birthDate             DATE,
                    eorHireDate           DATE,
                    email                 VARCHAR(200),
                    phone1                VARCHAR(20),
                    phone2                VARCHAR(20),
                    source                VARCHAR(50),
                    isCompletedI9Received BIT,
                    addressLine1          VARCHAR(200),
                    addressLine2          VARCHAR(200),
                    city                  VARCHAR(200),
                    state                 VARCHAR(10),
                    country               VARCHAR(20),
                    zip                   VARCHAR(10),
                    isReviewRequired      BIT,
                    isSkipped             BIT,
                    isValidSignature      BIT
                );

            DROP TABLE IF EXISTS #w4;

            CREATE TABLE #w4
                (
                    eorId            TINYINT,
                    employeeTypeId   SMALLINT,
                    filingStatus     VARCHAR(5),
                    extraWithholding DECIMAL(16, 2),
                    isMultipleJobs   DECIMAL(16, 2),
                    dependentAmounts DECIMAL(16, 2),
                    otherIncome      DECIMAL(16, 2),
                    deductions       DECIMAL(16, 2),
                    employeeType     VARCHAR(5),
                    isFwtExempt      BIT,
                    exemptExpiry     VARCHAR(5),
                    updateUser       VARCHAR(20),
                    source           VARCHAR(20),
                    ssn              VARCHAR(20),
                    lastName         VARCHAR(200),
                    firstName        VARCHAR(200),
                    middleInitial    VARCHAR(200),
                    addressLine1     VARCHAR(200),
                    city             VARCHAR(20),
                    state            VARCHAR(20),
                    country          VARCHAR(200),
                    zip              VARCHAR(10),
                    isReviewRequired BIT,
                    isSkipped        BIT,
                );


            DROP TABLE IF EXISTS #w9;

            CREATE TABLE #w9
                (
                    eorId             TINYINT,
                    ssn               VARCHAR(20),
                    employeeStatus    VARCHAR(5),
                    lastName          VARCHAR(200),
                    firstName         VARCHAR(200),
                    middleInitial     VARCHAR(200),
                    employeeTypeId    VARCHAR(20),
                    employeeType      VARCHAR(20),
                    corpTypeCombined  VARCHAR(5),
                    updateUser        VARCHAR(20),
                    source            VARCHAR(20),
                    isReviewRequired  BIT,
                    isSkipped         BIT,
                    isValidSignature  BIT,
                    isLOIReceived     BIT,
                    isLOISignature    BIT,
                    isIRSReceived     BIT,
                    is1065TRFReceived BIT,
                    comments          VARCHAR(2000),
                    corpName          VARCHAR(200),
                    fedId             VARCHAR(50),
                    address1          VARCHAR(200),
                    city              VARCHAR(50),
                    state             VARCHAR(50),
                    zip               VARCHAR(50),
                    country           VARCHAR(50)
                );

            DROP TABLE IF EXISTS #dd;

            CREATE TABLE #dd
                (
                    isDirectDepositActive BIT,
                    batchId               BIGINT,
                    ssn                   VARCHAR(20),
                    firstName             VARCHAR(200),
                    middleName            VARCHAR(200),
                    lastName              VARCHAR(200),
                    employeeTypeId        VARCHAR(20),
                    productionCompany     VARCHAR(200),
                    isDDSkipped           BIT,
                    isDDReviewRequired    BIT,
                    updateUser            VARCHAR(20),
                    source                VARCHAR(20),
                    fedId                 VARCHAR(200),
                    corpName              VARCHAR(200)
                );

            IF @P_Payload_Type != 5
                BEGIN
                    INSERT INTO #details
                        (
                            Payroll_Input_Id,
                            Payroll_Input
                        )
                                SELECT  DISTINCT
                                        cpinp.Payroll_Input_Id,
                                        cpinp.Payroll_Input AS childinput
                                FROM
                                        #tmp                  t
                                    JOIN
                                        CapsPay.Payroll_Input pinp
                                            ON pinp.Payroll_Input_Id = t.Payroll_Input_Id
                                    JOIN
                                        CapsPay.Payroll_Input cpinp
                                            ON cpinp.Child_Package_Tracking_Id = pinp.Child_Package_Tracking_Id;

                END;
            IF @P_Payload_Type = 5
                BEGIN

                    INSERT INTO #details
                        (
                            Payroll_Input_Id,
                            Payroll_Input
                        )
                                SELECT  DISTINCT
                                        cpinp.Payroll_Input_Id,
                                        cpinp.Payroll_Input AS childinput
                                FROM
                                        #tmp1                 t
                                    JOIN
                                        CapsPay.Payroll_Input pinp
                                            ON pinp.Payroll_Input_Id = t.Payroll_Input_Id
                                    JOIN
                                        CapsPay.Payroll_Input cpinp
                                            ON cpinp.Child_Package_Tracking_Id = pinp.Child_Package_Tracking_Id;
                END;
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
                        #details
                );


            IF (@P_Payload_Type = 1)
                BEGIN

                    WHILE (@i <= @count)
                        BEGIN




                            SELECT
                                @json              = t.Payroll_Input,
                                @payrroll_input_id = t.Payroll_Input_Id
                            FROM
                                #details t
                            WHERE
                                t.id = @i;



                            INSERT INTO #i9
                                (
                                    eorId,
                                    ssn,
                                    employeeStatus,
                                    lastName,
                                    firstName,
                                    middleInitial,
                                    citizenStatus,
                                    employeeTypeId,
                                    employeeType,
                                    nraExpiryDate,
                                    birthDate,
                                    eorHireDate,
                                    email,
                                    phone1,
                                    phone2,
                                    source,
                                    isCompletedI9Received,
                                    addressLine1,
                                    addressLine2,
                                    city,
                                    state,
                                    country,
                                    zip,
                                    isReviewRequired,
                                    isSkipped,
                                    isValidSignature
                                )
                                        SELECT
                                            eorId,
                                            ssn,
                                            employeeStatus,
                                            lastName,
                                            firstName,
                                            middleInitial,
                                            citizenStatus,
                                            employeeTypeId,
                                            employeeType,
                                            IIF(nraExpiryDate = '1900-01-01', NULL, nraExpiryDate),
                                            birthDate,
                                            eorHireDate,
                                            email,
                                            phone1,
                                            phone2,
                                            source,
                                            isCompletedI9Received,
                                            addressLine1,
                                            addressLine2,
                                            city,
                                            state,
                                            country,
                                            zip,
                                            isReviewRequired,
                                            isSkipped,
                                            isValidSignature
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
                                                        eorId TINYINT '$.eorId',
                                                        ssn VARCHAR(20) '$.ssn',
                                                        employeeStatus VARCHAR(5) '$.employeeStatus',
                                                        lastName VARCHAR(200) '$.lastName',
                                                        firstName VARCHAR(200) '$.firstName',
                                                        middleInitial VARCHAR(5) '$.middleInitial',
                                                        citizenStatus VARCHAR(5) '$.citizenStatus',
                                                        employeeTypeId TINYINT '$.employeeTypeId',
                                                        employeeType VARCHAR(5) '$.employeeType',
                                                        nraExpiryDate DATE '$.nraExpiryDate',
                                                        birthDate DATE '$.birthDate',
                                                        eorHireDate DATE '$.eorHireDate',
                                                        email VARCHAR(200) '$.email',
                                                        phone1 VARCHAR(20) '$.phone1',
                                                        phone2 VARCHAR(20) '$.phone2',
                                                        source VARCHAR(50) '$.source',
                                                        isCompletedI9Received BIT '$.isCompletedI9Received',
                                                        addressLine1 VARCHAR(200) '$.addressLine1',
                                                        addressLine2 VARCHAR(200) '$.addressLine2',
                                                        city VARCHAR(200) '$.city',
                                                        state VARCHAR(10) '$.state',
                                                        country VARCHAR(20) '$.country',
                                                        zip VARCHAR(10) '$.zip',
                                                        isReviewRequired BIT '$.isReviewRequired',
                                                        isSkipped BIT '$.isSkipped',
                                                        isValidSignature BIT '$.isValidSignature'
                                                    ) AS i9;





                            SET @json = NULL;
                            SET @i = @i + 1;

                        END;

                    IF @P_Report_Format = 'CSV'
                        BEGIN
                            SELECT
                                CONCAT(
                                          'Eor ID', ',', 'SSN', ',', 'Employee Status', ',', 'Last Name', ',',
                                          'First Name', ',', 'Middle Initial', ',', 'Citizen Status', ',',
                                          'Employee TypeId', ',', 'Employee Type', ',', 'NRA ExpiryDate', ',',
                                          'Birth Date', ',', 'Eor HireDate', ',', 'Email', ',', 'Phone1', ',',
                                          'Phone2', ',', 'Source', ',', 'Is Completed I9 Received', ',',
                                          'Address Line1', ',', 'Address Line2', ',', 'City', ',', 'State', ',',
                                          'Country', ',', 'Zip', ',', 'Is Review Required', ',', 'Is Skipped', ',',
                                          'Is Valid Signature'
                                      )
                            UNION ALL
                            SELECT
                                CONCAT(
                                          eorId, ',',
                                          IIF(@P_Is_Show_Full_SSN = 1, ssn, CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))),
                                          ',', employeeStatus, ',', lastName, ',', firstName, ',', middleInitial, ',',
                                          citizenStatus, ',', CONVERT(VARCHAR(5), employeeTypeId), ',', employeeType,
                                          ',', CONVERT(VARCHAR(100), nraExpiryDate), ',',
                                          CONVERT(VARCHAR(100), birthDate), ',', CONVERT(VARCHAR(100), eorHireDate),
                                          ',', email, ',', phone1, ',', phone2, ',', source, ',',
                                          CONVERT(VARCHAR(5), isCompletedI9Received), ',', addressLine1, ',',
                                          addressLine2, ',', city, ',', state, ',', country, ',', zip, ',',
                                          CONVERT(VARCHAR(100), isReviewRequired), ',',
                                          CONVERT(VARCHAR(100), isSkipped), ',',
                                          CONVERT(VARCHAR(100), isValidSignature)
                                      )
                            FROM
                                #i9 t;

                        END;
                    ELSE
                        BEGIN

                            SELECT
                                eorId                                                                      AS 'EOR Id',
                                IIF(@P_Is_Show_Full_SSN = 1, ssn, CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))) AS 'SSN',
                                employeeStatus                                                             AS 'Employee Status',
                                lastName                                                                   AS 'Last Name',
                                firstName                                                                  AS 'First Name',
                                middleInitial                                                              AS 'Middle Initial',
                                citizenStatus                                                              AS 'Citizen Status',
                                employeeTypeId                                                             AS 'Employee TypeId',
                                employeeType                                                               AS 'Employee Type',
                                nraExpiryDate                                                              AS 'Nra ExpiryDate',
                                birthDate                                                                  AS 'BirthDate',
                                eorHireDate                                                                AS 'EOR HireDate',
                                email                                                                      AS 'Email',
                                phone1                                                                     AS 'Phone1',
                                phone2                                                                     AS 'Phone2',
                                source                                                                     AS 'Source',
                                isCompletedI9Received                                                      AS 'Is Completed I9 Received',
                                addressLine1                                                               AS 'Address Line1',
                                addressLine2                                                               AS 'Address Line2',
                                city                                                                       AS 'City',
                                state                                                                      AS 'State',
                                country                                                                    AS 'Country',
                                zip                                                                        AS 'Zip',
                                isReviewRequired                                                           AS 'Is Review Required',
                                isSkipped                                                                  AS 'Is Skipped',
                                isValidSignature                                                           AS 'Is Valid Signature'
                            FROM
                                #i9 t;


                        END;

                END;


            ELSE IF (@P_Payload_Type = 2)
                     BEGIN



                         WHILE (@i <= @count)
                             BEGIN

                                 SELECT
                                     @json              = t.Payroll_Input,
                                     @payrroll_input_id = t.Payroll_Input_Id
                                 FROM
                                     #details t
                                 WHERE
                                     t.id = @i;



                                 INSERT INTO #w4
                                     (
                                         eorId,
                                         employeeTypeId,
                                         filingStatus,
                                         extraWithholding,
                                         isMultipleJobs,
                                         dependentAmounts,
                                         otherIncome,
                                         deductions,
                                         employeeType,
                                         isFwtExempt,
                                         exemptExpiry,
                                         updateUser,
                                         source,
                                         ssn,
                                         lastName,
                                         firstName,
                                         middleInitial,
                                         addressLine1,
                                         city,
                                         state,
                                         country,
                                         zip,
                                         isReviewRequired,
                                         isSkipped
                                     )
                                             SELECT
                                                 eorId,
                                                 employeeTypeId,
                                                 filingStatus,
                                                 extraWithholding,
                                                 isMultipleJobs,
                                                 dependentAmounts,
                                                 otherIncome,
                                                 deductions,
                                                 employeeType,
                                                 isFwtExempt,
                                                 exemptExpiry,
                                                 updateUser,
                                                 source,
                                                 ssn,
                                                 lastName,
                                                 firstName,
                                                 middleInitial,
                                                 addressLine1,
                                                 city,
                                                 state,
                                                 country,
                                                 zip,
                                                 isReviewRequired,
                                                 isSkipped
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
                                                             eorId TINYINT '$.eorId',
                                                             employeeTypeId SMALLINT '$.employeeTypeId',
                                                             filingStatus VARCHAR(5) '$.filingStatus',
                                                             extraWithholding DECIMAL(16, 2) '$.extraWithholding',
                                                             isMultipleJobs DECIMAL(16, 2) '$.isMultipleJobs',
                                                             dependentAmounts DECIMAL(16, 2) '$.dependentAmounts',
                                                             otherIncome DECIMAL(16, 2) '$.otherIncome',
                                                             deductions DECIMAL(16, 2) '$.deductions',
                                                             employeeType VARCHAR(5) '$.employeeType',
                                                             isFwtExempt BIT '$.isFwtExempt',
                                                             exemptExpiry VARCHAR(5) '$.exemptExpiry',
                                                             updateUser VARCHAR(20) '$.updateUser',
                                                             source VARCHAR(20) '$.source',
                                                             ssn VARCHAR(20) '$.ssn',
                                                             lastName VARCHAR(200) '$.lastName',
                                                             firstName VARCHAR(200) '$.firstName',
                                                             middleInitial VARCHAR(200) '$.middleInitial',
                                                             addressLine1 VARCHAR(200) '$.addressLine1',
                                                             city VARCHAR(20) '$.city',
                                                             state VARCHAR(20) '$.state',
                                                             country VARCHAR(200) '$.country',
                                                             zip VARCHAR(10) '$.zip',
                                                             isReviewRequired BIT '$.isReviewRequired',
                                                             isSkipped BIT '$.isSkipped'
                                                         ) AS w4;

                                 SET @json = NULL;
                                 SET @i = @i + 1;


                             END;
                         IF @P_Report_Format = 'CSV'
                             BEGIN
                                 SELECT
                                     CONCAT(
                                               'SSN', ',', 'Last Name', ',', 'First Name', ',', 'Middle Initial', ',',
                                               'Address Line1', ',', 'City', ',', 'State', ',', 'Country', ',', 'Zip',
                                               ',', 'Is Review Required', ',', 'Is Skipped', 'Eor ID ', ',',
                                               'Employee TypeId', ',', 'Filing Status', ',', 'Extra Withholding', ',',
                                               'Is Multiple Jobs', ',', 'Dependent Amounts', ',', 'Other Income', ',',
                                               'Deductions', ',', 'Employee Type', ',', 'Is Fwt Exempt', ',',
                                               'Exempt Expiry', ',', 'Update User', ',', 'Source'
                                           )
                                 UNION ALL
                                 SELECT
                                     CONCAT(
                                               IIF(@P_Is_Show_Full_SSN = 1,
                                                   ssn,
                                                   CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))), ',', lastName, ',',
                                               firstName, ',', middleInitial, ',', addressLine1, ',', city, ',', state,
                                               ',', country, ',', zip, ',', CONVERT(VARCHAR(5), isReviewRequired), ',',
                                               CONVERT(VARCHAR(5), isSkipped), ',', CONVERT(VARCHAR(5), eorId), ',',
                                               CONVERT(VARCHAR(5), employeeTypeId), ',', filingStatus, ',',
                                               CONVERT(VARCHAR(100), extraWithholding), ',',
                                               CONVERT(VARCHAR(100), isMultipleJobs), ',',
                                               CONVERT(VARCHAR(100), dependentAmounts), ',',
                                               CONVERT(VARCHAR(100), otherIncome), ',',
                                               CONVERT(VARCHAR(100), deductions), ',', employeeType, '', isFwtExempt,
                                               '', exemptExpiry, ',', updateUser, ',', source
                                           )
                                 FROM
                                     #w4 t;
                             END;
                         ELSE
                             BEGIN
                                 SELECT
                                     IIF(@P_Is_Show_Full_SSN = 1, ssn, CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))) AS 'SSN',
                                     lastName                                                                   AS 'Last Name',
                                     firstName                                                                  AS 'First Name',
                                     middleInitial                                                              'Middle Initial',
                                     addressLine1                                                               'Address Line1',
                                     city                                                                       AS 'City',
                                     state                                                                      AS 'State',
                                     country                                                                    AS 'Country',
                                     zip                                                                        AS 'Zip',
                                     isReviewRequired                                                           AS 'Is Review Required',
                                     isSkipped                                                                  AS 'Is Skipped',
                                     eorId                                                                      AS 'EOR ID',
                                     employeeTypeId                                                             AS 'Employee TypeId',
                                     filingStatus                                                               AS 'Filing Status',
                                     extraWithholding                                                           AS 'Extra Withholding',
                                     isMultipleJobs                                                             AS 'Is Multiple Jobs',
                                     dependentAmounts                                                           AS 'Dependent Amounts',
                                     otherIncome                                                                AS 'Other Income',
                                     deductions                                                                 AS 'Deductions',
                                     employeeType                                                               AS 'Employee Type',
                                     isFwtExempt                                                                AS 'Is Fwt Exempt',
                                     exemptExpiry                                                               AS 'Exempt Expiry',
                                     updateUser                                                                 AS 'Update User',
                                     source                                                                     AS 'Source'
                                 FROM
                                     #w4 t;
                             END;

                     END;
            ELSE IF (@P_Payload_Type = 3)
                     BEGIN


                         WHILE (@i <= @count)
                             BEGIN

                                 SELECT
                                     @json              = t.Payroll_Input,
                                     @payrroll_input_id = t.Payroll_Input_Id
                                 FROM
                                     #details t
                                 WHERE
                                     t.id = @i;



                                 INSERT INTO #w9
                                     (
                                         eorId,
                                         ssn,
                                         employeeStatus,
                                         lastName,
                                         firstName,
                                         middleInitial,
                                         employeeTypeId,
                                         employeeType,
                                         corpTypeCombined,
                                         updateUser,
                                         source,
                                         isReviewRequired,
                                         isSkipped,
                                         isValidSignature,
                                         isLOIReceived,
                                         isLOISignature,
                                         isIRSReceived,
                                         is1065TRFReceived,
                                         comments,
                                         corpName,
                                         fedId,
                                         address1,
                                         city,
                                         state,
                                         zip,
                                         country
                                     )
                                             SELECT
                                                 eorId,
                                                 ssn,
                                                 employeeStatus,
                                                 lastName,
                                                 firstName,
                                                 middleInitial,
                                                 employeeTypeId,
                                                 employeeType,
                                                 corpTypeCombined,
                                                 updateUser,
                                                 source,
                                                 isReviewRequired,
                                                 isSkipped,
                                                 isValidSignature,
                                                 isLOIReceived,
                                                 isLOISignature,
                                                 isIRSReceived,
                                                 is1065TRFReceived,
                                                 comments,
                                                 corpName,
                                                 fedId,
                                                 address1,
                                                 city,
                                                 state,
                                                 zip,
                                                 country
                                             FROM
                                                 OPENJSON(@json)
                                                     WITH
                                                         (
                                                             w9FormDto NVARCHAR(MAX) '$.w9FormDto' AS JSON,
                                                             onboardingEorEmployeeCorporationDto NVARCHAR(MAX) '$.onboardingEorEmployeeCorporationDto' AS JSON
                                                         )
                                                 CROSS APPLY
                                                 OPENJSON(w9FormDto)
                                                     WITH
                                                         (
                                                             eorId TINYINT '$.eorId',
                                                             ssn VARCHAR(20) '$.ssn',
                                                             employeeStatus VARCHAR(5) '$.employeeStatus',
                                                             lastName VARCHAR(200) '$.lastName',
                                                             firstName VARCHAR(200) '$.firstName',
                                                             middleInitial VARCHAR(200) '$.middleInitial',
                                                             employeeTypeId VARCHAR(20) '$.employeeTypeId',
                                                             employeeType VARCHAR(20) '$.employeeType',
                                                             corpTypeCombined VARCHAR(5) '$.corpTypeCombined',
                                                             updateUser VARCHAR(20) '$.updateUser',
                                                             source VARCHAR(20) '$.source',
                                                             isReviewRequired BIT '$.isReviewRequired',
                                                             isSkipped BIT '$.isSkipped',
                                                             isValidSignature BIT '$.isValidSignature',
                                                             isLOIReceived BIT '$.isLOIReceived',
                                                             isLOISignature BIT '$.isLOISignature',
                                                             isIRSReceived BIT '$.isIRSReceived',
                                                             is1065TRFReceived BIT '$.is1065TRFReceived',
                                                             comments VARCHAR(2000) '$.comments'
                                                         )
                                                 CROSS APPLY
                                                 OPENJSON(onboardingEorEmployeeCorporationDto)
                                                     WITH
                                                         (
                                                             corpName VARCHAR(200) '$.corpName',
                                                             fedId VARCHAR(50) '$.fedId',
                                                             address1 VARCHAR(200) '$.address1',
                                                             city VARCHAR(50) '$.city',
                                                             state VARCHAR(50) '$.state',
                                                             zip VARCHAR(50) '$.zip',
                                                             country VARCHAR(50) '$.country'
                                                         ) AS w9;
                                 SET @json = NULL;
                                 SET @i = @i + 1;

                             END;
                         IF @P_Report_Format = 'CSV'
                             BEGIN
                                 SELECT
                                     CONCAT(
                                               'Eor Id', ',', 'SSN', ',', 'Employee Status', ',', 'Last Name', ',',
                                               'First Name', ',', 'Middle Initial', ',', 'Employee TypeId', ',',
                                               'Employee Type', ',', 'CorpType Combined', ',', 'Update User', ',',
                                               'Source', ',', 'Is Review Required', ',', 'Is Skipped', ',',
                                               'Is Valid Signature', ',', 'Is LOI Received', ',', 'Is LOI Signature',
                                               ',', 'Is IRS Received', ',', 'Is 1065TRF Received', ',', 'Comments',
                                               'Corp Name', ',', 'Fed Id', ',', 'Address1', ',', 'City', ',', 'State',
                                               ',', 'Zip', ',', 'Country'
                                           )
                                 UNION ALL
                                 SELECT
                                     CONCAT(
                                               CONVERT(VARCHAR(5), eorId), ',',
                                               IIF(@P_Is_Show_Full_SSN = 1,
                                                   ssn,
                                                   CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))), ',', employeeStatus, ',',
                                               lastName, ',', firstName, ',', middleInitial, ',', employeeTypeId, ',',
                                               employeeType, ',', corpTypeCombined, ',', updateUser, ',', source, ',',
                                               CONVERT(VARCHAR(5), isReviewRequired), ',',
                                               CONVERT(VARCHAR(5), isSkipped), ',',
                                               CONVERT(VARCHAR(5), isValidSignature), ',',
                                               CONVERT(VARCHAR(5), isLOIReceived), ',',
                                               CONVERT(VARCHAR(5), isLOISignature), ',',
                                               CONVERT(VARCHAR(5), isIRSReceived), ',',
                                               CONVERT(VARCHAR(5), is1065TRFReceived), ',', comments, ',', corpName,
                                               ',', fedId, ',', address1, ',', city, ',', state, ',', zip, ',', country
                                           )
                                 FROM
                                     #w9 t;

                             END;
                         ELSE
                             BEGIN
                                 SELECT
                                     eorId                                                                      AS 'EOR',
                                     IIF(@P_Is_Show_Full_SSN = 1, ssn, CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))) AS 'SSN',
                                     employeeStatus                                                             AS 'Employee Status',
                                     lastName                                                                   AS 'Last Name',
                                     firstName                                                                  AS 'First Name',
                                     middleInitial                                                              AS 'Middle Initial',
                                     employeeTypeId                                                             AS 'Employee TypeId',
                                     employeeType                                                               AS 'Employee Type',
                                     corpTypeCombined                                                           AS 'CorpType Combined',
                                     updateUser                                                                 AS 'Update User',
                                     source                                                                     AS 'Source',
                                     isReviewRequired                                                           AS 'IsReviewRequired',
                                     isSkipped                                                                  AS 'Is Skipped',
                                     isValidSignature                                                           'Is Valid Signature',
                                     isLOIReceived                                                              AS 'Is LOI Received',
                                     isLOISignature                                                             AS 'Is LOI Signature',
                                     isIRSReceived                                                              AS 'Is IRS Received',
                                     is1065TRFReceived                                                          AS 'Is 1065TRF Received',
                                     comments                                                                   AS 'Comments',
                                     corpName                                                                   AS 'Corp Name',
                                     fedId                                                                      AS 'Fed Id',
                                     address1                                                                   AS 'Address1',
                                     city                                                                       AS 'City',
                                     state                                                                      AS 'State',
                                     zip                                                                        AS 'Zip',
                                     country                                                                    AS 'Country'
                                 FROM
                                     #w9 t;
                             END;

                     END;

            ELSE IF (@P_Payload_Type = 4)
                     BEGIN

                         WHILE (@i <= @count)
                             BEGIN

                                 SELECT
                                     @json              = t.Payroll_Input,
                                     @payrroll_input_id = t.Payroll_Input_Id
                                 FROM
                                     #details t
                                 WHERE
                                     t.id = @i;

                                 INSERT INTO #dd
                                     (
                                         isDirectDepositActive,
                                         batchId,
                                         ssn,
                                         firstName,
                                         middleName,
                                         lastName,
                                         employeeTypeId,
                                         productionCompany,
                                         isDDSkipped,
                                         isDDReviewRequired,
                                         updateUser,
                                         source,
                                         fedId,
                                         corpName
                                     )
                                             SELECT
                                                 isDirectDepositActive,
                                                 batchId,
                                                 ssn,
                                                 firstName,
                                                 middleName,
                                                 lastName,
                                                 employeeTypeId,
                                                 productionCompany,
                                                 isDDSkipped,
                                                 isDDReviewRequired,
                                                 updateUser,
                                                 source,
                                                 fedId,
                                                 corpName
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
                                                             isDirectDepositActive BIT '$.isDirectDepositActive',
                                                             batchId BIGINT '$.batchId',
                                                             ssn VARCHAR(20) '$.ssn',
                                                             firstName VARCHAR(200) '$.firstName',
                                                             middleName VARCHAR(200) '$.middleName',
                                                             lastName VARCHAR(200) '$.lastName',
                                                             employeeTypeId VARCHAR(20) '$.employeeTypeId',
                                                             productionCompany VARCHAR(200) '$.productionCompany',
                                                             isDDSkipped BIT '$.isDDSkipped',
                                                             isDDReviewRequired BIT '$.isDDReviewRequired',
                                                             updateUser VARCHAR(20) '$.updateUser',
                                                             source VARCHAR(20) '$.source',
                                                             fedId VARCHAR(200) '$.fedId',
                                                             corpName VARCHAR(200) '	$.corpName'
                                                         ) AS dd;


                                 SET @json = NULL;
                                 SET @i = @i + 1;
                             END;


                         IF @P_Report_Format = 'CSV'
                             BEGIN
                                 SELECT
                                     CONCAT(
                                               'Is DirectDeposit Active', ',', 'BatchId', ',', 'SSN', ',',
                                               'First Name', ',', 'Middle Name', ',', 'Last Name', ',',
                                               'Employee TypeId', ',', 'Production Company', ',', 'Is DDSkipped', ',',
                                               'Is DDReview Required', ',', 'Update User', ',', 'Source', ',',
                                               'Fed Id', ',', 'Corp Name'
                                           )
                                 UNION ALL
                                 SELECT
                                     CONCAT(
                                               CONVERT(VARCHAR(5), isDirectDepositActive), ',',
                                               CONVERT(VARCHAR(5), batchId), ',',
                                               IIF(@P_Is_Show_Full_SSN = 1,
                                                   ssn,
                                                   CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))), ',', firstName, ',',
                                               middleName, ',', lastName, ',', employeeTypeId, ',', productionCompany,
                                               ',', CONVERT(VARCHAR(5), isDDSkipped), ',',
                                               CONVERT(VARCHAR(5), isDDReviewRequired), ',', updateUser, ',', source,
                                               ',', fedId, ',', corpName
                                           )
                                 FROM
                                     #dd t;

                             END;
                         ELSE
                             BEGIN
                                 SELECT
                                     isDirectDepositActive                                                      AS 'Is DirectDeposit Active',
                                     batchId                                                                    AS 'BatchId',
                                     IIF(@P_Is_Show_Full_SSN = 1, ssn, CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))) AS 'SSN',
                                     firstName                                                                  AS 'First Name',
                                     middleName                                                                 AS 'Middle Name',
                                     lastName                                                                   AS 'Last Name',
                                     employeeTypeId                                                             AS 'Employee TypeId',
                                     productionCompany                                                          AS 'Production Company',
                                     isDDSkipped                                                                AS 'Is DD Skipped',
                                     isDDReviewRequired                                                         AS 'Is DD Review Required',
                                     updateUser                                                                 AS 'Update User',
                                     source                                                                     AS 'Source',
                                     fedId                                                                      AS 'Fed ID',
                                     corpName                                                                   AS 'Corp Name'
                                 FROM
                                     #dd t;


                             END;
                     END;
            ELSE IF (@P_Payload_Type = 5)
                     BEGIN

                         DROP TABLE IF EXISTS #All;
                         CREATE TABLE #All
                             (
                                 -- 1
                                 eorId                 TINYINT,
                                 ssn                   VARCHAR(20),
                                 employeeStatus        VARCHAR(5),
                                 lastName              VARCHAR(200),
                                 firstName             VARCHAR(200),
                                 middleInitial         VARCHAR(5),
                                 citizenStatus         VARCHAR(5),
                                 employeeTypeId        TINYINT,
                                 employeeType          VARCHAR(5),
                                 nraExpiryDate         DATE,
                                 birthDate             DATE,
                                 eorHireDate           DATE,
                                 email                 VARCHAR(200),
                                 phone1                VARCHAR(20),
                                 phone2                VARCHAR(20),
                                 source                VARCHAR(50),
                                 isCompletedI9Received BIT,
                                 addressLine1          VARCHAR(200),
                                 addressLine2          VARCHAR(200),
                                 city                  VARCHAR(200),
                                 state                 VARCHAR(10),
                                 country               VARCHAR(20),
                                 zip                   VARCHAR(10),
                                 isReviewRequired      BIT,
                                 isSkipped             BIT,
                                 isValidSignature      BIT,

                                 -- 2
                                 filingStatus          VARCHAR(5),
                                 extraWithholding      DECIMAL(16, 2),
                                 isMultipleJobs        DECIMAL(16, 2),
                                 dependentAmounts      DECIMAL(16, 2),
                                 otherIncome           DECIMAL(16, 2),
                                 deductions            DECIMAL(16, 2),
                                 isFwtExempt           BIT,
                                 exemptExpiry          VARCHAR(5),
                                 updateUser            VARCHAR(20),

                                 -- 3
                                 corpTypeCombined      VARCHAR(5),
                                 isLOIReceived         BIT,
                                 isLOISignature        BIT,
                                 isIRSReceived         BIT,
                                 is1065TRFReceived     BIT,
                                 comments              VARCHAR(2000),
                                 corpName              VARCHAR(200),
                                 fedId                 VARCHAR(50),
                                 address1              VARCHAR(200),
                                 -- 4
                                 isDirectDepositActive BIT,
                                 batchId               BIGINT,
                                 middleName            VARCHAR(200),
                                 productionCompany     VARCHAR(200),
                                 isDDSkipped           BIT,
                                 isDDReviewRequired    BIT,
                             );




                         WHILE (@i <= @count)
                             BEGIN




                                 SELECT
                                     @json              = t.Payroll_Input,
                                     @payrroll_input_id = t.Payroll_Input_Id
                                 FROM
                                     #details t
                                 WHERE
                                     t.id = @i;



                                 INSERT INTO #i9
                                     (
                                         eorId,
                                         ssn,
                                         employeeStatus,
                                         lastName,
                                         firstName,
                                         middleInitial,
                                         citizenStatus,
                                         employeeTypeId,
                                         employeeType,
                                         nraExpiryDate,
                                         birthDate,
                                         eorHireDate,
                                         email,
                                         phone1,
                                         phone2,
                                         source,
                                         isCompletedI9Received,
                                         addressLine1,
                                         addressLine2,
                                         city,
                                         state,
                                         country,
                                         zip,
                                         isReviewRequired,
                                         isSkipped,
                                         isValidSignature
                                     )
                                             SELECT
                                                 eorId,
                                                 ssn,
                                                 employeeStatus,
                                                 lastName,
                                                 firstName,
                                                 middleInitial,
                                                 citizenStatus,
                                                 employeeTypeId,
                                                 employeeType,
                                                 IIF(nraExpiryDate = '1900-01-01', NULL, nraExpiryDate),
                                                 birthDate,
                                                 eorHireDate,
                                                 email,
                                                 phone1,
                                                 phone2,
                                                 source,
                                                 isCompletedI9Received,
                                                 addressLine1,
                                                 addressLine2,
                                                 city,
                                                 state,
                                                 country,
                                                 zip,
                                                 isReviewRequired,
                                                 isSkipped,
                                                 isValidSignature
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
                                                             eorId TINYINT '$.eorId',
                                                             ssn VARCHAR(20) '$.ssn',
                                                             employeeStatus VARCHAR(5) '$.employeeStatus',
                                                             lastName VARCHAR(200) '$.lastName',
                                                             firstName VARCHAR(200) '$.firstName',
                                                             middleInitial VARCHAR(5) '$.middleInitial',
                                                             citizenStatus VARCHAR(5) '$.citizenStatus',
                                                             employeeTypeId TINYINT '$.employeeTypeId',
                                                             employeeType VARCHAR(5) '$.employeeType',
                                                             nraExpiryDate DATE '$.nraExpiryDate',
                                                             birthDate DATE '$.birthDate',
                                                             eorHireDate DATE '$.eorHireDate',
                                                             email VARCHAR(200) '$.email',
                                                             phone1 VARCHAR(20) '$.phone1',
                                                             phone2 VARCHAR(20) '$.phone2',
                                                             source VARCHAR(50) '$.source',
                                                             isCompletedI9Received BIT '$.isCompletedI9Received',
                                                             addressLine1 VARCHAR(200) '$.addressLine1',
                                                             addressLine2 VARCHAR(200) '$.addressLine2',
                                                             city VARCHAR(200) '$.city',
                                                             state VARCHAR(10) '$.state',
                                                             country VARCHAR(20) '$.country',
                                                             zip VARCHAR(10) '$.zip',
                                                             isReviewRequired BIT '$.isReviewRequired',
                                                             isSkipped BIT '$.isSkipped',
                                                             isValidSignature BIT '$.isValidSignature'
                                                         ) AS i9;





                                 SET @json = NULL;
                                 SET @i = @i + 1;

                             END;


                         WHILE (@i <= @count)
                             BEGIN

                                 SELECT
                                     @json              = t.Payroll_Input,
                                     @payrroll_input_id = t.Payroll_Input_Id
                                 FROM
                                     #details t
                                 WHERE
                                     t.id = @i;



                                 INSERT INTO #w4
                                     (
                                         eorId,
                                         employeeTypeId,
                                         filingStatus,
                                         extraWithholding,
                                         isMultipleJobs,
                                         dependentAmounts,
                                         otherIncome,
                                         deductions,
                                         employeeType,
                                         isFwtExempt,
                                         exemptExpiry,
                                         updateUser,
                                         source,
                                         ssn,
                                         lastName,
                                         firstName,
                                         middleInitial,
                                         addressLine1,
                                         city,
                                         state,
                                         country,
                                         zip,
                                         isReviewRequired,
                                         isSkipped
                                     )
                                             SELECT
                                                 eorId,
                                                 employeeTypeId,
                                                 filingStatus,
                                                 extraWithholding,
                                                 isMultipleJobs,
                                                 dependentAmounts,
                                                 otherIncome,
                                                 deductions,
                                                 employeeType,
                                                 isFwtExempt,
                                                 exemptExpiry,
                                                 updateUser,
                                                 source,
                                                 ssn,
                                                 lastName,
                                                 firstName,
                                                 middleInitial,
                                                 addressLine1,
                                                 city,
                                                 state,
                                                 country,
                                                 zip,
                                                 isReviewRequired,
                                                 isSkipped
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
                                                             eorId TINYINT '$.eorId',
                                                             employeeTypeId SMALLINT '$.employeeTypeId',
                                                             filingStatus VARCHAR(5) '$.filingStatus',
                                                             extraWithholding DECIMAL(16, 2) '$.extraWithholding',
                                                             isMultipleJobs DECIMAL(16, 2) '$.isMultipleJobs',
                                                             dependentAmounts DECIMAL(16, 2) '$.dependentAmounts',
                                                             otherIncome DECIMAL(16, 2) '$.otherIncome',
                                                             deductions DECIMAL(16, 2) '$.deductions',
                                                             employeeType VARCHAR(5) '$.employeeType',
                                                             isFwtExempt BIT '$.isFwtExempt',
                                                             exemptExpiry VARCHAR(5) '$.exemptExpiry',
                                                             updateUser VARCHAR(20) '$.updateUser',
                                                             source VARCHAR(20) '$.source',
                                                             ssn VARCHAR(20) '$.ssn',
                                                             lastName VARCHAR(200) '$.lastName',
                                                             firstName VARCHAR(200) '$.firstName',
                                                             middleInitial VARCHAR(200) '$.middleInitial',
                                                             addressLine1 VARCHAR(200) '$.addressLine1',
                                                             city VARCHAR(20) '$.city',
                                                             state VARCHAR(20) '$.state',
                                                             country VARCHAR(200) '$.country',
                                                             zip VARCHAR(10) '$.zip',
                                                             isReviewRequired BIT '$.isReviewRequired',
                                                             isSkipped BIT '$.isSkipped'
                                                         ) AS w4;

                                 SET @json = NULL;
                                 SET @i = @i + 1;


                             END;

                         WHILE (@i <= @count)
                             BEGIN

                                 SELECT
                                     @json              = t.Payroll_Input,
                                     @payrroll_input_id = t.Payroll_Input_Id
                                 FROM
                                     #details t
                                 WHERE
                                     t.id = @i;



                                 INSERT INTO #w9
                                     (
                                         eorId,
                                         ssn,
                                         employeeStatus,
                                         lastName,
                                         firstName,
                                         middleInitial,
                                         employeeTypeId,
                                         employeeType,
                                         corpTypeCombined,
                                         updateUser,
                                         source,
                                         isReviewRequired,
                                         isSkipped,
                                         isValidSignature,
                                         isLOIReceived,
                                         isLOISignature,
                                         isIRSReceived,
                                         is1065TRFReceived,
                                         comments,
                                         corpName,
                                         fedId,
                                         address1,
                                         city,
                                         state,
                                         zip,
                                         country
                                     )
                                             SELECT
                                                 eorId,
                                                 ssn,
                                                 employeeStatus,
                                                 lastName,
                                                 firstName,
                                                 middleInitial,
                                                 employeeTypeId,
                                                 employeeType,
                                                 corpTypeCombined,
                                                 updateUser,
                                                 source,
                                                 isReviewRequired,
                                                 isSkipped,
                                                 isValidSignature,
                                                 isLOIReceived,
                                                 isLOISignature,
                                                 isIRSReceived,
                                                 is1065TRFReceived,
                                                 comments,
                                                 corpName,
                                                 fedId,
                                                 address1,
                                                 city,
                                                 state,
                                                 zip,
                                                 country
                                             FROM
                                                 OPENJSON(@json)
                                                     WITH
                                                         (
                                                             w9FormDto NVARCHAR(MAX) '$.w9FormDto' AS JSON,
                                                             onboardingEorEmployeeCorporationDto NVARCHAR(MAX) '$.onboardingEorEmployeeCorporationDto' AS JSON
                                                         )
                                                 CROSS APPLY
                                                 OPENJSON(w9FormDto)
                                                     WITH
                                                         (
                                                             eorId TINYINT '$.eorId',
                                                             ssn VARCHAR(20) '$.ssn',
                                                             employeeStatus VARCHAR(5) '$.employeeStatus',
                                                             lastName VARCHAR(200) '$.lastName',
                                                             firstName VARCHAR(200) '$.firstName',
                                                             middleInitial VARCHAR(200) '$.middleInitial',
                                                             employeeTypeId VARCHAR(20) '$.employeeTypeId',
                                                             employeeType VARCHAR(20) '$.employeeType',
                                                             corpTypeCombined VARCHAR(5) '$.corpTypeCombined',
                                                             updateUser VARCHAR(20) '$.updateUser',
                                                             source VARCHAR(20) '$.source',
                                                             isReviewRequired BIT '$.isReviewRequired',
                                                             isSkipped BIT '$.isSkipped',
                                                             isValidSignature BIT '$.isValidSignature',
                                                             isLOIReceived BIT '$.isLOIReceived',
                                                             isLOISignature BIT '$.isLOISignature',
                                                             isIRSReceived BIT '$.isIRSReceived',
                                                             is1065TRFReceived BIT '$.is1065TRFReceived',
                                                             comments VARCHAR(2000) '$.comments'
                                                         )
                                                 CROSS APPLY
                                                 OPENJSON(onboardingEorEmployeeCorporationDto)
                                                     WITH
                                                         (
                                                             corpName VARCHAR(200) '$.corpName',
                                                             fedId VARCHAR(50) '$.fedId',
                                                             address1 VARCHAR(200) '$.address1',
                                                             city VARCHAR(50) '$.city',
                                                             state VARCHAR(50) '$.state',
                                                             zip VARCHAR(50) '$.zip',
                                                             country VARCHAR(50) '$.country'
                                                         ) AS w9;
                                 SET @json = NULL;
                                 SET @i = @i + 1;

                             END;

                         WHILE (@i <= @count)
                             BEGIN

                                 SELECT
                                     @json              = t.Payroll_Input,
                                     @payrroll_input_id = t.Payroll_Input_Id
                                 FROM
                                     #details t
                                 WHERE
                                     t.id = @i;

                                 INSERT INTO #dd
                                     (
                                         isDirectDepositActive,
                                         batchId,
                                         ssn,
                                         firstName,
                                         middleName,
                                         lastName,
                                         employeeTypeId,
                                         productionCompany,
                                         isDDSkipped,
                                         isDDReviewRequired,
                                         updateUser,
                                         source,
                                         fedId,
                                         corpName
                                     )
                                             SELECT
                                                 isDirectDepositActive,
                                                 batchId,
                                                 ssn,
                                                 firstName,
                                                 middleName,
                                                 lastName,
                                                 employeeTypeId,
                                                 productionCompany,
                                                 isDDSkipped,
                                                 isDDReviewRequired,
                                                 updateUser,
                                                 source,
                                                 fedId,
                                                 corpName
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
                                                             isDirectDepositActive BIT '$.isDirectDepositActive',
                                                             batchId BIGINT '$.batchId',
                                                             ssn VARCHAR(20) '$.ssn',
                                                             firstName VARCHAR(200) '$.firstName',
                                                             middleName VARCHAR(200) '$.middleName',
                                                             lastName VARCHAR(200) '$.lastName',
                                                             employeeTypeId VARCHAR(20) '$.employeeTypeId',
                                                             productionCompany VARCHAR(200) '$.productionCompany',
                                                             isDDSkipped BIT '$.isDDSkipped',
                                                             isDDReviewRequired BIT '$.isDDReviewRequired',
                                                             updateUser VARCHAR(20) '$.updateUser',
                                                             source VARCHAR(20) '$.source',
                                                             fedId VARCHAR(200) '$.fedId',
                                                             corpName VARCHAR(200) '	$.corpName'
                                                         ) AS dd;


                                 SET @json = NULL;
                                 SET @i = @i + 1;
                             END;

                         INSERT INTO #All
                             (
                                 eorId,
                                 ssn,
                                 employeeStatus,
                                 lastName,
                                 firstName,
                                 middleInitial,
                                 citizenStatus,
                                 employeeTypeId,
                                 employeeType,
                                 nraExpiryDate,
                                 birthDate,
                                 eorHireDate,
                                 email,
                                 phone1,
                                 phone2,
                                 source,
                                 isCompletedI9Received,
                                 addressLine1,
                                 addressLine2,
                                 city,
                                 state,
                                 country,
                                 zip,
                                 isReviewRequired,
                                 isSkipped,
                                 isValidSignature
                             )
                                     SELECT
                                         eorId,
                                         ssn,
                                         employeeStatus,
                                         lastName,
                                         firstName,
                                         middleInitial,
                                         citizenStatus,
                                         employeeTypeId,
                                         employeeType,
                                         nraExpiryDate,
                                         birthDate,
                                         eorHireDate,
                                         email,
                                         phone1,
                                         phone2,
                                         source,
                                         isCompletedI9Received,
                                         addressLine1,
                                         addressLine2,
                                         city,
                                         state,
                                         country,
                                         zip,
                                         isReviewRequired,
                                         isSkipped,
                                         isValidSignature
                                     FROM
                                         #i9;



                         -- 2
                         INSERT INTO #All
                             (
                                 filingStatus,
                                 extraWithholding,
                                 isMultipleJobs,
                                 dependentAmounts,
                                 otherIncome,
                                 deductions,
                                 isFwtExempt,
                                 exemptExpiry,
                                 updateUser
                             )
                                     SELECT
                                         filingStatus,
                                         extraWithholding,
                                         isMultipleJobs,
                                         dependentAmounts,
                                         otherIncome,
                                         deductions,
                                         isFwtExempt,
                                         exemptExpiry,
                                         updateUser
                                     FROM
                                         #w4;

                         INSERT INTO #All
                             (
                                 corpTypeCombined,
                                 isLOIReceived,
                                 isLOISignature,
                                 isIRSReceived,
                                 is1065TRFReceived,
                                 comments,
                                 corpName,
                                 fedId,
                                 address1
                             )
                                     SELECT
                                         corpTypeCombined,
                                         isLOIReceived,
                                         isLOISignature,
                                         isIRSReceived,
                                         is1065TRFReceived,
                                         comments,
                                         corpName,
                                         fedId,
                                         address1
                                     FROM
                                         #w9;


                         INSERT INTO #All
                             (
                                 isDirectDepositActive,
                                 batchId,
                                 middleName,
                                 productionCompany,
                                 isDDSkipped,
                                 isDDReviewRequired
                             )
                                     SELECT
                                         isDirectDepositActive,
                                         batchId,
                                         middleName,
                                         productionCompany,
                                         isDDSkipped,
                                         isDDReviewRequired
                                     FROM
                                         #dd;

                         IF @P_Report_Format = 'CSV'
                             BEGIN
                                 SELECT
                                     CONCAT(
                                               'EOR Id', ',', 'SSN', ',', ',', 'Employee Status', ',', 'Last Name',
                                               ',', 'First Name', ',', 'Middle Initial', ',', 'Citizen Status', ',',
                                               'Employee TypeId', ',', 'Employee Type', ',', 'Nra ExpiryDate', ',',
                                               'Birth Date', ',', 'eEOR HireDate', ',', 'Email', ',', 'Phone1', ',',
                                               'Phone2', ',', 'Source', ',', 'IsCompleted I9Received', ',',
                                               'Address Line1', ',', 'Address Line2', ',', 'City', ',', 'State', ',',
                                               'Country', ',', 'Zip', ',', 'IsReview Required', ',', 'Is Skipped', ',',
                                               'IsValid Signature', ',', 'Filing Status', ',', 'Extra Withholding',
                                               'IsMultiple Jobs', ',', 'Dependent Amounts', ',', 'Other Income', ',',
                                               'Deductions', ',', 'IsFwt Exempt', ',', 'Exempt Expiry', ',',
                                               'Updat eUser', ',', 'IsLOI Received', ',', 'IsLOI Signature', ',',
                                               'Is IRS Received', ',', 'Is1065 TRF Received', ',', 'Comments', ',',
                                               'Corp Name', ',', 'Fed Id', ',', 'Address1', ',',
                                               'IsDirectDeposit Active', ',', 'Batch Id', ',', 'Middle Name', ',',
                                               'Production Company', ',', 'IsDD Skipped', ',', 'SsDDReview Required'
                                           )
                                 UNION ALL
                                 SELECT
                                     CONCAT(
                                               eorId, ',',
                                               IIF(@P_Is_Show_Full_SSN = 1,
                                                   ssn,
                                                   CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))), ',', employeeStatus, ',',
                                               lastName, ',', firstName, ',', middleInitial, ',', citizenStatus, ',',
                                               employeeTypeId, ',', employeeType, ',', nraExpiryDate, ',', birthDate,
                                               ',', eorHireDate, ',', email, ',', phone1, ',', phone2, ',', source,
                                               ',', isCompletedI9Received, ',', addressLine1, ',', addressLine2, ',',
                                               city, ',', state, ',', country, ',', zip, ',', isReviewRequired, ',',
                                               isSkipped, ',', isValidSignature, ',', filingStatus, ',',
                                               extraWithholding, ',', isMultipleJobs, ',', dependentAmounts, ',',
                                               otherIncome, ',', deductions, ',', isFwtExempt, ',', exemptExpiry, ',',
                                               updateUser, ',', isLOIReceived, ',', isLOISignature, ',', isIRSReceived,
                                               ',', is1065TRFReceived, ',', comments, ',', corpName, ',', fedId, ',',
                                               address1, ',', isDirectDepositActive, ',', batchId, ',', middleName,
                                               ',', productionCompany, ',', isDDSkipped, ',', isDDReviewRequired, ','
                                           )
                                 FROM
                                     #All;

                             END;
                         ELSE
                             BEGIN

                                 SELECT
                                     eorId                                                                      AS 'EOR Id',
                                     IIF(@P_Is_Show_Full_SSN = 1, ssn, CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))) AS 'SSN',
                                     employeeStatus                                                             AS 'Employee Status',
                                     lastName                                                                   AS 'Last Name',
                                     firstName                                                                  AS 'First Name',
                                     middleInitial                                                              AS 'Middle Initial',
                                     citizenStatus                                                              AS 'Citizen Status',
                                     employeeTypeId                                                             AS 'Employee TypeId',
                                     employeeType                                                               AS 'Employee Type',
                                     nraExpiryDate                                                              AS 'Nra ExpiryDate',
                                     birthDate                                                                  AS 'Birth Date',
                                     eorHireDate                                                                AS 'eEOR HireDate',
                                     email                                                                      AS 'Email',
                                     phone1                                                                     AS 'Phone1',
                                     phone2                                                                     AS 'Phone2',
                                     source                                                                     AS 'Source',
                                     isCompletedI9Received                                                      AS 'IsCompleted I9Received',
                                     addressLine1                                                               AS 'Address Line1',
                                     addressLine2                                                               AS 'Address Line2',
                                     city                                                                       AS 'City',
                                     state                                                                      AS 'State',
                                     country                                                                    AS 'Country',
                                     zip                                                                        AS 'Zip',
                                     isReviewRequired                                                           AS 'IsReview Required',
                                     isSkipped                                                                  AS 'Is Skipped',
                                     isValidSignature                                                           AS 'IsValid Signature',
                                     filingStatus                                                               AS 'Filing Status',
                                     extraWithholding                                                           AS 'Extra Withholding',
                                     isMultipleJobs                                                             AS 'IsMultiple Jobs',
                                     dependentAmounts                                                           AS 'Dependent Amounts',
                                     otherIncome                                                                AS 'Other Income',
                                     deductions                                                                 AS 'Deductions',
                                     isFwtExempt                                                                AS 'IsFwt Exempt',
                                     exemptExpiry                                                               AS 'Exempt Expiry',
                                     updateUser                                                                 AS 'Updat eUser',
                                     isLOIReceived                                                              AS 'IsLOI Received',
                                     isLOISignature                                                             AS 'IsLOI Signature',
                                     isIRSReceived                                                              AS 'Is IRS Received',
                                     is1065TRFReceived                                                          AS 'Is1065 TRF Received',
                                     comments                                                                   AS 'Comments',
                                     corpName                                                                   AS 'Corp Name',
                                     fedId                                                                      AS 'Fed Id',
                                     address1                                                                   AS 'Address1',
                                     isDirectDepositActive                                                      AS 'IsDirectDeposit Active',
                                     batchId                                                                    AS 'Batch Id',
                                     middleName                                                                 AS 'Middle Name',
                                     productionCompany                                                          AS 'Production Company',
                                     isDDSkipped                                                                AS 'IsDD Skipped',
                                     isDDReviewRequired                                                         AS 'SsDDReview Required'
                                 FROM
                                     #All;

                             END;
                     END;
        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;

        DROP TABLE IF EXISTS #dd;
        DROP TABLE IF EXISTS #w9;
        DROP TABLE IF EXISTS #w4;
        DROP TABLE IF EXISTS #i9;


    END;