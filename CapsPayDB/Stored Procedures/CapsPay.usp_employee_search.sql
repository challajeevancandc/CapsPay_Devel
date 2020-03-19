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
												 @P_Is_Clone BIT)
AS
  BEGIN
      IF OBJECT_ID('tempdb..#tmp_Eor_employee_master_id') IS NOT NULL
        DROP TABLE #tmp_eor_employee_master_id

      DECLARE @Sql NVARCHAR(2000)
      DECLARE @Totsql NVARCHAR(2000)
      DECLARE @Sql_Where NVARCHAR(2000)
      DECLARE @Sql_Order_By NVARCHAR(2000)=concat(' Order By ', @P_Order_By, ' OFFSET ', CONVERT(VARCHAR, @P_Offset), ' ROWS FETCH NEXT ', CONVERT(VARCHAR, @P_Pagelimit), ' ROWS ONLY')
      DECLARE @V_Last_Name VARCHAR(200)
      DECLARE @V_First_Name VARCHAR(200)

      IF(@P_Filter_Type = 'Names')
        BEGIN
            SET @V_Last_Name=SUBSTRING(@P_Filter_Id, 1, CHARINDEX('#', @P_Filter_Id, 1) - 1)
            SET @V_First_Name=SUBSTRING(@P_Filter_Id, CHARINDEX('#', @P_Filter_Id, 1) + 1, 200)
        END

      IF @P_Filter_Type = 'EmployeeId'
        BEGIN
            SET @Sql_Where=' Where emp.Eor_Employee_Id = '''
                           + @P_Filter_Id + ''''
        END
      ELSE IF @P_Filter_Type = 'SSN'
        BEGIN
            SET @Sql_Where=' Where emp_m.ssn=''' + @P_Filter_Id + ''''
        END
      ELSE IF @P_Filter_Type = 'AlternateEmployeeID'
        BEGIN
            IF @P_Filter_Id IS NOT NULL
              SET @Sql_Where=' Where emp_m.alternate_employee_id like ''%'
                             + @P_Filter_Id + '%'''
            ELSE
              SET @Sql_Where=' Where emp_m.alternate_employee_id IS NULL '
        END
      ELSE IF @P_Filter_Type = 'SSN4LastName'
        BEGIN
            SET @Sql_Where=' Where Right(emp_m.SSN,4)='''
                           + SUBSTRING(@P_Filter_Id, 1, 4)
                           + iif(SUBSTRING(@P_Filter_Id, 5, 200) IS NOT NULL, ''' AND emp_m.Last_Name Like '''+ SUBSTRING(@P_Filter_Id, 5, 200) + '%''', '')
        END
      ELSE IF @P_Filter_Type = 'Names'
        BEGIN
            SET @Sql_Where=' Where emp_m.Last_Name like '''
                           + @V_Last_Name
                           + '%'' AND emp_m.First_Name like '''
                           + @V_First_Name + '%'''
        END
      ELSE IF @P_Filter_Type = 'Phone'
        BEGIN
            SET @Sql_Where=' Where COALESCE(emp_m.Phone1,emp_m.Phone2,'''') = '''
                           + @P_Filter_Id + '' + ''''
        END
      ELSE IF @P_Filter_Type = 'Corp'
        BEGIN
            SET @Sql_Where=' Where eor_locorp.Corp_Name like '''
                           + @P_Filter_Id + '%'''
        END
      ELSE IF @P_Filter_Type = 'CorpFedId'
        BEGIN
            SET @Sql_Where=' Where eor_locorp.Fed_Id = '''
                           + @P_Filter_Id + ''''
        END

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
           detail_type         VARCHAR(15)
        )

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
           id                  INT IDENTITY PRIMARY KEY
        )

      SET @Sql=
'Insert Into #tmp_pre_results SELECT Distinct Emp.Eor_Employee_Id,Emp_m.Last_Name,Emp_m.First_name,Emp_m.Ssn,Emp_m.Alternate_Employee_ID,Concat(Emp_type.Employee_type,IIF(Emp.[status]=''A'','''',CONCAT(''('',Emp.[status],'')''))),Eor_address.[state],isnull(Emp_m.Phone1, Emp_m.Phone2) As Phone,eor_locorp.Corp_Name,CONCAT(COALESCE(eor_address.addr_line_1, ''''), '' '',COALESCE(eor_address.addr_line_2, ''''), '' '',COALESCE(eor_address.city, ''''), '' '',COALESCE(eor_address.[state], ''''), '' '',COALESCE(eor_address.zip, '''')) AS fullAddress,emp.Eor_Loan_Out_Corp_Id as eorLoanOutCorpId,emp.Employee_Type_Id as employeeTypeId,null as totalcount, ''01-details'' as detail_type FROM Capspay.Eo_eor_employee_master emp_m INNER JOIN Capspay.Eo_eor_employee emp ON Emp.Eor_employee_master_id = Emp_m.Eor_employee_master_id AND Emp.Is_deleted = 0 INNER JOIN Capspay.Aa_employee_type emp_type ON Emp_type.Employee_type_id = Emp.Employee_type_id AND Emp_type.Is_deleted = 0 LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_locorp ON eor_locorp. Eor_Loan_Out_Corp_Id= emp.Eor_Loan_Out_Corp_Id AND eor_locorp.Is_Deleted=0 LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address eor_address ON eor_address.eor_employee_id = Emp.eor_employee_id AND eor_address.is_latest = 1 AND eor_address.addr_type = ''P'' AND Eor_address.effective_date < GETDATE() AND Eor_address.is_deleted = 0'
    SET @Totsql=@Sql + @Sql_Where + ' AND emp.Eor_Id='
                + CONVERT(VARCHAR, @P_Eor_Id)

    PRINT @Totsql

    EXEC sp_executesql
      @Totsql;

    IF @P_Filter_Type = 'SSN'
       AND NOT EXISTS(SELECT DISTINCT
                             1
                      FROM   #tmp_pre_results)
      BEGIN
          SET @Sql_Where=' Where  (IIF(SUBSTRING(emp_m.ssn, 1,1) = '''
                         + SUBSTRING(@P_Filter_Id, 1, 1)
                         + ''',1,0) +IIF(SUBSTRING(emp_m.ssn, 2,1) = '''
                         + SUBSTRING(@P_Filter_Id, 2, 1)
                         + ''',1,0) +IIF(SUBSTRING(emp_m.ssn, 3,1) = '''
                         + SUBSTRING(@P_Filter_Id, 3, 1)
                         + ''',1,0) +IIF(SUBSTRING(emp_m.ssn, 4,1) = '''
                         + SUBSTRING(@P_Filter_Id, 4, 1)
                         + ''',1,0) +IIF(SUBSTRING(emp_m.ssn, 5,1) = '''
                         + SUBSTRING(@P_Filter_Id, 5, 1)
                         + ''',1,0) +IIF(SUBSTRING(emp_m.ssn, 6,1) = '''
                         + SUBSTRING(@P_Filter_Id, 6, 1)
                         + ''',1,0) +IIF(SUBSTRING(emp_m.ssn, 7,1)= '''
                         + SUBSTRING(@P_Filter_Id, 7, 1)
                         + ''',1,0) +IIF(SUBSTRING(emp_m.ssn, 8,1) = '''
                         + SUBSTRING(@P_Filter_Id, 8, 1)
                         + ''',1,0) +IIF(SUBSTRING(emp_m.ssn, 9,1) = '''
                         + SUBSTRING(@P_Filter_Id, 9, 1)
                         + ''',1,0)) > 6'
          SET @Totsql=@Sql + @Sql_Where + ' AND emp.Eor_Id='
                      + CONVERT(VARCHAR, @P_Eor_Id)

          PRINT @Totsql

          EXEC sp_executesql
            @Totsql;
      END

    SET @Totsql =concat('Insert Into #tmp_results Select * From #tmp_pre_results ', ' ' )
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
           '02-Totals' AS detail_type
    FROM   #tmp_pre_results
	END

    SELECT *
    FROM   #tmp_results
    ORDER  BY
      id;
END

GO
