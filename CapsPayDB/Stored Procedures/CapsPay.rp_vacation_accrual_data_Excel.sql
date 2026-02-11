
SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;

GO  

CREATE PROCEDURE [CapsPay].[rp_vacation_accrual_data_Excel]
    @P_Client_Ids VARCHAR(MAX), -- Customer or Client Number     
    @P_Ssn_From   VARCHAR(50),  -- SSN
    @P_Ssn_To     VARCHAR(50),  -- SSN,
    @P_Show_SSN   BIT,
    @P_Rpt_Fmt    VARCHAR(10),
    @P_User_Id    INT,          -- USER ID 	
    @P_Eor_Id     SMALLINT      -- peor
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @Sql NVARCHAR(MAX);
        DECLARE @Field_Delimiter VARCHAR(2) = ',';

        DROP TABLE IF EXISTS #tmp_client_id;
        CREATE TABLE #tmp_client_id
            (
                client_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;




        DROP TABLE IF EXISTS #tresult;
        CREATE TABLE #tresult
            (
                id                     INT IDENTITY,
                eorEmployeeId          VARCHAR(100),
                clientId               VARCHAR(100),
                clientName             VARCHAR(100),
                customerNumber         VARCHAR(100),
                ssn                    VARCHAR(100),
                lastName               VARCHAR(100),
                firstName              VARCHAR(100),
                employeeType           VARCHAR(100),
                hireDate               VARCHAR(100),
                totalHours             VARCHAR(100),
                vacationAccrued        VARCHAR(100),
                vacationTaken          VARCHAR(100),
                TotalVacationAvailable VARCHAR(100),
                isEligible             VARCHAR(100)
            );

        DROP TABLE IF EXISTS #Vacation_Detail;
        SELECT  DISTINCT 
                ee.Eor_Employee_Id,
                cl.Client_Id,
                cl.Client_Name,
                cl.Am_Customer_Num,
                em.SSN,
                em.Last_Name,
                em.First_Name,
                emptype.Employee_Type,
                vacemp.Hire_Date,
                vacdata.Cap_Hours,
                vacdata.Is_Eligible,
                vacemp.Is_Per_Pay_Period,
                CAST(0.00 AS DECIMAL(18,2)) AS Pay_Sheet_Hours,
                CAST(0.00 AS DECIMAL(18,2)) AS Pay_Sheet_Accrued,
                CAST(0.00 AS DECIMAL(18,2)) AS Pay_Sheet_Taken,
				ps.Pay_Sheet_Id,
				CAST(0.00 AS decimal(18,2)) AS Vacation_Balance,
			    vacdata.Vacation_Accrual_Processed_Data_Void_From_Id ,
				vacdata.Vacation_Accrual_Processed_Data_Id,
				tcha.Adjustment_Type
        INTO    #Vacation_Detail
        FROM
                CapsPay.Vacation_Accrual_Employee     AS vacemp WITH (NOLOCK)
            INNER JOIN
                CapsPay.Vacation_Accrual_Process_Data AS vacdata WITH (NOLOCK)
                    ON vacdata.Vacation_Accrual_Employee_Id = vacemp.Vacation_Accrual_Employee_Id
                       AND vacemp.Is_Deleted = 0
                       AND vacdata.Is_Deleted = 0
                       AND vacdata.Vacation_Accrual_Processed_Data_Id =
                           (
                               SELECT
                                   MAX(p2.Vacation_Accrual_Processed_Data_Id)
                               FROM
                                   CapsPay.Vacation_Accrual_Process_Data p2
                               WHERE
                                   p2.Vacation_Accrual_Processed_Data_Id = vacdata.Vacation_Accrual_Processed_Data_Id
                                   AND p2.Is_Deleted = 0
                           )

            INNER JOIN
                CapsPay.Vacation_Accrual              AS vac
                    ON vac.Client_Id = vacemp.Client_Id
                       AND vac.Is_Deleted = 0
                       AND vac.Is_Active = 1
            INNER JOIN
                CapsPay.Ps_Pay_Sheet                  AS ps
                    ON ps.Pay_Sheet_Id = vacdata.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Client                     AS cl
                    ON cl.Client_Id = vacemp.Client_Id
                       AND cl.Is_Deleted = 0
            INNER JOIN
                CapsPay.Eo_Eor_Employee               AS ee
                    ON ee.Eor_Employee_Id = vacemp.Eor_Employee_Id
                       AND ee.Is_Deleted = 0
            INNER JOIN
                CapsPay.Aa_Employee_Type              AS emptype
                    ON emptype.Employee_Type_Id = ee.Employee_Type_Id
                       AND emptype.Is_Deleted = 0
            INNER JOIN
                CapsPay.Eo_Eor_Employee_Master        AS em
                    ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
                       AND em.Is_Deleted = 0
			JOIN CapsPay.Tc_Timecard_Header tch
					ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
						AND tch.Is_Deleted = 0
			LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha 
					ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id 
						AND tcha.Is_Deleted=0
			LEFT JOIN CapsPay.Tc_Timecard_Header tcho 
					ON tcho.Timecard_Header_Id=tch.Timecard_Header_Adjusted_From_Id
						AND tcho.Is_Deleted=0
        WHERE
                vacemp.Is_Exclude_From_Calculation = 0
                AND ee.Eor_Id = @P_Eor_Id
                AND
                    (
                        @P_Client_Ids IS NULL
                        OR cl.Client_Id IN
                               (
                                   SELECT
                                       client_id
                                   FROM
                                       #tmp_client_id
                               )
                    )
                AND
                    (
                        @P_Ssn_From IS NULL
                        OR
                            (
                                em.SSN >= @P_Ssn_From
                                AND em.SSN <= @P_Ssn_To
                            )
                    );

        DROP TABLE IF EXISTS #Vacation_Summary;
        SELECT DISTINCT
             Eor_Employee_Id,
             Client_Id
        INTO #Vacation_Summary
        FROM
             #Vacation_Detail;

		UPDATE vacd1
		SET vacd1.Vacation_Balance  = CAST(pps.vacation_Balance AS DECIMAL(18,2)),
			vacd1.Pay_Sheet_Accrued = CAST(pps.vacation_Accrued AS DECIMAL(18,2)),
			vacd1.Pay_Sheet_Taken   = CAST(pps.vacation_taken AS DECIMAL(18,2)),
			vacd1.Pay_Sheet_Hours   = CAST(pps.Vacation_Qualified_Hours AS DECIMAL(18,2))
		FROM 
			CapsPay.Ps_Pay_Sheet AS pps
		INNER JOIN 
			( SELECT Eor_Employee_Id,Client_Id,MAX(Pay_Sheet_Id)  AS 'Pay_Sheet_Id'
					 FROM #Vacation_Detail vac1
					 WHERE NOT EXISTS (
									SELECT 1
									FROM CapsPay.#Vacation_Detail vac2
									WHERE vac2.Vacation_Accrual_Processed_Data_Void_From_Id = vac1.Vacation_Accrual_Processed_Data_Id
									   )
					 AND vac1.Vacation_Accrual_Processed_Data_Void_From_Id IS NULL
					 GROUP BY Eor_Employee_Id,Client_Id) vacd
				ON pps.Pay_Sheet_Id =vacd.Pay_Sheet_Id
		INNER JOIN 
			#Vacation_Detail vacd1
				ON vacd1.Eor_Employee_Id = vacd.Eor_Employee_Id
					AND vacd1.Client_Id = vacd.Client_Id
		WHERE pps.Is_Deleted = 0
		AND vacd1.Adjustment_Type = 'CUSTOMER_VOID';

		UPDATE vacd1
		SET vacd1.Vacation_Balance  = CAST(pps.vacation_Balance AS DECIMAL(18,2)),
			vacd1.Pay_Sheet_Accrued = CAST(pps.vacation_Accrued AS DECIMAL(18,2)),
			vacd1.Pay_Sheet_Taken   = CAST(pps.vacation_taken AS DECIMAL(18,2)),
			vacd1.Pay_Sheet_Hours   = CAST(pps.Vacation_Qualified_Hours AS DECIMAL(18,2))
		FROM CapsPay.Ps_Pay_Sheet AS pps
		INNER JOIN ( SELECT Eor_Employee_Id,Client_Id,MAX(Pay_Sheet_Id)  AS 'Pay_Sheet_Id'
					 FROM #Vacation_Detail GROUP BY Eor_Employee_Id,Client_Id) vacd
		ON pps.Pay_Sheet_Id =vacd.Pay_Sheet_Id
		INNER JOIN #Vacation_Detail vacd1
		ON vacd1.Eor_Employee_Id = vacd.Eor_Employee_Id
		AND vacd1.Client_Id = vacd.Client_Id
		WHERE pps.is_deleted = 0
		AND vacd1.Adjustment_Type != 'CUSTOMER_VOID'

        UPDATE vacd1
		SET vacd1.Vacation_Balance  = CAST(pps.vacation_Balance AS DECIMAL(18,2)),
			vacd1.Pay_Sheet_Accrued = CAST(pps.vacation_Accrued AS DECIMAL(18,2)),
			vacd1.Pay_Sheet_Taken   = CAST(pps.vacation_taken AS DECIMAL(18,2)),
			vacd1.Pay_Sheet_Hours   = CAST(pps.Vacation_Qualified_Hours AS DECIMAL(18,2))
		FROM CapsPay.Ps_Pay_Sheet AS pps
		INNER JOIN ( SELECT Eor_Employee_Id,Client_Id,MAX(Pay_Sheet_Id)  AS 'Pay_Sheet_Id'
					 FROM #Vacation_Detail GROUP BY Eor_Employee_Id,Client_Id) vacd
		ON pps.Pay_Sheet_Id =vacd.Pay_Sheet_Id
		INNER JOIN #Vacation_Detail vacd1
		ON vacd1.Eor_Employee_Id = vacd.Eor_Employee_Id
		AND vacd1.Client_Id = vacd.Client_Id
		WHERE pps.is_deleted = 0
		AND vacd1.Adjustment_Type IS NULL

        INSERT INTO #tresult
                    SELECT
                        'eorEmployeeId',
                        'clientId',
                        'clientName',
                        'customerNumber',
                        'ssn',
                        'lastName',
                        'firstName',
                        'employeeType',
                        'hireDate',
                        'totalHours',
                        'vacationAccrued',
                        'vacationTaken',
                        'TotalVacationAvailable',
                        'isEligible';

        IF EXISTS
            (
				SELECT
						'1'
				FROM
						#Vacation_Summary t
					JOIN
						#Vacation_Detail  vac
							ON vac.Client_Id = t.Client_Id
							   AND vac.Eor_Employee_Id = t.Eor_Employee_Id
				WHERE
						vac.Pay_Sheet_Accrued > 0.00
            )
            BEGIN
                INSERT INTO #tresult
                    (
                        eorEmployeeId,
                        clientId,
                        clientName,
                        customerNumber,
                        ssn,
                        lastName,
                        firstName,
                        employeeType,
                        hireDate,
                        totalHours,
                        vacationAccrued,
                        vacationTaken,
                        TotalVacationAvailable,
                        isEligible
                    )
                            SELECT  DISTINCT
                                    t.Eor_Employee_Id,
                                    t.Client_Id,
                                    vac.Client_Name,
                                    vac.Am_Customer_Num,
                                    CASE
                                        WHEN ISNULL(@P_Show_SSN, 0) = 0
                                            THEN
                                            'xxx-xx-' + RIGHT(vac.SSN, 4)
                                        ELSE
                                            vac.SSN
                                    END,
                                    vac.Last_Name,
                                    vac.First_Name,
                                    vac.Employee_Type,
                                    vac.Hire_Date,
                                    CONVERT(DECIMAL(18, 2), vac.Pay_Sheet_Hours),
									CONVERT(DECIMAL(18, 2),vac.Pay_Sheet_Accrued),
                                    CONVERT(DECIMAL(18, 2),vac.Pay_Sheet_Taken),                      
									CONVERT(DECIMAL(18, 2),vac.vacation_Balance),
                                    CASE
                                        WHEN vac.Is_Eligible = 0
                                            THEN
                                            'N'
                                        ELSE
                                            'Y'
                                    END
                            FROM
                                    #Vacation_Summary t
                                JOIN
                                    #Vacation_Detail  vac
                                        ON vac.Client_Id = t.Client_Id
                                           AND vac.Eor_Employee_Id = t.Eor_Employee_Id
							WHERE vac.Pay_Sheet_Accrued >0.00;
            END;
		ELSE 
		  BEGIN
					INSERT INTO #tresult
                    (
                        eorEmployeeId,
                        clientId,
                        clientName,
                        customerNumber,
                        ssn,
                        lastName,
                        firstName,
                        employeeType,
                        hireDate,
                        totalHours,
                        vacationAccrued,
                        vacationTaken,
                        TotalVacationAvailable,
                        isEligible
                    )
				SELECT  DISTINCT
						emp.Eor_Employee_Id																			AS eorEmployeeId,
						vaccemp.Client_Id																			AS clientId,
						''																							AS clientName,
						''																							AS customerNumber,
						CASE
							WHEN ISNULL(@P_Show_SSN, 0) = 0
								THEN
								'xxx-xx-' + CONVERT(VARCHAR(4), RIGHT(SSN, 4))
							ELSE
								SSN
						END																							AS ssn,
						empmst.Last_Name																			AS lastName,
						empmst.First_Name																			AS firstName,
						emptype.Employee_Type																		AS employeeType,
						vaccemp.Hire_Date																			AS hireDate,
						0.00																						AS workedHours,
						CONVERT(DECIMAL(18, 2),Vacation_Accrued)													AS vacationAccrued,
						0.00																						AS vacationTaken,
						CONVERT(DECIMAL(18, 2),Vacation_Accrued)													AS TotalVacctionAvailable,
						CASE
							WHEN vaccemp.Is_Eligible = 0
								THEN
								'N'
							ELSE
								'Y'
						END																							AS isEligible
            FROM
				CapsPay.Vacation_Accrual_Employee AS vaccemp
			INNER JOIN
				CapsPay.Eo_Eor_Employee           AS emp
					ON emp.Eor_Employee_Id = vaccemp.Eor_Employee_Id
					   AND vaccemp.Is_Deleted = 0
					   AND emp.Is_Deleted = 0
			INNER JOIN
				CapsPay.Aa_Employee_Type          AS emptype
					ON emptype.Employee_Type_Id = emp.Employee_Type_Id
					   AND emptype.Is_Deleted = 0
			INNER JOIN
				CapsPay.Eo_Eor_Employee_Master    AS empmst
					ON empmst.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
					   AND empmst.Is_Deleted = 0
			INNER JOIN 
				CapsPay.Vacation_Accrual_Process_Data AS vaccp
					ON vaccp.Vacation_Accrual_Employee_Id = vaccemp.Vacation_Accrual_Employee_Id
						AND vaccp.Is_Deleted = 0
			WHERE
				emp.Eor_Id = @P_Eor_Id
				AND
					(
						@P_Client_Ids IS NULL
						OR vaccemp.Client_Id IN
							   (
								   SELECT
									   client_id
								   FROM
									   #tmp_client_id
							   )
					)
				AND
					(
						@P_Ssn_From IS NULL
						OR
							(
								empmst.SSN >= @P_Ssn_From
								AND empmst.SSN <= @P_Ssn_To
							)
					);
		  END 


        SELECT 
            CONCAT(
                      eorEmployeeId, @Field_Delimiter, clientId, @Field_Delimiter, customerNumber, @Field_Delimiter,
                      ssn, @Field_Delimiter, lastName, @Field_Delimiter, firstName, @Field_Delimiter, employeeType,
                      @Field_Delimiter, hireDate, @Field_Delimiter, totalHours, @Field_Delimiter, vacationAccrued,
                      @Field_Delimiter, vacationTaken, @Field_Delimiter, TotalVacationAvailable, @Field_Delimiter,
                      isEligible, @Field_Delimiter, REPLACE(clientName, ',', ' ')
                  )
        FROM
            #tresult
        ORDER BY
            id;
    END;
GO
