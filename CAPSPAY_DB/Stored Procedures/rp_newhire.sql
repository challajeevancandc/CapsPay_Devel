SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE capspay.rp_newhire

									@P_StateCodeRange_from VARCHAR(2),
                                    @P_StateCodeRange_to   VARCHAR(2),
                                    @P_EmployeeType_from   VARCHAR(5),
                                    @P_EmployeeType_to     VARCHAR(5),
                                    @P_HireDate_from       VARCHAR(50),
                                    @P_HireDate_to         VARCHAR(50),
                                    @P_Status              VARCHAR(2),
                                    @P_SortBy              VARCHAR(50),
                                    @P_RadioButton         VARCHAR(3),
                                    @P_PrintParams         SMALLINT,
                                    @P_UserId              BIGINT,
                                    @P_eor                 BIGINT
AS BEGIN -- this starts the stored procedure
SET NOCOUNT ON; -- does not display informative messages
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; -- read data thats not committed to database

IF isnull(CONVERT(VARCHAR, @p_eor), '') = ''
        BEGIN
            SET @P_eor = '57'
            SET @P_StateCodeRange_from = 'CA'
            SET @P_StateCodeRange_to = 'CA'
            SET @P_HireDate_from = '2013-2-01'
            SET @P_HireDate_to = '2013-2-08'
            SET @P_Status = 'A'
            SET @P_RadioButton = 'No'
            SET @P_SortBy = 'Hire Date + Last Name'
            SET @P_UserId = 8
            SET @P_PrintParams = 0
        END
DECLARE	@ParamStr VARCHAR(MAX)	
      SET @ParamStr = ''

      IF @P_eor IS NOT NULL
        SET @ParamStr =concat(@ParamStr, 'Corp: ', (SELECT corp_name
                                                              FROM   capspay.aa_eor
                                                              WHERE  Eor_Id = @P_eor), ';    ')

      IF @P_StateCodeRange_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'State Code: ', @P_StateCodeRange_from)

            IF @P_StateCodeRange_to IS NOT NULL
               AND @P_StateCodeRange_to != @P_StateCodeRange_from
              SET @ParamStr =concat(@ParamStr, ' to ', @P_StateCodeRange_to, ';   ')
            ELSE
              SET @ParamStr =concat(@ParamStr, ';    ')
        END

      IF @P_EmployeeType_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Employee Type: ', @P_EmployeeType_from)

            IF @P_EmployeeType_to IS NOT NULL
               AND @P_EmployeeType_to != @P_EmployeeType_from
              SET @ParamStr = concat(@ParamStr, ' to ', @P_EmployeeType_to, ';   ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_HireDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Hire Date: ', format(CAST(@P_HireDate_from AS DATE), 'MM/dd/yyyy'))

            IF @P_HireDate_to IS NOT NULL
               AND @P_HireDate_to != @P_HireDate_from
              SET @ParamStr =concat(@ParamStr, ' to ', format(CAST(@P_HireDate_to AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr =concat(@ParamStr, ';    ')
        END

      IF @P_RadioButton IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Supress Zero Earnings: ', @P_RadioButton)
      ELSE
        SET @ParamStr = concat(@ParamStr, ';    ')

      IF @P_Status IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Satus: ', @P_Status)
      ELSE
        SET @ParamStr = concat(@ParamStr, ';    ')

      IF @P_SortBy IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Sort By: ', @P_SortBy)
      ELSE
        SET @ParamStr = concat(@ParamStr, ';    ')

      -- Temp tables
      IF OBJECT_ID('tempdb..#nHire') IS NOT NULL
        DROP TABLE #nHire

      IF OBJECT_ID('tempdb..#nHireGrossEmployees') IS NOT NULL
        DROP TABLE #nHireGrossEmployees

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport


SELECT DISTINCT 
	eor.Eor_Employee_Id
	,eoa.Eor_Employee_Address_Id
INTO #nhire
FROM
	capspay.eo_eor_employee eor
INNER JOIN
	capspay.eo_eor_employee_address eoa ON eor.Eor_Employee_Id = eoa.Eor_Employee_Id
			AND eor.Is_Deleted = 0 
INNER JOIN
	capspay.Aa_Eor aoe ON eor.Eor_Id = aoe.Eor_Id
			AND aoe.Is_Deleted = 0
INNER JOIN
	capspay.Aa_Employee_Type etype ON eor.Employee_Type_Id = etype.Employee_Type_Id
			AND etype.Is_Deleted = 0 
WHERE
	eoa.Is_Latest = '1'
AND 
	eoa.Addr_Type = 'P'
AND
	eoa.Is_Deleted = 0
AND
	eoa.Effective_Date <= GETDATE ()
AND
	               aoe.eor_id = @P_eor
                 AND (isnull(@P_HireDate_from, '') = ''
                       OR @P_HireDate_from <= eor.eor_hire_date)
                 AND (isnull(@P_HireDate_to, '') = ''
                       OR @P_HireDate_to >= eor.eor_hire_date)
                 AND (isnull(@P_Status, 'X') = 'X'
                       OR @P_Status = eor.status)
                 AND (isnull(@P_EmployeeType_from, '') = ''
                       OR @P_EmployeeType_from <= etype.employee_type)
                 AND (isnull(@P_EmployeeType_to, '') = ''
                       OR @P_EmployeeType_to >= etype.employee_type)
                 AND (isnull(@P_StateCodeRange_from, '') = ''
                       OR @P_StateCodeRange_from <= eoa.state)
                 AND (isnull(@P_StateCodeRange_to, '') = ''
                       OR @P_StateCodeRange_to >= eoa.state);

  IF OBJECT_ID('tempdb..#nHireGrossEmployees') IS NOT NULL
        DROP TABLE #nHireGrossEmployees;

SELECT DISTINCT 
	psheet.Eor_Employee_Id
INTO #nhiregrossemployees
FROM
	capspay.ps_pay_sheet psheet
INNER JOIN
	#nhire ON #nhire.Eor_Employee_Id = psheet.Pay_Sheet_Id
			AND psheet.Is_Deleted = 0
ORDER BY
	psheet.Eor_Employee_Id;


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
           STATUS         VARCHAR(2),
           -- additional columns for AM variables
           AM_cReportUser VARCHAR(50),
           AM_cCompany    VARCHAR(50),
           AM_cTitle      VARCHAR(50),
           paramStr       VARCHAR(255)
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
              -- additional columns for AM variables    
              AM_cReportUser,
              AM_cCompany,
              AM_cTitle,
              paramStr)
SELECT DISTINCT
	@P_SortBy
	,eormast.ssn AS cempno 
	,eormast.Last_Name
	,eormast.Middle_Initial
	,eormast.First_Name
	,NULL AS cdeptno
    ,(CASE
                    WHEN LEN(eormast.SSN) = 9 THEN
                      concat(LEFT(eormast.SSN, 3), '-', SUBSTRING(eormast.SSN, 4, 2), '-', RIGHT(eormast.SSN, 4))
                    ELSE
                      eormast.SSN
                  END) AS cssn
	,eoree.Eor_Hire_Date
	,eoradd.Addr_Line_1
	,eoradd.Addr_Line_2
	,eoradd.City
	,eoradd.State
	,eoradd.Zip
	,eoree.status
    ,CONCAT(ssuser.first_Name, ' ', ssuser.last_name) AS AM_cReportUser
    ,aaeor.Corp_Code AS AM_cCompany
    ,'New Hire Report' AS AM_cTitle
	,CASE @P_PrintParams
                   WHEN 1 THEN
                     @paramStr
                   ELSE
                     ''
                 END
FROM
	#nhire t1 
INNER JOIN
	capspay.eo_eor_employee eoree ON t1.Eor_Employee_Id = eoree.Eor_Employee_Id
					AND eoree.Is_Deleted = 0	
INNER JOIN
	capspay.eo_eor_employee_address eoradd ON t1.Eor_Employee_Address_Id = eoradd.Eor_Employee_Address_Id
					AND eoradd.Is_Deleted = 0
INNER JOIN
	capspay.eo_eor_employee_master eormast ON eormast.Eor_Employee_Master_Id = eoree.Eor_Employee_Master_Id
					AND eormast.Is_Deleted =0
INNER JOIN
	capspay.Aa_Eor aaeor	ON eoree.Eor_Id = aaeor.Eor_Id
LEFT JOIN
	#nhiregrossemployees newee ON newee.Eor_Employee_Id = t1.Eor_Employee_Id
LEFT JOIN
	capspay.Sys_Security_User ssuser ON ssuser.Security_User_Id = @P_userid
WHERE
	(isnull(@P_RadioButton, 'No') = 'No'
                   OR newee.Eor_Employee_Id IS NOT NULL)

 SELECT xsortby,
             cempno,
             upper(clname) as clname,
             upper(cinitial) as cinitial,
             upper(cfname) as cfname,
             cdeptno,
             cssn,
             format(dhire, 'M/d/y') AS dhire,
             upper(caddr1) as caddr1,
             upper(caddr2) as caddr2,
             upper(ccity) as ccity,
             upper(cstate) as cstate,
             czip,
             STATUS,
             -- additional columns for AM variables
             AM_cReportUser,
             AM_cCompany,
             AM_cTitle,
             paramStr
      FROM   #treport
      ORDER  BY
        CASE @P_SortBy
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
        CASE @P_SortBy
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
        DROP TABLE #nHire

      IF OBJECT_ID('tempdb..#nHireGrossEmployees') IS NOT NULL
        DROP TABLE #nHireGrossEmployees

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport
  ----------------------------------------------------------------------------------------------------
  END 

