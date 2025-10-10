SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_eor_employee_details]
(
    @P_Eor_Id TINYINT,
    @P_Eor_Employee_Id INT,
	@client_Id INT
)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    SELECT DISTINCT
           Emp.Eor_Employee_Id AS eorEmployeeId,
           Emp.Eor_Id AS eorId,
           Emp_m.Eor_Employee_Master_Id AS eorEmployeeMasterId,
           Emp_m.SSN AS ssn,
           Emp_m.alternate_employee_id AS alternateEmployeeID,
           Emp.[Status] AS employeeStatus,
           Emp.Eor_Loan_Out_Corp_Id AS eorEmployeeCorporationId,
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
           --Eor_cl_rehire.client_id AS clientId,
           --Cl.client_name AS clientName,
           --Eor_cl_rehire.client_hire_date AS clientHireDate,
           --Eor_cl_rehire.rehire_date AS rehireDate,
           Emp_m.Is_Deleted AS deleted,
           Emp.Is_Deleted AS employeeDeleted,
           Emp_m.Update_Count AS updateCount,
           Emp.Update_Count AS employeeUpdateCount,
           --Usr.Updated_By AS updateUser,
		   Usr.Security_User_Id AS updateUser,
           Usr.[User_Id] AS userId,
           Emp_m.Updated_On AS updateDatetime,
           Emp_m.Is_Ssn_Verified AS isSsnVerified,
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
           Emp_perm_addr.is_latest AS permanentAddressIsLatest,
           --Mailing Fields
           Emp_mailing_addr.Eor_Employee_Address_Id AS mailingEorEmployeeAddressId,
           Emp_mailing_addr.Addr_Type AS mailingAddressType,
           Emp_mailing_addr.Effective_Date AS mailingEffectiveDate,
           IIF(Emp_mailing_addr.Addr_Line_1 = '' OR Emp_mailing_addr.Addr_Line_1 = ' ', NULL, Emp_mailing_addr.Addr_Line_1) AS mailingAddressLine1,
           IIF(Emp_mailing_addr.Addr_Line_2 = '' OR Emp_mailing_addr.Addr_Line_2 = ' ', NULL, Emp_mailing_addr.Addr_Line_2) AS mailingAddressLine2,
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
           Emp_mailing_addr.is_latest AS mailingAddressIsLatest,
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
           Cur_Emp_w4_fed.Is_Current_W4_Federal AS isCurrentW4Federal,
           COALESCE(Emp.Is_Direct_Deposit, 0) AS isDirectDeposit,
           IIF(ps.Pay_Sheet_Id IS NOT NULL, 1, 0) AS isEmployeePaid,
           COALESCE(Emp.Is_Completed_I9_Received, 0) AS isCompletedI9Received,
           ISNULL(corp.Is_W9_Received,Emp.Is_W9_Received) AS isW9Received,
           ISNULL(corp.Last_W9_Verified_Date,Emp.Last_W9_Verified_Date) AS lastW9VerifiedDate,
           Emp_m.Paystub_Notification_Opt_In AS paystubNotificationOptIn,
           ISNULL(corp.Corporation_Type_Id,Emp.Corporation_Type_Id) AS corpType,
		   ISNULL(corp.Is_LOI_Received,Emp.Is_LOI_Received) AS isLOIReceived,
		   ISNULL(corp.LOI_Received_Date,Emp.LOI_Received_Date) AS isLOIReceivedDate,
		   ISNULL(corp.LOI_Expiry_Date,Emp.LOI_Expiry_Date) AS isLOIExpiryDate,
           SecUsr.user_id AS loiUserId,
		   ISNULL(corp.LOI_Updated_By,Emp.LOI_Updated_By) AS loiUpdatedBy,
		   ISNULL(corp.LOI_Updated_On,Emp.LOI_Updated_On) AS loiUpdateDatetime,
		   ISNULL(emp_m.Is_Paperless_W2_Opt_In,0) AS isPaperlessW2OptIn,
		   Emp.Source AS source,
		   corp.Fed_Id AS fedIdNumber,
		   corp.Is_Active AS corporationStatus,
		   corp.Corp_Name AS corporationName,
		   corp.Addr_Line_1 AS corpAddress1,
		   corp.Addr_Line_2 AS corpAddress2,
		   corp.City AS corpCity,
		   corp.State AS corpState,
		   corp.Country AS corpCountry,
		   corp.Zip AS corpZip,
		   corp.Phone1 AS corpPhone1,
           corp.Phone2 AS corpPhone2,
		   ISNULL(Emp_m.Is_Non_Binary,0) AS isNonBinary,
		   eo_emp_cl.Client_Employee_Alternate_Id AS clientEmployeeAlternateID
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
        LEFT JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Eor_Employee_Id = Emp.Eor_Employee_Id
               AND ps.Is_Deleted = 0
               AND ps.Eor_Employee_Id = @P_Eor_Employee_Id
        LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp
		ON corp.Eor_Loan_Out_Corp_Id = Emp.Eor_Loan_Out_Corp_Id
		 AND corp.Is_Deleted=0 
		 LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl WITH (NOLOCK) ON eo_emp_cl.eor_employee_id = emp.eor_employee_id
												 AND eo_emp_cl.is_deleted = 0 AND (@client_Id IS NULL OR eo_emp_cl.client_id = @client_Id)
    WHERE Emp.Eor_Id = @P_Eor_Id
          AND Emp.Eor_Employee_Id = @P_Eor_Employee_Id
          AND Emp_m.Is_Deleted = 0;
END;
GO
