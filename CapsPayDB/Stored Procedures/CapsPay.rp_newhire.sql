CREATE PROCEDURE Capspay.rp_newhire @Pstatecoderange_From VARCHAR(2),
                                    @Pstatecoderange_To   VARCHAR(2),
                                    @Pemployeetype_From   VARCHAR(5),
                                    @Pemployeetype_To     VARCHAR(5),
                                    @Phiredate_From       VARCHAR(50),
                                    @Phiredate_To         VARCHAR(50),
                                    @Pstatus              VARCHAR(2),
                                    @Psortby              VARCHAR(50),
                                    @Pradiobutton         VARCHAR(3),
                                    @Pprintparams         SMALLINT,
                                    @Puserid              BIGINT,
                                    @Peor                 BIGINT
AS
  BEGIN 
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      IF isnull(CONVERT(VARCHAR, @Peor), '') = ''
        BEGIN
            SET @Peor = '57'
            SET @Pstatecoderange_From = 'CA'
            SET @Pstatecoderange_To = 'CA'
            SET @Phiredate_From = '2013-2-01'
            SET @Phiredate_To = '2013-2-08'
            SET @Pstatus = 'A'
            SET @Pradiobutton = 'No'
            SET @Psortby = 'Hire Date + Last Name'
            SET @Puserid = 8
            SET @Pprintparams = 0
        END

      --Handling empty string and zeoroes
      IF @Pstatecoderange_From = ''
        SET @Pstatecoderange_From = NULL;

      IF @Pstatecoderange_To = ''
        SET @Pstatecoderange_To = NULL;

      IF @Pemployeetype_From = ''
        SET @Pemployeetype_From = NULL;

      IF @Pemployeetype_To = ''
        SET @Pemployeetype_To = NULL;

      IF @Phiredate_From = ''
        SET @Phiredate_From = NULL;

      IF @Phiredate_To = ''
        SET @Phiredate_To = NULL;

      IF @Pstatus = ''
        SET @Pstatus = NULL;

      DECLARE @Paramstr VARCHAR(Max);
      DECLARE @Sql NVARCHAR(Max);

      IF OBJECT_ID('tempdb..#tmp_employee_type_id') IS NOT NULL
        DROP TABLE #tmp_employee_type_id

      CREATE TABLE #tmp_employee_type_id
        (
           employee_type_id INT
        )

      SET @Sql='INSERT INTO #tmp_employee_type_id Select '
               + REPLACE(@Pemployeetype_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      SET @Paramstr = ''

      IF @Peor IS NOT NULL
        SET @Paramstr =concat(@Paramstr, 'Corp: ', (SELECT corp_name
                                                    FROM   Capspay.Aa_Eor
                                                    WHERE  eor_id = @Peor), ';    ')

      IF @Pstatecoderange_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'State Code: ', @Pstatecoderange_From)

            IF @Pstatecoderange_To IS NOT NULL
               AND @Pstatecoderange_To != @Pstatecoderange_From
              SET @Paramstr =concat(@Paramstr, ' to ', @Pstatecoderange_To, ';   ')
            ELSE
              SET @Paramstr =concat(@Paramstr, ';    ')
        END

      IF @Pemployeetype_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Employee Type: ', (SELECT STUFF((SELECT DISTINCT
                                                                                       concat(';', etype.employee_type)
                                                                                FROM   Capspay.Aa_Employee_Type etype
                                                                                JOIN   #tmp_employee_type_id ON #tmp_Employee_Type_Id.employee_type_id = etype.employee_type_id
                                                                                ORDER  BY
                                                                                 concat(';', etype.employee_type)
                                                                                FOR Xml Path ('')), 1, 1, '') AS employee_type), ';    ')
        END

      IF @Phiredate_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Hire Date: ', format(CAST(@Phiredate_From AS DATE), 'MM/dd/yyyy'))

            IF @Phiredate_To IS NOT NULL
               AND @Phiredate_To != @Phiredate_From
              SET @Paramstr =concat(@Paramstr, ' to ', format(CAST(@Phiredate_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Paramstr =concat(@Paramstr, ';    ')
        END

      IF @Pradiobutton IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Supress Zero Earnings: ', @Pradiobutton)
      ELSE
        SET @Paramstr = concat(@Paramstr, ';    ')

      IF @Pstatus IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Satus: ', @Pstatus)
      ELSE
        SET @Paramstr = concat(@Paramstr, ';    ')

      IF @Psortby IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Sort By: ', @Psortby)
      ELSE
        SET @Paramstr = concat(@Paramstr, ';    ')

      -- Temp tables
      IF OBJECT_ID('tempdb..#nHire') IS NOT NULL
        DROP TABLE #nhire

      IF OBJECT_ID('tempdb..#nHireGrossEmployees') IS NOT NULL
        DROP TABLE #nhiregrossemployees

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      SELECT     DISTINCT
                 eor.eor_employee_id,
                 eoa.eor_employee_address_id
      INTO       #nhire
      FROM       Capspay.Eo_Eor_Employee eor
      INNER JOIN Capspay.Eo_Eor_Employee_Address eoa ON eor.eor_employee_id = eoa.eor_employee_id
                                                        AND eor.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor aoe ON eor.eor_id = aoe.eor_id
                                       AND aoe.is_deleted = 0
      INNER JOIN Capspay.Aa_Employee_Type etype ON eor.employee_type_id = etype.employee_type_id
                                                   AND etype.is_deleted = 0
      WHERE      eoa.is_latest = '1'
                 AND eoa.addr_type = 'P'
                 AND eoa.is_deleted = 0
                 AND eoa.effective_date <= GETDATE ()
                 AND aoe.eor_id = @Peor
                 AND (isnull(@Phiredate_From, '') = ''
                       OR @Phiredate_From <= eor.eor_hire_date)
                 AND (isnull(@Phiredate_To, '') = ''
                       OR @Phiredate_To >= eor.eor_hire_date)
                 AND (isnull(@Pstatus, 'X') = 'X'
                       OR @Pstatus = eor.status)
                 AND (isnull(@Pemployeetype_From, '') = ''
                       OR etype.employee_type_id IN (SELECT *
                                                     FROM   #tmp_employee_type_id))
                 AND (isnull(@Pstatecoderange_From, '') = ''
                       OR @Pstatecoderange_From = eoa.state)

      IF OBJECT_ID('tempdb..#nHireGrossEmployees') IS NOT NULL
        DROP TABLE #nhiregrossemployees;

      SELECT     
                 psheet.eor_employee_id,
				 ig.is_checks_printed
      INTO       #nhiregrossemployees
      FROM      Capspay.Ps_Pay_Sheet psheet
      INNER JOIN #nhire ON #nhire.eor_employee_id = psheet.eor_employee_id
                           AND psheet.is_deleted = 0
	  INNER JOIN Capspay.pr_invoice_group ig
	  ON psheet.invoice_group_id = ig.Invoice_Group_Id
	  AND ig.is_deleted = 0
	  GROUP BY psheet.Eor_Employee_Id, ig.is_checks_printed
      ORDER      BY
        psheet.eor_employee_id;

	  IF (@Pradiobutton = 'Yes')
		  DELETE FROM #nhiregrossemployees WHERE is_checks_printed = 0;

      CREATE TABLE #treport
        (
           xsortby        VARCHAR(50),
           cempno         VARCHAR(45),
           clname         VARCHAR(45),
           cinitial       VARCHAR(2),
           cfname         VARCHAR(45),
           cdeptno        VARCHAR(45),
           cssn           VARCHAR(15),
           dhire          DATE,
           caddr1         VARCHAR(50),
           caddr2         VARCHAR(50),
           ccity          VARCHAR(40),
           cstate         VARCHAR(2),
           czip           VARCHAR(10),
           status         VARCHAR(2),
           -- additional columns for AM variables
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(50),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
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
              status,
              -- additional columns for AM variables    
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     DISTINCT
                 @Psortby,
                 eormast.ssn AS cempno,
                 eormast.last_name,
                 eormast.middle_initial,
                 eormast.first_name,
                 NULL AS cdeptno,
                 (CASE
                    WHEN LEN(eormast.ssn) = 9 THEN
                      concat(LEFT(eormast.ssn, 3), '-', SUBSTRING(eormast.ssn, 4, 2), '-', RIGHT(eormast.ssn, 4))
                    ELSE
                      eormast.ssn
                  END) AS cssn,
                 eoree.eor_hire_date,
                 eoradd.addr_line_1,
                 eoradd.addr_line_2,
                 eoradd.city,
                 eoradd.state,
                 eoradd.zip,
                 eoree.status,
                 concat(ssuser.first_name, ' ', ssuser.last_name) AS AM_cReportUser,
                 aaeor.corp_name AS AM_cCompany,
                 'New Hire Report' AS AM_cTitle,
                 CASE @Pprintparams
                   WHEN 1 THEN
                     @Paramstr
                   ELSE
                     ''
                 END
      FROM       #nhire t1
      INNER JOIN Capspay.Eo_Eor_Employee eoree ON t1.eor_employee_id = eoree.eor_employee_id
                                                  AND eoree.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Address eoradd ON t1.eor_employee_address_id = eoradd.eor_employee_address_id
                                                           AND eoradd.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master eormast ON eormast.eor_employee_master_id = eoree.eor_employee_master_id
                                                           AND eormast.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor aaeor ON eoree.eor_id = aaeor.eor_id
      LEFT JOIN  #nhiregrossemployees newee ON newee.eor_employee_id = t1.eor_employee_id
      LEFT JOIN  Capspay.Sys_Security_User ssuser ON ssuser.security_user_id = @Puserid
      WHERE      (isnull(@Pradiobutton, 'No') = 'No'
                   OR newee.eor_employee_id IS NOT NULL)


	  UPDATE #treport 
	  SET cfname = REPLACE(ISNULL(cfname, ''), '''', ''); -- remove apostrophe from first name

	  UPDATE #treport 
	  SET clname = REPLACE(ISNULL(clname, ''), '''', ''); -- remove apostrophe from first name

	  UPDATE #treport 
	  SET cfname = REPLACE(ISNULL(cfname, ''), '"', '');  -- remove double quote from first name

	  UPDATE #treport 
	  SET clname = REPLACE(ISNULL(clname, ''), '"', '');  -- remove double quote from first name


      SELECT xsortby,
             cempno,
             UPPER(clname) AS clname,
             UPPER(cinitial) AS cinitial,
             UPPER(cfname) AS cfname,
             cdeptno,
             cssn,
             format(dhire, 'M/d/y') AS dhire,
             UPPER(caddr1) AS caddr1,
             UPPER(caddr2) AS caddr2,
             UPPER(ccity) AS ccity,
             UPPER(cstate) AS cstate,
             czip,
             status,
             -- additional columns for AM variables
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #treport
      ORDER  BY
        CASE @Psortby
          WHEN 'Last Name' THEN
            clname
          WHEN 'Employee #' THEN
            cempno
          WHEN 'Hire Date + Employee #' THEN
            CAST(dhire AS VARCHAR)
          WHEN 'Hire Date + Last Name' THEN
            CAST(dhire AS VARCHAR)
          ELSE
            CAST(dhire AS VARCHAR)
        END ASC,
        CASE @Psortby
          WHEN 'Last Name' THEN
            cfname
          WHEN 'Hire Date + Employee #' THEN
            cempno
          WHEN 'Hire Date + Last Name' THEN
            clname
          ELSE
            clname
        END ASC

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#nHire') IS NOT NULL
        DROP TABLE #nhire

      IF OBJECT_ID('tempdb..#nHireGrossEmployees') IS NOT NULL
        DROP TABLE #nhiregrossemployees

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport
  ----------------------------------------------------------------------------------------------------
  END 
