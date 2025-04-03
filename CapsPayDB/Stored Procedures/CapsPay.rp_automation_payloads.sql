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
                        OR DATEADD(DAY, DATEDIFF(DAY, 0, pinp.Created_On), 0)
                BETWEEN @P_Created_Date_From AND @P_Created_Date_To
                    )
                AND
                    (
                        pinp.Payroll_Input_Type LIKE (CASE
                                                          WHEN @P_Payload_Type = 2
                                                              THEN
                                                              '%i9%'
                                                          WHEN @P_Payload_Type = 3
                                                              THEN
                                                              '%w4%'
                                                          WHEN @P_Payload_Type = 4
                                                              THEN
                                                              '%w9%'
                                                          WHEN @P_Payload_Type = 5
                                                              THEN
                                                              '%DD_By_Form%'
                                                          WHEN @P_Payload_Type = 6
                                                              THEN
                                                              '%updateBatchStatus%'
                                                      END
                                                     )
                        OR @P_Payload_Type = 1
                    )
                AND pinp.Payroll_Input_Type IN (
                                                   'UPDATE_I9_EMPLOYEE', 'updateBatchStatus', 'CREATE_I9_EMPLOYEE',
                                                   'UPDATE_W4_EMPLOYEE', 'UPDATE_W9_EMPLOYEE', 'CREATE_W4_EMPLOYEE',
                                                   'DD_BY_FORM', 'CREATE_W9_EMPLOYEE'
                                               );

            DROP TABLE IF EXISTS #details;

            CREATE TABLE #details
                (
                    id                 INT IDENTITY(1, 1),
                    Payroll_Input_Id   BIGINT,
                    Payroll_Input      VARCHAR(MAX),
                    Payroll_Input_Type VARCHAR(20)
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
                    isValidSignature      BIT,
                    capspayTrackingId     BIGINT,
                    documentPageNumbers   VARCHAR(20),
                    fileName              VARCHAR(200),
                    PayloadReceived       DATE,
                    PayrollInputId        BIGINT
                );

            DROP TABLE IF EXISTS #w4;

            CREATE TABLE #w4
                (
                    eorId               TINYINT,
                    employeeTypeId      SMALLINT,
                    filingStatus        VARCHAR(5),
                    extraWithholding    DECIMAL(16, 2),
                    isMultipleJobs      DECIMAL(16, 2),
                    dependentAmounts    DECIMAL(16, 2),
                    otherIncome         DECIMAL(16, 2),
                    deductions          DECIMAL(16, 2),
                    employeeType        VARCHAR(5),
                    isFwtExempt         BIT,
                    exemptExpiry        VARCHAR(5),
                    updateUser          VARCHAR(20),
                    source              VARCHAR(20),
                    ssn                 VARCHAR(20),
                    lastName            VARCHAR(200),
                    firstName           VARCHAR(200),
                    middleInitial       VARCHAR(200),
                    addressLine1        VARCHAR(200),
                    city                VARCHAR(20),
                    state               VARCHAR(20),
                    country             VARCHAR(200),
                    zip                 VARCHAR(10),
                    isReviewRequired    BIT,
                    isSkipped           BIT,
                    capspayTrackingId   BIGINT,
                    documentPageNumbers VARCHAR(20),
                    fileName            VARCHAR(200),
                    PayloadReceived     DATE,
                    PayrollInputId      BIGINT
                );


            DROP TABLE IF EXISTS #w9;

            CREATE TABLE #w9
                (
                    eorId               TINYINT,
                    ssn                 VARCHAR(20),
                    employeeStatus      VARCHAR(5),
                    lastName            VARCHAR(200),
                    firstName           VARCHAR(200),
                    middleInitial       VARCHAR(200),
                    employeeTypeId      VARCHAR(20),
                    employeeType        VARCHAR(20),
                    corpTypeCombined    VARCHAR(5),
                    updateUser          VARCHAR(20),
                    source              VARCHAR(20),
                    isReviewRequired    BIT,
                    isSkipped           BIT,
                    isValidSignature    BIT,
                    isLOIReceived       BIT,
                    isLOISignature      BIT,
                    isIRSReceived       BIT,
                    is1065TRFReceived   BIT,
                    comments            VARCHAR(2000),
                    corpName            VARCHAR(200),
                    fedId               VARCHAR(50),
                    address1            VARCHAR(200),
                    city                VARCHAR(50),
                    state               VARCHAR(50),
                    zip                 VARCHAR(50),
                    country             VARCHAR(50),
                    capspayTrackingId   BIGINT,
                    documentPageNumbers VARCHAR(20),
                    fileName            VARCHAR(200),
                    PayloadReceived     DATE,
                    PayrollInputId      BIGINT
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
                    corpName              VARCHAR(200),
                    capspayTrackingId     BIGINT,
                    documentPageNumbers   VARCHAR(20),
                    fileName              VARCHAR(200),
                    PayloadReceived       DATE,
                    PayrollInputId        BIGINT
                );

            DROP TABLE IF EXISTS #Update_Batch_Status;

            CREATE TABLE #Update_Batch_Status
                (
                    userId            INT,
                    batchId           NVARCHAR(100),
                    batchStatus       NVARCHAR(100),
                    source            NVARCHAR(100),
                    PayloadReceived   DATE,
                    PayrollInputId    BIGINT,
                    PackageTrackingId NVARCHAR(100)
                );


            BEGIN

                IF @P_Payload_Type <> 6
                    BEGIN
                        INSERT INTO #details
                            (
                                Payroll_Input_Id,
                                Payroll_Input,
                                Payroll_Input_Type
                            )
                                    SELECT  DISTINCT
                                            cpinp.Payroll_Input_Id,
                                            cpinp.Payroll_Input AS childinput,
                                            cpinp.Payroll_Input_Type
                                    FROM
                                            #tmp                  t
                                        JOIN
                                            CapsPay.Payroll_Input pinp
                                                ON pinp.Payroll_Input_Id = t.Payroll_Input_Id
                                        JOIN
                                            CapsPay.Payroll_Input cpinp
                                                ON ISNULL(cpinp.Child_Package_Tracking_Id, cpinp.Package_Tracking_Id) = ISNULL(
                                                                                                                                  pinp.Child_Package_Tracking_Id,
                                                                                                                                  pinp.Package_Tracking_Id
                                                                                                                              );
                    END;
                IF @P_Payload_Type IN (
                                          6, 1
                                      )
                    BEGIN
                        INSERT INTO #details
                            (
                                Payroll_Input_Id,
                                Payroll_Input,
                                Payroll_Input_Type
                            )
                                    SELECT  DISTINCT
                                            pinp.Payroll_Input_Id,
                                            pinp.Payroll_Input AS childinput,
                                            pinp.Payroll_Input_Type
                                    FROM
                                            #tmp                  t
                                        JOIN
                                            CapsPay.Payroll_Input pinp
                                                ON pinp.Payroll_Input_Id = t.Payroll_Input_Id
                                    WHERE
                                            Payroll_Input_Type = 'updateBatchStatus';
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

                IF (
                       @P_Payload_Type = 2
                       OR @P_Payload_Type = 1
                   )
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
                                        isValidSignature,
                                        capspayTrackingId,
                                        documentPageNumbers,
                                        fileName,
                                        PayrollInputId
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
                                                isValidSignature,
                                                capspayTrackingId,
                                                documentPageNumbers,
                                                fileName,
                                                @payrroll_input_id
                                            FROM
                                                OPENJSON(@json)
                                                    WITH
                                                        (
                                                            i9FormDto NVARCHAR(MAX) '$.i9FormDto' AS JSON,
                                                            packageTrackingDetailsDto NVARCHAR(MAX) '$.packageTrackingDetailsDto' AS JSON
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
                                                        ) AS i9
                                                CROSS APPLY
                                                OPENJSON(packageTrackingDetailsDto)
                                                    WITH
                                                        (
                                                            capspayTrackingId BIGINT '$.capspayTrackingId',
                                                            documentPageNumbers VARCHAR(20) '$.documentPageNumbers',
                                                            fileName VARCHAR(200) '$.fileName'
                                                        ) AS PTD;

                                SET @json = NULL;
                                SET @i = @i + 1;


                            END;

                        UPDATE
                                i9
                        SET
                                PayloadReceived = pinp.Created_On
                        FROM
                                #i9                   i9
                            INNER JOIN
                                CapsPay.Payroll_Input pinp
                                    ON i9.PayrollInputId = pinp.Payroll_Input_Id;

                        IF @P_Payload_Type != 1
                            BEGIN

                                IF @P_Report_Format = 'CSV'
                                    BEGIN
                                        SELECT
                                            CONCAT(
                                                      'Eor ID', ',', 'SSN', ',', 'Employee Status', ',', 'Last Name',
                                                      ',', 'First Name', ',', 'Middle Initial', ',', 'Citizen Status',
                                                      ',', 'Employee TypeId', ',', 'Employee Type', ',',
                                                      'NRA ExpiryDate', ',', 'Birth Date', ',', 'EOR HireDate', ',',
                                                      'Email', ',', 'Phone1', ',', 'Phone2', ',', 'Source', ',',
                                                      'Is Completed I9 Received', ',', 'Address Line1', ',',
                                                      'Address Line2', ',', 'City', ',', 'State', ',', 'Country', ',',
                                                      'Zip', ',', 'Is Review Required', ',', 'Is Skipped', ',',
                                                      'Is Valid Signature', ',', 'Batch ID or Package Tracking Id',
                                                      ',', 'Document Page Numbers', ',', 'File Name', ',',
                                                      'Payload Received On', ','
                                                  )
                                        UNION ALL
                                        SELECT
                                            CONCAT(
                                                      eorId, ',',
                                                      IIF(@P_Is_Show_Full_SSN = 1,
                                                          ssn,
                                                          CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))), ',',
                                                      employeeStatus, ',', lastName, ',', firstName, ',',
                                                      middleInitial, ',', citizenStatus, ',',
                                                      CONVERT(VARCHAR(5), employeeTypeId), ',', employeeType, ',',
                                                      CONVERT(VARCHAR(100), nraExpiryDate), ',',
                                                      CONVERT(VARCHAR(100), birthDate), ',',
                                                      CONVERT(VARCHAR(100), eorHireDate), ',', email, ',', phone1, ',',
                                                      phone2, ',', source, ',',
                                                      CONVERT(VARCHAR(5), isCompletedI9Received), ',', addressLine1,
                                                      ',', addressLine2, ',', city, ',', state, ',', country, ',', zip,
                                                      ',', CONVERT(VARCHAR(100), isReviewRequired), ',',
                                                      CONVERT(VARCHAR(100), isSkipped), ',',
                                                      CONVERT(VARCHAR(100), isValidSignature), ',', capspayTrackingId,
                                                      ',', documentPageNumbers, ',', fileName, ',', PayloadReceived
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
                                            isValidSignature                                                           AS 'Is Valid Signature',
                                            capspayTrackingId                                                          AS 'Batch ID or Package Tracking Id',
                                            documentPageNumbers                                                        AS 'Document Page Numbers',
                                            fileName                                                                   AS 'File Name',
                                            PayloadReceived                                                            AS 'Payload Received On'
                                        FROM
                                            #i9 t;
                                    END;
                            END;
                    END;

                SET @i = 1;
                IF (
                       @P_Payload_Type = 3
                       OR @P_Payload_Type = 1
                   )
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
                                        isSkipped,
                                        capspayTrackingId,
                                        documentPageNumbers,
                                        fileName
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
                                                isSkipped,
                                                capspayTrackingId,
                                                documentPageNumbers,
                                                fileName
                                            FROM
                                                OPENJSON(@json)
                                                    WITH
                                                        (
                                                            w4FormDto NVARCHAR(MAX) '$.w4FormDto' AS JSON,
                                                            packageTrackingDetailsDto NVARCHAR(MAX) '$.packageTrackingDetailsDto' AS JSON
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
                                                        ) AS w4
                                                CROSS APPLY
                                                OPENJSON(packageTrackingDetailsDto)
                                                    WITH
                                                        (
                                                            capspayTrackingId BIGINT '$.capspayTrackingId',
                                                            documentPageNumbers VARCHAR(20) '$.documentPageNumbers',
                                                            fileName VARCHAR(200) '$.fileName'
                                                        ) AS PTD;

                                SET @json = NULL;
                                SET @i = @i + 1;

                            END;

                        UPDATE
                                w4
                        SET
                                PayloadReceived = pinp.Created_On
                        FROM
                                #w4                   w4
                            INNER JOIN
                                CapsPay.Payroll_Input pinp
                                    ON w4.PayrollInputId = pinp.Payroll_Input_Id;

                        IF @P_Payload_Type != 1
                            BEGIN

                                IF @P_Report_Format = 'CSV'
                                    BEGIN
                                        SELECT
                                            CONCAT(
                                                      'SSN', ',', 'Last Name', ',', 'First Name', ',',
                                                      'Middle Initial', ',', 'Address Line1', ',', 'City', ',',
                                                      'State', ',', 'Country', ',', 'Zip', ',', 'Is Review Required',
                                                      ',', 'Is Skipped', 'Eor ID ', ',', 'Employee TypeId', ',',
                                                      'Filing Status', ',', 'Extra Withholding', ',',
                                                      'Is Multiple Jobs', ',', 'Dependent Amounts', ',',
                                                      'Other Income', ',', 'Deductions', ',', 'Employee Type', ',',
                                                      'Is Fwt Exempt', ',', 'Exempt Expiry', ',', 'Update User', ',',
                                                      'Source', ',', 'Batch ID or Package Tracking Id', ',',
                                                      'Document Page Numbers', ',', 'File Name', ',',
                                                      'Payload Received On', ','
                                                  )
                                        UNION ALL
                                        SELECT
                                            CONCAT(
                                                      IIF(@P_Is_Show_Full_SSN = 1,
                                                          ssn,
                                                          CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))), ',', lastName, ',',
                                                      firstName, ',', middleInitial, ',', addressLine1, ',', city, ',',
                                                      state, ',', country, ',', zip, ',',
                                                      CONVERT(VARCHAR(5), isReviewRequired), ',',
                                                      CONVERT(VARCHAR(5), isSkipped), ',', CONVERT(VARCHAR(5), eorId),
                                                      ',', CONVERT(VARCHAR(5), employeeTypeId), ',', filingStatus, ',',
                                                      CONVERT(VARCHAR(100), extraWithholding), ',',
                                                      CONVERT(VARCHAR(100), isMultipleJobs), ',',
                                                      CONVERT(VARCHAR(100), dependentAmounts), ',',
                                                      CONVERT(VARCHAR(100), otherIncome), ',',
                                                      CONVERT(VARCHAR(100), deductions), ',', employeeType, '',
                                                      isFwtExempt, '', exemptExpiry, ',', updateUser, ',', source, ',',
                                                      capspayTrackingId, ',', documentPageNumbers, ',', fileName, '',
                                                      PayloadReceived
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
                                            source                                                                     AS 'Source',
                                            capspayTrackingId                                                          AS 'Batch ID or Package Tracking Id',
                                            documentPageNumbers                                                        AS 'Document Page Numbers',
                                            fileName                                                                   AS 'File Name',
                                            PayloadReceived                                                            AS 'Payload Received On'
                                        FROM
                                            #w4 t;
                                    END;
                            END;
                    END;

                SET @i = 1;
                IF (
                       @P_Payload_Type = 4
                       OR @P_Payload_Type = 1
                   )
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
                                        country,
                                        capspayTrackingId,
                                        documentPageNumbers,
                                        fileName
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
                                                country,
                                                capspayTrackingId,
                                                documentPageNumbers,
                                                fileName
                                            FROM
                                                OPENJSON(@json)
                                                    WITH
                                                        (
                                                            w9FormDto NVARCHAR(MAX) '$.w9FormDto' AS JSON,
                                                            packageTrackingDetailsDto NVARCHAR(MAX) '$.packageTrackingDetailsDto' AS JSON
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
                                                            comments VARCHAR(2000) '$.comments',
                                                            onboardingEorEmployeeCorporationDto NVARCHAR(MAX) '$.onboardingEorEmployeeCorporationDto' AS JSON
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
                                                        ) AS w9
                                                CROSS APPLY
                                                OPENJSON(packageTrackingDetailsDto)
                                                    WITH
                                                        (
                                                            capspayTrackingId BIGINT '$.capspayTrackingId',
                                                            documentPageNumbers VARCHAR(20) '$.documentPageNumbers',
                                                            fileName VARCHAR(200) '$.fileName'
                                                        ) AS PTD;
                                SET @json = NULL;
                                SET @i = @i + 1;

                            END;

                        UPDATE
                                w9
                        SET
                                PayloadReceived = pinp.Created_On
                        FROM
                                #w9                   w9
                            INNER JOIN
                                CapsPay.Payroll_Input pinp
                                    ON w9.PayrollInputId = pinp.Payroll_Input_Id;

                        IF @P_Payload_Type != 1
                            BEGIN
                                IF @P_Report_Format = 'CSV'
                                    BEGIN
                                        SELECT
                                            CONCAT(
                                                      'Eor Id', ',', 'SSN', ',', 'Employee Status', ',', 'Last Name',
                                                      ',', 'First Name', ',', 'Middle Initial', ',', 'Employee TypeId',
                                                      ',', 'Employee Type', ',', 'CorpType Combined', ',',
                                                      'Update User', ',', 'Source', ',', 'Is Review Required', ',',
                                                      'Is Skipped', ',', 'Is Valid Signature', ',', 'Is LOI Received',
                                                      ',', 'IsLOI Signature', ',', 'IsIRS Received', ',',
                                                      'Is 1065TRF Received', ',', 'Comments', ',', 'Corp Name', ',',
                                                      'Fed Id', ',', 'Address1', ',', 'City', ',', 'State', ',', 'Zip',
                                                      ',', 'Country', ',', 'Batch ID or Package Tracking Id', ',',
                                                      'Document Page Numbers', ',', 'File Name', ',',
                                                      'Payload Received On', ','
                                                  )
                                        UNION ALL
                                        SELECT
                                            CONCAT(
                                                      CONVERT(VARCHAR(5), eorId), ',',
                                                      IIF(@P_Is_Show_Full_SSN = 1,
                                                          ssn,
                                                          CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))), ',',
                                                      employeeStatus, ',', lastName, ',', firstName, ',',
                                                      middleInitial, ',', employeeTypeId, ',', employeeType, ',',
                                                      corpTypeCombined, ',', updateUser, ',', source, ',',
                                                      CONVERT(VARCHAR(5), isReviewRequired), ',',
                                                      CONVERT(VARCHAR(5), isSkipped), ',',
                                                      CONVERT(VARCHAR(5), isValidSignature), ',',
                                                      CONVERT(VARCHAR(5), isLOIReceived), ',',
                                                      CONVERT(VARCHAR(5), isLOISignature), ',',
                                                      CONVERT(VARCHAR(5), isIRSReceived), ',',
                                                      CONVERT(VARCHAR(5), is1065TRFReceived), ',', comments, ',',
                                                      corpName, ',', fedId, ',', address1, ',', city, ',', state, ',',
                                                      zip, ',', country, ',', capspayTrackingId, ',',
                                                      documentPageNumbers, ',', fileName, ',', t.PayloadReceived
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
                                            isIRSReceived                                                              AS 'IsIRS Received',
                                            is1065TRFReceived                                                          AS 'Is 1065TRF Received',
                                            comments                                                                   AS 'Comments',
                                            corpName                                                                   AS 'Corp Name',
                                            fedId                                                                      AS 'Fed Id',
                                            address1                                                                   AS 'Address1',
                                            city                                                                       AS 'City',
                                            state                                                                      AS 'State',
                                            zip                                                                        AS 'Zip',
                                            country                                                                    AS 'Country',
                                            capspayTrackingId                                                          AS 'Batch ID or Package Tracking Id',
                                            documentPageNumbers                                                        AS 'Document Page Numbers',
                                            fileName                                                                   AS 'File Name',
                                            t.PayloadReceived                                                          AS 'Payload Received On'
                                        FROM
                                            #w9 t;
                                    END;
                            END;
                    END;

                SET @i = 1;
                IF (
                       @P_Payload_Type = 5
                       OR @P_Payload_Type = 1
                   )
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
                                        corpName,
                                        capspayTrackingId,
                                        documentPageNumbers,
                                        fileName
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
                                                corpName,
                                                capspayTrackingId,
                                                documentPageNumbers,
                                                fileName
                                            FROM
                                                OPENJSON(@json)
                                                    WITH
                                                        (
                                                            ddFormDto NVARCHAR(MAX) '$.ddFormDto' AS JSON,
                                                            packageTrackingDetailsDto NVARCHAR(MAX) '$.packageTrackingDetailsDto' AS JSON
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
                                                            corpName VARCHAR(200) ' $.corpName'
                                                        ) AS dd
                                                CROSS APPLY
                                                OPENJSON(packageTrackingDetailsDto)
                                                    WITH
                                                        (
                                                            capspayTrackingId BIGINT '$.capspayTrackingId',
                                                            documentPageNumbers VARCHAR(20) '$.documentPageNumbers',
                                                            fileName VARCHAR(200) '$.fileName'
                                                        ) AS PTD;

                                SET @json = NULL;
                                SET @i = @i + 1;
                            END;

                        UPDATE
                                dd
                        SET
                                PayloadReceived = pinp.Created_On
                        FROM
                                #dd                   dd
                            INNER JOIN
                                CapsPay.Payroll_Input pinp
                                    ON dd.PayrollInputId = pinp.Payroll_Input_Id;

                        IF @P_Payload_Type != 1
                            BEGIN
                                IF @P_Report_Format = 'CSV'
                                    BEGIN
                                        SELECT
                                            CONCAT(
                                                      'Is DirectDeposit Active', ',', 'BatchId', ',', 'SSN', ',',
                                                      'First Name', ',', 'Middle Name', ',', 'Last Name', ',',
                                                      'Employee TypeId', ',', 'Production Company', ',',
                                                      'Is DDSkipped', ',', 'Is DDReview Required', ',', 'Update User',
                                                      ',', 'Source', ',', 'Fed Id', ',', 'Corp Name', ',',
                                                      'Batch ID or Package Tracking Id', ',', 'Document Page Numbers',
                                                      ',', 'File Name', ',', 'Payload Received On'
                                                  )
                                        UNION ALL
                                        SELECT
                                            CONCAT(
                                                      isDirectDepositActive, ',', batchId, ',',
                                                      IIF(@P_Is_Show_Full_SSN = 1,
                                                          ssn,
                                                          CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4))), ',', firstName,
                                                      ',', middleName, ',', lastName, ',', employeeTypeId, ',',
                                                      productionCompany, ',', CONVERT(VARCHAR(5), isDDSkipped), ',',
                                                      isDDReviewRequired, ',', updateUser, ',', source, ',', fedId,
                                                      ',', corpName, ',', capspayTrackingId, ',', documentPageNumbers,
                                                      ',', fileName, ',', PayloadReceived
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
                                            corpName                                                                   AS 'Corp Name',
                                            capspayTrackingId                                                          AS 'Batch ID or Package Tracking Id',
                                            documentPageNumbers                                                        AS 'Document Page Numbers',
                                            fileName                                                                   AS 'File Name',
                                            PayloadReceived                                                            AS 'Payload Received On'
                                        FROM
                                            #dd t;
                                    END;
                            END;
                    END;

                -- Updatebatchstatus starts  

                SET @i = 1;
                IF (
                       @P_Payload_Type = 6
                       OR @P_Payload_Type = 1
                   )
                    BEGIN
                        IF NOT EXISTS
                            (
                                SELECT
                                    1
                                FROM
                                    #details t
                                WHERE
                                    t.Payroll_Input_Type = 'updateBatchStatus'
                            )
                           AND @P_Payload_Type = 6
                            BEGIN

                                IF @P_Payload_Type != 1
                                    BEGIN
                                        IF @P_Report_Format = 'CSV'
                                            BEGIN
                                                SELECT
                                                    CONCAT(
                                                              'User Id', ',', 'BatchId or Package Tracking Id', ',',
                                                              'Batch Status', ',', 'Source', ',',
                                                              'Payload Received On', ','
                                                          )
                                                UNION ALL
                                                SELECT
                                                    CONCAT(
                                                              userId, ',', batchId, ',',
                                                              ISNULL(batchId, PackageTrackingId), ',', source, ',',
                                                              upbs.PayloadReceived
                                                          )
                                                FROM
                                                    #Update_Batch_Status upbs;
                                            END;
                                        ELSE
                                            BEGIN
                                                SELECT
                                                    userId                             AS 'User Id',
                                                    ISNULL(batchId, PackageTrackingId) AS 'BatchId or Package Tracking Id',
                                                    batchStatus                        AS 'Batch Status',
                                                    source                             AS 'Source',
                                                    upbs.PayloadReceived               AS 'Payload Received On'
                                                FROM
                                                    #Update_Batch_Status upbs;


                                            END;
                                    END;
                            END;

                        IF EXISTS
                            (
                                SELECT
                                    1
                                FROM
                                    #details t
                                WHERE
                                    t.Payroll_Input_Type = 'updateBatchStatus'
                            )
                            BEGIN

                                WHILE (@i <= @count)
                                    BEGIN

                                        SELECT
                                            @json              = t.Payroll_Input,
                                            @payrroll_input_id = t.Payroll_Input_Id
                                        FROM
                                            #details t
                                        WHERE
                                            t.id = @i
                                            AND t.Payroll_Input_Type = 'updateBatchStatus';

                                        INSERT INTO #Update_Batch_Status
                                            (
                                                userId,
                                                batchId,
                                                batchStatus,
                                                source,
                                                PackageTrackingId,
                                                PayrollInputId
                                            )
                                                    SELECT DISTINCT
                                                           JSON_VALUE(t.Payroll_Input, '$.userId')            AS userId,
                                                           JSON_VALUE(t.Payroll_Input, '$.batchId')           AS batchId,
                                                           JSON_VALUE(t.Payroll_Input, '$.batchStatus')       AS batchStatus,
                                                           JSON_VALUE(t.Payroll_Input, '$.source')            AS source,
                                                           JSON_VALUE(t.Payroll_Input, '$.packageTrackingId') AS packageTrackingId,
                                                           @payrroll_input_id
                                                    FROM
                                                           #details t
                                                        CROSS APPLY
                                                           (
                                                               SELECT
                                                                   t.Payroll_Input
                                                           )        AS json_data;

                                        SET @json = NULL;
                                        SET @i = @i + 1;
                                    END;

                                UPDATE
                                        ubs
                                SET
                                        PayloadReceived = pinp.Created_On
                                FROM
                                        #Update_Batch_Status  ubs
                                    INNER JOIN
                                        CapsPay.Payroll_Input pinp
                                            ON ubs.PayrollInputId = pinp.Payroll_Input_Id;


                                DELETE FROM
                                #Update_Batch_Status
                                WHERE
                                    batchStatus IS NULL;

                                WITH cte_Dup
                                AS (   SELECT
                                           *,
                                           ROW_NUMBER() OVER (PARTITION BY
                                                                  userId,
                                                                  batchId,
                                                                  batchStatus,
                                                                  source,
                                                                  PackageTrackingId,
                                                                  PayrollInputId
                                                              ORDER BY
                                                                  batchId
                                                             ) AS idrank
                                       FROM
                                           #Update_Batch_Status)
                                DELETE FROM
                                cte_Dup
                                WHERE
                                    idrank > 1;

                                IF @P_Payload_Type != 1
                                    BEGIN
                                        IF @P_Report_Format = 'CSV'
                                            BEGIN
                                                SELECT
                                                    CONCAT(
                                                              'User Id', ',', 'BatchId or Package Tracking Id', ',',
                                                              'Batch Status', ',', 'Source', ',',
                                                              'Payload Received On', ','
                                                          )
                                                UNION ALL
                                                SELECT
                                                    CONCAT(
                                                              userId, ',', -- batchId, ',',
                                                              ISNULL(batchId, PackageTrackingId), ',', batchStatus,
                                                              ',', source, ',', upbs.PayloadReceived
                                                          )
                                                FROM
                                                    #Update_Batch_Status upbs;
                                            END;
                                        ELSE
                                            BEGIN
                                                SELECT
                                                    userId                             AS 'User Id',
                                                    ISNULL(batchId, PackageTrackingId) AS 'BatchId or Package Tracking Id',
                                                    batchStatus                        AS 'Batch Status',
                                                    source                             AS 'Source',
                                                    upbs.PayloadReceived               AS 'Payload Received On'
                                                FROM
                                                    #Update_Batch_Status upbs;


                                            END;
                                    END;
                            END;
                    END;

                -- Updatebatchstatus end  

                SET @i = 1;
                IF (@P_Payload_Type = 1)
                    BEGIN

                        DROP TABLE IF EXISTS #All;
                        CREATE TABLE #All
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
                                isValidSignature      BIT,
                                filingStatus          VARCHAR(5),
                                extraWithholding      DECIMAL(16, 2),
                                isMultipleJobs        DECIMAL(16, 2),
                                dependentAmounts      DECIMAL(16, 2),
                                otherIncome           DECIMAL(16, 2),
                                deductions            DECIMAL(16, 2),
                                isFwtExempt           BIT,
                                exemptExpiry          VARCHAR(5),
                                updateUser            VARCHAR(20),
                                corpTypeCombined      VARCHAR(5),
                                isLOIReceived         BIT,
                                isLOISignature        BIT,
                                isIRSReceived         BIT,
                                is1065TRFReceived     BIT,
                                comments              VARCHAR(2000),
                                corpName              VARCHAR(200),
                                fedId                 VARCHAR(50),
                                address1              VARCHAR(200),
                                isDirectDepositActive BIT,
                                batchId               VARCHAR(200),
                                middleName            VARCHAR(200),
                                productionCompany     VARCHAR(200),
                                isDDSkipped           BIT,
                                isDDReviewRequired    BIT,
                                PayLoad_Type          VARCHAR(20),
                                capspayTrackingId     VARCHAR(200),
                                documentPageNumbers   VARCHAR(20),
                                fileName              VARCHAR(200),
                                batchstaus            VARCHAR(20),
                                PayloadReceivedOn     DATE
                            );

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
                                isValidSignature,
                                PayLoad_Type,
                                capspayTrackingId,
                                documentPageNumbers,
                                fileName,
                                PayloadReceivedOn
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
                                        isValidSignature,
                                        'I9',
                                        capspayTrackingId,
                                        documentPageNumbers,
                                        fileName,
                                        PayloadReceived
                                    FROM
                                        #i9;

                        INSERT INTO #All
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
                                isSkipped,
                                PayLoad_Type,
                                capspayTrackingId,
                                documentPageNumbers,
                                fileName,
                                PayloadReceivedOn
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
                                        isSkipped,
                                        'W4',
                                        capspayTrackingId,
                                        documentPageNumbers,
                                        fileName,
                                        PayloadReceived
                                    FROM
                                        #w4;

                        INSERT INTO #All
                            (
                                zip,
                                updateUser,
                                state,
                                ssn,
                                source,
                                middleInitial,
                                lastName,
                                isValidSignature,
                                isSkipped,
                                isReviewRequired,
                                isLOISignature,
                                isLOIReceived,
                                isIRSReceived,
                                is1065TRFReceived,
                                firstName,
                                fedId,
                                eorId,
                                employeeTypeId,
                                employeeType,
                                employeeStatus,
                                country,
                                corpTypeCombined,
                                corpName,
                                comments,
                                city,
                                address1,
                                PayLoad_Type,
                                capspayTrackingId,
                                documentPageNumbers,
                                fileName,
                                PayloadReceivedOn
                            )
                                    SELECT
                                        zip,
                                        updateUser,
                                        state,
                                        ssn,
                                        source,
                                        middleInitial,
                                        lastName,
                                        isValidSignature,
                                        isSkipped,
                                        isReviewRequired,
                                        isLOISignature,
                                        isLOIReceived,
                                        isIRSReceived,
                                        is1065TRFReceived,
                                        firstName,
                                        fedId,
                                        eorId,
                                        employeeTypeId,
                                        employeeType,
                                        employeeStatus,
                                        country,
                                        corpTypeCombined,
                                        corpName,
                                        comments,
                                        city,
                                        address1,
                                        'W9',
                                        capspayTrackingId,
                                        documentPageNumbers,
                                        fileName,
                                        PayloadReceived
                                    FROM
                                        #w9;

                        INSERT INTO #All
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
                                corpName,
                                PayLoad_Type,
                                capspayTrackingId,
                                documentPageNumbers,
                                fileName,
                                PayloadReceivedOn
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
                                        corpName,
                                        'DD',
                                        capspayTrackingId,
                                        documentPageNumbers,
                                        fileName,
                                        PayloadReceived
                                    FROM
                                        #dd;

                        INSERT INTO #All
                            (
                                batchId,
                                batchstaus,
                                PayLoad_Type,
                                PayloadReceivedOn,
                                capspayTrackingId
                            )
                                    SELECT
                                        batchId,
                                        batchStatus,
                                        'BATCH_STATUS',
                                        PayloadReceived,
                                        PackageTrackingId
                                    FROM
                                        #Update_Batch_Status;

                        IF @P_Report_Format = 'CSV'
                            BEGIN
                                SELECT
                                    CONCAT(
                                              'PayLoad Type', ',', 'Batch Status', ',', 'EOR Id', ',', 'SSN', ',',
                                              'Employee Status', ',', 'Last Name', ',', 'First Name', ',',
                                              'Middle Initial', ',', 'Citizen Status', ',', 'Employee TypeId', ',',
                                              'Employee Type', ',', 'Nra ExpiryDate', ',', 'Birth Date', ',',
                                              'EOR HireDate', ',', 'Email', ',', 'Phone1', ',', 'Phone2', ',',
                                              'Source', ',', 'IsCompleted I9Received', ',', 'Address Line1', ',',
                                              'Address Line2', ',', 'City', ',', 'State', ',', 'Country', ',', 'Zip',
                                              ',', 'IsReview Required', ',', 'Is Skipped', ',', 'IsValid Signature',
                                              ',', 'Filing Status', ',', 'Extra Withholding', ',', 'IsMultiple Jobs',
                                              ',', 'Dependent Amounts', ',', 'Other Income', ',', 'Deductions', ',',
                                              'IsFwt Exempt', ',', 'Exempt Expiry', ',', 'Update User', ',',
                                              'IsLOI Received', ',', 'IsLOI Signature', ',', 'IsIRS Received', ',',
                                              'Is1065 TRF Received', ',', 'Comments', ',', 'Corp Name', ',', 'Fed Id',
                                              ',', 'Address1', ',', 'IsDirectDeposit Active', ',', 'Batch Id', ',',
                                              'Middle Name', ',', 'Production Company', ',', 'IsDD Skipped', ',',
                                              'IsDDReview Required', ',', 'Batch ID or Package Tracking Id', ',',
                                              'Document Page Numbers', ',', 'File Name', ',', 'Payload Received On'
                                          )
                                UNION ALL
                                SELECT
                                    CONCAT(
                                              PayLoad_Type, ',', batchstaus, ',', eorId, ',',
                                              CASE
                                                  WHEN ISNULL(ssn, '') = ''
                                                      THEN
                                                      ''
                                                  ELSE
                                                      IIF(@P_Is_Show_Full_SSN = 1,
                                                          ssn,
                                                          CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4)))
                                              END, ',', ',', employeeStatus, ',', lastName, ',', firstName, ',',
                                              middleInitial, ',', citizenStatus, ',', employeeTypeId, ',',
                                              employeeType, ',', nraExpiryDate, ',', birthDate, ',', eorHireDate, ',',
                                              email, ',', phone1, ',', phone2, ',', source, ',', isCompletedI9Received,
                                              ',', addressLine1, ',', addressLine2, ',', city, ',', state, ',',
                                              country, ',', zip, ',', isReviewRequired, ',', isSkipped, ',',
                                              isValidSignature, ',', filingStatus, ',', extraWithholding, ',',
                                              isMultipleJobs, ',', dependentAmounts, ',', otherIncome, ',', deductions,
                                              ',', isFwtExempt, ',', exemptExpiry, ',', updateUser, ',', isLOIReceived,
                                              ',', isLOISignature, ',', isIRSReceived, ',', is1065TRFReceived, ',',
                                              comments, ',', corpName, ',', fedId, ',', address1, ',',
                                              isDirectDepositActive, ',', batchId, ',', middleName, ',',
                                              productionCompany, ',', isDDSkipped, ',', isDDReviewRequired, ',',
                                              capspayTrackingId, ',', documentPageNumbers, ',', fileName, ',',
                                              PayloadReceivedOn, ','
                                          )
                                FROM
                                    #All;
                            END;
                        ELSE
                            BEGIN

                                SELECT
                                    PayLoad_Type                       AS 'PayLoad Type',
                                    batchstaus                         AS 'Batch Status',
                                    eorId                              AS 'EOR Id',
                                    CASE
                                        WHEN ISNULL(ssn, '') = ''
                                            THEN
                                            ''
                                        ELSE
                                            IIF(@P_Is_Show_Full_SSN = 1, ssn, CONCAT('xxx-xx-', SUBSTRING(ssn, 6, 4)))
                                    END                                AS 'SSN',
                                    employeeStatus                     AS 'Employee Status',
                                    lastName                           AS 'Last Name',
                                    firstName                          AS 'First Name',
                                    middleInitial                      AS 'Middle Initial',
                                    citizenStatus                      AS 'Citizen Status',
                                    employeeTypeId                     AS 'Employee TypeId',
                                    employeeType                       AS 'Employee Type',
                                    nraExpiryDate                      AS 'Nra ExpiryDate',
                                    birthDate                          AS 'Birth Date',
                                    eorHireDate                        AS 'EOR HireDate',
                                    email                              AS 'Email',
                                    phone1                             AS 'Phone1',
                                    phone2                             AS 'Phone2',
                                    source                             AS 'Source',
                                    isCompletedI9Received              AS 'IsCompleted I9Received',
                                    addressLine1                       AS 'Address Line1',
                                    addressLine2                       AS 'Address Line2',
                                    city                               AS 'City',
                                    state                              AS 'State',
                                    country                            AS 'Country',
                                    zip                                AS 'Zip',
                                    isReviewRequired                   AS 'IsReview Required',
                                    isSkipped                          AS 'Is Skipped',
                                    isValidSignature                   AS 'IsValid Signature',
                                    filingStatus                       AS 'Filing Status',
                                    extraWithholding                   AS 'Extra Withholding',
                                    isMultipleJobs                     AS 'IsMultiple Jobs',
                                    dependentAmounts                   AS 'Dependent Amounts',
                                    otherIncome                        AS 'Other Income',
                                    deductions                         AS 'Deductions',
                                    isFwtExempt                        AS 'IsFwt Exempt',
                                    exemptExpiry                       AS 'Exempt Expiry',
                                    updateUser                         AS 'Update User',
                                    isLOIReceived                      AS 'IsLOI Received',
                                    isLOISignature                     AS 'IsLOI Signature',
                                    isIRSReceived                      AS 'IsIRS Received',
                                    is1065TRFReceived                  AS 'Is1065 TRF Received',
                                    comments                           AS 'Comments',
                                    corpName                           AS 'Corp Name',
                                    fedId                              AS 'Fed Id',
                                    address1                           AS 'Address1',
                                    isDirectDepositActive              AS 'IsDirectDeposit Active',
                                    ISNULL(batchId, capspayTrackingId) AS 'Batch Id or Package Tracking Id',
                                    middleName                         AS 'Middle Name',
                                    productionCompany                  AS 'Production Company',
                                    isDDSkipped                        AS 'IsDD Skipped',
                                    isDDReviewRequired                 AS 'IsDDReview Required',
                                    documentPageNumbers                AS 'Document Page Numbers',
                                    fileName                           AS 'File Name',
                                    PayloadReceivedOn                  AS 'Payload Received On'
                                FROM
                                    #All;
                            END;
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
        DROP TABLE IF EXISTS #Update_Batch_Status;

    END;


