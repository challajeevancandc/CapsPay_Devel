CREATE PROCEDURE [CapsPay].[usp_get_employee_details_fms]
    @P_SSN    VARCHAR(20),
    @P_Eor_Id TINYINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DROP TABLE IF EXISTS #employeebyssn;
        SELECT
                emp.Eor_Employee_Master_Id,
                emp.Eor_Employee_Id,
                emp.Eor_Id,
                emp.Employee_Type_Id,
                emp.Eor_Loan_Out_Corp_Id,
                ROW_NUMBER() OVER (ORDER BY
                                       empm.Updated_On DESC,
                                       emp.Updated_On DESC
                                  ) AS rownum
        INTO    #employeebyssn
        FROM
                CapsPay.Eo_Eor_Employee_Master empm
            JOIN
                CapsPay.Eo_Eor_Employee        emp
                    ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
                       AND emp.Is_Deleted = 0
            JOIN
                CapsPay.Aa_Eor                 eor
                    ON eor.Eor_Id = emp.Eor_Id
                       AND eor.Is_Deleted = 0
        WHERE
                empm.SSN = @P_SSN
                AND
                    (
                        @P_Eor_Id IS NULL
                        OR emp.Eor_Id = @P_Eor_Id
                    )
                AND ISNULL(emp.Status, '') != 'I';

        SELECT
            Eor_Employee_Master_Id,
            Eor_Employee_Id,
            Eor_Id,
            Employee_Type_Id
        FROM
            #employeebyssn
        ORDER BY
            rownum DESC;

        DROP TABLE IF EXISTS #masterdata;

        SELECT  DISTINCT
                empm.Last_Name,
                empm.First_Name,
                empm.Middle_Initial,
                empm.SSN,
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
                empm.Is_Deleted,
                empm.Update_Count,
                empm.Created_On,
                empm.Updated_On,
                empm.Updated_By,
                empm.alternate_employee_id,
                empm.Paystub_Notification_Opt_In,
                empm.Is_Paperless_W2_Opt_In,
                empm.Last_Payroll_Input_Id,
                empm.Is_Non_Binary,
                empm.Eor_Employee_Master_Id,
                emp.Eor_Employee_Id
        INTO    #masterdata
        FROM
                #employeebyssn                 emp
            JOIN
                CapsPay.Eo_Eor_Employee_Master empm
                    ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                       AND empm.Is_Deleted = 0;

        SELECT DISTINCT
               empm.Eor_Employee_Master_Id,
               empm.Last_Name,
               empm.First_Name,
               empm.Middle_Initial,
               empm.SSN,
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
               empm.Is_Deleted,
               empm.Update_Count,
               empm.Created_On,
               empm.Updated_On,
               empm.Updated_By,
               empm.alternate_employee_id,
               empm.Paystub_Notification_Opt_In,
               empm.Is_Paperless_W2_Opt_In,
               empm.Last_Payroll_Input_Id,
               empm.Is_Non_Binary
        FROM
               #masterdata empm
        ORDER BY
               empm.Updated_On DESC;

        SELECT  DISTINCT
                fed.Eor_Employee_Id,
                emp.Eor_Id,
                fed.Eor_Employee_W4_Fed_Id,
                ISNULL(fed.Is_Irs_Status_Lock, 0) AS isIrsStatusLock
        FROM
                #employeebyssn                 emp
            JOIN
                CapsPay.Eo_Eor_Employee_W4_Fed fed
                    ON fed.Eor_Employee_Id = emp.Eor_Employee_Id
                       AND fed.Is_Deleted = 0
                       AND fed.Is_Latest = 1
                       AND fed.Is_Current_W4_Federal = 1;
        SELECT
                addr.Eor_Employee_Address_Id,
                addr.Eor_Employee_Id,
                emp.Eor_Id,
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
                addr.Is_Deleted,
                addr.Updated_On
        FROM
                #employeebyssn                  emp
            JOIN
                CapsPay.Eo_Eor_Employee_Address addr
                    ON addr.Eor_Employee_Id = emp.Eor_Employee_Id
        WHERE
                addr.Is_Deleted = 0
                AND addr.Is_Latest = 1;

        SELECT  DISTINCT
                emerg_cont.Eor_Employee_Emergency_Contact_Id,
                emerg_cont.Eor_Employee_Id,
                emp.Eor_Id,
                emerg_cont.Addr_Line_1,
                emerg_cont.Addr_Line_2,
                emerg_cont.City,
                emerg_cont.State,
                emerg_cont.Zip,
                emerg_cont.Country,
                emerg_cont.Home_Phone,
                emerg_cont.Day_Phone,
                emerg_cont.Mobile_Phone,
                emerg_cont.Relationship,
                emerg_cont.Is_Deleted,
                emerg_cont.Update_Count,
                emerg_cont.Created_On,
                emerg_cont.Updated_On,
                emerg_cont.Updated_By,
                emerg_cont.Emergency_Contact_Name,
                emerg_cont.Last_Payroll_Input_Id
        FROM
                #employeebyssn                            emp
            JOIN
                CapsPay.Eo_Eor_Employee_Emergency_Contact emerg_cont
                    ON emerg_cont.Eor_Employee_Id = emp.Eor_Employee_Id
        WHERE
                emerg_cont.Is_Deleted = 0;


        SELECT  DISTINCT
                emp.Eor_Employee_Id,
                emp.Eor_Id,
                loc.Eor_Loan_Out_Corp_Id,
                loc.Fed_Id AS fedid,
                emp.Status AS employeeStatus,
                emp.Updated_On
        FROM
                CapsPay.Eo_Eor_Employee_Master empm
            JOIN
                CapsPay.Eo_Eor_Employee        emp
                    ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
                       AND emp.Is_Deleted = 0
            JOIN
                CapsPay.Eo_Eor_Loan_Out_Corp   loc
                    ON loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
                       AND loc.Is_Deleted = 0
        WHERE
                empm.SSN = @P_SSN
                AND
                    (
                        @P_Eor_Id IS NULL
                        OR emp.Eor_Id = @P_Eor_Id
                    )
        ORDER BY
                emp.Updated_On;

        DROP TABLE IF EXISTS #masterdata;
        DROP TABLE IF EXISTS #employeebyssn;
    END;
GO