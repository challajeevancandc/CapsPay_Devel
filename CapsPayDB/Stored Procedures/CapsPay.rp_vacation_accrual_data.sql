SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[rp_vacation_accrual_data]
    @P_Client_Ids                VARCHAR(MAX),  -- Customer or Client Number
    @P_Ssn_From                  VARCHAR(50),   -- SSN
    @P_Ssn_To                    VARCHAR(50),   -- SSN,
    @P_Show_SSN                  BIT,
    @P_Eor_Id                    SMALLINT       -- peor
AS
   BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @Sql NVARCHAR(MAX);

        CREATE TABLE #tmp_client_id
            (
                client_id INT
            );

        SET @Sql = N'INSERT INTO #tmp_client_id Select ' + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ');

        EXEC sp_executesql
            @Sql;

		-- Step 1: Retrieve and store vacation details in a temporary table
		SELECT
				vae.Eor_Employee_Id,
				vae.Client_Id,
				vae.Hire_Date,
				vapd.Pay_Sheet_Hours,
				vapd.Pay_Sheet_Accrued,
				vapd.Pay_Sheet_Taken,
				vapd.Cap_Hours,
				vapd.Is_Eligible
		INTO    #Vacation_Details
		FROM
				CapsPay.Vacation_Accrual_Employee     AS vae WITH (NOLOCK)
			INNER JOIN
				CapsPay.Vacation_Accrual_Process_Data AS vapd WITH (NOLOCK)
					ON vapd.Vacation_Accrual_Employee_Id = vae.Vacation_Accrual_Employee_Id
					   AND vae.Is_Deleted = 0
					   AND vapd.Is_Deleted = 0
			INNER JOIN
				CapsPay.Vacation_Accrual              AS vac
					ON vac.Client_Id = vae.Client_Id
					   AND vac.Is_Deleted = 0
					   AND vac.Is_Active = 1
			INNER JOIN
				CapsPay.Cl_Client                     AS cl
					ON cl.Client_Id = vae.Client_Id
					   AND cl.Is_Deleted = 0
			INNER JOIN
				CapsPay.Eo_Eor_Employee               AS ee
					ON ee.Eor_Employee_Id = vae.Eor_Employee_Id
					   AND ee.Is_Deleted = 0
			INNER JOIN
				CapsPay.Aa_Employee_Type              AS emptype
					ON emptype.Employee_Type_Id = ee.Employee_Type_Id
					   AND emptype.Is_Deleted = 0
			INNER JOIN
				CapsPay.Eo_Eor_Employee_Master        AS em
					ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
					   AND em.Is_Deleted = 0
		WHERE
				vae.Is_Exclude_From_Calculation = 0
				AND vae.Is_Active = 1
				AND vapd.Is_Eligible = 0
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

		-- Step 2: Summarize vacation details into a second temporary table
		SELECT
			 Eor_Employee_Id,
			 Client_Id,
			 Hire_Date,
			 Cap_Hours,
			 Is_Eligible,
			 SUM(Pay_Sheet_Hours)   AS Worked_Hours,
			 SUM(Pay_Sheet_Accrued) AS Vacation_Accrued,
			 SUM(Pay_Sheet_Taken)   AS Vacation_Taken
		INTO #Vacation_Summary
		FROM
			 #Vacation_Details AS vd
		GROUP BY
			 Eor_Employee_Id,
			 Client_Id,
			 Hire_Date,
			 Cap_Hours,
			 Is_Eligible;

		-- Step 3: Final selection and formatting of vacation details
		SELECT
				ee.Eor_Employee_Id                                                                           AS eorEmployeeId,
				cl.Client_Id                                                                                 AS clientId,
				cl.Client_Name                                                                               AS clientName,
				cl.Am_Customer_Num                                                                           AS customerNumber,
				CASE
					WHEN ISNULL(@P_Show_SSN, 0) = 0
						THEN
						'xxx-xx-' + CONVERT(VARCHAR(4), RIGHT(em.SSN, 4))
					ELSE
						em.SSN
				END                                                                                          AS ssn,
				em.Last_Name                                                                                 AS lastName,
				em.First_Name                                                                                AS firstName,
				emptype.Employee_Type                                                                        AS employeeType,
				vd.Hire_Date                                                                                 AS hireDate,
				CONVERT(DECIMAL(18, 2), vd.Worked_Hours)                                                     AS workedHours,
				CONVERT(   DECIMAL(18, 2), CASE
											   WHEN vd.Vacation_Accrued - vd.Vacation_Taken > vd.Cap_Hours
												   THEN
												   vd.Cap_Hours
											   ELSE
												   vd.Vacation_Accrued
										   END
					   )                                                                                     AS vacationAccrued,
				CONVERT(DECIMAL(18, 2), vd.Vacation_Taken)                                                   AS vacationTaken,
				CONVERT(DECIMAL(18, 2), ISNULL(vd.Vacation_Accrued, 0.00) - ISNULL(vd.Vacation_Taken, 0.00)) AS TotalVacctionAvailable,
				CASE
					WHEN vd.Is_Eligible = 0
						THEN
						'N'
					ELSE
						'Y'
				END                                                                                          AS isEligible
		FROM
				#Vacation_Summary              AS vd
			INNER JOIN
				CapsPay.Vacation_Accrual       AS vac
					ON vac.Client_Id = vd.Client_Id
					   AND vac.Is_Deleted = 0
					   AND vac.Is_Active = 1
			INNER JOIN
				CapsPay.Cl_Client              AS cl
					ON cl.Client_Id = vd.Client_Id
					   AND cl.Is_Deleted = 0
			INNER JOIN
				CapsPay.Eo_Eor_Employee        AS ee
					ON ee.Eor_Employee_Id = vd.Eor_Employee_Id
					   AND ee.Is_Deleted = 0
			INNER JOIN
				CapsPay.Aa_Employee_Type       AS emptype
					ON emptype.Employee_Type_Id = ee.Employee_Type_Id
					   AND emptype.Is_Deleted = 0
			INNER JOIN
				CapsPay.Eo_Eor_Employee_Master AS em
					ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
					   AND em.Is_Deleted = 0
		WHERE
				ee.Eor_Id = @P_Eor_Id
				

        DROP TABLE IF EXISTS #tmp_client_id;
      
    END;





