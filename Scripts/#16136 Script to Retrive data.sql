DECLARE @P_Start_Date DATE = '01/01/2023',
        @P_End_Date DATE = '04/04/2023';
BEGIN
    DROP TABLE IF EXISTS #whiletest;
    CREATE TABLE #whiletest
    (
        id BIGINT IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
        Payroll_Input_Id BIGINT,
        [Payroll_Input] [VARCHAR](MAX) NULL,
        [Created_On] [DATETIME] NULL,
        payrollInputType VARCHAR(1)
    );



    DROP TABLE IF EXISTS #emp_list;
    CREATE TABLE #emp_list
    (
        eorEmployeeId INT,
        eorEmployeeMasterId INT,
        eorId INT,
        ssn VARCHAR(30),
        employeeStatus VARCHAR(10),
        lastName VARCHAR(50),
        firstName VARCHAR(50),
        middleInitial VARCHAR(50),
        citizenStatus VARCHAR(50),
        employeeTypeId VARCHAR(100),
        employeeType VARCHAR(50),
        nraExpiryDate VARCHAR(50),
        birthDate VARCHAR(50),
        eorHireDate VARCHAR(50),
        email VARCHAR(50),
        phone1 VARCHAR(50),
        phone2 VARCHAR(50),
        source VARCHAR(50),
        expenses VARCHAR(50),
        deleted BIT,
        updateUser VARCHAR(20),
        isCompletedI9Received INT,
        addressLine1 VARCHAR(250),
        addressLine2 VARCHAR(250),
        city VARCHAR(50),
        state VARCHAR(10),
        country VARCHAR(10),
        zip VARCHAR(20),
        Is_I9 INT
            DEFAULT ((0)),
        Is_W4 INT
            DEFAULT ((0)),
        typeOfRequest VARCHAR(1),
        requestProcessedOn DATETIME,
        id INT,
        batchId BIGINT,
        filingStatus INT,
        extraWithholding VARCHAR(50),
        isMultipleJobs VARCHAR(50),
        dependentAmounts VARCHAR(50),
        otherIncome VARCHAR(50),
        deductions VARCHAR(50),
        mEmployeeType VARCHAR(50),
        exemptExpiry VARCHAR(50),
        mAddressLine1 VARCHAR(250),
        mAddressLine2 VARCHAR(250),
        mCity VARCHAR(50),
        mState VARCHAR(10),
        mCountry VARCHAR(10),
        mZip VARCHAR(20),
        isReviewRequired VARCHAR(5),
        isSkipped VARCHAR(5),
        mIsReviewRequired VARCHAR(5),
        mIsSkipped VARCHAR(5)
    );



    INSERT INTO #whiletest
    (
        Payroll_Input,
        Created_On,
        Payroll_Input_Id,
        payrollInputType
    )
    SELECT Payroll_Input,
           Created_On,
           pay.Payroll_Input_Id,
           IIF(Payroll_Input_Type = 'CREATE_EMPLOYEE', 'C', 'U') AS payrollInputType
    FROM CapsPay.Payroll_Input pay
    WHERE Payroll_Input_Type IN ( 'CREATE_EMPLOYEE', 'UPDATE_EMPLOYEE' )
          AND DATEADD(DAY, 0, Created_On) >= @P_Start_Date
          AND DATEADD(DAY, 0, Created_On) <= @P_End_Date;



    DECLARE @Counter INT =
            (
                SELECT COUNT(1)FROM #whiletest
            );
    DECLARE @j INT = 1;
    WHILE (@j <= @Counter)
    BEGIN

        DECLARE @json VARCHAR(MAX) =
                (
                    SELECT Payroll_Input FROM #whiletest WHERE id = @j
                );

        DECLARE @payrollInputType VARCHAR(1) =
                (
                    SELECT payrollInputType FROM #whiletest WHERE id = @j
                );

        DECLARE @requestProcessedOn DATETIME =
                (
                    SELECT Created_On FROM #whiletest WHERE id = @j
                );

        INSERT INTO #emp_list
        (
            eorEmployeeId,
            eorEmployeeMasterId,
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
            expenses,
            deleted,
            updateUser,
            isCompletedI9Received,
            addressLine1,
            addressLine2,
            city,
            state,
            country,
            zip,
            Is_I9,
            Is_W4,
            typeOfRequest,
            requestProcessedOn,
            id,
            batchId,
            filingStatus,
            extraWithholding,
            isMultipleJobs,
            dependentAmounts,
            otherIncome,
            deductions,
            mEmployeeType,
            exemptExpiry,
            mAddressLine1,
            mAddressLine2,
            mCity,
            mState,
            mCountry,
            mZip,
            isReviewRequired,
            isSkipped,
            mIsReviewRequired,
            mIsSkipped
        )
        SELECT eorEmployeeId,
               eorEmployeeMasterId,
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
               expenses,
               deleted,
               updateUser,
               isCompletedI9Received,
               addressLine1,
               addressLine2,
               city,
               state,
               country,
               zip,
               1 AS Is_I9,
               0 AS Is_W4,
               @payrollInputType,
               @requestProcessedOn,
               @j,
               batchId,
               filingStatus,
               extraWithholding,
               isMultipleJobs,
               dependentAmounts,
               otherIncome,
               deductions,
               NULL AS mEmployeeType,
               exemptExpiry,
               NULL AS mAddressLine1,
               NULL AS mAddressLine2,
               NULL AS mCity,
               NULL AS mState,
               NULL AS mCountry,
               NULL AS mZip,
               isReviewRequired,
               isSkipped,
               NULL AS mIsReviewRequired,
               NULL AS mIsSkipped
        FROM
            OPENJSON(@json, '$.i9FormDto')
            WITH
            (
                eorEmployeeId INT '$.eorEmployeeId',
                eorEmployeeMasterId INT '$.eorEmployeeMasterId',
                eorId INT '$.eorId',
                ssn VARCHAR(20) '$.ssn',
                employeeStatus VARCHAR(10) '$.employeeStatus',
                lastName VARCHAR(50) '$.lastName',
                firstName VARCHAR(50) '$.firstName',
                middleInitial VARCHAR(50) '$.middleInitial',
                citizenStatus VARCHAR(50) '$.citizenStatus',
                employeeTypeId VARCHAR(100) '$.employeeTypeId',
                employeeType VARCHAR(50) '$.employeeType',
                nraExpiryDate VARCHAR(50) '$.nraExpiryDate',
                birthDate VARCHAR(50) '$.birthDate',
                eorHireDate VARCHAR(50) '$.eorHireDate',
                email VARCHAR(250) '$.email',
                phone1 VARCHAR(50) '$.phone1',
                phone2 VARCHAR(50) '$.phone2',
                source VARCHAR(50) '$.source',
                expenses VARCHAR(50) '$.Reimbursement',
                deleted BIT '$.deleted',
                updateUser VARCHAR(20) '$.updateUser',
                isCompletedI9Received INT '$.isCompletedI9Received',
                addressLine1 VARCHAR(250) '$.addressLine1',
                addressLine2 VARCHAR(250) '$.addressLine2',
                city VARCHAR(50) '$.city',
                state VARCHAR(10) '$.state',
                country VARCHAR(10) '$.country',
                zip VARCHAR(20) '$.zip',
                filingStatus VARCHAR(50) '$.filingStatus',
                extraWithholding VARCHAR(50) '$.extraWithholding',
                isMultipleJobs VARCHAR(50) '$.isMultipleJobs',
                dependentAmounts VARCHAR(50) '$.dependentAmounts',
                otherIncome VARCHAR(50) '$.otherIncome',
                deductions VARCHAR(50) '$.deductions',
                mEmployeeType VARCHAR(50) '$.employeeType',
                isFwtExempt VARCHAR(10) '$.isFwtExempt',
                exemptExpiry VARCHAR(10) '$.exemptExpiry',
                maddressLine1 VARCHAR(250) '$.addressLine1',
                mAddressLine2 VARCHAR(250) '$.addressLine2',
                mCity VARCHAR(50) '$.city',
                mState VARCHAR(10) '$.state',
                mCountry VARCHAR(10) '$.country',
                mZip VARCHAR(20) '$.zip',
                isReviewRequired VARCHAR(5) '$.isReviewRequired',
                isSkipped VARCHAR(5) '$.isSkipped',
                mIsReviewRequired VARCHAR(5) '$.mIsReviewRequired',
                mIsSkipped VARCHAR(5) '$.mIsSkipped'
            ),
            OPENJSON(@json, '$.packageTrackingDetailsDto')
            WITH
            (
                batchId VARCHAR(20) '$.capspayTrackingId'
            )
        UNION ALL
        SELECT eorEmployeeId,
               eorEmployeeMasterId,
               eorId,
               ssn,
               NULL AS employeeStatus,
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
               expenses,
               deleted,
               updateUser,
               isCompletedI9Received,
               NULL AS addressLine1,
               NULL AS addressLine2,
               NULL AS city,
               NULL AS state,
               NULL AS country,
               NULL AS zip,
               0 AS Is_I9,
               1 AS Is_W4,
               @payrollInputType,
               @requestProcessedOn,
               @j,
               batchId,
               filingStatus,
               extraWithholding,
               isMultipleJobs,
               dependentAmounts,
               otherIncome,
               deductions,
               mEmployeeType,
               exemptExpiry,
               maddressLine1,
               mAddressLine2,
               mCity,
               mState,
               mCountry,
               mZip,
               NULL AS isReviewRequired,
               NULL AS isSkipped,
               mIsReviewRequired,
               mIsSkipped
        FROM
            OPENJSON(@json, '$.w4FormDto')
            WITH
            (
                eorEmployeeId INT '$.eorEmployeeId',
                eorEmployeeMasterId INT '$.eorEmployeeMasterId',
                eorId INT '$.eorId',
                ssn VARCHAR(20) '$.ssn',
                employeeStatus VARCHAR(10) '$.employeeStatus',
                lastName VARCHAR(50) '$.lastName',
                firstName VARCHAR(50) '$.firstName',
                middleInitial VARCHAR(50) '$.middleInitial',
                citizenStatus VARCHAR(50) '$.citizenStatus',
                employeeTypeId VARCHAR(100) '$.employeeTypeId',
                employeeType VARCHAR(50) '$.employeeType',
                nraExpiryDate VARCHAR(50) '$.nraExpiryDate',
                birthDate VARCHAR(50) '$.birthDate',
                eorHireDate VARCHAR(50) '$.eorHireDate',
                email VARCHAR(250) '$.email',
                phone1 VARCHAR(50) '$.phone1',
                phone2 VARCHAR(50) '$.phone2',
                source VARCHAR(50) '$.source',
                expenses VARCHAR(50) '$.Reimbursement',
                deleted BIT '$.deleted',
                updateUser VARCHAR(20) '$.updateUser',
                isCompletedI9Received INT '$.isCompletedI9Received',
                addressLine1 VARCHAR(250) '$.addressLine1',
                addressLine2 VARCHAR(250) '$.addressLine2',
                city VARCHAR(50) '$.city',
                state VARCHAR(10) '$.state',
                country VARCHAR(10) '$.country',
                zip VARCHAR(20) '$.zip',
                filingStatus VARCHAR(50) '$.filingStatus',
                extraWithholding VARCHAR(50) '$.extraWithholding',
                isMultipleJobs VARCHAR(50) '$.isMultipleJobs',
                dependentAmounts VARCHAR(50) '$.dependentAmounts',
                otherIncome VARCHAR(50) '$.otherIncome',
                deductions VARCHAR(50) '$.deductions',
                mEmployeeType VARCHAR(50) '$.employeeType',
                isFwtExempt VARCHAR(10) '$.isFwtExempt',
                exemptExpiry VARCHAR(10) '$.exemptExpiry',
                maddressLine1 VARCHAR(250) '$.addressLine1',
                mAddressLine2 VARCHAR(250) '$.addressLine2',
                mCity VARCHAR(50) '$.city',
                mState VARCHAR(10) '$.state',
                mCountry VARCHAR(10) '$.country',
                mZip VARCHAR(20) '$.zip',
                isReviewRequired VARCHAR(5) '$.isReviewRequired',
                isSkipped VARCHAR(5) '$.isSkipped',
                mIsReviewRequired VARCHAR(5) '$.mIsReviewRequired',
                mIsSkipped VARCHAR(5) '$.mIsSkipped'
            ),
            OPENJSON(@json, '$.packageTrackingDetailsDto')
            WITH
            (
                batchId VARCHAR(20) '$.capspayTrackingId'
            );

        SET @j = @j + 1;
    END;




--    SELECT batchId,
--           COUNT(*) AS sss
--    FROM #emp_list WHERE 
--	batchId=1452347
--    GROUP BY batchId
--	ORDER BY 2 desc;

--	SELECT typeOfRequest,* FROM #emp_list WHERE batchId=1452347 AND Is_I9=1
	
--	SELECT typeOfRequest,* FROM #emp_list WHERE batchId=1452347 AND Is_I9=0

--	SELECT emp.batchId,COUNT(*)
--FROM #emp_list emp
--WHERE LEN(ISNULL(emp.ssn,''))<9

--GROUP BY emp.batchId



--SELECT *
--FROM CapsPay.Su_Text txt
--WHERE txt.Updated_By=40299 AND txt.Parent_Table='EOREM'
--AND txt.Comment NOT LIKE '%Timecard page number%'
--AND txt.Comment NOT LIKE '%The Address has been modified in the batch%'

--    --SELECT * FROM #whiletest WHERE Payroll_Input LIKE '%512470622%'--id BETWEEN 1750 AND 1755
--    --SELECT ssn,SUM(Is_I9+Is_W4) AS sss
--    --FROM #emp_list 

--    --GROUP BY 
--    --ssn
--    --HAVING
--    --SUM(Is_I9+Is_W4)>2

--    SELECT *
--    FROM #emp_list emp;
END;

--SELECT * FROM #whiletest WHERE id IN (7)

--SELECT * FROM #emp_list
--WHERE ssn='223365526'