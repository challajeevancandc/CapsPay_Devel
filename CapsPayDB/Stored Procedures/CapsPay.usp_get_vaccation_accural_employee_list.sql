SET ANSI_NULLS ON 
GO 
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE CapsPay.usp_get_vaccation_accural_employee_list 
    @P_Client_Id       BIGINT,
    @P_Eor_Employee_Id BIGINT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN
				DROP TABLE IF EXISTS #Vacation_Accrual_Detail
				SELECT  
                        vacemp.Eor_Employee_Id													AS eorEmployeeId,
                        CONCAT('XXX-XX-', RIGHT(empm.SSN, 4))									AS last4ssn,
                        empm.First_Name															AS firstName,
                        empm.Last_Name															AS lastName,
                        emptype.Employee_Type													AS employeeType,
                        vacemp.Hire_Date														AS hireDate,
                        IIF(ISNULL(vacdata.Is_Eligible,vacemp.Is_Eligible) = 1, 'Y', 'N')		AS Eligible,
						IIF(vacemp.Is_Exclude_From_Calculation=1,'Y', 'N')						AS isExcludeFromCalculation,
						IIF(vacemp.Is_Front_Loaded=1,'Y','N')									AS isFrontLoaded,
						ISNULL(vacemp.Front_Load_Hours,0)										AS frontLoadHours,
						vacemp.Is_Per_Pay_Period                   								AS isPerPayPeriod,
						ISNULL(vacemp.Flat_Units,0.00)											AS flatUnits,
						vacdata.Cap_Hours														AS Cap_Hours,
						convert(decimal(18,2),ISNULL(ps.Vacation_Qualified_Hours,0.00)  )		AS workedHours,
                        convert(decimal(18,2),ISNULL(ps.Vacation_Accrued,0.00) )				AS vacationAccrued,
                        convert(decimal(18,2),ISNULL(ps.Vacation_Taken,0.00) )					AS vacationTaken,
                        convert(decimal(18,2),(0.00))											AS vacationAvailable
						INTO #Vacation_Accrual_Detail
                FROM 
                        CapsPay.Vacation_Accrual_Employee vacemp
				   LEFT JOIN
						CapsPay.Vacation_Accrual_Process_Data AS vacdata WITH (NOLOCK)
							ON vacdata.Vacation_Accrual_Employee_Id = vacemp.Vacation_Accrual_Employee_Id
								AND vacemp.Is_Deleted = 0
								AND vacdata.Is_Deleted = 0
                   LEFT JOIN
                        CapsPay.Ps_Pay_Sheet              ps
                            ON ps.Pay_Sheet_Id             = vacdata.Pay_Sheet_Id
							AND ps.Is_Deleted			   = 0
                   LEFT JOIN
                        CapsPay.Vacation_Accrual          vac
                            ON vac.Client_Id               = vacemp.Client_Id
                               AND  vac.Is_Deleted         = 0
                    JOIN
                        CapsPay.Eo_Eor_Employee           emp
                            ON emp.Eor_Employee_Id         = vacemp.Eor_Employee_Id
                               AND  emp.Is_Deleted         = 0
                    JOIN
                        CapsPay.Eo_Eor_Employee_Master    empm
                            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                               AND  empm.Is_Deleted        = 0
                    JOIN
                        CapsPay.Aa_Employee_Type          emptype
                            ON emptype.Employee_Type_Id    = emp.Employee_Type_Id
                               AND  emptype.Is_Deleted     = 0
                WHERE
                        vacemp.Client_Id = @P_Client_Id
						AND vacemp.Is_Deleted=0

				DROP TABLE IF EXISTS #Vacation_Summary
				SELECT		
					 eorEmployeeId,
					 last4ssn,
					 firstName,
					 lastName,
					 employeeType,
					 hireDate,
					 Eligible,
					 isExcludeFromCalculation,
					 isFrontLoaded,
					 frontLoadHours,
					 isPerPayPeriod,
					 flatUnits,
					 Cap_Hours,
					 convert(decimal(18,2),SUM(ISNULL(workedHours,0.00)))		AS workedHours,
					 convert(decimal(18,2),SUM(ISNULL(vacationAccrued,0.00)))	AS vacationAccrued,
					 convert(decimal(18,2),SUM(ISNULL(vacationTaken,0.00)))		AS vacationTaken
				INTO #Vacation_Summary
				FROM
					 #Vacation_Accrual_Detail
				GROUP BY
					eorEmployeeId,
					last4ssn,
					firstName,
					lastName,
					employeeType,
					hireDate,
					Eligible,
					isExcludeFromCalculation,
					isFrontLoaded,
					frontLoadHours,
					isPerPayPeriod,
					flatUnits,
					Cap_Hours

                SELECT
                        eorEmployeeId,
                        last4ssn,
                        firstName,
                        lastName,
                        employeeType,
                         hireDate,
                        convert(decimal(18,2),workedHours)										AS workedHours,
                        CONVERT(DECIMAL(18, 2), CONVERT(   DECIMAL(18, 2),
											CASE
											   WHEN vacationAccrued - vacationTaken > Cap_Hours AND Cap_Hours>0 AND isPerPayPeriod=0
												   THEN
												   Cap_Hours
											   ELSE
												   vacationAccrued
										   END ))												AS vacationAccrued,
                        convert(decimal(18,2),vacationTaken)									AS vacationTaken,
                        CONVERT(DECIMAL(18, 2), CONVERT(   DECIMAL(18, 2),
											CASE
											   WHEN vacationAccrued - vacationTaken > Cap_Hours AND Cap_Hours>0 AND Is_Per_Pay_Period=0
												   THEN
												   Cap_Hours
											   ELSE
												   vacationAccrued
										   END - ISNULL(vacationTaken, 0.00))) 				   AS vacationAvailable,
                        Eligible,
						isExcludeFromCalculation,
						isFrontLoaded,
						frontLoadHours,
						isPerPayPeriod,
						flatUnits
                FROM 
                        #Vacation_Summary
            END;



			
   