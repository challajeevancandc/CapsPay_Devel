
DROP TABLE IF EXISTS #tmp;
SELECT
        pb.Batch_Id,
        cpinp.Payroll_Input,
        cpinp.Payroll_Input_Type,
        cpinp.Created_On,
        cpinp.Updated_On,
        cpinp.Is_Processed,
        cpinp.Is_Errored,
        cpinp.Exception
INTO    #tmp
FROM
        CapsPay.Payroll_Input pinp
    JOIN
        CapsPay.Pa_Batch      pb
            ON pb.Payroll_Input_Id = pinp.Payroll_Input_Id
               AND pb.Is_Deleted = 0
    JOIN
        CapsPay.Payroll_Input cpinp
            ON cpinp.Package_Tracking_Id = pinp.Package_Tracking_Id
WHERE
        pb.Batch_Id =1677801-- 1676421
ORDER BY
        1 DESC;


SELECT DISTINCT
       timecardHeaderId,
       code,
       name,
       isReworkRequired,
       t.Created_On,
       t.Updated_On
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
                   isReworkRequired BIT '$.isReworkRequired'
               )
    CROSS APPLY
       OPENJSON(capspayTimecardHeader)
           WITH
               (
                   timecardHeaderId BIGINT '$.timecardHeaderId',
                   employee NVARCHAR(MAX) '$.employee' AS JSON
               )
    CROSS APPLY
       OPENJSON(employee)
           WITH
               (
                   code VARCHAR(20) '$.code',
                   name VARCHAR(200) '$.name'
               )
WHERE
       t.Payroll_Input_Type = 'TIMECARD_REVIEW';

SELECT DISTINCT
       t.Payroll_Input_Type,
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
       deleted,
       updateUser,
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
                   employeeStatus VARCHAR(10) '$.employeeStatus',
                   lastName VARCHAR(100) '$.lastName',
                   firstName VARCHAR(100) '$.firstName',
                   middleInitial VARCHAR(100) '$.middleInitial',
                   citizenStatus VARCHAR(100) '$.citizenStatus',
                   employeeTypeId VARCHAR(100) '$.employeeTypeId',
                   employeeType VARCHAR(100) '$.employeeType',
                   nraExpiryDate VARCHAR(100) '$.nraExpiryDate',
                   birthDate VARCHAR(100) '$.birthDate',
                   eorHireDate VARCHAR(100) '$.eorHireDate',
                   email VARCHAR(100) '$.email',
                   phone1 VARCHAR(100) '$.phone1',
                   phone2 VARCHAR(100) '$.phone2',
                   source VARCHAR(100) '$.source',
                   deleted VARCHAR(100) '$.deleted',
                   updateUser VARCHAR(100) '$.updateUser',
                   isCompletedI9Received VARCHAR(100) '$.isCompletedI9Received',
                   addressLine1 VARCHAR(100) '$.addressLine1',
                   addressLine2 VARCHAR(100) '$.addressLine2',
                   city VARCHAR(100) '$.city',
                   state VARCHAR(100) '$.state',
                   country VARCHAR(100) '$.country',
                   zip VARCHAR(100) '$.zip',
                   isReviewRequired VARCHAR(100) '$.isReviewRequired',
                   isSkipped VARCHAR(100) '$.isSkipped',
                   isValidSignature VARCHAR(100) '$.isValidSignature'
               )
WHERE
       t.Payroll_Input_Type IN (
                                   'CREATE_I9_EMPLOYEE', 'UPDATE_I9_EMPLOYEE'
                               );

SELECT
    t.Payroll_Input_Type,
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
    deleted,
    updateUser,
    source,
    ssn,
    lastName,
    firstName,
    middleInitial,
    addressLine1,
    addressLine2,
    city,
    state,
    country,
    zip,
    isReviewRequired,
    isSkipped,
    isSameAsPermanentAddress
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
                employeeTypeId VARCHAR(20) '$.employeeTypeId',
                filingStatus VARCHAR(20) '$.filingStatus',
                extraWithholding VARCHAR(20) '$.extraWithholding',
                isMultipleJobs VARCHAR(20) '$.isMultipleJobs',
                dependentAmounts VARCHAR(20) '$.dependentAmounts',
                otherIncome VARCHAR(20) '$.otherIncome',
                deductions VARCHAR(20) '$.deductions',
                employeeType VARCHAR(20) '$.employeeType',
                isFwtExempt VARCHAR(20) '$.isFwtExempt',
                exemptExpiry VARCHAR(20) '$.exemptExpiry',
                deleted VARCHAR(20) '$.deleted',
                updateUser VARCHAR(20) '$.updateUser',
                source VARCHAR(20) '$.source',
                ssn VARCHAR(20) '$.ssn',
                lastName VARCHAR(20) '$.lastName',
                firstName VARCHAR(20) '$.firstName',
                middleInitial VARCHAR(20) '$.middleInitial',
                addressLine1 VARCHAR(20) '$.addressLine1',
                addressLine2 VARCHAR(20) '$.addressLine2',
                city VARCHAR(20) '$.city',
                state VARCHAR(20) '$.state',
                country VARCHAR(20) '$.country',
                zip VARCHAR(20) '$.zip',
                isReviewRequired VARCHAR(20) '$.isReviewRequired',
                isSkipped VARCHAR(20) '$.isSkipped',
                isSameAsPermanentAddress VARCHAR(20) '$.isSameAsPermanentAddress'
            )
WHERE
    t.Payroll_Input_Type IN (
                                'CREATE_W4_EMPLOYEE', 'UPDATE_W4_EMPLOYEE'
                            );


						

SELECT  

'DD_BY_FORM' AS payroll_input_type,
isDirectDepositActive,
batchId,
ssn,
firstName ,
	middleName ,
	lastName ,
	employeeTypeId ,
	--productionCompany ,
	isDDSkipped,
	isDDReviewRequired ,
	updateUser,
	SOURCE ,
	fedId ,
	corpName ,
	--childPackageTrackingId ,
	documentPageNumbers ,
	bankName ,
	bankRoute ,
	accountType ,
	bankAccount ,
	limitAmount ,
	SEQUENCE ,
	isPaperlessCheckStub ,
	splitBy ,
	percentAmount ,
	isDDTermination ,
	comments ,
	employeeSignature 
FROM
    #tmp t
    CROSS APPLY
    OPENJSON(t.Payroll_Input)
        WITH
            (
                ddFormDto NVARCHAR(MAX) '$.ddFormDto' AS JSON
            )
    CROSS APPLY
	OPENJSON(ddFormDto)
	WITH (
	isDirectDepositActive BIT '$.isDirectDepositActive',
	batchId BIGINT '$.batchId',
	ssn  VARCHAR(10) '$.ssn',
	firstName VARCHAR(100) '$.firstName' ,
	middleName VARCHAR(100) '$.middleName',
	lastName VARCHAR(100) '$.lastName',
	employeeTypeId bigint  '$.employeeTypeId',
	isDDSkipped bit '$.isDDSkipped',
	isDDReviewRequired bit '$.isDDReviewRequired',
	updateUser INT '$.updateUser',
	SOURCE varchar(100) '$.SOURCE',
	fedId bigint  '$.fedId',
	corpName varchar(10) '$.corpName',
	directDeposits NVARCHAR(MAX) '$.directDeposits' AS json
	)
	CROSS APPLY
    OPENJSON(directDeposits)

	WITH
    (
	documentPageNumbers VARCHAR(100) '$.documentPageNumbers',
	bankName VARCHAR(100) '$.bankName',
	bankRoute VARCHAR(100) '$.bankRoute',
	accountType VARCHAR(100) '$.accountType',
	bankAccount VARCHAR(100) '$.bankAccount',
	limitAmount decimal(10,2) '$.limitAmount',
	SEQUENCE INT '$.SEQUENCE',
	isPaperlessCheckStub BIT '$.isPaperlessCheckStub',
	splitBy VARCHAR(100) '$.splitBy',
	percentAmount decimal(10,2) '$.percentAmount',
	isDDTermination BIT '$.isDDTermination',
	comments VARCHAR(100) '$.comments',
	employeeSignature VARCHAR(100) '$.employeeSignature'
	)
	WHERE  t.Payroll_Input_Type ='DD_BY_FORM'
	
/*
DROP TABLE IF EXISTS #tmpbatchstatus
SELECT 
pinp.Payroll_Input_Id
,pinp.Payroll_Input
,pinp.Created_On
,pinp.Updated_On
INTO #tmpbatchstatus
FROM CapsPay.Payroll_Input pinp 
WHERE pinp.Payroll_Input_Id=431144


SELECT batchid,batchStatus,source,Payroll_Input_Id,Created_On,Updated_On
FROM #tmpbatchstatus 
CROSS APPLY
OPENJSON(Payroll_Input)
WITH(
batchId BIGINT '$.batchId' ,
batchStatus VARCHAR(100) '$.batchStatus',
source varchar(100) '$.source'
)
*/

--SELECT * FROM #tmp
SELECT 
t.Payroll_Input_Type,
eorEmployeeId ,
eorEmployeeMasterId,
eorId,
ssn,
employeeStatus,
lastName,
firstName,
middleInitial,
employeeTypeId,
employeeType,
corpTypeW9,
corpTypeCombined,
payFrequency,
updateUser,
SOURCE,
isReviewRequired,
isSkipped,
notes,
isValidSignature,
isLOIReceived,
isLOISignature,
isIRSReceived ,
is1065TRFReceived,
comments,
eorEmployeeCorporationId,
eorId ,
corpName,
fedId ,
address1 ,
addres2,
city,
STATE,
zip,
country,
isActive,
deleted ,
updateCount,
updateDatetime ,
updateUser,
eorEmployeeCorporationStateDtoList 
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
	WITH (
	
	    eorEmployeeId INT '$.eorEmployeeId',
		eorEmployeeMasterId INT '$.eorEmployeeMasterId',
		eorId TINYINT '$.eorId',
		ssn  varchar(10) '$.ssn',
		employeeStatus  varchar(2) '$.employeeStatus',
		lastName varchar(50) '$.lastName',
		firstName varchar(50) '$.firstName',
		middleInitial varchar(2) '$.middleInitial',
		employeeTypeId INT '$.employeeTypeId',
		employeeType VARCHAR(5) '$.employeeType',
		corpTypeW9 varchar(50) '$.corpTypeW9',
		corpTypeCombined  VARCHAR(10)'$.corpTypeCombined',
		payFrequency varchar(2) '$.payFrequency',
		updateUser bigint '$.updateUser',
		SOURCE varchar(50) '$.SOURCE',
        isReviewRequired bigint '$.isReviewRequired',
		isSkipped bigint '$.isSkipped',
		notes varchar(500) '$.notes',
		isValidSignature bit '$.isValidSignature',
		isLOIReceived bit '$.isLOIReceived',
		isLOISignature bit '$.isLOISignature',
		isIRSReceived bit '$.isIRSReceived',
		is1065TRFReceived bit '$.is1065TRFReceived',
		comments NVARCHAR(255) '$.comments',
		onboardingEorEmployeeCorporationDto NVARCHAR(MAX) '$.onboardingEorEmployeeCorporationDto' AS json
	)
	CROSS APPLY
    OPENJSON(onboardingEorEmployeeCorporationDto)

	WITH
    (
	        eorEmployeeCorporationId INT  '$.eorEmployeeCorporationId',
			eorId TINYINT '$.eorId',
		    corpName varchar(45) '$.corpName',
			fedId varchar(10) '$.fedId',
			address1 varchar(200) '$.address1',
			address2 varchar(200) '$.address2',
			city varchar(50) '$.city',
		    STATE varchar(2) '$.STATE',
			zip varchar(10) '$.zip',
			country varchar(2) '$.country',
			isActive BIT '$.isActive',
			deleted BIT '$.deleted',
			updateCount INT '$.updateCount',
			updateDatetime DATETIME '$.updateDatetime',
			updateUser BIGINT '$.updateUser',
			eorEmployeeCorporationStateDtoList VARCHAR(50) '$.eorEmployeeCorporationStateDtoList'
	)
	WHERE  t.Payroll_Input_Type ='UPDATE_W9_EMPLOYEE'