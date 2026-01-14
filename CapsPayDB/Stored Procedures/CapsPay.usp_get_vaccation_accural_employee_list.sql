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
				SELECT  DISTINCT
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
						CASE WHEN vacdata.Cap_Hours > 0 AND vacemp.Is_Per_Pay_Period = 1 
								THEN 0 ELSE vacdata.Cap_Hours END								AS Cap_Hours,
						convert(decimal(18,2),ISNULL(ps.Vacation_Qualified_Hours,0.00)  )		AS workedHours,
                        convert(decimal(18,2),ISNULL(ps.Vacation_Accrued,0.00) )				AS vacationAccrued,
                        convert(decimal(18,2),ISNULL(ps.Vacation_Taken,0.00) )					AS vacationTaken,
                        convert(decimal(18,2),(0.00))											AS vacationAvailable,
						ps.Pay_Sheet_Id															AS Pay_Sheet_Id,
						vac.Client_Id															AS Client_Id,
						CONVERT(DECIMAL(18,2),(0.00))											AS Vacation_Balance
						INTO #Vacation_Accrual_Detail
                FROM 
                        CapsPay.Vacation_Accrual_Employee vacemp
				   LEFT JOIN
						CapsPay.Vacation_Accrual_Process_Data AS vacdata WITH (NOLOCK)
							ON vacdata.Vacation_Accrual_Employee_Id = vacemp.Vacation_Accrual_Employee_Id
								AND vacemp.Is_Deleted = 0
								AND vacdata.Is_Deleted = 0
				   				AND NOT EXISTS (
									SELECT 1
									FROM CapsPay.Vacation_Accrual_Process_Data v
										WHERE v.Vacation_Accrual_Processed_Data_Void_From_Id = vacdata.Vacation_Accrual_Processed_Data_Id
						  						)
				   				AND vacdata.Vacation_Accrual_Processed_Data_Void_From_Id IS null
                   LEFT JOIN
                        CapsPay.Ps_Pay_Sheet              ps
                            ON ps.Pay_Sheet_Id             = vacdata.Pay_Sheet_Id
							AND ps.Is_Deleted			   = 0
                   LEFT JOIN
                        CapsPay.Vacation_Accrual          vac
                            ON vac.Client_Id               = vacemp.Client_Id
                               AND  vac.Is_Deleted         = 0
                   INNER JOIN
                        CapsPay.Eo_Eor_Employee           emp
                            ON emp.Eor_Employee_Id         = vacemp.Eor_Employee_Id
                               AND  emp.Is_Deleted         = 0
                    INNER JOIN
                        CapsPay.Eo_Eor_Employee_Master    empm
                            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                               AND  empm.Is_Deleted        = 0
                    INNER JOIN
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
					 Client_Id,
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
					Cap_Hours,
					Client_Id

				UPDATE vacd1
				SET vacd1.Vacation_Balance = CAST(pps.vacation_Balance AS DECIMAL(18,2)),
				    vacd1.vacationAccrued  = CAST(pps.vacation_Accrued AS DECIMAL(18,2)),
					vacd1.vacationTaken    = CAST(pps.vacation_taken AS DECIMAL(18,2)),
					vacd1.workedHours      = CAST(pps.Vacation_Qualified_Hours AS DECIMAL(18,2))
				FROM 
					CapsPay.Ps_Pay_Sheet AS pps
				INNER JOIN 
					( SELECT eorEmployeeId,Client_Id,MAX(Pay_Sheet_Id)  AS 'Pay_Sheet_Id'
							FROM #Vacation_Accrual_Detail GROUP BY eorEmployeeId,Client_Id) vacd
						ON pps.Pay_Sheet_Id =vacd.Pay_Sheet_Id
				INNER JOIN 
					#Vacation_Accrual_Detail vacd1
						ON vacd1.eorEmployeeId = vacd.eorEmployeeId
						AND vacd1.Client_Id = vacd.Client_Id
				where pps.Is_Deleted = 0
		
                SELECT  DISTINCT 
                        vacs.eorEmployeeId,
                        vacs.last4ssn,
                        vacs.firstName,
                        vacs.lastName,
                        vacs.employeeType,
                        vacs.hireDate,
                        CONVERT(DECIMAL(18,2),vacd.workedHours)										AS workedHours,  						 
						 CASE WHEN CONVERT(DECIMAL(18,2),vacd.vacationAccrued 	) <> 0.00
						 			THEN CONVERT(DECIMAL(18,2),vacd.vacationAccrued 	)  
						 		WHEN CONVERT(DECIMAL(18,2),vacd.vacationAccrued 	)  = 0.00
								 		AND vaccemp.Vacation_Accrued > 0.00
						 			THEN vaccemp.Vacation_Accrued 
						 		ELSE cast (0.00  AS decimal(18,2)) END   							AS vacationAccrued,
                         CONVERT(DECIMAL(18,2),vacd.vacationTaken)									AS vacationTaken,
						 CASE WHEN CONVERT(DECIMAL(18,2),vacd.Vacation_Balance)  <> 0.00
						 			THEN CONVERT(DECIMAL(18,2),vacd.Vacation_Balance) 
						 		WHEN CONVERT(DECIMAL(18,2),vacd.Vacation_Balance)  = 0.00 
								 		AND vaccemp.Vacation_Accrued > 0.00
									 THEN vaccemp.Vacation_Accrued 
								 ELSE CAST (0.00  AS DECIMAL(18,2)) END  							AS vacationAvailable,
                        vacs.Eligible,
						vacs.isExcludeFromCalculation,
						vacs.isFrontLoaded,
						vacs.frontLoadHours,
						vacs.isPerPayPeriod,
						vacs.flatUnits
                FROM 
                        #Vacation_Summary vacs
				INNER JOIN 
						#Vacation_Accrual_Detail AS vacd
							ON vacd.eorEmployeeId = vacs.eorEmployeeId
							AND vacd.Client_Id		=	vacs.Client_Id
				LEFT JOIN 
						CapsPay.Vacation_Accrual_Employee AS vaccemp
							ON vaccemp.Client_Id = vacd.Client_Id
								AND vaccemp.Eor_Employee_Id	=	vacd.eorEmployeeId 
				
				

            END;



			
