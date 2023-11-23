SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_employee_search_external] (@P_Ssn       VARCHAR(12),
                                                           @P_Eor_Id    TINYINT,
                                                           @P_Client_Id INT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DROP TABLE IF EXISTS #tmp_results

      CREATE TABLE #tmp_results
        (
           eoremployeeid    INT,
           lastname         VARCHAR(200),
           firstname        VARCHAR(200),
           ssn              VARCHAR(10),
           employeetype     VARCHAR(15),
           [state]          VARCHAR(2),
           phone            VARCHAR(20),
           corporationname  VARCHAR(100),
           fulladdress      VARCHAR(200),
           eorloanoutcorpid INT,
           employeetypeid   SMALLINT,
		   employee_id INT
        )

      INSERT INTO #tmp_results
      SELECT          DISTINCT
                      Emp.eor_employee_id,
                      cl_emp.last_name,
                      cl_emp.first_name,
                      cl_emp.ssn,
                      CONCAT(Emp_type.employee_type, IIF(Emp.[status] = 'A', '', CONCAT('(', Emp.[status], ')'))),
                      Eor_address.[state],
                      isnull(Emp_m.phone1, Emp_m.phone2) AS Phone,
                      eor_locorp.corp_name,
                      concat(COALESCE(eor_address.addr_line_1, ''), ' ', COALESCE(eor_address.addr_line_2, ''), ' ', COALESCE(eor_address.city, ''), ' ', COALESCE(eor_address.[state], ''), ' ',
                      COALESCE(eor_address.zip, '')) AS fullAddress,
                      emp.eor_loan_out_corp_id AS eorLoanOutCorpId,
                      emp.employee_type_id AS employeeTypeId,
					  cl_emp.employee_id
      FROM            Capspay.Em_Employee cl_emp
      INNER JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                     AND Emp.is_deleted = 0
                                                     AND emp.eor_id = @P_Eor_Id
      LEFT JOIN       Capspay.Eo_Eor_Employee_Master emp_m ON Emp.eor_employee_master_id = Emp_m.eor_employee_master_id
                                                              AND Emp_m.is_deleted = 0
      LEFT JOIN       Capspay.Aa_Employee_Type emp_type ON Emp_type.employee_type_id = Emp.employee_type_id
                                                           AND Emp_type.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp eor_locorp ON eor_locorp. eor_loan_out_corp_id = emp.eor_loan_out_corp_id
                                                                 AND eor_locorp.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address eor_address ON eor_address.eor_employee_id = Emp.eor_employee_id
                                                                     AND eor_address.is_latest = 1
                                                                     AND eor_address.addr_type = 'P'
                                                                     AND Eor_address.is_deleted = 0
      WHERE           cl_emp.ssn = @P_Ssn
                      AND cl_emp.client_id = @P_Client_Id
					  AND cl_emp.Is_Deleted = 0

    
	 
      SELECT eoremployeeid AS eorEmployeeId,
             lastname AS lastName,
             firstname AS firstName,
             ssn,
             employeetype AS employeeType,
             state,
             phone,
             corporationname AS corporationName,
             fulladdress AS fullAddress,
             eorloanoutcorpid AS eorLoanOutCorpId,
             employeetypeid AS employeeTypeId,
             employee_id AS employeeId
      FROM   #tmp_results
      ORDER  BY
        employee_id DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY;

		DROP TABLE IF EXISTS #tmp_results
  END 