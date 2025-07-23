SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_employee_search] (@P_Filter_Type VARCHAR(50),
                                                 @P_Filter_Id   VARCHAR(400),
                                                 @P_Eor_Id      TINYINT,
                                                 @P_Order_By    VARCHAR(100),
                                                 @P_Offset      INT,
                                                 @P_Pagelimit   INT,
												 @P_Is_Clone BIT,
												 @P_Client_Id INT)
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      IF OBJECT_ID('tempdb..#tmp_Eor_employee_master_id') IS NOT NULL
        DROP TABLE #tmp_eor_employee_master_id

BEGIN TRY
      DECLARE @Sql NVARCHAR(2000)
      DECLARE @Totsql NVARCHAR(2000)
      DECLARE @Sql_Where NVARCHAR(2000)
      DECLARE @Sql_Order_By NVARCHAR(2000)=CONCAT(' Order By ', @P_Order_By, ' OFFSET ', CONVERT(VARCHAR, @P_Offset), ' ROWS FETCH NEXT ', CONVERT(VARCHAR, @P_Pagelimit), ' ROWS ONLY')
      DECLARE @V_Last_Name VARCHAR(200)
      DECLARE @V_First_Name VARCHAR(200);

	  /*
	  
	  EXEC CapsPay.usp_employee_search
		@P_Filter_Type = 'clientEmployeeAlternateID', -- varchar(50)
		@P_Filter_Id = '7896',   -- varchar(400)
		@P_Eor_Id = 1,       -- tinyint
		@P_Order_By = '1',    -- varchar(100)
		@P_Offset = 0,       -- int
		@P_Pagelimit = 100,    -- int
		@P_Is_Clone = 0,   -- bit
		@P_client_Id = 8289
	  
	  */

	  SET @P_Is_Clone = ISNULL(@P_Is_Clone,0);

      CREATE TABLE #tmp_pre_results
        (
           eoremployeeid       INT,
           lastname            VARCHAR(200),
           firstname           VARCHAR(200),
           ssn                 VARCHAR(10),
           alternateemployeeid VARCHAR(10),
           employeetype        VARCHAR(15),
           [state]             VARCHAR(2),
           phone               VARCHAR(20),
           corporationname     VARCHAR(100),
           fulladdress         VARCHAR(200),
           eorloanoutcorpid    INT,
           employeetypeid      SMALLINT,
           totalcount          INT,
           detail_type         VARCHAR(15),
		   agentName VARCHAR(40),
	       agentAddress VARCHAR(300),
		   clientEmployeeAlternateID INT,
		   clientNumber VARCHAR(50),
		   fedId VARCHAR(11)
        );
      CREATE TABLE #tmp_results
        (
           eoremployeeid       INT,
           lastname            VARCHAR(200),
           firstname           VARCHAR(200),
           ssn                 VARCHAR(10),
           alternateemployeeid VARCHAR(50),
           employeetype        VARCHAR(15),
           [state]             VARCHAR(2),
           phone               VARCHAR(20),
           corporationname     VARCHAR(100),
           fulladdress         VARCHAR(200),
           eorloanoutcorpid    INT,
           employeetypeid      SMALLINT,
           totalcount          INT,
           detail_type         VARCHAR(15),
           id                  INT IDENTITY PRIMARY KEY,
		   agentName VARCHAR(40),
	       agentAddress VARCHAR(300),
		   clientEmployeeAlternateID INT,
		   clientNumber  VARCHAR(50),
		   fedId VARCHAR(11)
        )

		IF (@P_Filter_Id LIKE '%&%' OR 
		    @P_Filter_Id LIKE '%=%' OR
			@P_Filter_Id LIKE '%<%' OR
			@P_Filter_Id LIKE '%>%')
			BEGIN
					IF (@P_Is_Clone=0)
						BEGIN
						INSERT INTO #tmp_results
						    (
						        eoremployeeid,
						        lastname,
						        firstname,
						        ssn,
						        alternateemployeeid,
						        employeetype,
						        state,
						        phone,
						        corporationname,
						        fulladdress,
						        eorloanoutcorpid,
						        employeetypeid,
						        totalcount,
						        detail_type,
						        agentName,
						        agentAddress,
						        clientEmployeeAlternateID,
								clientNumber,
								fedId
						    )
						SELECT 0 AS Eor_Employee_Id,
							   '' AS last_name,
							   '' AS First_name,
							   '' AS SSN,
							   '' AS alternateEmployeeID,
							   '' AS Employee_Type,
							   '' AS state,
							   '' AS Phone,
							   '' AS Corp_Name,
							   '' AS fullAddress,
							   '' AS eorLoanOutCorpId,
							   '' AS employeeTypeId,
							   COUNT(*) AS c,
							   '02-Totals' AS detail_type,
							   '' AS agentName,
						       '' AS agentAddress,
							   '' AS clientEmployeeAlternateID,
							   '' AS clientNumber,
							   '' AS fedId
						FROM   #tmp_pre_results
						END
						RETURN;
			END

      IF @P_Filter_Type = 'EmployeeId'
        BEGIN
			IF(ISNUMERIC(@P_Filter_Id)=0)
			BEGIN
					IF (@P_Is_Clone=0)
						BEGIN
						INSERT INTO #tmp_results
						    (
						        eoremployeeid,
						        lastname,
						        firstname,
						        ssn,
						        alternateemployeeid,
						        employeetype,
						        state,
						        phone,
						        corporationname,
						        fulladdress,
						        eorloanoutcorpid,
						        employeetypeid,
						        totalcount,
						        detail_type,
						        agentName,
						        agentAddress,
						        clientEmployeeAlternateID,
								clientNumber,
								fedId
						    )
						SELECT 0 AS Eor_Employee_Id,
							   '' AS last_name,
							   '' AS First_name,
							   '' AS SSN,
							   '' AS alternateEmployeeID,
							   '' AS Employee_Type,
							   '' AS state,
							   '' AS Phone,
							   '' AS Corp_Name,
							   '' AS fullAddress,
							   '' AS eorLoanOutCorpId,
							   '' AS employeeTypeId,
							   COUNT(*) AS c,
							   '02-Totals' AS detail_type,
							   '' AS agentName,
							   '' AS agentAddress,
							   '' AS clientEmployeeAlternateID,
							   '' AS clientNumber,
							   '' AS fedId
						FROM   #tmp_pre_results
						END
						RETURN;
			END

			INSERT INTO #tmp_pre_results
			    (
			        eoremployeeid,
			        lastname,
			        firstname,
			        ssn,
			        alternateemployeeid,
			        employeetype,
			        state,
			        phone,
			        corporationname,
			        fulladdress,
			        eorloanoutcorpid,
			        employeetypeid,
			        totalcount,
			        detail_type,
			        agentName,
			        agentAddress,
			        clientEmployeeAlternateID,
					clientNumber,
					fedId
			    )
			SELECT DISTINCT
					emp.Eor_Employee_Id,
					emp_m.Last_Name,
					emp_m.First_Name,
					emp_m.SSN,
					emp_m.alternate_employee_id,
					CONCAT(emp_type.Employee_Type, IIF(emp.[Status] = 'A', '', CONCAT('(', emp.[Status], ')'))),
					eor_address.[State],
					ISNULL(emp_m.Phone1, emp_m.Phone2) AS Phone,
					eor_locorp.Corp_Name,
					CONCAT(
								COALESCE(eor_address.Addr_Line_1, ''),
								' ',
								COALESCE(eor_address.Addr_Line_2, ''),
								' ',
								COALESCE(eor_address.City, ''),
								' ',
								COALESCE(eor_address.[State], ''),
								' ',
								COALESCE(eor_address.Zip, '')
							) AS fullAddress,
					emp.Eor_Loan_Out_Corp_Id AS eorLoanOutCorpId,
					emp.Employee_Type_Id AS employeeTypeId,
					NULL AS totalcount,
					'01-details' AS detail_type,
					 ag.Agent_Name AS agentName,
					 CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							) AS agentAddress,
					eo_emp_cl.Client_Employee_Alternate_Id   AS   clientEmployeeAlternateID,
					cl.Am_Customer_Num AS clientNumber,
					eor_locorp.Fed_Id AS fedId
			FROM CapsPay.Eo_Eor_Employee_Master emp_m
				INNER JOIN CapsPay.Eo_Eor_Employee emp
					ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
						AND emp.Is_Deleted = 0
				INNER JOIN CapsPay.Aa_Employee_Type emp_type
					ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
						AND emp_type.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_locorp
					ON eor_locorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
						AND eor_locorp.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address eor_address
					ON eor_address.Eor_Employee_Id = emp.Eor_Employee_Id
						AND eor_address.Is_Latest = 1
						AND eor_address.Addr_Type = 'P'
						AND eor_address.Effective_Date < GETDATE()
						AND eor_address.Is_Deleted = 0
				LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
				LEFT JOIN CapsPay.cl_client cl
                     ON cl.client_id                        = eo_emp_cl.client_id
                       AND  cl.Is_Deleted                     = 0
                LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = emp.Agent_Id
				        AND ag.Is_Deleted=0 AND ag.Is_Active=1
			WHERE emp.Eor_Id = @P_Eor_Id
					AND emp.Eor_Employee_Id = @P_Filter_Id;
        END
      ELSE IF @P_Filter_Type = 'SSN'
        BEGIN
			IF(ISNUMERIC(@P_Filter_Id)=0 OR LEN(@P_Filter_Id)>10)
				BEGIN
					IF (@P_Is_Clone=0)
						BEGIN
						INSERT INTO #tmp_results
						    (
						        eoremployeeid,
						        lastname,
						        firstname,
						        ssn,
						        alternateemployeeid,
						        employeetype,
						        state,
						        phone,
						        corporationname,
						        fulladdress,
						        eorloanoutcorpid,
						        employeetypeid,
						        totalcount,
						        detail_type,
						        agentName,
						        agentAddress,
						        clientEmployeeAlternateID,
								clientNumber,
								fedId
						    )
						SELECT 0 AS Eor_Employee_Id,
							   '' AS last_name,
							   '' AS First_name,
							   '' AS SSN,
							   '' AS alternateEmployeeID,
							   '' AS Employee_Type,
							   '' AS state,
							   '' AS Phone,
							   '' AS Corp_Name,
							   '' AS fullAddress,
							   '' AS eorLoanOutCorpId,
							   '' AS employeeTypeId,
							   COUNT(*) AS c,
							   '02-Totals' AS detail_type,
							   '' AS agentName,
							  '' AS agentAddress,
							  '' AS clientEmployeeAlternateID,
							  '' AS clientNumber,
							  '' AS fedId
						FROM   #tmp_pre_results
						END
						RETURN;
				END

			INSERT INTO #tmp_pre_results
			    (
			        eoremployeeid,
			        lastname,
			        firstname,
			        ssn,
			        alternateemployeeid,
			        employeetype,
			        state,
			        phone,
			        corporationname,
			        fulladdress,
			        eorloanoutcorpid,
			        employeetypeid,
			        totalcount,
			        detail_type,
			        agentName,
			        agentAddress,
			        clientEmployeeAlternateID,
					clientNumber,
					fedId
			    )
			SELECT DISTINCT
				   emp.Eor_Employee_Id,
				   emp_m.Last_Name,
				   emp_m.First_Name,
				   emp_m.SSN,
				   emp_m.alternate_employee_id,
				   CONCAT(emp_type.Employee_Type, IIF(emp.[Status] = 'A', '', CONCAT('(', emp.[Status], ')'))),
				   eor_address.[State],
				   ISNULL(emp_m.Phone1, emp_m.Phone2) AS Phone,
				   eor_locorp.Corp_Name,
				   CONCAT(
							 COALESCE(eor_address.Addr_Line_1, ''),
							 ' ',
							 COALESCE(eor_address.Addr_Line_2, ''),
							 ' ',
							 COALESCE(eor_address.City, ''),
							 ' ',
							 COALESCE(eor_address.[State], ''),
							 ' ',
							 COALESCE(eor_address.Zip, '')
						 ) AS fullAddress,
				   emp.Eor_Loan_Out_Corp_Id AS eorLoanOutCorpId,
				   emp.Employee_Type_Id AS employeeTypeId,
				   NULL AS totalcount,
				   '01-details' AS detail_type,
					 ag.Agent_Name AS agentName,
					 CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							) AS agentAddress,
					eo_emp_cl.Client_Employee_Alternate_Id   AS   clientEmployeeAlternateID,
					cl.Am_Customer_Num AS clientNumber,
					eor_locorp.Fed_Id AS fedId
			FROM CapsPay.Eo_Eor_Employee_Master emp_m
				INNER JOIN CapsPay.Eo_Eor_Employee emp
					ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
					   AND emp.Is_Deleted = 0
				INNER JOIN CapsPay.Aa_Employee_Type emp_type
					ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
					   AND emp_type.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_locorp
					ON eor_locorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
					   AND eor_locorp.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address eor_address
					ON eor_address.Eor_Employee_Id = emp.Eor_Employee_Id
					   AND eor_address.Is_Latest = 1
					   AND eor_address.Addr_Type = 'P'
					   AND eor_address.Effective_Date < GETDATE()
					   AND eor_address.Is_Deleted = 0
				LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
				LEFT JOIN CapsPay.cl_client cl
                     ON cl.client_id                        =eo_emp_cl.client_id
                       AND  cl.Is_Deleted                     = 0
                LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = emp.Agent_Id
				        AND ag.Is_Deleted=0 AND ag.Is_Active=1  
			WHERE emp.Eor_Id = @P_Eor_Id
				  AND emp_m.SSN = @P_Filter_Id;

		IF NOT EXISTS(SELECT 1
                      FROM   #tmp_pre_results)
		BEGIN
			
			INSERT INTO #tmp_pre_results
			    (
			        eoremployeeid,
			        lastname,
			        firstname,
			        ssn,
			        alternateemployeeid,
			        employeetype,
			        state,
			        phone,
			        corporationname,
			        fulladdress,
			        eorloanoutcorpid,
			        employeetypeid,
			        totalcount,
			        detail_type,
			        agentName,
			        agentAddress,
			        clientEmployeeAlternateID,
					clientNumber,
					fedId
			    )
			SELECT DISTINCT
				   emp.Eor_Employee_Id,
				   emp_m.Last_Name,
				   emp_m.First_Name,
				   emp_m.SSN,
				   emp_m.alternate_employee_id,
				   CONCAT(emp_type.Employee_Type, IIF(emp.[Status] = 'A', '', CONCAT('(', emp.[Status], ')'))),
				   eor_address.[State],
				   ISNULL(emp_m.Phone1, emp_m.Phone2) AS Phone,
				   eor_locorp.Corp_Name,
				   CONCAT(
							 COALESCE(eor_address.Addr_Line_1, ''),
							 ' ',
							 COALESCE(eor_address.Addr_Line_2, ''),
							 ' ',
							 COALESCE(eor_address.City, ''),
							 ' ',
							 COALESCE(eor_address.[State], ''),
							 ' ',
							 COALESCE(eor_address.Zip, '')
						 ) AS fullAddress,
				   emp.Eor_Loan_Out_Corp_Id AS eorLoanOutCorpId,
				   emp.Employee_Type_Id AS employeeTypeId,
				   NULL AS totalcount,
				   '01-details' AS detail_type,
					 ag.Agent_Name AS agentName,
					 CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							) AS agentAddress,
					eo_emp_cl.Client_Employee_Alternate_Id  AS   clientEmployeeAlternateID,
					cl.Am_Customer_Num AS clientNumber,
					eor_locorp.Fed_Id AS fedId
			FROM CapsPay.Eo_Eor_Employee_Master emp_m
				INNER JOIN CapsPay.Eo_Eor_Employee emp
					ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
					   AND emp.Is_Deleted = 0
				INNER JOIN CapsPay.Aa_Employee_Type emp_type
					ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
					   AND emp_type.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_locorp
					ON eor_locorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
					   AND eor_locorp.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address eor_address
					ON eor_address.Eor_Employee_Id = emp.Eor_Employee_Id
					   AND eor_address.Is_Latest = 1
					   AND eor_address.Addr_Type = 'P'
					   AND eor_address.Effective_Date < GETDATE()
					   AND eor_address.Is_Deleted = 0
				LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
				LEFT JOIN CapsPay.cl_client cl
                     ON cl.client_id                        = eo_emp_cl.client_id
                       AND  cl.Is_Deleted                     = 0
                LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = emp.Agent_Id
				        AND ag.Is_Deleted=0 AND ag.Is_Active=1 
			WHERE emp.Eor_Id = @P_Eor_Id
                AND (IIF(SUBSTRING(emp_m.SSN, 1,1) =  SUBSTRING(@P_Filter_Id, 1, 1),1,0) +
				     IIF(SUBSTRING(emp_m.SSN, 2,1) =  SUBSTRING(@P_Filter_Id, 2, 1),1,0) +
					 IIF(SUBSTRING(emp_m.SSN, 3,1) =  SUBSTRING(@P_Filter_Id, 3, 1),1,0) +
					 IIF(SUBSTRING(emp_m.SSN, 4,1) =  SUBSTRING(@P_Filter_Id, 4, 1),1,0) +
					 IIF(SUBSTRING(emp_m.SSN, 5,1) =  SUBSTRING(@P_Filter_Id, 5, 1),1,0) +
					 IIF(SUBSTRING(emp_m.SSN, 6,1) =  SUBSTRING(@P_Filter_Id, 6, 1),1,0) +
					 IIF(SUBSTRING(emp_m.SSN, 7,1)=   SUBSTRING(@P_Filter_Id, 7, 1),1,0) +
					 IIF(SUBSTRING(emp_m.SSN, 8,1) =  SUBSTRING(@P_Filter_Id, 8, 1),1,0) +
					 IIF(SUBSTRING(emp_m.SSN, 9,1) =  SUBSTRING(@P_Filter_Id, 9, 1),1,0)) > 6
			END
        END
      ELSE IF @P_Filter_Type = 'ETCEmployeeID'
        BEGIN
			IF(LEN(@P_Filter_Id)>20)
				BEGIN
					IF (@P_Is_Clone=0)
						BEGIN
						INSERT INTO #tmp_results
						    (
						        eoremployeeid,
						        lastname,
						        firstname,
						        ssn,
						        alternateemployeeid,
						        employeetype,
						        state,
						        phone,
						        corporationname,
						        fulladdress,
						        eorloanoutcorpid,
						        employeetypeid,
						        totalcount,
						        detail_type,
						        agentName,
						        agentAddress,
						        clientEmployeeAlternateID,
								clientNumber,
								fedId
						    )
						SELECT 0 AS Eor_Employee_Id,
							   '' AS last_name,
							   '' AS First_name,
							   '' AS SSN,
							   '' AS alternateEmployeeID,
							   '' AS Employee_Type,
							   '' AS state,
							   '' AS Phone,
							   '' AS Corp_Name,
							   '' AS fullAddress,
							   '' AS eorLoanOutCorpId,
							   '' AS employeeTypeId,
							   COUNT(*) AS c,
							   '02-Totals' AS detail_type,
							   '' AS agentName,
							   '' AS agentAddress,
							   '' AS clientEmployeeAlternateID,
							   '' AS clientNumber,
							   '' AS fedId
						FROM   #tmp_pre_results
						END
						RETURN;
				END
				
			INSERT INTO #tmp_pre_results
			    (
			        eoremployeeid,
			        lastname,
			        firstname,
			        ssn,
			        alternateemployeeid,
			        employeetype,
			        state,
			        phone,
			        corporationname,
			        fulladdress,
			        eorloanoutcorpid,
			        employeetypeid,
			        totalcount,
			        detail_type,
			        agentName,
			        agentAddress,
			        clientEmployeeAlternateID,
					clientNumber,
					fedId
			    )
			SELECT DISTINCT
				   emp.Eor_Employee_Id,
				   emp_m.Last_Name,
				   emp_m.First_Name,
				   emp_m.SSN,
				   emp_m.alternate_employee_id,
				   CONCAT(emp_type.Employee_Type, IIF(emp.[Status] = 'A', '', CONCAT('(', emp.[Status], ')'))),
				   eor_address.[State],
				   ISNULL(emp_m.Phone1, emp_m.Phone2) AS Phone,
				   eor_locorp.Corp_Name,
				   CONCAT(
							 COALESCE(eor_address.Addr_Line_1, ''),
							 ' ',
							 COALESCE(eor_address.Addr_Line_2, ''),
							 ' ',
							 COALESCE(eor_address.City, ''),
							 ' ',
							 COALESCE(eor_address.[State], ''),
							 ' ',
							 COALESCE(eor_address.Zip, '')
						 ) AS fullAddress,
				   emp.Eor_Loan_Out_Corp_Id AS eorLoanOutCorpId,
				   emp.Employee_Type_Id AS employeeTypeId,
				   NULL AS totalcount,
				   '01-details' AS detail_type,
					 ag.Agent_Name AS agentName,
					  CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							) AS agentAddress,
					eo_emp_cl.Client_Employee_Alternate_Id   AS   clientEmployeeAlternateID,
					cl.Am_Customer_Num AS clientNumber,
					eor_locorp.Fed_Id As fedId
			FROM CapsPay.Eo_Eor_Employee_Master emp_m
				INNER JOIN CapsPay.Eo_Eor_Employee emp
					ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
					   AND emp.Is_Deleted = 0
				INNER JOIN CapsPay.Aa_Employee_Type emp_type
					ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
					   AND emp_type.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_locorp
					ON eor_locorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
					   AND eor_locorp.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address eor_address
					ON eor_address.Eor_Employee_Id = emp.Eor_Employee_Id
					   AND eor_address.Is_Latest = 1
					   AND eor_address.Addr_Type = 'P'
					   AND eor_address.Effective_Date < GETDATE()
					   AND eor_address.Is_Deleted = 0
				Left JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
				LEFT JOIN CapsPay.cl_client cl
                     ON cl.client_id                        =eo_emp_cl.client_id
                       AND  cl.Is_Deleted                     = 0
                LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = emp.Agent_Id
				        AND ag.Is_Deleted=0 AND ag.Is_Active=1 
			WHERE emp.Eor_Id = @P_Eor_Id
				  AND emp_m.alternate_employee_id LIKE '%' + @P_Filter_Id + '%';
        END
	  ELSE IF @P_Filter_Type = 'clientEmployeeAlternateID'
        BEGIN
			IF(LEN(@P_Filter_Id)>6)
				BEGIN
					IF (@P_Is_Clone=0)
						BEGIN
						INSERT INTO #tmp_results
						    (
						        eoremployeeid,
						        lastname,
						        firstname,
						        ssn,
						        alternateemployeeid,
						        employeetype,
						        state,
						        phone,
						        corporationname,
						        fulladdress,
						        eorloanoutcorpid,
						        employeetypeid,
						        totalcount,
						        detail_type,
						        agentName,
						        agentAddress,
						        clientEmployeeAlternateID,
								clientNumber,
								fedId
						    )
						SELECT 0 AS Eor_Employee_Id,
							   '' AS last_name,
							   '' AS First_name,
							   '' AS SSN,
							   '' AS alternateEmployeeID,
							   '' AS Employee_Type,
							   '' AS state,
							   '' AS Phone,
							   '' AS Corp_Name,
							   '' AS fullAddress,
							   '' AS eorLoanOutCorpId,
							   '' AS employeeTypeId,
							   COUNT(*) AS c,
							   '02-Totals' AS detail_type,
							   '' AS agentName,
							   '' AS agentAddress,
							   '' AS clientEmployeeAlternateID,
							   '' AS clientNumber,
							   '' AS fedId
						FROM   #tmp_pre_results
						END
						RETURN;
				END
				
			INSERT INTO #tmp_pre_results
			    (
			        eoremployeeid,
			        lastname,
			        firstname,
			        ssn,
			        alternateemployeeid,
			        employeetype,
			        state,
			        phone,
			        corporationname,
			        fulladdress,
			        eorloanoutcorpid,
			        employeetypeid,
			        totalcount,
			        detail_type,
			        agentName,
			        agentAddress,
			        clientEmployeeAlternateID,
					clientNumber,
					fedId
			    )
			SELECT DISTINCT
				   emp.Eor_Employee_Id,
				   emp_m.Last_Name,
				   emp_m.First_Name,
				   emp_m.SSN,
				   emp_m.alternate_employee_id,
				   CONCAT(emp_type.Employee_Type, IIF(emp.[Status] = 'A', '', CONCAT('(', emp.[Status], ')'))),
				   eor_address.[State],
				   ISNULL(emp_m.Phone1, emp_m.Phone2) AS Phone,
				   eor_locorp.Corp_Name,
				   CONCAT(
							 COALESCE(eor_address.Addr_Line_1, ''),
							 ' ',
							 COALESCE(eor_address.Addr_Line_2, ''),
							 ' ',
							 COALESCE(eor_address.City, ''),
							 ' ',
							 COALESCE(eor_address.[State], ''),
							 ' ',
							 COALESCE(eor_address.Zip, '')
						 ) AS fullAddress,
				   emp.Eor_Loan_Out_Corp_Id AS eorLoanOutCorpId,
				   emp.Employee_Type_Id AS employeeTypeId,
				   NULL AS totalcount,
				   '01-details' AS detail_type,
					 ag.Agent_Name AS agentName,
					  CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							) AS agentAddress,
				eo_emp_cl.Client_Employee_Alternate_Id   AS   clientEmployeeAlternateID,
				cl.Am_Customer_Num AS clientNumber,
				eor_locorp.Fed_Id AS fedId
			FROM CapsPay.Eo_Eor_Employee_Master emp_m
				INNER JOIN CapsPay.Eo_Eor_Employee emp
					ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
					   AND emp.Is_Deleted = 0
				INNER JOIN CapsPay.Aa_Employee_Type emp_type
					ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
					   AND emp_type.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_locorp
					ON eor_locorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
					   AND eor_locorp.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address eor_address
					ON eor_address.Eor_Employee_Id = emp.Eor_Employee_Id
					   AND eor_address.Is_Latest = 1
					   AND eor_address.Addr_Type = 'P'
					   AND eor_address.Effective_Date < GETDATE()
					   AND eor_address.Is_Deleted = 0
				Inner JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
				LEFT JOIN CapsPay.cl_client cl
                     ON cl.client_id                        =eo_emp_cl.client_id
                       AND  cl.Is_Deleted                     = 0
                LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = emp.Agent_Id
				        AND ag.Is_Deleted=0 AND ag.Is_Active=1 
			WHERE emp.Eor_Id = @P_Eor_Id
				  AND eo_emp_cl.Client_Employee_Alternate_Id LIKE '%' + @P_Filter_Id + '%';
        END
      ELSE IF @P_Filter_Type = 'SSN4LastName'
        BEGIN
			IF(ISNUMERIC(SUBSTRING(@P_Filter_Id, 1, 4))=0 OR LEN(SUBSTRING(@P_Filter_Id, 5, 200))>50)
				BEGIN
					IF (@P_Is_Clone=0)
						BEGIN
						INSERT INTO #tmp_results
						    (
						        eoremployeeid,
						        lastname,
						        firstname,
						        ssn,
						        alternateemployeeid,
						        employeetype,
						        state,
						        phone,
						        corporationname,
						        fulladdress,
						        eorloanoutcorpid,
						        employeetypeid,
						        totalcount,
						        detail_type,
						        agentName,
						        agentAddress,
						        clientEmployeeAlternateID,
								clientNumber,
								fedId
						    )
						SELECT 0 AS Eor_Employee_Id,
							   '' AS last_name,
							   '' AS First_name,
							   '' AS SSN,
							   '' AS alternateEmployeeID,
							   '' AS Employee_Type,
							   '' AS state,
							   '' AS Phone,
							   '' AS Corp_Name,
							   '' AS fullAddress,
							   '' AS eorLoanOutCorpId,
							   '' AS employeeTypeId,
							   COUNT(*) AS c,
							   '02-Totals' AS detail_type,
							   '' AS agentName,
							   '' AS agentAddress,
							   '' AS clientEmployeeAlternateID,
							   '' AS clientNumber,
							   '' AS fedId
						FROM   #tmp_pre_results
						END
						RETURN;
				END

			INSERT INTO #tmp_pre_results
			    (
			        eoremployeeid,
			        lastname,
			        firstname,
			        ssn,
			        alternateemployeeid,
			        employeetype,
			        state,
			        phone,
			        corporationname,
			        fulladdress,
			        eorloanoutcorpid,
			        employeetypeid,
			        totalcount,
			        detail_type,
			        agentName,
			        agentAddress,
			        clientEmployeeAlternateID,
					clientNumber,
					fedId
			    )
			SELECT DISTINCT
				   emp.Eor_Employee_Id,
				   emp_m.Last_Name,
				   emp_m.First_Name,
				   emp_m.SSN,
				   emp_m.alternate_employee_id,
				   CONCAT(emp_type.Employee_Type, IIF(emp.[Status] = 'A', '', CONCAT('(', emp.[Status], ')'))),
				   eor_address.[State],
				   ISNULL(emp_m.Phone1, emp_m.Phone2) AS Phone,
				   eor_locorp.Corp_Name,
				   CONCAT(
							 COALESCE(eor_address.Addr_Line_1, ''),
							 ' ',
							 COALESCE(eor_address.Addr_Line_2, ''),
							 ' ',
							 COALESCE(eor_address.City, ''),
							 ' ',
							 COALESCE(eor_address.[State], ''),
							 ' ',
							 COALESCE(eor_address.Zip, '')
						 ) AS fullAddress,
				   emp.Eor_Loan_Out_Corp_Id AS eorLoanOutCorpId,
				   emp.Employee_Type_Id AS employeeTypeId,
				   NULL AS totalcount,
				   '01-details' AS detail_type,
					 ag.Agent_Name AS agentName,
					  CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							) AS agentAddress,
					eo_emp_cl.Client_Employee_Alternate_Id   AS   clientEmployeeAlternateID,
					cl.Am_Customer_Num AS clientNumber,
					eor_locorp.Fed_Id AS fedId
			FROM CapsPay.Eo_Eor_Employee_Master emp_m
				INNER JOIN CapsPay.Eo_Eor_Employee emp
					ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
					   AND emp.Is_Deleted = 0
				INNER JOIN CapsPay.Aa_Employee_Type emp_type
					ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
					   AND emp_type.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_locorp
					ON eor_locorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
					   AND eor_locorp.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address eor_address
					ON eor_address.Eor_Employee_Id = emp.Eor_Employee_Id
					   AND eor_address.Is_Latest = 1
					   AND eor_address.Addr_Type = 'P'
					   AND eor_address.Effective_Date < GETDATE()
					   AND eor_address.Is_Deleted = 0
				Left JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
				LEFT JOIN CapsPay.cl_client cl
                     ON cl.client_id                        =eo_emp_cl.client_id
                       AND  cl.Is_Deleted                     = 0
                LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = emp.Agent_Id
				        AND ag.Is_Deleted=0 AND ag.Is_Active=1   
			WHERE emp.Eor_Id = @P_Eor_Id
				  AND RIGHT(emp_m.SSN, 4) = SUBSTRING(@P_Filter_Id, 1, 4)
				  AND
				  (
					  SUBSTRING(@P_Filter_Id, 5, 200) IS NULL
					  OR emp_m.Last_Name LIKE SUBSTRING(@P_Filter_Id, 5, 200) + '%'
				  );
        END
      ELSE IF @P_Filter_Type = 'Names'
        BEGIN
			SET @V_Last_Name = '%' + SUBSTRING(@P_Filter_Id, 1, CHARINDEX('#', @P_Filter_Id, 1) - 1) + '%';
			SET @V_First_Name = '%' + SUBSTRING(@P_Filter_Id, CHARINDEX('#', @P_Filter_Id, 1) + 1, 200) + '%';
			PRINT @V_First_Name
			PRINT @V_Last_Name

			PRINT LEN(@V_Last_Name)
			PRINT LEN(@V_First_Name)

			IF (LEN(@V_Last_Name)>50 OR LEN(@V_First_Name)>50)
				BEGIN
					IF (@P_Is_Clone=0)
						BEGIN
						INSERT INTO #tmp_results
						    (
						        eoremployeeid,
						        lastname,
						        firstname,
						        ssn,
						        alternateemployeeid,
						        employeetype,
						        state,
						        phone,
						        corporationname,
						        fulladdress,
						        eorloanoutcorpid,
						        employeetypeid,
						        totalcount,
						        detail_type,
						        agentName,
						        agentAddress,
						        clientEmployeeAlternateID,
								clientNumber,
								fedId
						    )
						SELECT 0 AS Eor_Employee_Id,
							   '' AS last_name,
							   '' AS First_name,
							   '' AS SSN,
							   '' AS alternateEmployeeID,
							   '' AS Employee_Type,
							   '' AS state,
							   '' AS Phone,
							   '' AS Corp_Name,
							   '' AS fullAddress,
							   '' AS eorLoanOutCorpId,
							   '' AS employeeTypeId,
							   COUNT(*) AS c,
							   '02-Totals' AS detail_type,
							   '' AS agentName,
							   '' AS agentAddress,
							   '' AS clientEmployeeAlternateID,
							   '' AS clientNumber,
							   '' AS fedId
						FROM   #tmp_pre_results
						END
						RETURN;
				END

			INSERT INTO #tmp_pre_results
			    (
			        eoremployeeid,
			        lastname,
			        firstname,
			        ssn,
			        alternateemployeeid,
			        employeetype,
			        state,
			        phone,
			        corporationname,
			        fulladdress,
			        eorloanoutcorpid,
			        employeetypeid,
			        totalcount,
			        detail_type,
			        agentName,
			        agentAddress,
			        clientEmployeeAlternateID,
					clientNumber,
					fedId
			    )
			SELECT DISTINCT
				   emp.Eor_Employee_Id,
				   emp_m.Last_Name,
				   emp_m.First_Name,
				   emp_m.SSN,
				   emp_m.alternate_employee_id,
				   CONCAT(emp_type.Employee_Type, IIF(emp.[Status] = 'A', '', CONCAT('(', emp.[Status], ')'))),
				   eor_address.[State],
				   ISNULL(emp_m.Phone1, emp_m.Phone2) AS Phone,
				   eor_locorp.Corp_Name,
				   CONCAT(
							 COALESCE(eor_address.Addr_Line_1, ''),
							 ' ',
							 COALESCE(eor_address.Addr_Line_2, ''),
							 ' ',
							 COALESCE(eor_address.City, ''),
							 ' ',
							 COALESCE(eor_address.[State], ''),
							 ' ',
							 COALESCE(eor_address.Zip, '')
						 ) AS fullAddress,
				   emp.Eor_Loan_Out_Corp_Id AS eorLoanOutCorpId,
				   emp.Employee_Type_Id AS employeeTypeId,
				   NULL AS totalcount,
				   '01-details' AS detail_type,
					 ag.Agent_Name AS agentName,
					 CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							) AS agentAddress,
						eo_emp_cl.Client_Employee_Alternate_Id   AS   clientEmployeeAlternateID,
						cl.Am_Customer_Num AS clientNumber,
						eor_locorp.Fed_Id AS fedId
			FROM CapsPay.Eo_Eor_Employee_Master emp_m
				INNER JOIN CapsPay.Eo_Eor_Employee emp
					ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
					   AND emp.Is_Deleted = 0
				INNER JOIN CapsPay.Aa_Employee_Type emp_type
					ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
					   AND emp_type.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_locorp
					ON eor_locorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
					   AND eor_locorp.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address eor_address
					ON eor_address.Eor_Employee_Id = emp.Eor_Employee_Id
					   AND eor_address.Is_Latest = 1
					   AND eor_address.Addr_Type = 'P'
					   AND eor_address.Effective_Date < GETDATE()
					   AND eor_address.Is_Deleted = 0
				LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
				LEFT JOIN CapsPay.cl_client cl
                     ON cl.client_id                        =eo_emp_cl.client_id
                       AND  cl.Is_Deleted                     = 0
                LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = emp.Agent_Id
				        AND ag.Is_Deleted=0 AND ag.Is_Active=1
			WHERE emp.Eor_Id = @P_Eor_Id
				  AND emp_m.Last_Name LIKE @V_Last_Name
				  AND emp_m.First_Name LIKE @V_First_Name;

        END
      ELSE IF @P_Filter_Type = 'Phone'
        BEGIN
			IF(LEN(@P_Filter_Id)>20)
				BEGIN
					IF (@P_Is_Clone=0)
						BEGIN
						INSERT INTO #tmp_results
						    (
						        eoremployeeid,
						        lastname,
						        firstname,
						        ssn,
						        alternateemployeeid,
						        employeetype,
						        state,
						        phone,
						        corporationname,
						        fulladdress,
						        eorloanoutcorpid,
						        employeetypeid,
						        totalcount,
						        detail_type,
						        agentName,
						        agentAddress,
						        clientEmployeeAlternateID,
								clientNumber,
								fedId
						    )
						SELECT 0 AS Eor_Employee_Id,
							   '' AS last_name,
							   '' AS First_name,
							   '' AS SSN,
							   '' AS alternateEmployeeID,
							   '' AS Employee_Type,
							   '' AS state,
							   '' AS Phone,
							   '' AS Corp_Name,
							   '' AS fullAddress,
							   '' AS eorLoanOutCorpId,
							   '' AS employeeTypeId,
							   COUNT(*) AS c,
							   '02-Totals' AS detail_type,
							   '' AS agentName,
							   '' AS agentAddress,
							   '' AS clientEmployeeAlternateID,
							   '' AS clientNumber,
							   '' AS fedId
						FROM   #tmp_pre_results
						END
						RETURN;
				END

			INSERT INTO #tmp_pre_results
			    (
			        eoremployeeid,
			        lastname,
			        firstname,
			        ssn,
			        alternateemployeeid,
			        employeetype,
			        state,
			        phone,
			        corporationname,
			        fulladdress,
			        eorloanoutcorpid,
			        employeetypeid,
			        totalcount,
			        detail_type,
			        agentName,
			        agentAddress,
			        clientEmployeeAlternateID,
					clientNumber,
					fedId				
			    )
			SELECT DISTINCT
				   emp.Eor_Employee_Id,
				   emp_m.Last_Name,
				   emp_m.First_Name,
				   emp_m.SSN,
				   emp_m.alternate_employee_id,
				   CONCAT(emp_type.Employee_Type, IIF(emp.[Status] = 'A', '', CONCAT('(', emp.[Status], ')'))),
				   eor_address.[State],
				   ISNULL(emp_m.Phone1, emp_m.Phone2) AS Phone,
				   eor_locorp.Corp_Name,
				   CONCAT(
							 COALESCE(eor_address.Addr_Line_1, ''),
							 ' ',
							 COALESCE(eor_address.Addr_Line_2, ''),
							 ' ',
							 COALESCE(eor_address.City, ''),
							 ' ',
							 COALESCE(eor_address.[State], ''),
							 ' ',
							 COALESCE(eor_address.Zip, '')
						 ) AS fullAddress,
				   emp.Eor_Loan_Out_Corp_Id AS eorLoanOutCorpId,
				   emp.Employee_Type_Id AS employeeTypeId,
				   NULL AS totalcount,
				   '01-details' AS detail_type,
					 ag.Agent_Name AS agentName,
				 CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							) AS agentAddress,
					eo_emp_cl.Client_Employee_Alternate_Id   AS   clientEmployeeAlternateID,
					cl.Am_Customer_Num AS clientNumber,
					eor_locorp.Fed_Id AS fedId
			FROM CapsPay.Eo_Eor_Employee_Master emp_m
				INNER JOIN CapsPay.Eo_Eor_Employee emp
					ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
					   AND emp.Is_Deleted = 0
				INNER JOIN CapsPay.Aa_Employee_Type emp_type
					ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
					   AND emp_type.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_locorp
					ON eor_locorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
					   AND eor_locorp.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address eor_address
					ON eor_address.Eor_Employee_Id = emp.Eor_Employee_Id
					   AND eor_address.Is_Latest = 1
					   AND eor_address.Addr_Type = 'P'
					   AND eor_address.Effective_Date < GETDATE()
					   AND eor_address.Is_Deleted = 0
				LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
				LEFT JOIN CapsPay.cl_client cl
                     ON cl.client_id                        =eo_emp_cl.client_id
                       AND  cl.Is_Deleted                     = 0
                LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = emp.Agent_Id
				        AND ag.Is_Deleted=0 AND ag.Is_Active=1
			WHERE emp.Eor_Id = @P_Eor_Id
				  AND COALESCE(emp_m.Phone1, emp_m.Phone2, '') = @P_Filter_Id;
        END
      ELSE IF @P_Filter_Type = 'Corp'
        BEGIN
			IF(LEN(@P_Filter_Id)>45)
				BEGIN
					RAISERROR ('Invalid Request',16,1);
				END

			INSERT INTO #tmp_pre_results
			    (
			        eoremployeeid,
			        lastname,
			        firstname,
			        ssn,
			        alternateemployeeid,
			        employeetype,
			        state,
			        phone,
			        corporationname,
			        fulladdress,
			        eorloanoutcorpid,
			        employeetypeid,
			        totalcount,
			        detail_type,
			        agentName,
			        agentAddress,
			        clientEmployeeAlternateID,
					clientNumber,
					fedId
			    )
			SELECT DISTINCT
				   emp.Eor_Employee_Id,
				   emp_m.Last_Name,
				   emp_m.First_Name,
				   emp_m.SSN,
				   emp_m.alternate_employee_id,
				   CONCAT(emp_type.Employee_Type, IIF(emp.[Status] = 'A', '', CONCAT('(', emp.[Status], ')'))),
				   eor_address.[State],
				   ISNULL(emp_m.Phone1, emp_m.Phone2) AS Phone,
				   eor_locorp.Corp_Name,
				   CONCAT(
							 COALESCE(eor_address.Addr_Line_1, ''),
							 ' ',
							 COALESCE(eor_address.Addr_Line_2, ''),
							 ' ',
							 COALESCE(eor_address.City, ''),
							 ' ',
							 COALESCE(eor_address.[State], ''),
							 ' ',
							 COALESCE(eor_address.Zip, '')
						 ) AS fullAddress,
				   emp.Eor_Loan_Out_Corp_Id AS eorLoanOutCorpId,
				   emp.Employee_Type_Id AS employeeTypeId,
				   NULL AS totalcount,
				   '01-details' AS detail_type,
					 ag.Agent_Name AS agentName,
					 CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							) AS agentAddress,
					eo_emp_cl.Client_Employee_Alternate_Id   AS   clientEmployeeAlternateID,
					cl.Am_Customer_Num AS clientNumber,
					eor_locorp.Fed_Id AS fedId
			FROM CapsPay.Eo_Eor_Employee_Master emp_m
				INNER JOIN CapsPay.Eo_Eor_Employee emp
					ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
					   AND emp.Is_Deleted = 0
				INNER JOIN CapsPay.Aa_Employee_Type emp_type
					ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
					   AND emp_type.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_locorp
					ON eor_locorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
					   AND eor_locorp.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address eor_address
					ON eor_address.Eor_Employee_Id = emp.Eor_Employee_Id
					   AND eor_address.Is_Latest = 1
					   AND eor_address.Addr_Type = 'P'
					   AND eor_address.Effective_Date < GETDATE()
					   AND eor_address.Is_Deleted = 0
				LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
				LEFT JOIN CapsPay.cl_client cl
                     ON cl.client_id                        =eo_emp_cl.client_id
                       AND  cl.Is_Deleted                     = 0
                LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = emp.Agent_Id
				        AND ag.Is_Deleted=0 AND ag.Is_Active=1
			WHERE emp.Eor_Id = @P_Eor_Id
				  AND eor_locorp.Corp_Name LIKE '%' + @P_Filter_Id + '%';
        END
      ELSE IF @P_Filter_Type = 'CorpFedId'
        BEGIN
			IF(LEN(@P_Filter_Id)>11)
				BEGIN
					IF (@P_Is_Clone=0)
						BEGIN
						INSERT INTO #tmp_results
						    (
						        eoremployeeid,
						        lastname,
						        firstname,
						        ssn,
						        alternateemployeeid,
						        employeetype,
						        state,
						        phone,
						        corporationname,
						        fulladdress,
						        eorloanoutcorpid,
						        employeetypeid,
						        totalcount,
						        detail_type,
						        agentName,
						        agentAddress,
						        clientEmployeeAlternateID,
								clientNumber,
								fedId
						    )
						SELECT 0 AS Eor_Employee_Id,
							   '' AS last_name,
							   '' AS First_name,
							   '' AS SSN,
							   '' AS alternateEmployeeID,
							   '' AS Employee_Type,
							   '' AS state,
							   '' AS Phone,
							   '' AS Corp_Name,
							   '' AS fullAddress,
							   '' AS eorLoanOutCorpId,
							   '' AS employeeTypeId,
							   COUNT(*) AS c,
							   '02-Totals' AS detail_type,
							   '' AS agentName,
							   '' AS agentAddress,
							   '' AS clientEmployeeAlternateID,
							   '' AS clientNumber,
							   '' AS fedId
						FROM   #tmp_pre_results
						END
						RETURN;
				END

			INSERT INTO #tmp_pre_results
			    (
			        eoremployeeid,
			        lastname,
			        firstname,
			        ssn,
			        alternateemployeeid,
			        employeetype,
			        state,
			        phone,
			        corporationname,
			        fulladdress,
			        eorloanoutcorpid,
			        employeetypeid,
			        totalcount,
			        detail_type,
			        agentName,
			        agentAddress,
			        clientEmployeeAlternateID,
					clientNumber,
					fedId
			    )
			SELECT DISTINCT
				   emp.Eor_Employee_Id,
				   emp_m.Last_Name,
				   emp_m.First_Name,
				   emp_m.SSN,
				   emp_m.alternate_employee_id,
				   CONCAT(emp_type.Employee_Type, IIF(emp.[Status] = 'A', '', CONCAT('(', emp.[Status], ')'))),
				   eor_address.[State],
				   ISNULL(emp_m.Phone1, emp_m.Phone2) AS Phone,
				   eor_locorp.Corp_Name,
				   CONCAT(
							 COALESCE(eor_address.Addr_Line_1, ''),
							 ' ',
							 COALESCE(eor_address.Addr_Line_2, ''),
							 ' ',
							 COALESCE(eor_address.City, ''),
							 ' ',
							 COALESCE(eor_address.[State], ''),
							 ' ',
							 COALESCE(eor_address.Zip, '')
						 ) AS fullAddress,
				   emp.Eor_Loan_Out_Corp_Id AS eorLoanOutCorpId,
				   emp.Employee_Type_Id AS employeeTypeId,
				   NULL AS totalcount,
				   '01-details' AS detail_type,
					 ag.Agent_Name AS agentName,
					 CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							) AS agentAddress,
					eo_emp_cl.Client_Employee_Alternate_Id   AS   clientEmployeeAlternateID,
					cl.Am_Customer_Num AS clientNumber,
					eor_locorp.Fed_Id AS fedId
			FROM CapsPay.Eo_Eor_Employee_Master emp_m
				INNER JOIN CapsPay.Eo_Eor_Employee emp
					ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
					   AND emp.Is_Deleted = 0
				INNER JOIN CapsPay.Aa_Employee_Type emp_type
					ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
					   AND emp_type.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_locorp
					ON eor_locorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
					   AND eor_locorp.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address eor_address
					ON eor_address.Eor_Employee_Id = emp.Eor_Employee_Id
					   AND eor_address.Is_Latest = 1
					   AND eor_address.Addr_Type = 'P'
					   AND eor_address.Effective_Date < GETDATE()
					   AND eor_address.Is_Deleted = 0
				LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
				LEFT JOIN CapsPay.cl_client cl
                     ON cl.client_id                        =eo_emp_cl.client_id
                       AND  cl.Is_Deleted                     = 0
               LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = emp.Agent_Id
				        AND ag.Is_Deleted=0 AND ag.Is_Active=1
			WHERE emp.Eor_Id = @P_Eor_Id
				  AND eor_locorp.Fed_Id = @P_Filter_Id;
        END
      ELSE IF @P_Filter_Type = 'ClientEmployeeID'
        BEGIN
			IF(LEN(@P_Filter_Id)>6)
				BEGIN
					IF (@P_Is_Clone=0)
						BEGIN
						INSERT INTO #tmp_results
						    (
						        eoremployeeid,
						        lastname,
						        firstname,
						        ssn,
						        alternateemployeeid,
						        employeetype,
						        state,
						        phone,
						        corporationname,
						        fulladdress,
						        eorloanoutcorpid,
						        employeetypeid,
						        totalcount,
						        detail_type,
						        agentName,
						        agentAddress,
						        clientEmployeeAlternateID,
								clientNumber,
								fedId
						    )
						SELECT 0 AS Eor_Employee_Id,
							   '' AS last_name,
							   '' AS First_name,
							   '' AS SSN,
							   '' AS alternateEmployeeID,
							   '' AS Employee_Type,
							   '' AS state,
							   '' AS Phone,
							   '' AS Corp_Name,
							   '' AS fullAddress,
							   '' AS eorLoanOutCorpId,
							   '' AS employeeTypeId,
							   COUNT(*) AS c,
							   '02-Totals' AS detail_type,
							   '' AS agentName,
							   '' AS agentAddress,
							   '' AS clientEmployeeAlternateID,
							   '' AS clientNumber,
							   '' AS fedId
						FROM   #tmp_pre_results
						END
						RETURN;
				END

			INSERT INTO #tmp_pre_results
			    (
			        eoremployeeid,
			        lastname,
			        firstname,
			        ssn,
			        alternateemployeeid,
			        employeetype,
			        state,
			        phone,
			        corporationname,
			        fulladdress,
			        eorloanoutcorpid,
			        employeetypeid,
			        totalcount,
			        detail_type,
			        agentName,
			        agentAddress,
			        clientEmployeeAlternateID,
					clientNumber,
					fedId
			    )
			SELECT DISTINCT
				   emp.Eor_Employee_Id,
				   emp_m.Last_Name,
				   emp_m.First_Name,
				   emp_m.SSN,
				   emp_m.alternate_employee_id,
				   CONCAT(emp_type.Employee_Type, IIF(emp.[Status] = 'A', '', CONCAT('(', emp.[Status], ')'))),
				   eor_address.[State],
				   ISNULL(emp_m.Phone1, emp_m.Phone2) AS Phone,
				   eor_locorp.Corp_Name,
				   CONCAT(
							 COALESCE(eor_address.Addr_Line_1, ''),
							 ' ',
							 COALESCE(eor_address.Addr_Line_2, ''),
							 ' ',
							 COALESCE(eor_address.City, ''),
							 ' ',
							 COALESCE(eor_address.[State], ''),
							 ' ',
							 COALESCE(eor_address.Zip, '')
						 ) AS fullAddress,
				   emp.Eor_Loan_Out_Corp_Id AS eorLoanOutCorpId,
				   emp.Employee_Type_Id AS employeeTypeId,
				   NULL AS totalcount,
				   '01-details' AS detail_type,
					 ag.Agent_Name AS agentName,
					 CONCAT(
								COALESCE(ag.Addr_Line_1, ''),
								' ',
								COALESCE(ag.Addr_Line_2, ''),
								' ',
								COALESCE(ag.City, ''),
								' ',
								COALESCE(ag.[State], ''),
								' ',
								COALESCE(ag.Zip, '')
							) AS agentAddress,
					eo_emp_cl.Client_Employee_Alternate_Id   AS   clientEmployeeAlternateID,
					cl.Am_Customer_Num AS clientNumber,
					eor_locorp.Fed_Id AS fedId
			FROM CapsPay.Eo_Eor_Employee_Master emp_m
				INNER JOIN CapsPay.Eo_Eor_Employee emp
					ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
					   AND emp.Is_Deleted = 0
				INNER JOIN CapsPay.Eo_Eor_Employee_Client eorclient
				    ON eorclient.eor_employee_id = emp.eor_employee_id and eorclient.is_deleted=0
				INNER JOIN CapsPay.Aa_Employee_Type emp_type
					ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
					   AND emp_type.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_locorp
					ON eor_locorp.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
					   AND eor_locorp.Is_Deleted = 0
				LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address eor_address
					ON eor_address.Eor_Employee_Id = emp.Eor_Employee_Id
					   AND eor_address.Is_Latest = 1
					   AND eor_address.Addr_Type = 'P'
					   AND eor_address.Effective_Date < GETDATE()
					   AND eor_address.Is_Deleted = 0
				LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id              = emp.eor_employee_id
					   AND eo_emp_cl.client_id                   = @P_Client_Id
                       AND  eo_emp_cl.Is_Deleted                     = 0
				LEFT JOIN CapsPay.cl_client cl
                     ON cl.client_id                        =eo_emp_cl.client_id
                       AND  cl.Is_Deleted                     = 0
                LEFT JOIN CapsPay.Ax_Agent ag ON ag.Agent_Id = emp.Agent_Id
				        AND ag.Is_Deleted=0 AND ag.Is_Active=1
			WHERE emp.Eor_Id = @P_Eor_Id
				  AND eorclient.Client_Employee_Alternate_Id = @P_Filter_Id
				 
        END
    SET @Totsql =CONCAT('Insert Into #tmp_results Select * From #tmp_pre_results ', ' ' )
                 + @Sql_Order_By;

    PRINT @Totsql

    EXEC sp_executesql
      @Totsql;

	IF (@P_Is_Clone=0)
	BEGIN
    INSERT INTO #tmp_results
    SELECT 0 AS Eor_Employee_Id,
           '' AS last_name,
           '' AS First_name,
           '' AS SSN,
           '' AS alternateEmployeeID,
           '' AS Employee_Type,
           '' AS state,
           '' AS Phone,
           '' AS Corp_Name,
           '' AS fullAddress,
           '' AS eorLoanOutCorpId,
           '' AS employeeTypeId,
           COUNT(*) AS c,
           '02-Totals' AS detail_type,
		   '' AS agentName,
		   '' AS agentAddress,
		   '' AS clientEmployeeAlternateID,
		   '' AS clientNumber,
		   '' AS fedId
    FROM   #tmp_pre_results
	END

    SELECT *
    FROM   #tmp_results
    ORDER  BY
      id;
END TRY
BEGIN CATCH
            DECLARE @ErrorMessage NVARCHAR(4000);
            DECLARE @ErrorSeverity INT;
            DECLARE @ErrorState INT;

            SET @ErrorMessage
                = CONCAT(
                            'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                            ISNULL(ERROR_LINE(), '0'), ' and error message is ', ERROR_MESSAGE()
                        );
            SET @ErrorSeverity = ERROR_SEVERITY();
            SET @ErrorState = ERROR_STATE();

            RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
END CATCH
END

GO