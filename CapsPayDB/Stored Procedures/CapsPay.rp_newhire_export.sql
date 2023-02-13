SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [CapsPay].[rp_newhire_export] @P_State_Code VARCHAR(MAX),
											@P_Employee_Type_Id   VARCHAR(MAX),
											@P_HireDate_From       VARCHAR(50),
											@P_HireDate_To         VARCHAR(50),
											@P_Status              VARCHAR(2),
											@P_SortBy              VARCHAR(50),
											@P_RadioButton         VARCHAR(3),
											@P_PrintParams         VARCHAR(20),
											@P_RptFmt              VARCHAR(50),
											@P_UserId              BIGINT,
											@P_Eor                 BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        -- --------------------------------------------------------------------------------
      DECLARE @Field_Delimiter VARCHAR(8000)
      DECLARE @Rownum BIGINT
	  DECLARE @Sql NVARCHAR(MAX)

      SET @Rownum=@Rownum + 1

      IF UPPER(@P_RptFmt) = 'CSV'
        SET @Field_Delimiter = '|'
      ELSE
        SET @Field_Delimiter = ''

      --  -----------------------------------
      --  Key Table
      --  -----------------------------------
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#nHire') IS NOT NULL
        DROP TABLE #nHire

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport

	  IF OBJECT_ID('tempdb..#tmp_employee_id') IS NOT NULL
        DROP TABLE #tmp_employee_id

	  IF OBJECT_ID('tempdb..#tmp_state_code') IS NOT NULL
        DROP TABLE #tmp_state_code

      ----------------------------------------------------------------------------------------------------
      --

	  CREATE TABLE #tmp_employee_id
	    (
	       employee_type_id INT
	    )
	  IF @P_Employee_Type_Id IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_employee_id Select '
	           + REPLACE(@P_Employee_Type_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
		END
	  
	  CREATE TABLE #tmp_state_code
	    (
	       state_code VARCHAR(2)
	    )
      
	  IF @P_State_Code IS NOT NULL     
	  
	  
	  BEGIN
	  
	  INSERT into #tmp_state_code
		SELECT LTRIM(RTRIM(m.n.value('.[1]','varchar(8000)')))  AS state_code
				FROM
					(
						SELECT CAST('<XMLRoot><RowData>' + REPLACE(@P_State_Code,',','</RowData><RowData>') + '</RowData></XMLRoot>' AS XML) AS x
					)t
			CROSS APPLY x.nodes('/XMLRoot/RowData')m(n)
	  
	  END



      SELECT    distinct eorem.Eor_Employee_Id 
      INTO       #nHire
      FROM       CapsPay.Eo_Eor_Employee eorem
	 INNER JOIN CapsPay.Eo_Eor_Employee_Address addr ON addr.Eor_Employee_Id = eorem.Eor_Employee_Id AND addr.Is_Deleted=0
	 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast		on eorem.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id and mast.Is_Deleted = 0
      INNER JOIN CapsPay.Aa_Eor eor ON eorem.Eor_Id = eor.Eor_Id
                               AND eor.Is_Deleted = 0
						 AND eorem.Is_Deleted = 0
      WHERE      eor.Eor_Id = @P_Eor
                 AND (isnull(@P_HireDate_From, '') = ''
                       OR @P_HireDate_From <= eorem.Eor_Hire_Date)
                 AND (isnull(@P_HireDate_To, '') = ''
                       OR @P_HireDate_To >= eorem.Eor_Hire_Date)
                 AND (isnull(@P_Status, 'X') = 'X'
                       OR @P_Status = eorem.status)

      --  -----------------------------------
      --  Build Report Table
      --  -----------------------------------
      CREATE TABLE #treport
        (
           xsortby             VARCHAR(50),
           cempno              VARCHAR(45),
           clname              VARCHAR(45),
           cinitial            VARCHAR(2),
           cfname              VARCHAR(45),
           cdeptno             VARCHAR(45),
           cssn                VARCHAR(15),
           dhire               DATE,
           caddr1              VARCHAR(50),
           caddr2              VARCHAR(50),
           ccity               VARCHAR(30),
           cstate              VARCHAR(2),
           czip                VARCHAR(10),
           STATUS              VARCHAR(2),
           corp_name           VARCHAR(45),
           eor_fed_id          VARCHAR(10),
           eor_employer_number VARCHAR(10),
           eor_address1        VARCHAR(50),
           eor_address2        VARCHAR(50),
           eor_city            VARCHAR(45),
           eor_state           VARCHAR(15),
           eor_zip             VARCHAR(10),
           AM_cReportUser      VARCHAR(50),
           AM_cCompany         VARCHAR(50),
           AM_cTitle           VARCHAR(50),
           paramStr            VARCHAR(255)
        )

      CREATE TABLE #tExport
        (
           id           INT IDENTITY,
           record_order INT NOT NULL,
           detail_order INT,
           data_record  VARCHAR(8000) DEFAULT '' NOT NULL
        )

      INSERT #treport
             (xsortby,
              cempno,
              clname,
              cinitial,
              cfname,
              cdeptno,
              cssn,
              dhire,
              caddr1,
              caddr2,
              ccity,
              cstate,
              czip,
              STATUS,
              corp_name,
              eor_fed_id,
              eor_employer_number,
              eor_address1,
              eor_address2,
              eor_city,
              eor_state,
              eor_zip,  
              AM_cReportUser,
              AM_cCompany,
              AM_cTitle,
              paramStr)
      SELECT     DISTINCT
                 @P_SortBy,
                 mast.ssn AS cempno,
                 upper(mast.last_name) AS clname,
                 UPPER(mast.middle_initial) AS cinitial,
                 UPPER(mast.first_name) AS cfname,
                 NULL AS cdeptno,
                 mast.SSN AS cssn,
                 eorem.Eor_Hire_Date AS dhire,
                 UPPER(eoa.Addr_Line_1) AS caddr1,
                 UPPER(eoa.Addr_Line_2) AS caddr2,
                 UPPER(eoa.city) AS ccity,
                 UPPER(eoa.state) AS cstate,
                 UPPER(eoa.zip) AS czip,
                 eorem.status AS status,
                 eor.corp_name AS corp_name,
                 REPLACE(eor.fed_id, '-', '') AS fed_id,
                 REPLACE(eor.sui_id, '-', '') AS employer_number,
                 eor.Addr_Line_1 AS address_1,
                 eor.Addr_Line_2 AS address_2,
                 eor.city AS city,
                 eor.state AS state,
                 eor.zip AS zip,
                 concat(isnull(ss_user.first_Name, ''), ' ', isnull(ss_user.last_name, '')) AS AM_cReportUser,
                 eor.corp_name AS AM_cCompany,
                 'New Hire Report' AS AM_cTitle,
                 ''
      FROM       #nHire
      INNER JOIN CapsPay.Eo_Eor_Employee eorem ON #nHire.Eor_Employee_Id = eorem.Eor_Employee_Id
	  INNER JOIN CapsPay.Eo_Eor_Employee_Master mast	on eorem.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
														and mast.Is_Deleted = 0
      INNER JOIN CapsPay.Aa_Eor eor ON eorem.Eor_Id = eor.Eor_Id
                               AND eor.Is_Deleted = 0
      --  address
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Address eoa on #nHire.Eor_Employee_Id = eoa.Eor_Employee_Id
													 and eoa.Is_Deleted = 0
													 and eoa.Addr_Type = 'P'
													 and eoa.Is_Latest = 1
      LEFT JOIN  (SELECT     paysht.Eor_Employee_Id
                  FROM       #nHire
                  INNER JOIN CapsPay.Ps_Pay_Sheet paysht ON #nHire.Eor_Employee_Id = paysht.Eor_Employee_Id
                                             AND paysht.Is_Deleted = 0
				  INNER JOIN Capspay.pr_invoice_group ig
					ON paysht.invoice_group_id = ig.Invoice_Group_Id
					AND ig.is_deleted = 0
					AND ig.Is_Checks_Printed = 1
				  INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on paysht.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
																and tcHed.Is_Deleted = 0
                  INNER JOIN CapsPay.vw_tc_timecard_gross tcGross	on tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
																and tcGross.Is_Deleted = 0
                  UNION 
				  SELECT     paysht.Eor_Employee_Id
                  FROM       #nHire
                  INNER JOIN CapsPay.Ps_Pay_Sheet paysht ON #nHire.Eor_Employee_Id = paysht.Eor_Employee_Id
                                             AND paysht.Is_Deleted = 0
				  INNER JOIN Capspay.pr_invoice_group ig
				  ON paysht.invoice_group_id = ig.Invoice_Group_Id
					AND ig.is_deleted = 0
					AND ig.Is_Checks_Printed = 1
				  INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on paysht.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
																and tcHed.Is_Deleted = 0
                  INNER JOIN CapsPay.vw_tc_expense tce	on tcHed.Timecard_Header_Id = tce.Timecard_Header_Id
																and tce.Is_Deleted = 0
				  UNION 
				  SELECT     paysht.Eor_Employee_Id
                  FROM       #nHire
                  INNER JOIN CapsPay.Ps_Pay_Sheet paysht ON #nHire.Eor_Employee_Id = paysht.Eor_Employee_Id
                                             AND paysht.Is_Deleted = 0
				  INNER JOIN Capspay.pr_invoice_group ig
				  ON paysht.invoice_group_id = ig.Invoice_Group_Id
					AND ig.is_deleted = 0
					AND ig.Is_Checks_Printed = 1
				  INNER JOIN CapsPay.Tc_Timecard_Header tcHed	on paysht.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
																and tcHed.Is_Deleted = 0
                  INNER JOIN CapsPay.vw_Tc_Other_Pay tco	on tcHed.Timecard_Header_Id = tco.Timecard_Header_Id
																and tco.Is_Deleted = 0
				  ) nonZeroGross ON #nHire.Eor_Employee_Id = nonZeroGross.Eor_Employee_Id
      LEFT JOIN  CapsPay.Sys_Security_User ss_user ON ss_user.Security_User_Id = @P_UserId
                                              AND ss_user.Is_Deleted = 0
      LEFT JOIN  CapsPay.Aa_Employee_Type atype ON atype.Employee_Type_Id = eorem.Employee_Type_Id
                                     AND atype.Is_Deleted = 0
      WHERE      ( @P_State_Code IS NULL
                              OR (eoa.state IN (SELECT *
                                                       FROM   #tmp_state_code)) )
				 AND ( @P_Employee_Type_Id IS NULL
                              OR (eorem.Employee_Type_Id IN (SELECT *
                                                       FROM   #tmp_employee_id)) )
                 AND ( @P_Employee_Type_Id IS NULL
                              OR (eorem.Employee_Type_Id IN (SELECT *
                                                       FROM   #tmp_employee_id)) )
                 AND (isnull(@P_RadioButton, 'No') = 'No'
                       OR nonZeroGross.Eor_Employee_Id IS NOT NULL)

      --	Export table

	  UPDATE #treport 
	  SET cfname = REPLACE(ISNULL(cfname, ''), '''', ''); -- remove apostrophe from first name

	  UPDATE #treport 
	  SET clname = REPLACE(ISNULL(clname, ''), '''', ''); -- remove apostrophe from first name

	  UPDATE #treport 
	  SET corp_name = REPLACE(ISNULL(corp_name, ''), '''', ''); -- remove apostrophe from corp name

	  UPDATE #treport 
	  SET cfname = REPLACE(ISNULL(cfname, ''), '"', '');  -- remove double quote from first name

	  UPDATE #treport 
	  SET clname = REPLACE(ISNULL(clname, ''), '"', '');  -- remove double quote from first name

	  UPDATE #treport 
	  SET corp_name = REPLACE(ISNULL(corp_name, ''), '"', ''); -- remove double quote from corp name

      INSERT #tExport
             (record_order,
              data_record)
      SELECT TOP(1) 1 AS record_order,
                    concat(-- LEFT('0' + REPLICATE(' ', 9), 9)
                    LEFT('E4' + REPLICATE(' ', 2), 2), @Field_Delimiter, LEFT(isnull(#treport.eor_fed_id + REPLICATE(' ', 9), ''), 9), @Field_Delimiter, LEFT(
                    isnull(#treport.eor_employer_number
                           + REPLICATE(' ', 11), ''), 11),
                    @Field_Delimiter, LEFT(isnull(#treport.corp_name, '')
                    + REPLICATE(' ', 45), 45), @Field_Delimiter, LEFT(concat(isnull(#treport.eor_address1, ''), ' ', isnull(#treport.eor_address2, ''))
                                                                           + REPLICATE(' ', 40), 40), @Field_Delimiter, LEFT(isnull(#treport.eor_city, '')
                                                                                                                                  + REPLICATE(' ', 25), 25), @Field_Delimiter, LEFT(
                    isnull(#treport.eor_state, '')
                    + REPLICATE(' ', 2), 2),
                    @Field_Delimiter, LEFT(isnull(#treport.eor_zip, '')
                    + REPLICATE(' ', 9), 9), @Field_Delimiter, LEFT('' + REPLICATE(' ', 32), 32), @Field_Delimiter) AS data_record
      FROM   #treport

      --	detail
      INSERT #tExport
             (record_order,
              detail_order,
              data_record)
      SELECT 2 AS record_order,
             (SWA_ColAl + 1) AS SWA_ColAl,
             concat(LEFT('W4' + REPLICATE(' ', 2), 2), @Field_Delimiter, LEFT(isnull(#treport.cssn, '') + REPLICATE(' ', 9), 9), @Field_Delimiter, LEFT(isnull(#treport.cfname, '')
                                                                                                                                                                  + REPLICATE(' ', 16), 16),
             @Field_Delimiter,
             LEFT(isnull(#treport.cinitial, '')
             + REPLICATE(' ', 1), 1), @Field_Delimiter, LEFT(isnull(#treport.clname, '')
                                                                  + REPLICATE(' ', 30), 30), @Field_Delimiter, LEFT(concat(isnull(#treport.caddr1, ''), ' ', isnull(#treport.caddr2, ''))
                                                                                                                         + REPLICATE(' ', 40), 40), @Field_Delimiter, LEFT(
             isnull(#treport.ccity, '')
             + REPLICATE(' ', 25), 25),
             @Field_Delimiter, LEFT(isnull(#treport.cstate, '')
             + REPLICATE(' ', 2), 2), @Field_Delimiter, LEFT(isnull(#treport.czip, '') + REPLICATE(' ', 9), 9), @Field_Delimiter, LEFT(
             isnull(format(CAST(#treport.dhire AS DATE), 'yyyyMMdd'), '')
             + REPLICATE(' ', 8), 8), @Field_Delimiter, LEFT(
             '' + REPLICATE(' ', 33), 33), @Field_Delimiter)
      FROM   #treport,
             (SELECT 0 AS SWA_ColAl) AS r
      ORDER  BY
        CASE @P_SortBy
          WHEN 'Last Name' THEN
            clname
          WHEN 'Employee #' THEN
            cempno
          WHEN 'Hire Date + Employee #' THEN
            format(CAST(#treport.dhire AS DATE), 'yyyyMMdd')
          WHEN 'Hire Date + Last Name' THEN
            format(CAST(#treport.dhire AS DATE), 'yyyyMMdd')
          ELSE
            format(CAST(#treport.dhire AS DATE), 'yyyyMMdd')
        END ASC,
        CASE @P_SortBy
          WHEN 'Last Name' THEN
            clname
          WHEN 'Hire Date + Employee #' THEN
            cempno
          WHEN 'Hire Date + Last Name' THEN
            clname
          ELSE
            clname
        END ASC

      -- filler: rate group ext   
      INSERT #tExport
             (record_order,
              data_record)
      SELECT 3 AS record_order,
             concat(RIGHT(REPLICATE(' ', 2) + 'T4', 2), @Field_Delimiter, RIGHT(REPLICATE('0', 11) + LEFT(COUNT(*), 11), 11), @Field_Delimiter, RIGHT(REPLICATE(' ', 162) + '', 162),
             @Field_Delimiter
             ) AS data_record
      FROM   #treport

      SELECT REPLACE((REPLACE(data_record, ',', ' ')), '|', ',') AS data_record
      --	data_record
      FROM   #tExport
      ORDER  BY
        id
      --Sorting added as per the insertion into the table

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#nHire') IS NOT NULL
        DROP TABLE #nHire

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport

	  IF OBJECT_ID('tempdb..#tmp_employee_id') IS NOT NULL
        DROP TABLE #tmp_employee_id

	  IF OBJECT_ID('tempdb..#tmp_state_code') IS NOT NULL
        DROP TABLE #tmp_state_code
  ----------------------------------------------------------------------------------------------------
  END



