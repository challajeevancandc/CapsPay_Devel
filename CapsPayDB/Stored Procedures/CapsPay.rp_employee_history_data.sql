SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE [CapsPay].[rp_employee_history_data]
    @P_SSN VARCHAR(10),
    @P_Output_Id TINYINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF (@P_Output_Id = 1)
    BEGIN
        DROP TABLE IF EXISTS #Master;
        SELECT DISTINCT
               Eor_Employee_Master_Id
        INTO #Master
        FROM CapsPay.Eo_Eor_Employee_Master
        WHERE SSN = @P_SSN
              AND Is_Deleted = 0;


        SELECT 'current' AS recordType,
               mast.Eor_Employee_Master_Id,
               --tmpmas.Eor_Employee_Master_Id,
               CONCAT(
                         ISNULL(CONCAT(mast.Last_Name, ', '), ''),
                         ISNULL(mast.First_Name, ''),
                         ISNULL(CONCAT(' ', mast.Middle_Initial), '')
                     ) AS Employee_Name,
               RIGHT(mast.SSN, 4) AS Last4SSN,
               mast.Gender,
               mast.Ethnicity,
               mast.Citizen_Status,
               mast.Birth_Date,
               mast.Email,
               mast.Phone1,
               mast.Phone2,
               mast.Home_Venue,
               mast.Home_Division,
               mast.Home_Department,
               mast.Is_Ssn_Verified,
               mast.Is_Deleted AS MasteremployeeDeleted,
               mast.Created_On AS masterRecordCreatedOn,
               mast.Updated_On AS masterRecordUpdatedOn,
               mast.alternate_employee_id,
               mast.Paystub_Notification_Opt_In,
               --mast.Valid_From,
               --mast.Valid_To,
               mast.Is_Paperless_W2_Opt_In,
               musr.User_Id AS masterRecordModifiedBy,
               eor.Eor_Employee_Id,
               eor.Eor_Id,
               eor.Employee_Type_Id,
               eor.Eor_Loan_Out_Corp_Id,
               eor.Status,
               eor.Pay_Frequency,
               eor.Eor_Hire_Date,
               eor.Is_Pay_To_Agent,
               eor.Is_Direct_Deposit,
               eor.Is_Expense_On_Sep_Check,
               eor.Agent_Id,
               eor.Agent_Commission,
               eor.Term_Date,
               eor.Warning_Message,
               eor.Check_Memo,
               eor.Is_Deleted AS eorEmployeeDeleted,
               eor.Created_On AS eorRecordCreatedOn,
               eor.Updated_On AS eorEmployeeUpdatedOn,
               eor.Nra_Expiry_Date,
               eor.Source,
               eor.Is_Completed_I9_Received,
               eor.Is_W9_Received,
               eor.Last_W9_Verified_Date,
               eor.Is_LOI_Received,
               eor.LOI_Received_Date,
               eor.LOI_Expiry_Date,
               eor.LOI_Updated_By,
               eor.LOI_Updated_On,
               eor.Corporation_Type_Id,
               --eor.Valid_From,
               --eor.Valid_To,
               usr.User_Id AS eorEmployeeModifiedBy
        FROM #Master tmpmas
            JOIN CapsPay.Eo_Eor_Employee_Master mast
                ON mast.Eor_Employee_Master_Id = tmpmas.Eor_Employee_Master_Id
            JOIN CapsPay.Eo_Eor_Employee eor
                ON eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
                   AND eor.Is_Deleted = 0
            JOIN CapsPay.Sys_Security_User usr
                ON usr.Security_User_Id = eor.Updated_By
            JOIN CapsPay.Sys_Security_User musr
                ON musr.Security_User_Id = mast.Updated_By
        UNION ALL
        SELECT DISTINCT
               'history' AS recordType,
               hmast.Eor_Employee_Master_Id,
               CONCAT(
                         ISNULL(CONCAT(hmast.Last_Name, ', '), ''),
                         ISNULL(hmast.First_Name, ''),
                         ISNULL(CONCAT(' ', hmast.Middle_Initial), '')
                     ) AS Employee_Name,
               RIGHT(hmast.SSN, 4) AS Last4SSN,
               hmast.Gender,
               hmast.Ethnicity,
               hmast.Citizen_Status,
               hmast.Birth_Date,
               hmast.Email,
               hmast.Phone1,
               hmast.Phone2,
               hmast.Home_Venue,
               hmast.Home_Division,
               hmast.Home_Department,
               hmast.Is_Ssn_Verified,
               hmast.Is_Deleted,
               hmast.Created_On,
               hmast.Updated_On,
               hmast.alternate_employee_id,
               hmast.Paystub_Notification_Opt_In,
               --hmast.Valid_From,
               --hmast.Valid_To,
               hmast.Is_Paperless_W2_Opt_In,
               musr.User_Id AS masterRecordModifiedBy,
               heor.Eor_Employee_Id,
               heor.Eor_Id,
               heor.Employee_Type_Id,
               heor.Eor_Loan_Out_Corp_Id,
               heor.Status,
               heor.Pay_Frequency,
               heor.Eor_Hire_Date,
               heor.Is_Pay_To_Agent,
               heor.Is_Direct_Deposit,
               heor.Is_Expense_On_Sep_Check,
               heor.Agent_Id,
               heor.Agent_Commission,
               heor.Term_Date,
               heor.Warning_Message,
               heor.Check_Memo,
               heor.Is_Deleted,
               heor.Created_On,
               heor.Updated_On,
               heor.Nra_Expiry_Date,
               heor.Source,
               heor.Is_Completed_I9_Received,
               heor.Is_W9_Received,
               heor.Last_W9_Verified_Date,
               heor.Is_LOI_Received,
               heor.LOI_Received_Date,
               heor.LOI_Expiry_Date,
               heor.LOI_Updated_By,
               heor.LOI_Updated_On,
               heor.Corporation_Type_Id,
               --heor.Valid_From,
               --heor.Valid_To,
               usr.User_Id AS eorEmployeeModifiedBy
        FROM #Master tmpmas
            JOIN CapsPay.Eo_Eor_Employee_Master empm
                ON empm.Eor_Employee_Master_Id = tmpmas.Eor_Employee_Master_Id
                   AND empm.Is_Deleted = 0
            JOIN HIST.Eo_Eor_Employee_Master hmast
                ON hmast.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
            LEFT JOIN HIST.Eo_Eor_Employee heor
                ON hmast.Eor_Employee_Master_Id = heor.Eor_Employee_Master_Id
                   AND heor.Is_Deleted = 0
            LEFT JOIN CapsPay.Sys_Security_User usr
                ON usr.Security_User_Id = heor.Updated_By
            LEFT JOIN CapsPay.Sys_Security_User musr
                ON musr.Security_User_Id = hmast.Updated_By
        ORDER BY masterRecordUpdatedOn DESC,
                 eorEmployeeUpdatedOn DESC;
    END;

    IF (@P_Output_Id = 2)
    BEGIN
        SELECT 'Employee address' AS recordType,
               empm.Eor_Employee_Master_Id,
               CONCAT(
                         ISNULL(CONCAT(empm.Last_Name, ', '), ''),
                         ISNULL(empm.First_Name, ''),
                         ISNULL(CONCAT(' ', empm.Middle_Initial), '')
                     ) AS Employee_Name,
               RIGHT(empm.SSN, 4) AS Last4SSN,
               empm.Gender,
               empm.Ethnicity,
               empm.Citizen_Status,
               empm.Birth_Date,
               empm.Email,
               empm.Phone1,
               empm.Phone2,
               empm.Home_Venue,
               empm.Home_Division,
               empm.Home_Department,
               empm.Is_Ssn_Verified,
               empm.Is_Deleted AS MasteremployeeDeleted,
               empm.Created_On AS masterRecordCreatedOn,
               empm.Updated_On AS masterRecordUpdatedOn,
               --empm.Updated_By,
               empm.alternate_employee_id,
               empm.Paystub_Notification_Opt_In,
               --empm.Valid_From,
               --empm.Valid_To,
               empm.Is_Paperless_W2_Opt_In,
               emp.Eor_Employee_Id,
               emp.Eor_Id,
               emp.Employee_Type_Id,
               emp.Eor_Loan_Out_Corp_Id,
               emp.Status,
               emp.Pay_Frequency,
               emp.Eor_Hire_Date,
               emp.Is_Pay_To_Agent,
               emp.Is_Direct_Deposit,
               emp.Is_Expense_On_Sep_Check,
               emp.Agent_Id,
               emp.Agent_Commission,
               emp.Term_Date,
               emp.Warning_Message,
               emp.Check_Memo,
               emp.Is_Deleted AS eorEmployeeDeleted,
               emp.Created_On AS eorRecordCreatedOn,
               emp.Updated_On AS eorEmployeeUpdatedOn,
               --emp.Updated_By,
               emp.Nra_Expiry_Date,
               emp.Source,
               emp.Is_Completed_I9_Received,
               emp.Is_W9_Received,
               emp.Last_W9_Verified_Date,
               emp.Is_LOI_Received,
               emp.LOI_Received_Date,
               emp.LOI_Expiry_Date,
               emp.LOI_Updated_By,
               emp.LOI_Updated_On,
               emp.Corporation_Type_Id,
               --emp.Valid_From,
               --emp.Valid_To
               addr.Eor_Employee_Address_Id,
               addr.Effective_Date,
               addr.Addr_Type,
               addr.Addr_Line_1,
               addr.Addr_Line_2,
               addr.City,
               addr.State,
               addr.Zip,
               addr.Country,
               addr.Phone,
               addr.Addr_Geocode,
               addr.Municipality_Code,
               addr.School_District_Code,
               addr.Transit_District_Code,
               addr.Is_Mailing_Active,
               addr.Is_Deleted AS AddressDeleted,
               addr.Created_On AS addressCreatedOn,
               addr.Updated_On AS addressUpdatedOn,
               addr.Updated_By AS addressUpdatedBy,
               addr.Is_Latest,
               usr.User_Id AS eorEmployeeModifiedBy
        FROM #Master tempmas
            JOIN CapsPay.Eo_Eor_Employee_Master empm
                ON empm.Eor_Employee_Master_Id = tempmas.Eor_Employee_Master_Id
            JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
                   AND emp.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee_Address addr
                ON addr.Eor_Employee_Id = emp.Eor_Employee_Id
            JOIN CapsPay.Sys_Security_User usr
                ON usr.Security_User_Id = emp.Updated_By
            JOIN CapsPay.Sys_Security_User musr
                ON musr.Security_User_Id = empm.Updated_By
        ORDER BY addr.Updated_On DESC;
    END;

    IF (@P_Output_Id = 3)
    BEGIN
        SELECT 'w4fed Employee' AS recordType,
               empm.Eor_Employee_Master_Id,
               CONCAT(
                         ISNULL(CONCAT(empm.Last_Name, ', '), ''),
                         ISNULL(empm.First_Name, ''),
                         ISNULL(CONCAT(' ', empm.Middle_Initial), '')
                     ) AS Employee_Name,
               RIGHT(empm.SSN, 4) AS Last4SSN,
               empm.Gender,
               empm.Ethnicity,
               empm.Citizen_Status,
               empm.Birth_Date,
               empm.Email,
               empm.Phone1,
               empm.Phone2,
               empm.Home_Venue,
               empm.Home_Division,
               empm.Home_Department,
               empm.Is_Ssn_Verified,
               empm.Is_Deleted AS MasteremployeeDeleted,
               empm.Created_On AS masterRecordCreatedOn,
               empm.Updated_On AS masterRecordUpdatedOn,
               --empm.Updated_By,
               empm.alternate_employee_id,
               empm.Paystub_Notification_Opt_In,
               --empm.Valid_From,
               --empm.Valid_To,
               empm.Is_Paperless_W2_Opt_In,
               emp.Eor_Employee_Id,
               emp.Eor_Id,
               emp.Employee_Type_Id,
               emp.Eor_Loan_Out_Corp_Id,
               emp.Status,
               emp.Pay_Frequency,
               emp.Eor_Hire_Date,
               emp.Is_Pay_To_Agent,
               emp.Is_Direct_Deposit,
               emp.Is_Expense_On_Sep_Check,
               emp.Agent_Id,
               emp.Agent_Commission,
               emp.Term_Date,
               emp.Warning_Message,
               emp.Check_Memo,
               emp.Is_Deleted AS eorEmployeeDeleted,
               emp.Created_On AS eorRecordCreatedOn,
               emp.Updated_On AS eorEmployeeUpdatedOn,
               --emp.Updated_By,
               emp.Nra_Expiry_Date,
               emp.Source,
               emp.Is_Completed_I9_Received,
               emp.Is_W9_Received,
               emp.Last_W9_Verified_Date,
               emp.Is_LOI_Received,
               emp.LOI_Received_Date,
               emp.LOI_Expiry_Date,
               emp.LOI_Updated_By,
               emp.LOI_Updated_On,
               emp.Corporation_Type_Id,
               --emp.Valid_From,
               --emp.Valid_To
               w4fed.Eor_Employee_W4_Fed_Id,
               w4fed.Eor_Employee_Id,
               w4fed.Effective_Date,
               w4fed.Filing_Status,
               w4fed.Num_Allowances,
               w4fed.Additional_Wh,
               w4fed.Is_Fwt_Exempt,
               w4fed.Exempt_Expiry,
               w4fed.Is_Sui_Res_State,
               w4fed.Is_Specify_Sui_State,
               w4fed.Res_State,
               w4fed.Sui_State,
               w4fed.Is_Irs_Status_Lock,
               w4fed.Is_Deleted AS w4fedDeleted,
               w4fed.Created_On AS w4fedCreatedOn,
               w4fed.Updated_On AS w4fedUpdatedOn,
               w4fed.Updated_By AS w4fedUpdatedBy,
               w4fed.Is_Latest,
               w4fed.Is_Multiple_Jobs,
               w4fed.Dependent_Amounts,
               w4fed.Other_Income,
               w4fed.Deductions,
               w4fed.Is_Current_W4_Federal,
               w4fed.Include_GTL_Income_In_FIT,
               w4fed.Job_Pension_Total,
               usr.User_Id AS eorEmployeeModifiedBy
        FROM #Master m
            JOIN CapsPay.Eo_Eor_Employee_Master empm
                ON empm.Eor_Employee_Master_Id = m.Eor_Employee_Master_Id
            JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
                   AND emp.Is_Deleted = 0
            JOIN CapsPay.Eo_Eor_Employee_W4_Fed w4fed
                ON w4fed.Eor_Employee_Id = emp.Eor_Employee_Id
            JOIN CapsPay.Sys_Security_User usr
                ON usr.Security_User_Id = emp.Updated_By
            JOIN CapsPay.Sys_Security_User musr
                ON musr.Security_User_Id = empm.Updated_By
        ORDER BY w4fed.Updated_On DESC;
    END;
    ELSE
    BEGIN
        PRINT 'Output_Id parameter is null OR not between 1 and 3';
    END;
    DROP TABLE IF EXISTS #Master;

END;