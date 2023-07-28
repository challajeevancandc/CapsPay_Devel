SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_validate_user_access_for_eor_employee
     @P_Eor_Employee_Data VARCHAR(MAX),
    @P_Tab               VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        DECLARE
            @Eor_Employee_Id INT,
            @Is_Valid        BIT         = 1,
            @json_user       VARCHAR(MAX);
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
                    SELECT
                        updateUser
                    FROM
                        OPENJSON(@json_user)
                            WITH
                                (
                                    updateUser INT '$.updateUser'
                                );

		INSERT INTO CapsPay.API_Log
		(
		    Method_Name,
		    Step,
		    Msg,
		    Created_On,
		    Created_By
		)
		Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
		    'Starting', -- Step - varchar(1000)
		    @P_Eor_Employee_Data, -- Msg - varchar(max)
		    GETDATE(), -- Created_On - datetime
		    updateUser  -- Created_By - int
		FROM #user
								
        DROP TABLE IF EXISTS #userrolsecurables;
        SELECT  DISTINCT
                sec.Security_Securable_Id,
                sec.Securable_Name,
                sec.Description,
                rol.Role_Name,
                rol.Description AS rol_Description,
                usr.Security_User_Id
        INTO
                #userrolsecurables
        FROM
                CapsPay.Sys_Security_User           usr
            JOIN
                CapsPay.Sys_Security_User_Role      usrrol
                    ON usrrol.Security_User_Id   = usr.Security_User_Id
                       AND  usrrol.Is_Deleted    = 0
            JOIN
                CapsPay.Sys_Security_Role           rol
                    ON rol.Security_Role_Id      = usrrol.Security_Role_Id
                       AND  rol.Is_Deleted       = 0
            JOIN
                CapsPay.Sys_Security_Role_Securable rolsec
                    ON rolsec.Security_Role_Id   = rol.Security_Role_Id
                       AND  rolsec.Is_Deleted    = 0
            JOIN
                CapsPay.Sys_Security_Securable      sec
                    ON sec.Security_Securable_Id = rolsec.Security_Securable_Id
                       AND  sec.Is_Deleted       = 0
        WHERE
                usr.Security_User_Id IN
                    (
                        SELECT  TOP 1
                                updateUser
                        FROM
                                #user
                    );
        IF EXISTS
            (
                SELECT
                    *
                FROM
                    CapsPay.Sys_Security_User_Role
                WHERE
                    Security_User_Id     =
                    (
                        SELECT  TOP 1
                                updateUser
                        FROM
                                #user
                    )
                    AND Security_Role_Id = 1
            )
            BEGIN
                SELECT
                    1 AS isValid;
                RETURN;
            END;
        IF (@P_Tab = 'EOR')
            BEGIN
                DECLARE @json VARCHAR(MAX);
                SET @json = @P_Eor_Employee_Data;
                DROP TABLE IF EXISTS #newdata;
                CREATE TABLE #newdata
                    (
                        eorEmployeeId              INT,
                        ssn                        VARCHAR(20),
                        employeeStatus             VARCHAR(10),
                        lastName                   VARCHAR(50),
                        firstName                  VARCHAR(50),
                        middleInitial              VARCHAR(5),
						eorHireDate                DATE,
                        w4FederalIsIrsStatusLock   BIT,
                        w4FederalIsSuiResState     BIT,
                        w4FederalIsSpecifySuiState BIT,
                        w4FederalSuiState          VARCHAR(10),
                        isLOIReceived              BIT,
                        isLOIReceivedDate          DATE,
                        isLOIExpiryDate            DATE,
                        isPaperlessW2OptIn         BIT,
						updateuser					INT,
						isPaid                      BIT NOT NULL DEFAULT((0))
                    );
                INSERT INTO #newdata
                    (
                        eorEmployeeId,
                        ssn,
                        employeeStatus,
                        lastName,
                        firstName,
                        middleInitial,
                        eorHireDate,
                        w4FederalIsIrsStatusLock,
                        w4FederalIsSuiResState,
                        w4FederalIsSpecifySuiState,
                        w4FederalSuiState,
                        isLOIReceived,
                        isLOIReceivedDate,
                        isLOIExpiryDate,
                        isPaperlessW2OptIn,
						updateuser
                    )
                            SELECT
                                *
                            FROM
                                OPENJSON(@json)
                                    WITH
                                        (
                                            eorEmployeeId INT '$.eorEmployeeId',
                                            ssn VARCHAR(20) '$.ssn',
                                            employeeStatus VARCHAR(10) '$.employeeStatus',
                                            lastName VARCHAR(50) '$.lastName',
                                            firstName VARCHAR(50) '$.firstName',
                                            middleInitial VARCHAR(5) '$.middleInitial',
                                            eorHireDate DATE '$.eorHireDate',
                                            w4FederalIsIrsStatusLock BIT '$.w4FederalIsIrsStatusLock',
                                            w4FederalIsSuiResState BIT '$.w4FederalIsSuiResState',
                                            w4FederalIsSpecifySuiState BIT '$.w4FederalIsSpecifySuiState',
                                            w4FederalSuiState VARCHAR(10) '$.w4FederalSuiState',
                                            isLOIReceived BIT '$.isLOIReceived',
                                            isLOIReceivedDate DATE '$.isLOIReceivedDate',
                                            isLOIExpiryDate DATE '$.isLOIExpiryDate',
                                            isPaperlessW2OptIn BIT '$.isPaperlessW2OptIn',
											updateuser INT '$.updateUser'
                                        );
                SET @Eor_Employee_Id =
                    (
                        SELECT  TOP 1
                                eorEmployeeId
                        FROM
                                #newdata
                    );
                DROP TABLE IF EXISTS #olddata;
                BEGIN
                    SELECT  DISTINCT
                            Emp.Eor_Employee_Id                                                                      AS eorEmployeeId,
                            Emp_m.SSN                                                                                AS ssn,
                            Emp.[Status]                                                                             AS employeeStatus,
                            Emp_m.Last_Name                                                                          AS lastName,
                            Emp_m.First_Name                                                                         AS firstName,
                            IIF(Emp_m.Middle_Initial = '' OR Emp_m.Middle_Initial = ' ', NULL, Emp_m.Middle_Initial) AS middleInitial,
                            Emp.Eor_Hire_Date                                                                        AS eorHireDate,
                            ISNULL(Emp_w4_fed.Is_Irs_Status_Lock, 0)                                                 AS w4FederalIsIrsStatusLock,
                            ISNULL(Emp_w4_fed.Is_Sui_Res_State, 0)                                                   AS w4FederalIsSuiResState,
                            ISNULL(Emp_w4_fed.Is_Specify_Sui_State, 0)                                               AS w4FederalIsSpecifySuiState,
                            IIF(Emp_w4_fed.Sui_State = '' OR Emp_w4_fed.Sui_State = ' ', NULL, Emp_w4_fed.Sui_State) AS w4FederalSuiState,
                            Emp.LOI_Expiry_Date                                                                      AS isLOIExpiryDate,
                            Emp.LOI_Updated_On                                                                       AS loiUpdateDatetime,
                            ISNULL(Emp.Is_LOI_Received, 0)                                                           AS isLOIReceived,
                            Emp_m.Is_Paperless_W2_Opt_In                                                             AS isPaperlessW2OptIn,
							emp.LOI_Received_Date AS isLOIReceivedDate
                    INTO
                            #olddata
                    FROM
                            CapsPay.Eo_Eor_Employee_Master  Emp_m
                        INNER JOIN
                            CapsPay.Eo_Eor_Employee         Emp
                                ON Emp.Eor_Employee_Master_Id                = Emp_m.Eor_Employee_Master_Id
                                   AND  Emp.Is_Deleted                       = 0
                        LEFT OUTER JOIN
                            CapsPay.Eo_Eor_Employee_W4_Fed  Emp_w4_fed
                                ON Emp_w4_fed.Eor_Employee_Id                = Emp.Eor_Employee_Id
                                   AND  Emp_w4_fed.Is_Deleted                = 0
                                   AND  Emp_w4_fed.Is_Current_W4_Federal     = 0
                                   AND  Emp_w4_fed.Is_Latest                 = 1
                       
                    WHERE
                            Emp.Eor_Employee_Id  = @Eor_Employee_Id
                            AND Emp_m.Is_Deleted = 0;

                    UPDATE emp SET isPaid=1
					FROM #newdata emp
					WHERE  EXISTS (SELECT 1 FROM CapsPay.Ps_Pay_Sheet ps 
					WHERE ps.Eor_Employee_Id=emp.eorEmployeeId AND ps.Is_Deleted=0)
					
                    IF NOT EXISTS
                        (
                            SELECT
                                1
                            FROM
                                #userrolsecurables
                            WHERE
                                Securable_Name = 'EorEmployee'
                        )
                        BEGIN

					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'EOR_TAB', -- Step - varchar(1000)
							'EorEmployee', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user;

                            SELECT
                                0 AS isValid;
                            RETURN;
                        END;
                    ELSE
                        BEGIN

                            --SELECT @Is_Valid AS v
                            SELECT
                                   @Is_Valid = 0
                            FROM
                                    #olddata           o
                                JOIN
                                    #newdata           n
                                        ON o.eorEmployeeId         = n.eorEmployeeId
                                JOIN
                                    #userrolsecurables usrsec
                                        ON usrsec.Security_User_Id = n.updateUser
                            WHERE
                                    (
                                        ISNULL(o.firstName, '')    != ISNULL(n.firstName, '')
                                        OR  ISNULL(o.lastName, '') != ISNULL(n.lastName, '')
                                    ) AND n.isPaid=1
                                    AND NOT EXISTS
                                (
                                    SELECT
                                        1
                                    FROM
                                        #userrolsecurables
                                    WHERE
                                        Securable_Name IN (
                                                              'EorEmployeeAllowFirstLastNameSSNLock'
                                                          )
                                );
                            IF @Is_Valid = 0
                                BEGIN

					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'EOR_TAB', -- Step - varchar(1000)
							'EorEmployeeAllowFirstLastNameSSNLock', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user;
                                    SELECT
                                        @Is_Valid AS isValid;
                                    RETURN;
                                END;
                            SELECT
                                    @Is_Valid = 0   -- n.employeeStatus,o.employeeStatus --@Is_Valid = 0
                            FROM
                                    #olddata           o
                                JOIN
                                    #newdata           n
                                        ON o.eorEmployeeId         = n.eorEmployeeId
                                JOIN
                                    #userrolsecurables usrsec
                                        ON usrsec.Security_User_Id = n.updateUser
                            WHERE
                                    n.employeeStatus != o.employeeStatus
                                    AND NOT EXISTS
                                (
                                    SELECT
                                        1
                                    FROM
                                        #userrolsecurables
                                    WHERE
                                        Securable_Name IN (
                                                              'EorEmployeeStatus_RW'
                                                          )
                                );
                            IF @Is_Valid = 0
                                BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'EOR_TAB', -- Step - varchar(1000)
							'EorEmployeeStatus_RW', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user;
                                    SELECT
                                        @Is_Valid AS isValid;
                                    RETURN;
                                END;
                            SELECT
                                    @Is_Valid = 0
                            FROM
                                    #olddata           o
                                JOIN
                                    #newdata           n
                                        ON o.eorEmployeeId         = n.eorEmployeeId
                                JOIN
                                    #userrolsecurables usrsec
                                        ON usrsec.Security_User_Id = n.updateUser
                            WHERE
                                    n.w4FederalIsIrsStatusLock = 1
                                    AND NOT EXISTS
                                (
                                    SELECT
                                        1
                                    FROM
                                        #userrolsecurables
                                    WHERE
                                        Securable_Name IN (
                                                              'EorEmployeeIRS_Status_LOCK'
                                                          )
                                );
                            IF @Is_Valid = 0
                                BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'EOR_TAB', -- Step - varchar(1000)
							'EorEmployeeIRS_Status_LOCK', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user;
                                    SELECT
                                        @Is_Valid AS isValid;
                                    RETURN;
                                END;
                            SELECT
                                    @Is_Valid = 0
                            FROM
                                    #olddata           o
                                JOIN
                                    #newdata           n
                                        ON o.eorEmployeeId         = n.eorEmployeeId
                                JOIN
                                    #userrolsecurables usrsec
                                        ON usrsec.Security_User_Id = n.updateUser
                            WHERE
                                    n.w4FederalIsIrsStatusLock = 0
                                    AND NOT EXISTS
                                (
                                    SELECT
                                        1
                                    FROM
                                        #userrolsecurables
                                    WHERE
                                        Securable_Name IN (
                                                              'EorEmployeeIRS_Status_UNLOCK'
                                                          )
                                );
                            IF @Is_Valid = 0
                                BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'EOR_TAB', -- Step - varchar(1000)
							'EorEmployeeIRS_Status_UNLOCK', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user;
                                    SELECT
                                        @Is_Valid AS isValid;
                                    RETURN;
                                END;
                            SELECT
                                    @Is_Valid = 0
                            FROM
                                    #olddata           o
                                JOIN
                                    #newdata           n
                                        ON o.eorEmployeeId         = n.eorEmployeeId
                                JOIN
                                    #userrolsecurables usrsec
                                        ON usrsec.Security_User_Id = n.updateUser
                            WHERE
                                    n.eorHireDate != o.eorHireDate
                                    AND NOT EXISTS
                                (
                                    SELECT
                                        1
                                    FROM
                                        #userrolsecurables
                                    WHERE
                                        Securable_Name IN (
                                                              'EorEmployeeHireDate_RW'
                                                          )
                                );
                            IF @Is_Valid = 0
                                BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'EOR_TAB', -- Step - varchar(1000)
							'EorEmployeeHireDate_RW', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user;
                                    SELECT
                                        @Is_Valid AS isValid;
                                    RETURN;
                                END;
                            SELECT
                                    @Is_Valid = 0
                            FROM
                                    #olddata           o
                                JOIN
                                    #newdata           n
                                        ON o.eorEmployeeId         = n.eorEmployeeId
                                JOIN
                                    #userrolsecurables usrsec
                                        ON usrsec.Security_User_Id = n.updateUser
                            WHERE
                                    (
                                        n.isLOIExpiryDate       != o.isLOIExpiryDate
										AND ISNULL(n.isLOIReceivedDate,'') = ISNULL(o.isLOIReceivedDate,'')
										AND n.isLOIReceived=1
                                     
                                    )
                                    AND NOT EXISTS
                                (
                                    SELECT
                                        1
                                    FROM
                                        #userrolsecurables
                                    WHERE
                                        Securable_Name IN (
                                                              'EorEmployeeLOI'
                                                          )
                                );
                            IF @Is_Valid = 0
                                BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'EOR_TAB', -- Step - varchar(1000)
							'EorEmployeeLOI', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user;
                                    SELECT
                                        @Is_Valid AS isValid;
                                    RETURN;
                                END;
                            SELECT
                                    @Is_Valid = 0
                            FROM
                                    #olddata           o
                                JOIN
                                    #newdata           n
                                        ON o.eorEmployeeId         = n.eorEmployeeId
                                JOIN
                                    #userrolsecurables usrsec
                                        ON usrsec.Security_User_Id = n.updateUser
                            WHERE
                                    (
                                        n.w4FederalIsSuiResState         != o.w4FederalIsSuiResState
                                        OR  n.w4FederalIsSpecifySuiState != o.w4FederalIsSpecifySuiState
                                        OR  n.w4FederalSuiState          != o.w4FederalSuiState
                                    )
                                    AND NOT EXISTS
                                (
                                    SELECT
                                        1
                                    FROM
                                        #userrolsecurables
                                    WHERE
                                        Securable_Name IN (
                                                              'EorEmployeeW4SUI_Access'
                                                          )
                                );
                            IF @Is_Valid = 0
                                BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'EOR_TAB', -- Step - varchar(1000)
							'EorEmployeeW4SUI_Access', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user;
                                    SELECT
                                        @Is_Valid AS isValid;
                                    RETURN;
                                END;
                            SELECT
                                    @Is_Valid = 0
                            FROM
                                    #olddata           o
                                JOIN
                                    #newdata           n
                                        ON o.eorEmployeeId         = n.eorEmployeeId
                                JOIN
                                    #userrolsecurables usrsec
                                        ON usrsec.Security_User_Id = n.updateUser
                            WHERE
                                    o.isPaperlessW2OptIn != n.isPaperlessW2OptIn
                                    AND NOT EXISTS
                                (
                                    SELECT
                                        1
                                    FROM
                                        #userrolsecurables
                                    WHERE
                                        Securable_Name IN (
                                                              'EorEmployeePaperlessW2OptIn_RW'
                                                          )
                                );
                            IF @Is_Valid = 0
                                BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'EOR_TAB', -- Step - varchar(1000)
							'EorEmployeePaperlessW2OptIn_RW', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user;
                                    SELECT
                                        @Is_Valid AS isValid;
                                    RETURN;
                                END;
                        END;
                END;
            END;
        IF (@P_Tab = 'sw4')
            BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'sw4', -- Step - varchar(1000)
							'sw4', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user
						WHERE @Is_Valid=0;
                SELECT
                    @Is_Valid AS vaild;
                RETURN;
            END;
        IF (@P_Tab = 'GRNT')
            SELECT
                @Is_Valid = 0
            WHERE
                NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #userrolsecurables
                    WHERE
                        Securable_Name = 'EorEmployeeGarnishment_RW'
                );
        IF @Is_Valid = 0
            BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'GRNT', -- Step - varchar(1000)
							'EorEmployeeGarnishment_RW', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user
                SELECT
                    0 AS isValid;
                RETURN;
            END;
        IF (@P_Tab = 'TF')
            SELECT
                @Is_Valid = 0
            WHERE
                NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #userrolsecurables
                    WHERE
                        Securable_Name = 'EorEmployeeMinorTrustFund_RW'
                );
        IF @Is_Valid = 0
            BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'TF', -- Step - varchar(1000)
							'EorEmployeeMinorTrustFund_RW', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user
                SELECT
                    0 AS isValid;
                RETURN;
            END;
        IF (@P_Tab = 'DED')
            SELECT
                @Is_Valid = 0
            WHERE
                NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #userrolsecurables
                    WHERE
                        Securable_Name = 'EorEmployeeDeduction_RW'
                );
        IF @Is_Valid = 0
            BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'DED', -- Step - varchar(1000)
							'EorEmployeeDeduction_RW', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user
                SELECT
                    @Is_Valid AS isValid;
                RETURN;
            END;
        IF (@P_Tab = 'DD')
            SELECT
                @Is_Valid = 0
            WHERE
                NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #userrolsecurables
                    WHERE
                        (Securable_Name = 'EorEmployeePayment_RW' OR Securable_Name = 'EorEmployeePayment_RWOWNER')
                );
        IF @Is_Valid = 0
            BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'DD', -- Step - varchar(1000)
							'EorEmployeePayment_RW or EorEmployeePayment_RWOWNER', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user
                SELECT
                    @Is_Valid AS isValid;
                RETURN;
            END;
        IF (@P_Tab = 'note')
            BEGIN
                SELECT
                    @Is_Valid AS vaild;
                RETURN;
            END;
        IF @Is_Valid = 0
            BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'note', -- Step - varchar(1000)
							'note', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user
                SELECT
                    @Is_Valid AS isValid;
                RETURN;
            END;
        IF (@P_Tab = 'EMRCNT')
            BEGIN
					INSERT INTO CapsPay.API_Log
						(
							Method_Name,
							Step,
							Msg,
							Created_On,
							Created_By
						)
						Select  'usp_validate_user_access_for_eor_employee', -- Method_Name - varchar(1000)
							'EMRCNT', -- Step - varchar(1000)
							'EMRCNT', -- Msg - varchar(max)
							GETDATE(), -- Created_On - datetime
							updateUser  -- Created_By - int
						FROM #user
						WHERE @Is_Valid=0;
                SELECT
                    @Is_Valid AS vaild;
                RETURN;
            END;
        SELECT
            @Is_Valid AS isvalid;
    END;

