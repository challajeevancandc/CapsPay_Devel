SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_validate_user_access_for_eor_employee
    @P_Eor_Employee_Data VARCHAR(MAX),
    @P_Tab VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DECLARE @Eor_Employee_Id INT,
            @Is_Valid BIT = 1,
            @json_user VARCHAR(MAX);
    SET @json_user = @P_Eor_Employee_Data;
    DROP TABLE IF EXISTS #user;
    CREATE TABLE #user
    (
        updateUser INT
    );
    INSERT INTO #user
    (
        updateUser
    )
    SELECT updateUser
    FROM
        OPENJSON(@json_user)
        WITH
        (
            updateUser INT '$.updateUser'
        );
    DROP TABLE IF EXISTS #userrolsecurables;
    SELECT DISTINCT
           sec.Security_Securable_Id,
           sec.Securable_Name,
           sec.Description,
           rol.Role_Name,
           rol.Description AS rol_Description,
           usr.Security_User_Id
    INTO #userrolsecurables
    FROM CapsPay.Sys_Security_User usr
        JOIN CapsPay.Sys_Security_User_Role usrrol
            ON usrrol.Security_User_Id = usr.Security_User_Id
               AND usrrol.Is_Deleted = 0
        JOIN CapsPay.Sys_Security_Role rol
            ON rol.Security_Role_Id = usrrol.Security_Role_Id
               AND rol.Is_Deleted = 0
        JOIN CapsPay.Sys_Security_Role_Securable rolsec
            ON rolsec.Security_Role_Id = rol.Security_Role_Id
               AND rolsec.Is_Deleted = 0
        JOIN CapsPay.Sys_Security_Securable sec
            ON sec.Security_Securable_Id = rolsec.Security_Securable_Id
               AND sec.Is_Deleted = 0
    WHERE usr.Security_User_Id IN
          (
              SELECT TOP 1 updateUser FROM #user
          );
    IF EXISTS
    (
        SELECT *
        FROM CapsPay.Sys_Security_User_Role
        WHERE Security_User_Id =
        (
            SELECT TOP 1 updateUser FROM #user
        )
              AND Security_Role_Id = 1
    )
    BEGIN
        SELECT 1 AS isValid;
        RETURN;
    END;
    IF (@P_Tab = 'EOR')
    BEGIN
        DECLARE @json VARCHAR(MAX);
        SET @json = @P_Eor_Employee_Data;
        DROP TABLE IF EXISTS #newdata;
        CREATE TABLE #newdata
        (
            eorEmployeeId INT,
            eorEmployeeMasterId INT,
            eorId tinyint,
            ssn VARCHAR(20),
            alternateEmployeeID VARCHAR(20),
            employeeStatus VARCHAR(10),
            termDate DATETIME,
            lastName VARCHAR(50),
            firstName VARCHAR(50),
            middleInitial VARCHAR(5),
            gender VARCHAR(5),
            citizenStatus VARCHAR(5),
            employeeTypeId SMALLINT,
            employeeType VARCHAR(10),
            eorEmployeeCorporationId INT,
            isAllowFedW4Override BIT,
            nraExpiryDate DATE,
            birthDate DATE,
            eorHireDate DATE,
            ethnicity VARCHAR(5),
            email VARCHAR(100),
            phone1 VARCHAR(30),
            phone2 VARCHAR(30),
            isPayToAgent BIT,
            agentId INT,
            agentName VARCHAR(40),
            agentNum VARCHAR(10),
            warningMessage VARCHAR(300),
            payFrequency VARCHAR(5),
            isExpenseOnSepCheck BIT,
            checkMemo VARCHAR(200),
            source VARCHAR(20),
            homeVenue VARCHAR(20),
            homeDivision VARCHAR(20),
            homeDepartment VARCHAR(20),
            clientId INT,
            clientName VARCHAR(200),
            clientHireDate DATE,
            rehireDate DATE,
            clientTermDate1 DATE,
            clientTermDate2 DATE,
            isSsnVerified BIT,
            deleted BIT,
            employeeDeleted BIT,
            updateCount INT,
            employeeUpdateCount INT,
            updateUser INT,
            userId VARCHAR(20),
            updateDatetime DATETIME,
            clientEmployeeAlternateID INT,
            pEorEmployeeAddressId BIGINT,
            pAddressType VARCHAR(5),
            pEffectiveDate DATETIME,
            pAddressLine1 VARCHAR(100),
            pAddressLine2 VARCHAR(100),
            pCity VARCHAR(80),
            pState VARCHAR(5),
            pCountry VARCHAR(5),
            pZip VARCHAR(10),
            pAddressGeocode VARCHAR(50),
            pMunicipalityCode VARCHAR(15),
            pSchoolDistrictCode VARCHAR(15),
            pTransitDistrictCode VARCHAR(15),
            pIsMailingActive BIT,
            pDeleted BIT,
            pUpdateCount INT,
            pUserId VARCHAR(20),
            pUpdateDatetime DATETIME,
            permanentAddressIsLatest BIT,
            mailingEorEmployeeAddressId BIGINT,
            mailingAddressType VARCHAR(5),
            mailingEffectiveDate DATETIME,
            mailingAddressLine1 VARCHAR(100),
            mailingAddressLine2 VARCHAR(100),
            mailingCity VARCHAR(80),
            mailingState VARCHAR(5),
            mailingCountry VARCHAR(5),
            mailingZip VARCHAR(10),
            mailingAddressGeocode VARCHAR(15),
            mailingMunicipalityCode VARCHAR(15),
            mailingSchoolDistrictCode VARCHAR(15),
            mailingTransitDistrictCode VARCHAR(15),
            mailingIsMailingActive BIT,
            mailingDeleted BIT,
            mailingUpdateCount INT,
            mailingUserId VARCHAR(20),
            mailingUpdateDatetime DATETIME,
            mailingAddressIsLatest BIT,
            eorEmployeeW4FederalId BIGINT,
            w4FederalFilingStatus VARCHAR(5),
            w4FederalNumAllowances smallint,
            w4FederalAdditionalWh DECIMAL(16,2),
            w4FederalIsFwtExempt BIT,
            w4FederalExemptExpiry DATE,
            w4FederalIsSuiResState BIT,
            w4FederalIsSpecifySuiState BIT,
            w4FederalSuiState VARCHAR(10),
            w4FederalEffectiveDate DATETIME,
            w4FederalIsIrsStatusLock BIT,
            w4FederalDeleted BIT,
            w4FederalUpdateCount INT,
            w4FederalUserId VARCHAR(20),
            w4FederalUpdateDatetime DATETIME,
            w4FederalIsLatest BIT,
            eorEmployeeCurrentW4FederalId BIGINT,
            currentW4FederalFilingStatus VARCHAR(50),
            currentW4FederalExtraWithholding DECIMAL(16,2),
            currentW4FederalIsMultipleJobs BIT,
            currentW4FederalDependentAmounts DECIMAL(16,2),
            currentW4FederalOtherIncome DECIMAL(16,2),
            currentW4FederalDeductions DECIMAL(16,2),
            currentW4FederalIsFwtExempt BIT,
            currentW4FederalExemptExpiry DATE,
            currentW4FederalIsSuiResState BIT,
            currentW4FederalIsSpecifySuiState BIT,
            currentW4FederalSuiState VARCHAR(5),
            currentW4FederalEffectiveDate DATETIME,
            currentW4FederalIsIrsStatusLock BIT,
            currentW4FederalDeleted BIT,
            currentW4FederalUpdateCount INT,
            currentW4FederalUserId VARCHAR(20),
            currentW4FederalUpdateDatetime DATETIME,
            currentW4FederalIsLatest BIT,
            currentW4FederalJobPensionTotal DECIMAL(16,2),
            --eorEmployeeCorporationDto VARCHAR(8000),
            [message] VARCHAR(8000),
            isEmployeePaid BIT,
            isDirectDeposit BIT,
            isCompletedI9Received BIT,
            --eorEmployeeEmergencyContactDto VARCHAR(8000),
            projectId INT,
            isEmergencyContactFormEmpty BIT,
            isW9Received BIT,
            includeGTLIncomeInFIT INT,
            isEmployeeNewRegistration BIT,
            isW9VerificationSuccess BIT,
            isEmployeeExistInETC BIT,
            corpType VARCHAR(10),
            lastW9VerifiedDate DATE,
            inactiveCorpEmployeeId INT,
            w2EmployeeId INT,
            inactiveEmployeeLOCorpId INT,
            paystubNotificationOptIn BIT,
			isPaperlessW2OptIn BIT,
            isLOIReceived BIT,
            isLOIReceivedDate DATE,
            isLOIExpiryDate DATE,
            loiUserId INT,
            loiUpdatedBy INT,
            loiUpdateDatetime DATETIME,
            newEorEmployee VARCHAR(20)
			        );
        INSERT INTO #newdata
        (
            eorEmployeeId,
            eorEmployeeMasterId,
            eorId,
            ssn,
            alternateEmployeeID,
            employeeStatus,
            termDate,
            lastName,
            firstName,
            middleInitial,
            gender,
            citizenStatus,
            employeeTypeId,
            employeeType,
            eorEmployeeCorporationId,
            isAllowFedW4Override,
            nraExpiryDate,
            birthDate,
            eorHireDate,
            ethnicity,
            email,
            phone1,
            phone2,
            isPayToAgent,
            agentId,
            agentName,
            agentNum,
            warningMessage,
            payFrequency,
            isExpenseOnSepCheck,
            checkMemo,
            source,
            homeVenue,
            homeDivision,
            homeDepartment,
            clientId,
            clientName,
            clientHireDate,
            rehireDate,
            clientTermDate1,
            clientTermDate2,
            isSsnVerified,
            deleted,
            employeeDeleted,
            updateCount,
            employeeUpdateCount,
            updateUser,
            userId,
            updateDatetime,
            clientEmployeeAlternateID,
            pEorEmployeeAddressId,
            pAddressType,
            pEffectiveDate,
            pAddressLine1,
            pAddressLine2,
            pCity,
            pState,
            pCountry,
            pZip,
            pAddressGeocode,
            pMunicipalityCode,
            pSchoolDistrictCode,
            pTransitDistrictCode,
            pIsMailingActive,
            pDeleted,
            pUpdateCount,
            pUserId,
            pUpdateDatetime,
            permanentAddressIsLatest,
            mailingEorEmployeeAddressId,
            mailingAddressType,
            mailingEffectiveDate,
            mailingAddressLine1,
            mailingAddressLine2,
            mailingCity,
            mailingState,
            mailingCountry,
            mailingZip,
            mailingAddressGeocode,
            mailingMunicipalityCode,
            mailingSchoolDistrictCode,
            mailingTransitDistrictCode,
            mailingIsMailingActive,
            mailingDeleted,
            mailingUpdateCount,
            mailingUserId,
            mailingUpdateDatetime,
            mailingAddressIsLatest,
            eorEmployeeW4FederalId,
            w4FederalFilingStatus,
            w4FederalNumAllowances,
            w4FederalAdditionalWh,
            w4FederalIsFwtExempt,
            w4FederalExemptExpiry,
            w4FederalIsSuiResState,
            w4FederalIsSpecifySuiState,
            w4FederalSuiState,
            w4FederalEffectiveDate,
            w4FederalIsIrsStatusLock,
            w4FederalDeleted,
            w4FederalUpdateCount,
            w4FederalUserId,
            w4FederalUpdateDatetime,
            w4FederalIsLatest,
            eorEmployeeCurrentW4FederalId,
            currentW4FederalFilingStatus,
            currentW4FederalExtraWithholding,
            currentW4FederalIsMultipleJobs,
            currentW4FederalDependentAmounts,
            currentW4FederalOtherIncome,
            currentW4FederalDeductions,
            currentW4FederalIsFwtExempt,
            currentW4FederalExemptExpiry,
            currentW4FederalIsSuiResState,
            currentW4FederalIsSpecifySuiState,
            currentW4FederalSuiState,
            currentW4FederalEffectiveDate,
            currentW4FederalIsIrsStatusLock,
            currentW4FederalDeleted,
            currentW4FederalUpdateCount,
            currentW4FederalUserId,
            currentW4FederalUpdateDatetime,
            currentW4FederalIsLatest,
            currentW4FederalJobPensionTotal,
            --eorEmployeeCorporationDto,
            [message],
            isEmployeePaid,
            isDirectDeposit,
            isCompletedI9Received,
            --eorEmployeeEmergencyContactDto,
            projectId,
            isEmergencyContactFormEmpty,
            isW9Received,
            includeGTLIncomeInFIT,
            isEmployeeNewRegistration,
            isW9VerificationSuccess,
            isEmployeeExistInETC,
            corpType,
            lastW9VerifiedDate,
            inactiveCorpEmployeeId,
            w2EmployeeId,
            inactiveEmployeeLOCorpId,
            paystubNotificationOptIn,
			isPaperlessW2OptIn,
            isLOIReceived,
            isLOIReceivedDate,
            isLOIExpiryDate,
            loiUserId,
            loiUpdatedBy,
            loiUpdateDatetime,
            newEorEmployee
        )
        SELECT *
        FROM
            OPENJSON(@json)
            WITH
            (
                eorEmployeeId INT '$.eorEmployeeId',
                eorEmployeeMasterId INT '$.eorEmployeeMasterId',
                eorId TINYINT '$.eorId',
                ssn VARCHAR(20) '$.ssn',
                alternateEmployeeID VARCHAR(20) '$.alternateEmployeeID',
                employeeStatus VARCHAR(10) '$.employeeStatus',
                termDate DATETIME '$.termDate',
                lastName VARCHAR(50) '$.lastName',
                firstName VARCHAR(50) '$.firstName',
                middleInitial VARCHAR(5) '$.middleInitial',
                gender VARCHAR(5) '$.gender',
                citizenStatus VARCHAR(5) '$.citizenStatus',
                employeeTypeId SMALLINT '$.employeeTypeId',
                employeeType VARCHAR(10) '$.employeeType',
                eorEmployeeCorporationId INT '$.eorEmployeeCorporationId',
                isAllowFedW4Override BIT '$.isAllowFedW4Override',
                nraExpiryDate DATE '$.nraExpiryDate',
                birthDate DATE '$.birthDate',
                eorHireDate DATE '$.eorHireDate',
                ethnicity VARCHAR(5) '$.ethnicity',
                email VARCHAR(100) '$.email',
                phone1 VARCHAR(20) '$.phone1',
                phone2 VARCHAR(20) '$.phone2',
                isPayToAgent BIT '$.isPayToAgent',
                agentId INT '$.agentId',
                agentName VARCHAR(40) '$.agentName',
                agentNum VARCHAR(10) '$.agentNum',
                warningMessage VARCHAR(300) '$.warningMessage',
                payFrequency VARCHAR(5) '$.payFrequency',
                isExpenseOnSepCheck BIT '$.isExpenseOnSepCheck',
                checkMemo VARCHAR(200) '$.checkMemo',
                source VARCHAR(20) '$.source',
                homeVenue VARCHAR(20) '$.homeVenue',
                homeDivision VARCHAR(20) '$.homeDivision',
                homeDepartment VARCHAR(20) '$.homeDepartment',
                clientId INT '$.clientId',
                clientName VARCHAR(200) '$.clientName',
                clientHireDate DATE '$.clientHireDate',
                rehireDate DATE '$.rehireDate',
                clientTermDate1 DATE '$.clientTermDate1',
                clientTermDate2 DATE '$.clientTermDate2',
                isSsnVerified BIT '$.isSsnVerified',
                deleted BIT '$.deleted',
                employeeDeleted BIT '$.employeeDeleted',
                updateCount INT '$.updateCount',
                employeeUpdateCount INT '$.employeeUpdateCount',
                updateUser INT '$.updateUser',
                userId VARCHAR(20) '$.userId',
                updateDatetime DATETIME '$.updateDatetime',
                clientEmployeeAlternateID INT '$.clientEmployeeAlternateID',
                pEorEmployeeAddressId BIGINT '$.pEorEmployeeAddressId',
                pAddressType VARCHAR(5) '$.pAddressType',
                pEffectiveDate DATETIME '$.pEffectiveDate',
                pAddressLine1 VARCHAR(100) '$.pAddressLine1',
                pAddressLine2 VARCHAR(100) '$.pAddressLine2',
                pCity VARCHAR(80) '$.pCity',
                pState VARCHAR(5) '$.pState',
                pCountry VARCHAR(5) '$.pCountry',
                pZip VARCHAR(10) '$.pZip',
                pAddressGeocode VARCHAR(50) '$.pAddressGeocode',
                pMunicipalityCode VARCHAR(15) '$.pMunicipalityCode',
                pSchoolDistrictCode VARCHAR(15) '$.pSchoolDistrictCode',
                pTransitDistrictCode VARCHAR(15) '$.pTransitDistrictCode',
                pIsMailingActive BIT '$.pIsMailingActive',
                pDeleted BIT '$.pDeleted',
                pUpdateCount INT '$.pUpdateCount',
                pUserId VARCHAR(20) '$.pUserId',
                pUpdateDatetime DATETIME '$.pUpdateDatetime',
                permanentAddressIsLatest BIT '$.permanentAddressIsLatest',
                mailingEorEmployeeAddressId BIGINT '$.mailingEorEmployeeAddressId',
                mailingAddressType VARCHAR(5) '$.mailingAddressType',
                mailingEffectiveDate DATETIME '$.mailingEffectiveDate',
                mailingAddressLine1 VARCHAR(100) '$.mailingAddressLine1',
                mailingAddressLine2 VARCHAR(100) '$.mailingAddressLine2',
                mailingCity VARCHAR(80) '$.mailingCity',
                mailingState VARCHAR(5) '$.mailingState',
                mailingCountry VARCHAR(5) '$.mailingCountry',
                mailingZip VARCHAR(10) '$.mailingZip',
                mailingAddressGeocode VARCHAR(15) '$.mailingAddressGeocode',
                mailingMunicipalityCode VARCHAR(15) '$.mailingMunicipalityCode',
                mailingSchoolDistrictCode VARCHAR(15) '$.mailingSchoolDistrictCode',
                mailingTransitDistrictCode VARCHAR(15) '$.mailingTransitDistrictCode',
                mailingIsMailingActive BIT '$.mailingIsMailingActive',
                mailingDeleted BIT '$.mailingDeleted',
                mailingUpdateCount INT '$.mailingUpdateCount',
                mailingUserId VARCHAR(20) '$.mailingUserId',
                mailingUpdateDatetime DATETIME '$.mailingUpdateDatetime',
                mailingAddressIsLatest BIT '$.mailingAddressIsLatest',
                eorEmployeeW4FederalId BIGINT '$.eorEmployeeW4FederalId',
                w4FederalFilingStatus VARCHAR(5) '$.w4FederalFilingStatus',
                w4FederalNumAllowances SMALLINT '$.w4FederalNumAllowances',
                w4FederalAdditionalWh DECIMAL(16,2) '$.w4FederalAdditionalWh',
                w4FederalIsFwtExempt BIT '$.w4FederalIsFwtExempt',
                w4FederalExemptExpiry DATE '$.w4FederalExemptExpiry',
                w4FederalIsSuiResState BIT '$.w4FederalIsSuiResState',
                w4FederalIsSpecifySuiState BIT '$.w4FederalIsSpecifySuiState',
                w4FederalSuiState VARCHAR(10) '$.w4FederalSuiState',
                w4FederalEffectiveDate DATETIME '$.w4FederalEffectiveDate',
                w4FederalIsIrsStatusLock BIT '$.w4FederalIsIrsStatusLock',
                w4FederalDeleted BIT '$.w4FederalDeleted',
                w4FederalUpdateCount INT '$.w4FederalUpdateCount',
                w4FederalUserId VARCHAR(20) '$.w4FederalUserId',
                w4FederalUpdateDatetime DATETIME '$.w4FederalUpdateDatetime',
                w4FederalIsLatest BIT '$.w4FederalIsLatest',
                eorEmployeeCurrentW4FederalId BIGINT '$.eorEmployeeCurrentW4FederalId',
                currentW4FederalFilingStatus VARCHAR(50) '$.currentW4FederalFilingStatus',
                currentW4FederalExtraWithholding DECIMAL(16,2) '$.currentW4FederalExtraWithholding',
                currentW4FederalIsMultipleJobs BIT '$.currentW4FederalIsMultipleJobs',
                currentW4FederalDependentAmounts DECIMAL(16,2) '$.currentW4FederalDependentAmounts',
                currentW4FederalOtherIncome DECIMAL(16,2) '$.currentW4FederalOtherIncome',
                currentW4FederalDeductions DECIMAL(16,2) '$.currentW4FederalDeductions',
                currentW4FederalIsFwtExempt BIT '$.currentW4FederalIsFwtExempt',
                currentW4FederalExemptExpiry DATE '$.currentW4FederalExemptExpiry',
                currentW4FederalIsSuiResState BIT '$.currentW4FederalIsSuiResState',
                currentW4FederalIsSpecifySuiState BIT '$.currentW4FederalIsSpecifySuiState',
                currentW4FederalSuiState VARCHAR(50) '$.currentW4FederalSuiState',
                currentW4FederalEffectiveDate DATETIME '$.currentW4FederalEffectiveDate',
                currentW4FederalIsIrsStatusLock BIT '$.currentW4FederalIsIrsStatusLock',
                currentW4FederalDeleted BIT '$.currentW4FederalDeleted',
                currentW4FederalUpdateCount INT '$.currentW4FederalUpdateCount',
                currentW4FederalUserId VARCHAR(20) '$.currentW4FederalUserId',
                currentW4FederalUpdateDatetime DATETIME '$.currentW4FederalUpdateDatetime',
                currentW4FederalIsLatest BIT '$.currentW4FederalIsLatest',
                currentW4FederalJobPensionTotal DECIMAL(16,2) '$.currentW4FederalJobPensionTotal',
                --eorEmployeeCorporationDto VARCHAR(8000) '$.eorEmployeeCorporationDto',
                [message] VARCHAR(8000) '$.message',
                isEmployeePaid BIT '$.isEmployeePaid',
                isDirectDeposit BIT '$.isDirectDeposit',
                isCompletedI9Received BIT '$.isCompletedI9Received',
                --eorEmployeeEmergencyContactDto VARCHAR(8000) '$.eorEmployeeEmergencyContactDto',
                projectId INT '$.projectId',
                isEmergencyContactFormEmpty BIT '$.isEmergencyContactFormEmpty',
                isW9Received BIT '$.isW9Received',
                includeGTLIncomeInFIT INT '$.includeGTLIncomeInFIT',
                isEmployeeNewRegistration BIT '$.isEmployeeNewRegistration',
                isW9VerificationSuccess BIT '$.isW9VerificationSuccess',
                isEmployeeExistInETC BIT '$.isEmployeeExistInETC',
                corpType VARCHAR(10) '$.corpType',
                lastW9VerifiedDate DATE '$.lastW9VerifiedDate',
                inactiveCorpEmployeeId INT '$.inactiveCorpEmployeeId',
                w2EmployeeId INT '$.w2EmployeeId',
                inactiveEmployeeLOCorpId INT '$.inactiveEmployeeLOCorpId',
                paystubNotificationOptIn INT '$.paystubNotificationOptIn',
				isPaperlessW2OptIn BIT '$.isPaperlessW2OptIn',
                isLOIReceived BIT '$.isLOIReceived',
                isLOIReceivedDate DATE '$.isLOIReceivedDate',
                isLOIExpiryDate DATE '$.isLOIExpiryDate',
                loiUserId INT '$.loiUserId',
                loiUpdatedBy INT '$.loiUpdatedBy',
                loiUpdateDatetime DATETIME '$.loiUpdateDatetime',
                newEorEmployee VARCHAR(20) '$.newEorEmployee'
            );
        SET @Eor_Employee_Id =
        (
            SELECT TOP 1 eorEmployeeId FROM #newdata
        );
        DROP TABLE IF EXISTS #olddata;
        BEGIN
            SELECT DISTINCT
                   Emp.Eor_Employee_Id AS eorEmployeeId,
                   Emp_m.Eor_Employee_Master_Id AS eorEmployeeMasterId,
                   Emp.Eor_Id AS eorId,
                   Emp_m.SSN AS ssn,
                   Emp_m.alternate_employee_id AS alternateEmployeeID,
                   Emp.[Status] AS employeeStatus,
                   Emp.Term_Date AS termDate,
                   Emp_m.Last_Name AS lastName,
                   Emp_m.First_Name AS firstName,
                   IIF(Emp_m.Middle_Initial = '' OR Emp_m.Middle_Initial = ' ', NULL, Emp_m.Middle_Initial) AS middleInitial,
                   Emp_m.Gender AS gender,
                   Emp_m.Citizen_Status AS citizenStatus,
                   Emp_type.Employee_Type_Id AS employeeTypeId,
                   Emp_type.Employee_Type AS employeeType,
                   Emp_type.Is_Allow_Fed_W4_Override AS isAllowFedW4Override,
                   Emp.Nra_Expiry_Date AS nraExpiryDate,
                   Emp_m.Birth_Date AS birthDate,
                   Emp.Eor_Hire_Date AS eorHireDate,
                   IIF(Emp_m.Ethnicity = '' OR Emp_m.Ethnicity = ' ', NULL, Emp_m.Ethnicity) AS ethnicity,
                   IIF(Emp_m.Email = '' OR Emp_m.Email = ' ', NULL, Emp_m.Email) AS email,
                   IIF(Emp_m.Phone1 = '' OR Emp_m.Phone1 = ' ', NULL, Emp_m.Phone1) AS phone1,
                   IIF(Emp_m.Phone2 = '' OR Emp_m.Phone2 = ' ', NULL, Emp_m.Phone2) AS phone2,
                   ISNULL(Emp.Is_Pay_To_Agent, 0) AS isPayToAgent,
                   Agent.Agent_Id AS agentId,
                   Agent.Agent_Name AS agentName,
                   Agent.Agent_Num AS agentNum,
                   IIF(Emp.Warning_Message = '' OR Emp.Warning_Message = ' ', NULL, Emp.Warning_Message) AS warningMessage,
                   Emp.Pay_Frequency AS payFrequency,
                   ISNULL(Emp.Is_Expense_On_Sep_Check, 0) AS isExpenseOnSepCheck,
                   IIF(Emp.Check_Memo = '' OR Emp.Check_Memo = ' ', NULL, Emp.Check_Memo) AS checkMemo,
                   IIF(Emp_m.Home_Venue = '' OR Emp_m.Home_Venue = ' ', NULL, Emp_m.Home_Venue) AS homeVenue,
                   IIF(Emp_m.Home_Division = '' OR Emp_m.Home_Division = ' ', NULL, Emp_m.Home_Division) AS homeDivision,
                   IIF(Emp_m.Home_Department = '' OR Emp_m.Home_Department = ' ', NULL, Emp_m.Home_Department) AS homeDepartment,
                   Eor_cl_rehire.Client_Id AS clientId,
                   Cl.Client_Name AS clientName,
                   Eor_cl_rehire.Client_Hire_Date AS clientHireDate,
                   Eor_cl_rehire.Rehire_Date AS rehireDate,
                   Emp_m.Is_Deleted AS deleted,
                   Emp.Is_Deleted AS employeeDeleted,
                   Emp_m.Update_Count AS updateCount,
                   Emp.Update_Count AS employeeUpdateCount,
                   Usr.Updated_By AS updateUser,
                   Usr.[User_Id] AS userId,
                   Emp_m.Updated_On AS updateDatetime,
                   Emp_m.alternate_employee_id AS clientEmployeeAlternateID,
                   --Emp_m.Is_Ssn_Verified AS isSsnVerified,
                   --Address Fields
                   Emp_perm_addr.Eor_Employee_Address_Id AS pEorEmployeeAddressId,
                   Emp_perm_addr.Addr_Type AS pAddressType,
                   Emp_perm_addr.Effective_Date AS pEffectiveDate,
                   IIF(Emp_perm_addr.Addr_Line_1 = '' OR Emp_perm_addr.Addr_Line_1 = ' ', NULL, Emp_perm_addr.Addr_Line_1) AS pAddressLine1,
                   IIF(Emp_perm_addr.Addr_Line_2 = '' OR Emp_perm_addr.Addr_Line_2 = ' ', NULL, Emp_perm_addr.Addr_Line_2) AS pAddressLine2,
                   IIF(Emp_perm_addr.City = '' OR Emp_perm_addr.City = ' ', NULL, Emp_perm_addr.City) AS pCity,
                   IIF(Emp_perm_addr.[State] = '' OR Emp_perm_addr.[State] = ' ', NULL, Emp_perm_addr.[State]) AS pState,
                   IIF(Emp_perm_addr.Country = '' OR Emp_perm_addr.Country = ' ', NULL, Emp_perm_addr.Country) AS pCountry,
                   Emp_perm_addr.Zip AS pZip,
                   Emp_perm_addr.Addr_Geocode AS pAddressGeocode,
                   Emp_perm_addr.Municipality_Code AS pMunicipalityCode,
                   Emp_perm_addr.School_District_Code AS pSchoolDistrictCode,
                   Emp_perm_addr.Transit_District_Code AS pTransitDistrictCode,
                   Emp_perm_addr.Is_Mailing_Active AS pIsMailingActive,
                   Emp_perm_addr.Is_Deleted AS pDeleted,
                   Emp_perm_addr.Update_Count AS pUpdateCount,
                   Perm_addr_usr.[User_Id] AS pUserId,
                   Emp_perm_addr.Updated_On AS pUpdateDatetime,

                   --Mailing Fields
                   Emp_mailing_addr.Eor_Employee_Address_Id AS mailingEorEmployeeAddressId,
                   Emp_mailing_addr.Addr_Type AS mailingAddressType,
                   Emp_mailing_addr.Effective_Date AS mailingEffectiveDate,
                   IIF(Emp_mailing_addr.Addr_Line_1 = '' OR Emp_mailing_addr.Addr_Line_1 = ' ',
                    NULL,
                    Emp_mailing_addr.Addr_Line_1) AS mailingAddressLine1,
                   IIF(Emp_mailing_addr.Addr_Line_2 = '' OR Emp_mailing_addr.Addr_Line_2 = ' ',
                    NULL,
                    Emp_mailing_addr.Addr_Line_2) AS mailingAddressLine2,
                   IIF(Emp_mailing_addr.City = '' OR Emp_mailing_addr.City = ' ', NULL, Emp_mailing_addr.City) AS mailingCity,
                   IIF(Emp_mailing_addr.[State] = '' OR Emp_mailing_addr.[State] = ' ', NULL, Emp_mailing_addr.[State]) AS mailingState,
                   IIF(Emp_mailing_addr.Country = '' OR Emp_mailing_addr.Country = ' ', NULL, Emp_mailing_addr.Country) AS mailingCountry,
                   Emp_mailing_addr.Zip AS mailingZip,
                   Emp_mailing_addr.Addr_Geocode AS mailingAddressGeocode,
                   Emp_mailing_addr.Municipality_Code AS mailingMunicipalityCode,
                   Emp_mailing_addr.School_District_Code AS mailingSchoolDistrictCode,
                   Emp_mailing_addr.Transit_District_Code AS mailingTransitDistrictCode,
                   Emp_mailing_addr.Is_Mailing_Active AS mailingIsMailingActive,
                   Emp_mailing_addr.Is_Deleted AS mailingDeleted,
                   Emp_mailing_addr.Update_Count AS mailingUpdateCount,
                   Mailing_addr_usr.[User_Id] AS mailingUserId,
                   Emp_mailing_addr.Updated_On AS mailingUpdateDatetime,

                   --W4 Fed Fields
                   Emp_w4_fed.Eor_Employee_W4_Fed_Id AS eorEmployeeW4FederalId,
                   Emp_w4_fed.Filing_Status AS w4FederalFilingStatus,
                   Emp_w4_fed.Num_Allowances AS w4FederalNumAllowances,
                   Emp_w4_fed.Additional_Wh AS w4FederalAdditionalWh,
                   ISNULL(Emp_w4_fed.Is_Fwt_Exempt, 0) AS w4FederalIsFwtExempt,
                   Emp_w4_fed.Exempt_Expiry AS w4FederalExemptExpiry,
                   ISNULL(Emp_w4_fed.Is_Sui_Res_State, 0) AS w4FederalIsSuiResState,
                   ISNULL(Emp_w4_fed.Is_Specify_Sui_State, 0) AS w4FederalIsSpecifySuiState,
                   IIF(Emp_w4_fed.Sui_State = '' OR Emp_w4_fed.Sui_State = ' ', NULL, Emp_w4_fed.Sui_State) AS w4FederalSuiState,
                   Emp_w4_fed.Effective_Date AS w4FederalEffectiveDate,
                   ISNULL(Emp_w4_fed.Is_Irs_Status_Lock, 0) AS w4FederalIsIrsStatusLock,
                   Emp_w4_fed.Is_Deleted AS w4FederalDeleted,
                   Emp_w4_fed.Update_Count AS w4FederalUpdateCount,
                   Emp_w4_fed_usr.[User_Id] AS w4FederalUserId,
                   Emp_w4_fed.Updated_On AS w4FederalUpdateDatetime,
                   --Current W4 Fed Fields
                   Cur_Emp_w4_fed.Eor_Employee_W4_Fed_Id AS eorEmployeeCurrentW4FederalId,
                   Cur_Emp_w4_fed.Filing_Status AS currentW4FederalFilingStatus,
                   Cur_Emp_w4_fed.Additional_Wh AS currentW4FederalExtraWithholding,
                   Cur_Emp_w4_fed.Dependent_Amounts AS currentW4FederalDependentAmounts,
                   Cur_Emp_w4_fed.Other_Income AS currentW4FederalOtherIncome,
                   Cur_Emp_w4_fed.Deductions AS currentW4FederalDeductions,
                   ISNULL(Cur_Emp_w4_fed.Is_Multiple_Jobs, 0) AS currentW4FederalIsMultipleJobs,
                   ISNULL(Cur_Emp_w4_fed.Is_Fwt_Exempt, 0) AS currentW4FederalIsFwtExempt,
                   Cur_Emp_w4_fed.Exempt_Expiry AS currentW4FederalExemptExpiry,
                   ISNULL(Cur_Emp_w4_fed.Is_Sui_Res_State, 0) AS currentW4FederalIsSuiResState,
                   ISNULL(Cur_Emp_w4_fed.Is_Specify_Sui_State, 0) AS currentW4FederalIsSpecifySuiState,
                   IIF(Cur_Emp_w4_fed.Sui_State = '' OR Cur_Emp_w4_fed.Sui_State = ' ', NULL, Cur_Emp_w4_fed.Sui_State) AS currentW4FederalSuiState,
                   Cur_Emp_w4_fed.Effective_Date AS currentW4FederalEffectiveDate,
                   COALESCE(Cur_Emp_w4_fed.Is_Irs_Status_Lock, Emp_w4_fed.Is_Irs_Status_Lock, 0) AS currentW4FederalIsIrsStatusLock,
                   Cur_Emp_w4_fed.Is_Deleted AS currentW4FederalDeleted,
                   Cur_Emp_w4_fed.Update_Count AS currentW4FederalUpdateCount,
                   Cur_Emp_w4_fed_usr.[User_Id] AS currentW4FederalUserId,
                   Cur_Emp_w4_fed.Updated_On AS currentW4FederalUpdateDatetime,
                   Cur_Emp_w4_fed.Is_Latest AS currentW4FederalIsLatest,
                   Cur_Emp_w4_fed.Is_Current_W4_Federal AS isCurrentW4Federal,
                   COALESCE(Emp.Is_Direct_Deposit, 0) AS isDirectDeposit,
                   --IIF(ps.Pay_Sheet_Id IS NOT NULL, 1, 0) AS isEmployeePaid,
                   COALESCE(Emp.Is_Completed_I9_Received, 0) AS isCompletedI9Received,
                   Mailing_addr_usr.Project_Id AS Project_Id,
                   ISNULL(Emp.Is_W9_Received, 0) AS isW9Received,
                   Emp.Last_W9_Verified_Date AS lastW9VerifiedDate,
                   Emp_m.Paystub_Notification_Opt_In AS paystubNotificationOptIn,
				   --Emp_m.Is_Paperless_W2_Opt_In AS isPaperlessW2OptIn,
                   Emp.Corporation_Type_Id AS corpType,
                   Emp.LOI_Received_Date AS isLOIReceivedDate,
                   Emp.LOI_Expiry_Date AS isLOIExpiryDate,
                   SecUsr.User_Id AS loiUserId,
                   SecUsr.Security_User_Id AS loiUpdatedBy,
                   Emp.LOI_Updated_On AS loiUpdateDatetime,
                   ISNULL(Emp.Is_LOI_Received, 0) AS isLOIReceived
            INTO #olddata
            FROM CapsPay.Eo_Eor_Employee_Master Emp_m
                INNER JOIN CapsPay.Eo_Eor_Employee Emp
                    ON Emp.Eor_Employee_Master_Id = Emp_m.Eor_Employee_Master_Id
                       AND Emp.Is_Deleted = 0
                INNER JOIN CapsPay.Aa_Employee_Type Emp_type
                    ON Emp_type.Employee_Type_Id = Emp.Employee_Type_Id
                       AND Emp_type.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Client_Rehire Eor_cl_rehire
                    ON Eor_cl_rehire.Eor_Employee_Id = Emp.Eor_Employee_Id
                       AND Eor_cl_rehire.Is_Deleted = 0
                LEFT JOIN CapsPay.Cl_Client Cl
                    ON Cl.Client_Id = Eor_cl_rehire.Client_Id
                       AND Cl.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Ax_Agent Agent
                    ON Agent.Agent_Id = Emp.Agent_Id
                       AND Agent.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Sys_Security_User Usr
                    ON Usr.Security_User_Id = Emp_m.Updated_By
                       AND Usr.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Sys_Security_User SecUsr
                    ON SecUsr.Security_User_Id = Emp.LOI_Updated_By
                       AND SecUsr.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address Emp_perm_addr
                    ON Emp_perm_addr.Eor_Employee_Id = Emp.Eor_Employee_Id
                       AND Emp_perm_addr.Is_Deleted = 0
                       AND Emp_perm_addr.Addr_Type = 'P'
                       AND Emp_perm_addr.Is_Latest = 1
                LEFT OUTER JOIN CapsPay.Sys_Security_User Perm_addr_usr
                    ON Perm_addr_usr.Security_User_Id = Emp_perm_addr.Updated_By
                       AND Perm_addr_usr.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address Emp_mailing_addr
                    ON Emp_mailing_addr.Eor_Employee_Id = Emp.Eor_Employee_Id
                       AND Emp_mailing_addr.Is_Deleted = 0
                       AND Emp_mailing_addr.Is_Latest = 1
                       AND Emp_mailing_addr.Addr_Type = 'M'
                LEFT OUTER JOIN CapsPay.Sys_Security_User Mailing_addr_usr
                    ON Mailing_addr_usr.Security_User_Id = Emp_mailing_addr.Updated_By
                       AND Mailing_addr_usr.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_W4_Fed Emp_w4_fed
                    ON Emp_w4_fed.Eor_Employee_Id = Emp.Eor_Employee_Id
                       AND Emp_w4_fed.Is_Deleted = 0
                       AND Emp_w4_fed.Is_Current_W4_Federal = 0
                       AND Emp_w4_fed.Is_Latest = 1
                LEFT OUTER JOIN CapsPay.Sys_Security_User Emp_w4_fed_usr
                    ON Emp_w4_fed_usr.Security_User_Id = Emp_w4_fed.Updated_By
                       AND Emp_w4_fed_usr.Is_Deleted = 0
                LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_W4_Fed Cur_Emp_w4_fed
                    ON Cur_Emp_w4_fed.Eor_Employee_Id = Emp.Eor_Employee_Id
                       AND Cur_Emp_w4_fed.Is_Deleted = 0
                       AND Cur_Emp_w4_fed.Is_Current_W4_Federal = 1
                       AND Cur_Emp_w4_fed.Is_Latest = 1
                LEFT OUTER JOIN CapsPay.Sys_Security_User Cur_Emp_w4_fed_usr
                    ON Cur_Emp_w4_fed_usr.Security_User_Id = Cur_Emp_w4_fed.Updated_By
                       AND Cur_Emp_w4_fed_usr.Is_Deleted = 0
            --LEFT JOIN CapsPay.Ps_Pay_Sheet ps
            --    ON ps.Eor_Employee_Id = Emp.Eor_Employee_Id
            --       AND ps.Is_Deleted = 0
            --AND ps.Eor_Employee_Id = @Eor_Employee_Id
            WHERE Emp.Eor_Employee_Id = @Eor_Employee_Id
                  AND Emp_m.Is_Deleted = 0;
            IF NOT EXISTS
            (
                SELECT 1
                FROM #userrolsecurables
                WHERE Securable_Name = 'EorEmployee'
            )
            BEGIN
                SELECT 0 AS isValid;
                RETURN;
            END;
            ELSE
            BEGIN

                --SELECT @Is_Valid AS v
                SELECT @Is_Valid = 0

                --SELECT n.firstName,o.firstName,n.lastName,o.lastName
                FROM #olddata o
                    JOIN #newdata n
                        ON o.eorEmployeeId = n.eorEmployeeId
                    JOIN #userrolsecurables usrsec
                        ON usrsec.Security_User_Id = n.updateUser
                WHERE (
                          ISNULL(o.firstName, '') != ISNULL(n.firstName, '')
                          OR ISNULL(o.lastName, '') != ISNULL(n.lastName, '')
                      )
                      AND NOT EXISTS
                (
                    SELECT 1
                    FROM #userrolsecurables
                    WHERE Securable_Name IN ( 'EorEmployeeAllowFirstLastName' )
                );
                IF @Is_Valid = 0
                BEGIN
                    SELECT @Is_Valid AS isValid;
                    RETURN;
                END;
                SELECT @Is_Valid = 0 -- n.employeeStatus,o.employeeStatus --@Is_Valid = 0
                FROM #olddata o
                    JOIN #newdata n
                        ON o.eorEmployeeId = n.eorEmployeeId
                    JOIN #userrolsecurables usrsec
                        ON usrsec.Security_User_Id = n.updateUser
                WHERE n.employeeStatus != o.employeeStatus
                      AND NOT EXISTS
                (
                    SELECT 1
                    FROM #userrolsecurables
                    WHERE Securable_Name IN ( 'EorEmployeeStatus_RW' )
                );
                IF @Is_Valid = 0
                BEGIN
                    SELECT @Is_Valid AS isValid;
                    RETURN;
                END;
                SELECT @Is_Valid = 0
                FROM #olddata o
                    JOIN #newdata n
                        ON o.eorEmployeeId = n.eorEmployeeId
                    JOIN #userrolsecurables usrsec
                        ON usrsec.Security_User_Id = n.updateUser
                WHERE n.w4FederalIsIrsStatusLock = 1
                      AND NOT EXISTS
                (
                    SELECT 1
                    FROM #userrolsecurables
                    WHERE Securable_Name IN ( 'EorEmployeeIRS_Status_LOCK' )
                );
                IF @Is_Valid = 0
                BEGIN
                    SELECT @Is_Valid AS isValid;
                    RETURN;
                END;
                SELECT @Is_Valid = 0
                FROM #olddata o
                    JOIN #newdata n
                        ON o.eorEmployeeId = n.eorEmployeeId
                    JOIN #userrolsecurables usrsec
                        ON usrsec.Security_User_Id = n.updateUser
                WHERE n.w4FederalIsIrsStatusLock = 0
                      AND NOT EXISTS
                (
                    SELECT 1
                    FROM #userrolsecurables
                    WHERE Securable_Name IN ( 'EorEmployeeIRS_Status_UNLOCK' )
                );
                IF @Is_Valid = 0
                BEGIN
                    SELECT @Is_Valid AS isValid;
                    RETURN;
                END;
                SELECT @Is_Valid = 0
                FROM #olddata o
                    JOIN #newdata n
                        ON o.eorEmployeeId = n.eorEmployeeId
                    JOIN #userrolsecurables usrsec
                        ON usrsec.Security_User_Id = n.updateUser
                WHERE n.eorHireDate != o.eorHireDate
                      AND NOT EXISTS
                (
                    SELECT 1
                    FROM #userrolsecurables
                    WHERE Securable_Name IN ( 'EorEmployeeHireDate_RW' )
                );
                IF @Is_Valid = 0
                BEGIN
                    SELECT @Is_Valid AS isValid;
                    RETURN;
                END;
                SELECT @Is_Valid = 0
                FROM #olddata o
                    JOIN #newdata n
                        ON o.eorEmployeeId = n.eorEmployeeId
                    JOIN #userrolsecurables usrsec
                        ON usrsec.Security_User_Id = n.updateUser
                WHERE (n.isLOIExpiryDate != o.isLOIExpiryDate
                      OR n.isLOIReceived != o.isLOIReceived
                      OR n.isLOIReceived != o.isLOIReceived)
                         AND NOT EXISTS
                (
                    SELECT 1
                    FROM #userrolsecurables
                    WHERE Securable_Name IN ( 'EorEmployeeLOI' )
                );
                IF @Is_Valid = 0
                BEGIN
                    SELECT @Is_Valid AS isValid;
                    RETURN;
                END;
                SELECT @Is_Valid = 0
                FROM #olddata o
                    JOIN #newdata n
                        ON o.eorEmployeeId = n.eorEmployeeId
                    JOIN #userrolsecurables usrsec
                        ON usrsec.Security_User_Id = n.updateUser
                WHERE (n.w4FederalIsSuiResState != o.w4FederalIsSuiResState
                      OR n.w4FederalIsSpecifySuiState != o.w4FederalIsSpecifySuiState
                      OR n.w4FederalSuiState != o.w4FederalSuiState)
                         AND NOT EXISTS
                (
                    SELECT 1
                    FROM #userrolsecurables
                    WHERE Securable_Name IN ( 'EorEmployeeW4SUI_Access' )
                );
                IF @Is_Valid = 0
                BEGIN
                    SELECT @Is_Valid AS isValid;
                    RETURN;
                END;
				 SELECT @Is_Valid = 0
                FROM #olddata o
                    JOIN #newdata n
                        ON o.eorEmployeeId = n.eorEmployeeId
                    JOIN #userrolsecurables usrsec
                        ON usrsec.Security_User_Id = n.updateUser
                WHERE o.Is_Paperless_W2_Opt_In !=n.isPaperlessW2OptIn
                         AND NOT EXISTS
                (
                    SELECT 1
                    FROM #userrolsecurables
                    WHERE Securable_Name IN ( 'EorEmployeePaperlessW2OptIn_RW' )
                );
                IF @Is_Valid = 0
                BEGIN
                    SELECT @Is_Valid AS isValid;
                    RETURN;
                END;
            END;
        END;
    END;
    IF (@P_Tab = 'sw4')
    BEGIN
        SELECT @Is_Valid AS vaild;
        RETURN;
    END;
    IF (@P_Tab = 'GRNT')
        SELECT @Is_Valid = 0
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM #userrolsecurables
            WHERE Securable_Name = 'EorEmployeeGarnishment_RW'
        );
    IF @Is_Valid = 0
    BEGIN
        SELECT 0 AS isValid;
        RETURN;
    END;
    IF (@P_Tab = 'TF')
        SELECT @Is_Valid = 0
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM #userrolsecurables
            WHERE Securable_Name = 'EorEmployeeMinorTrustFund_RW'
        );
    IF @Is_Valid = 0
    BEGIN
        SELECT 0 AS isValid;
        RETURN;
    END;
    IF (@P_Tab = 'DED')
        SELECT @Is_Valid = 0
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM #userrolsecurables
            WHERE Securable_Name = 'EorEmployeeDeduction_RW'
        );
    IF @Is_Valid = 0
    BEGIN
        SELECT @Is_Valid AS isValid;
        RETURN;
    END;
    IF (@P_Tab = 'DD')
        SELECT @Is_Valid = 0
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM #userrolsecurables
            WHERE Securable_Name = 'EorEmployeePayment_RW'
        );
    IF @Is_Valid = 0
    BEGIN
        SELECT @Is_Valid AS isValid;
        RETURN;
    END;
    IF (@P_Tab = 'note')
        SELECT @Is_Valid = 0
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM #userrolsecurables
            WHERE Securable_Name = 'EorEmployeeNotePrivs_RW'
        ) AND EXISTS
        (Select 1
        From #userrolsecurables
            WHERE Securable_Name = 'EorEmployee_RO');
    IF @Is_Valid = 0
    BEGIN
        SELECT @Is_Valid AS isValid;
        RETURN;
    END;
    IF (@P_Tab = 'EMRCNT')
    BEGIN
        SELECT @Is_Valid AS vaild;
        RETURN;
    END;
    SELECT @Is_Valid AS isvalid;
END;
