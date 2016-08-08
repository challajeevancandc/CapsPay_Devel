CREATE PROCEDURE [CapsPay].[usp_employee_search_external] (@P_Ssn       VARCHAR(12),
                                                           @P_Eor_Id    TINYINT,
                                                           @P_Client_Id INT)
AS
  BEGIN
      IF OBJECT_ID('tempdb..#tmp_Eor_employee_master_id') IS NOT NULL
        DROP TABLE #tmp_eor_employee_master_id

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results

      DECLARE @Sql NVARCHAR(2000)
      DECLARE @Totsql NVARCHAR(2000)
      DECLARE @Sql_Where NVARCHAR(2000)=' Where emp_m.ssn=''' + @P_Ssn + ''''
       + ' AND cl_emp.client_id='
       + CONVERT(VARCHAR, @P_Client_Id)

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
           totalcount       INT,
           detail_type      VARCHAR(15),
           id               INT IDENTITY PRIMARY KEY
        )

      SET @Sql=
'Insert Into #tmp_results SELECT Distinct Emp.Eor_Employee_Id,Emp_m.Last_Name,Emp_m.First_name,Emp_m.Ssn,Concat(Emp_type.Employee_type,IIF(Emp.[status]=''A'','''',CONCAT(''('',Emp.[status],'')''))),Eor_address.[state],isnull(Emp_m.Phone1, Emp_m.Phone2) As


 Phone,eor_locorp.Corp_Name,CONCAT(COALESCE(eor_address.addr_line_1, ''''), '' '',COALESCE(eor_address.addr_line_2, ''''), '' '',COALESCE(eor_address.city, ''''), '' '',COALESCE(eor_address.[state], ''''), '' '','
    SET @Sql=@Sql
             +
'COALESCE(eor_address.zip, '''')) AS fullAddress,emp.Eor_Loan_Out_Corp_Id as eorLoanOutCorpId,emp.Employee_Type_Id as employeeTypeId,null as totalcount, ''01-details'' as detail_type FROM Capspay.Eo_eor_employee_master emp_m '
    SET @Sql=@Sql
             +
'INNER JOIN Capspay.Eo_eor_employee emp ON Emp.Eor_employee_master_id = Emp_m.Eor_employee_master_id AND Emp.Is_deleted = 0 INNER JOIN Capspay.Aa_employee_type emp_type ON Emp_type.Employee_type_id = Emp.Employee_type_id '
    SET @Sql=@Sql
             + 'AND Emp_type.Is_deleted = 0 LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_locorp ON eor_locorp. Eor_Loan_Out_Corp_Id= emp.Eor_Loan_Out_Corp_Id AND eor_locorp.Is_Deleted=0 '
    SET @Sql=@Sql
             + 'INNER JOIN CapsPay.Em_Employee cl_emp on cl_emp.eor_employee_id = emp.eor_employee_id and cl_emp.is_deleted=0 '
    SET @Sql=@Sql
             +
'LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address eor_address ON eor_address.eor_employee_id = Emp.eor_employee_id AND eor_address.is_latest = 1 AND eor_address.addr_type = ''P'' AND Eor_address.effective_date < GETDATE() AND Eor_address.is_deleted = 0'
    SET @Totsql=@Sql + @Sql_Where + ' AND emp.Eor_Id='
                + CONVERT(VARCHAR, @P_Eor_Id)

    PRINT @Totsql

    EXEC sp_executesql
      @Totsql;

    SELECT *
    FROM   #tmp_results
    ORDER  BY
      id;
END 
