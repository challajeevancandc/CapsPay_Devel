DECLARE @pai_eor_employee_id INT;

INSERT INTO CapsPay.Eo_Eor_Employee_Master (   Last_Name ,
                                               First_Name ,
                                               Middle_Initial ,
                                               SSN ,
                                               Gender ,
                                               Ethnicity ,
                                               Citizen_Status ,
                                               Birth_Date ,
                                               Email ,
                                               Phone1 ,
                                               Phone2 ,
                                               Home_Venue ,
                                               Home_Division ,
                                               Home_Department ,
                                               Is_Ssn_Verified ,
                                               Is_Deleted ,
                                               Update_Count ,
                                               Created_On ,
                                               Updated_On ,
                                               Updated_By ,
                                               alternate_employee_id
                                           )
SELECT Last_Name ,
       First_Name ,
       Middle_Initial ,
       SSN ,
       Gender ,
       Ethnicity ,
       Citizen_Status ,
       Birth_Date ,
       Email ,
       Phone1 ,
       Phone2 ,
       Home_Venue ,
       Home_Division ,
       Home_Department ,
       Is_Ssn_Verified ,
       Is_Deleted ,
       0 AS Update_Count ,
       GETDATE() AS Created_On ,
       GETDATE() AS Updated_On ,
       10347 AS Updated_By ,
       NULL AS alternate_employee_id
FROM CapsPay.Eo_Eor_Employee_Master
WHERE Eor_Employee_Master_Id=1826538
DECLARE @masterid BIGINT

SELECT --@masterid=
MAX(Eor_Employee_Master_Id)
FROM CapsPay.Eo_Eor_Employee_Master
WHERE SSN='121761029' AND Is_Deleted=0 AND Updated_By=10347


INSERT Into CapsPay.Eo_Eor_Employee (   Eor_Id ,
                                        Employee_Type_Id ,
                                        Eor_Loan_Out_Corp_Id ,
                                        Status ,
                                        Pay_Frequency ,
                                        Eor_Hire_Date ,
                                        Is_Pay_To_Agent ,
                                        Is_Direct_Deposit ,
                                        Is_Expense_On_Sep_Check ,
                                        Agent_Id ,
                                        Agent_Commission ,
                                        Term_Date ,
                                        Warning_Message ,
                                        Check_Memo ,
                                        Is_Deleted ,
                                        Update_Count ,
                                        Created_On ,
                                        Updated_On ,
                                        Updated_By ,
                                        Nra_Expiry_Date ,
                                        Eor_Employee_Master_Id ,
                                        Source
                                    )
SELECT 3 AS Eor_Id ,
                                        Employee_Type_Id ,
                                        Eor_Loan_Out_Corp_Id ,
                                        Status ,
                                        Pay_Frequency ,
                                        Eor_Hire_Date ,
                                        Is_Pay_To_Agent ,
                                        Is_Direct_Deposit ,
                                        Is_Expense_On_Sep_Check ,
                                        Agent_Id ,
                                        Agent_Commission ,
                                        Term_Date ,
                                        Warning_Message ,
                                        Check_Memo ,
                                        Is_Deleted ,
                                        0 AS Update_Count ,
                                        GETDATE() AS Created_On ,
                                        GETDATE() AS Updated_On ,
                                        10347 Updated_By ,
                                        Nra_Expiry_Date ,
                                        @masterid AS Eor_Employee_Master_Id ,
                                        Source
FROM CapsPay.Eo_Eor_Employee
WHERE Eor_Employee_Id=1641471

SELECT --@pai_eor_employee_id=
emp.eor_employee_id
FROM CapsPay.Eo_Eor_Employee emp
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted=0
WHERE empm.SSN='121761029' AND emp.Is_Deleted=0 AND emp.Eor_Id=3

INSERT INTO CapsPay.Eo_Eor_Employee_W4_State (   Eor_Employee_Id ,
                                                 State ,
                                                 Effective_Date ,
                                                 Internal_Param_Name ,
                                                 Value ,
                                                 Is_Deleted ,
                                                 Update_Count ,
                                                 Created_On ,
                                                 Updated_On ,
                                                 Updated_By
                                             )
SELECT @pai_eor_employee_id AS Eor_Employee_Id ,
                                                 State ,
                                                 Effective_Date ,
                                                 Internal_Param_Name ,
                                                 Value ,
                                                 Is_Deleted ,
                                                 0 AS Update_Count ,
                                                 GETDATE() AS Created_On ,
                                                 GETDATE() AS Updated_On ,
                                                 10347 AS Updated_By
FROM CapsPay.Eo_Eor_Employee_W4_State
WHERE Eor_Employee_Id=1641471


INSERT INTO CapsPay.Eo_Eor_Employee_Address (   Eor_Employee_Id ,
                                                Effective_Date ,
                                                Addr_Type ,
                                                Addr_Line_1 ,
                                                Addr_Line_2 ,
                                                City ,
                                                State ,
                                                Zip ,
                                                Country ,
                                                Phone ,
                                                Addr_Geocode ,
                                                Municipality_Code ,
                                                School_District_Code ,
                                                Transit_District_Code ,
                                                Is_Mailing_Active ,
                                                Is_Deleted ,
                                                Update_Count ,
                                                Created_On ,
                                                Updated_On ,
                                                Updated_By ,
                                                Is_Latest
                                            )
SELECT @pai_eor_employee_id AS Eor_Employee_Id ,
                                                Effective_Date ,
                                                Addr_Type ,
                                                Addr_Line_1 ,
                                                Addr_Line_2 ,
                                                City ,
                                                State ,
                                                Zip ,
                                                Country ,
                                                Phone ,
                                                Addr_Geocode ,
                                                Municipality_Code ,
                                                School_District_Code ,
                                                Transit_District_Code ,
                                                Is_Mailing_Active ,
                                                Is_Deleted ,
                                                0 AS Update_Count ,
                                                GETDATE() AS Created_On ,
                                                GETDATE() AS Updated_On ,
                                                10347 AS Updated_By ,
                                                Is_Latest
FROM CapsPay.Eo_Eor_Employee_Address
WHERE Eor_Employee_Id=1641471

INSERT INTO CapsPay.Eo_Eor_Employee_Client_Rehire (   Eor_Employee_Id ,
                                              Client_Id ,
                                              Rehire_Date ,
                                              Is_Deleted ,
                                              Updated_By ,
                                              Updated_On ,
                                              Client_Hire_Date ,
                                              is_apply_sick_time ,
                                              Max_Accrual_Per_Year ,
                                              Client_Term_Date_1 ,
                                              Client_Term_Date_2
                                          )
SELECT @pai_eor_employee_id AS Eor_Employee_Id ,
                                              Client_Id ,
                                              Rehire_Date ,
                                              Is_Deleted ,
                                              10347 AS Updated_By ,
                                              GETDATE() AS Updated_On ,
                                              Client_Hire_Date ,
                                              is_apply_sick_time ,
                                              Max_Accrual_Per_Year ,
                                              Client_Term_Date_1 ,
                                              Client_Term_Date_2
FROM CapsPay.Eo_Eor_Employee_Client_Rehire
WHERE Eor_Employee_Id=1641471

INSERT INTO CapsPay.Eo_Eor_Employee_I9 (   Eor_Employee_Id ,
                                           A_Document ,
                                           A_Issuing_Authority ,
                                           A_Document_Num ,
                                           A_Expiry_Date ,
                                           B_Document ,
                                           B_Issuing_Authority ,
                                           B_Document_Num ,
                                           B_Expiry_Date ,
                                           C_Document ,
                                           C_Issuing_Authority ,
                                           C_Document_Num ,
                                           C_Expiry_Date ,
                                           Is_Deleted ,
                                           Update_Count ,
                                           Created_On ,
                                           Updated_On ,
                                           Updated_By
                                       )
SELECT @pai_eor_employee_id AS Eor_Employee_Id ,
                                           A_Document ,
                                           A_Issuing_Authority ,
                                           A_Document_Num ,
                                           A_Expiry_Date ,
                                           B_Document ,
                                           B_Issuing_Authority ,
                                           B_Document_Num ,
                                           B_Expiry_Date ,
                                           C_Document ,
                                           C_Issuing_Authority ,
                                           C_Document_Num ,
                                           C_Expiry_Date ,
                                           Is_Deleted ,
                                           0 AS Update_Count ,
                                           GETDATE() AS Created_On ,
                                           GETDATE() AS Updated_On ,
                                           10347 AS Updated_By
FROM CapsPay.Eo_Eor_Employee_I9
WHERE Eor_Employee_Id=1641471

INSERT INTO CapsPay.Eo_Eor_Employee_Payment (   Eor_Employee_Id ,
                                                Bank_Name ,
                                                Bank_Route ,
                                                Acct_Type ,
                                                Bank_Acct ,
                                                Limit_Amount ,
                                                Prenote_Status ,
                                                Prenote_Status_Date ,
                                                Sequence ,
                                                Is_Deleted ,
                                                Update_Count ,
                                                Created_On ,
                                                Updated_On ,
                                                Updated_By ,
                                                Is_Paperless_Check_Stub
                                            )
SELECT @pai_eor_employee_id AS Eor_Employee_Id ,
                                                Bank_Name ,
                                                Bank_Route ,
                                                Acct_Type ,
                                                Bank_Acct ,
                                                Limit_Amount ,
                                                Prenote_Status ,
                                                Prenote_Status_Date ,
                                                Sequence ,
                                                Is_Deleted ,
                                                0 AS Update_Count ,
                                                GETDATE() AS Created_On ,
                                                GETDATE() AS Updated_On ,
                                                10347 AS Updated_By ,
                                                Is_Paperless_Check_Stub
FROM CapsPay.Eo_Eor_Employee_Payment
WHERE Eor_Employee_Id=1641471

INSERT INTO CapsPay.Eo_Eor_Employee_W4_Fed (   Eor_Employee_Id ,
                                               Effective_Date ,
                                               Filing_Status ,
                                               Num_Allowances ,
                                               Additional_Wh ,
                                               Is_Fwt_Exempt ,
                                               Exempt_Expiry ,
                                               Is_Sui_Res_State ,
                                               Is_Specify_Sui_State ,
                                               Res_State ,
                                               Sui_State ,
                                               Is_Irs_Status_Lock ,
                                               Is_Deleted ,
                                               Update_Count ,
                                               Created_On ,
                                               Updated_On ,
                                               Updated_By ,
                                               Is_Latest
                                           )
SELECT @pai_eor_employee_id AS Eor_Employee_Id ,
                                               Effective_Date ,
                                               Filing_Status ,
                                               Num_Allowances ,
                                               Additional_Wh ,
                                               Is_Fwt_Exempt ,
                                               Exempt_Expiry ,
                                               Is_Sui_Res_State ,
                                               Is_Specify_Sui_State ,
                                               Res_State ,
                                               Sui_State ,
                                               Is_Irs_Status_Lock ,
                                               Is_Deleted ,
                                               0 AS Update_Count ,
                                               GETDATE() AS Created_On ,
                                               GETDATE() AS Updated_On ,
                                               10347 AS Updated_By ,
                                               Is_Latest
FROM CapsPay.Eo_Eor_Employee_W4_Fed
WHERE Eor_Employee_Id=1641471



UPDATE ps SET ps.Eor_Employee_Id=paiemp.Eor_Employee_Id,ps.Eor_Employee_Address_Res_Id=addr.Eor_Employee_Address_Id,
ps.Eor_Employee_W4_Fed_Id=fed.Eor_Employee_W4_Fed_Id
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Eo_Eor_Employee capemp ON capemp.Eor_Employee_Id = ps.Eor_Employee_Id AND capemp.Eor_Id=1
JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = capemp.Eor_Employee_Master_Id
JOIN CapsPay.Eo_Eor_Employee_Master paimast ON paimast.SSN = empm.SSN AND paimast.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Employee paiemp ON paiemp.Eor_Employee_Master_Id = paimast.Eor_Employee_Master_Id AND paiemp.Eor_Id=3
JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = paiemp.Eor_Employee_Id
AND addr.Effective_Date='2014-01-01 00:00:00.000'
JOIN CapsPay.Eo_Eor_Employee_W4_Fed fed ON fed.Eor_Employee_Id = paiemp.Eor_Employee_Id
AND fed.Effective_Date='2018-08-29 13:11:30.507'
WHERE Pay_Sheet_Id=5326755

UPDATE tch SET tch.Eor_Employee_Id=ps.Eor_Employee_Id
FROM CapsPay.Tc_Timecard_Header tch
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted=0
WHERE tch.Pay_Sheet_Id=5326755

UPDATE CapsPay.Em_Employee SET Eor_Employee_Id=@pai_eor_employee_id
WHERE Eor_Employee_Id=1641471 AND Client_Id=9948

UPDATE CapsPay.Pr_Invoice_Sheet SET Eor_Employee_Id=@pai_eor_employee_id
WHERE Invoice_Id=503235 AND Eor_Employee_Id=1641471