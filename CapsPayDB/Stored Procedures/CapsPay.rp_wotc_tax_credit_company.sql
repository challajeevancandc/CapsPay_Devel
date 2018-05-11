SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

CREATE PROCEDURE [CapsPay].[rp_wotc_tax_credit_company] (@P_Office                TINYINT,
                                                         @P_Client_Id             VARCHAR(Max),
                                                         @P_Project_Id            VARCHAR(Max),
                                                         @P_Invoice_Group_Id_From BIGINT,
                                                         @P_Invoice_Group_Id_To   BIGINT,
                                                         @P_Invoice_Num_From      BIGINT,
                                                         @P_Invoice_Num_To        BIGINT,
                                                         @P_Batch_From            BIGINT,
                                                         @P_Batch_To              BIGINT,
                                                         @P_Ssn_From              VARCHAR(10),
                                                         @P_Ssn_To                VARCHAR(10),
                                                         @P_Invoice_Date_From     DATE,
                                                         @P_Invoice_Date_To       DATE,
                                                         @P_Work_Date_From        DATE,
                                                         @P_Work_Date_To          DATE,
                                                         @P_Check_Date_From       DATE,
                                                         @P_Check_Date_To         DATE,
                                                         @P_Aggregate_By          VARCHAR(50),
                                                         @P_Order_By              VARCHAR(50),
                                                         @P_Eor_Id                TINYINT,
                                                         @P_User_Id               INT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

  /*
  
  DECLARE @RC int
  DECLARE @P_Office tinyint
  DECLARE @P_Client_Id varchar(max) = '12276'
  DECLARE @P_Project_Id varchar(max)
  DECLARE @P_Invoice_Group_Id_From bigint
  DECLARE @P_Invoice_Group_Id_To bigint
  DECLARE @P_Invoice_Num_From bigint = 1000755589
  DECLARE @P_Invoice_Num_To bigint = 1000755589
  DECLARE @P_Batch_From bigint
  DECLARE @P_Batch_To bigint
  DECLARE @P_Ssn_From varchar(10)
  DECLARE @P_Ssn_To varchar(10)
  DECLARE @P_Invoice_Date_From date
  DECLARE @P_Invoice_Date_To date
  DECLARE @P_Work_Date_From date
  DECLARE @P_Work_Date_To date
  DECLARE @P_Check_Date_From date
  DECLARE @P_Check_Date_To date
  DECLARE @P_Aggregate_By varchar(50) = 'INVOICE'
  DECLARE @P_Order_By varchar(50) = 'SSN'
  DECLARE @P_Eor_Id tinyint = 1
  DECLARE @P_User_Id int = 707
  
  EXECUTE @RC = [CapsPay].[rp_wotc_tax_credit_company] 
     @P_Office
    ,@P_Client_Id
    ,@P_Project_Id
    ,@P_Invoice_Group_Id_From
    ,@P_Invoice_Group_Id_To
    ,@P_Invoice_Num_From
    ,@P_Invoice_Num_To
    ,@P_Batch_From
    ,@P_Batch_To
    ,@P_Ssn_From
    ,@P_Ssn_To
    ,@P_Invoice_Date_From
    ,@P_Invoice_Date_To
    ,@P_Work_Date_From
    ,@P_Work_Date_To
    ,@P_Check_Date_From
    ,@P_Check_Date_To
    ,@P_Aggregate_By
    ,@P_Order_By
    ,@P_Eor_Id
    ,@P_User_Id
  GO
  
  
  select ig.pay_date, inv.invoice_num, ba.batch_id, p.project_id, inv.Invoice_Balance
  from capspay.pr_invoice_group ig
  join capspay.pr_invoice inv
  	on ig.invoice_group_id = inv.invoice_group_id
  	and ig.is_deleted = 0
  	and inv.is_deleted = 0
  join capspay.pa_batch ba
  	on inv.invoice_id = ba.invoice_id
  	and ba.is_deleted = 0
  join capspay.cl_project p
  	on ba.project_id = p.project_id
  	and p.is_deleted = 0
  	and p.client_id = '12276'
  */
      --  temp tables and variables
      -- Development
      DECLARE @V_User_Name VARCHAR(100);
      DECLARE @V_Eor_Name VARCHAR(45);
      DECLARE @V_Logo_Path VARCHAR(200);
      DECLARE @Sql NVARCHAR(Max);
      DECLARE @V_Print_Params VARCHAR(Max);
      DECLARE @V_Pay_Sheets INT
      DECLARE @V_Min_Work_Date DATE
      DECLARE @V_Max_Work_Date DATE
      DECLARE @V_Date_Diff INT
      DECLARE @I INT=0
      DECLARE @J INT=0
      DECLARE @V_File_Name VARCHAR(200)
      DECLARE @V_Export_Path VARCHAR(250)

      SELECT @V_File_Name = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(isnull(corp_name, ''), ',', ''), '.', ''), '\', ''), '/', ''), ':', ''), ' ', '-')
      FROM   Capspay.Aa_Eor
      WHERE  eor_id = @P_Eor_Id;

      SET @V_File_Name = @V_File_Name + '_' + '17520' + '_'
                         + format(GETDATE(), 'yyyyMMdd_HHmmss') + '_'
                         + '{FILE_TYPE}' + '_' + '0001.txt'

      /*
      {FILETYPE} values:  EMPLOYEEPAYROLL, LOCATION, PAYCODE, ORGANIZATION, INTEGRITY
      */
      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from dev IDE, not Application
        BEGIN
            SET @P_Office = NULL;
            SET @P_Client_Id = NULL;
            SET @P_Project_Id = NULL;
            SET @P_Invoice_Group_Id_From = NULL;
            SET @P_Invoice_Group_Id_To = NULL;
            SET @P_Invoice_Num_From = NULL;
            SET @P_Invoice_Num_To = NULL;
            SET @P_Batch_From = 58808;
            SET @P_Batch_To = 58808;
            SET @P_Ssn_From = NULL;
            SET @P_Ssn_To = NULL;
            SET @P_Invoice_Date_From = NULL;
            SET @P_Invoice_Date_To = NULL;
            SET @P_Work_Date_From = NULL;
            SET @P_Work_Date_To = NULL;
            SET @P_Check_Date_From = NULL;
            SET @P_Check_Date_To = NULL;
            SET @P_Aggregate_By = 'Invoice';
            SET @P_Order_By = 'Check';
            SET @P_Eor_Id = '1';
            SET @P_User_Id = 1799;
        END;

      IF isnull(@P_Aggregate_By, '') = ''
        SET @P_Aggregate_By = 'Invoice';

      SET @V_User_Name = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id);
      SET @V_Eor_Name = (SELECT corp_name
                         FROM   Capspay.Aa_Eor
                         WHERE  eor_id = @P_Eor_Id
                                AND is_deleted = 0);
      SET @V_Logo_Path = (SELECT isnull(logo_path, 'CAPSUniversalLogo.jpg')
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @P_Eor_Id
                                 AND is_deleted = 0);

      --  cleanup
      IF OBJECT_ID('tempdb..#tmpCRKeys') IS NOT NULL
        DROP TABLE #tmpcrkeys;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#output') IS NOT NULL
        DROP TABLE #output;

      IF OBJECT_ID('tempdb..#pr_detail') IS NOT NULL
        DROP TABLE #pr_detail;

      IF OBJECT_ID('tempdb..#pr_agg') IS NOT NULL
        DROP TABLE #pr_agg;

      IF OBJECT_ID('tempdb..#ee_info') IS NOT NULL
        DROP TABLE #ee_info;

      IF OBJECT_ID('tempdb..#employeepayroll') IS NOT NULL
        DROP TABLE #employeepayroll;

      CREATE TABLE #tmpcrkeys
        (
           table_id             BIGINT IDENTITY,
           pay_sheet_id         BIGINT,
           eor_employee_id      BIGINT,
           pay_date             DATETIME,
           is_corp              SMALLINT,
           is_feature           SMALLINT,
           pay_sheet_id_payment BIGINT,
           sheet_check_number   BIGINT,
           employerlocationid   VARCHAR(20),
           client_id            BIGINT,
           am_customer_num      VARCHAR(15),
           fein                 VARCHAR(10) DEFAULT '',
           sein                 VARCHAR(10) DEFAULT '',
           entityname           VARCHAR(50) DEFAULT '',
           internallocationname VARCHAR(50) DEFAULT '',
           externallocationname VARCHAR(50) DEFAULT '',
           locationtype         VARCHAR(50) DEFAULT '',
           dateopened           DATE,
           dateclosed           DATE,
           street               VARCHAR(50) DEFAULT '',
           city                 VARCHAR(50) DEFAULT '',
           state                VARCHAR(2) DEFAULT '',
           postalcode           VARCHAR(10) DEFAULT '',
           phonenumber          VARCHAR(20) DEFAULT '',
           faxnumber            VARCHAR(20) DEFAULT '',
           emailaddress         VARCHAR(100) DEFAULT '',
           contactname          VARCHAR(100) DEFAULT '',
           contactstreet        VARCHAR(50) DEFAULT '',
           contactcity          VARCHAR(50) DEFAULT '',
           contactstate         VARCHAR(15) DEFAULT '',
           contactpostalcode    VARCHAR(10) DEFAULT '',
           contactphonenumber   VARCHAR(20) DEFAULT '',
           contactfaxnumber     VARCHAR(20) DEFAULT '',
           contactemailaddress  VARCHAR(100) DEFAULT '',
           eor_id               INT,
           PRIMARY KEY ( table_id )
        );

      CREATE INDEX Ix_tmpcrkeys_pay_sheet_id
        ON #tmpcrkeys(pay_sheet_id)

      CREATE INDEX Ix_tmpcrkeys_pay_sheet_id_payment
        ON #tmpcrkeys(pay_sheet_id_payment)

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      INSERT #tmpcrkeys
             (pay_sheet_id,
              eor_employee_id,
              pay_date,
              is_corp,
              is_feature,
              pay_sheet_id_payment,
              sheet_check_number,
              employerlocationid,
              client_id,
              am_customer_num,
              eor_id,
              fein,
              entityname,
              street,
              city,
              state,
              postalcode,
              phonenumber,
              contactname,
              contactstreet,
              contactcity,
              contactstate,
              contactpostalcode,
              contactphonenumber,
              contactfaxnumber,
              internallocationname,
              externallocationname)
      SELECT     DISTINCT
                 ps.pay_sheet_id,
                 ps.eor_employee_id,
                 COALESCE(ig.pay_date, ig.finalized_date) AS as_of_date,
                 CASE
                   WHEN ps.eor_loan_out_corp_id IS NULL THEN
                     0
                   ELSE
                     1
                 END AS is_corp,
                 CASE
                   WHEN cl_type.client_type = 'FEATURE' THEN
                     1
                   ELSE
                     0
                 END AS is_feature,
                 COALESCE(psReissue.pay_sheet_id, ps.pay_sheet_id) AS pay_sheet_id_payment,
                 isnull(COALESCE(psReissue.check_number, ps.check_number), '0') AS sheet_check_number,
                 cl.am_customer_num,
                 cl.client_id,
                 cl.am_customer_num,
                 ig.eor_id,
                 REPLACE(REPLACE(eor.fed_id, '-', ''), '.', ''),
                 eor.legal_name,
                 eor.addr_line_1,
                 eor.city,
                 eor.state,
                 eor.zip,
                 office.phone,
                 office.process_center_name,
                 office.addr_line_1,
                 office.addr_city,
                 office.addr_state,
                 office.addr_zip,
                 office.phone,
                 office.fax,
                 'CAPS Payroll',
                 'Cast & Crew Entertainment Services, LLC'
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON pb.office_id = office.office_id
                                             AND office.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
                                                AND emp.is_deleted = 0
      LEFT JOIN  Capspay.Ps_Pay_Sheet psReissue ON psReissue.pay_sheet_reprint_id = ps.pay_sheet_id
                                                   AND psReissue.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = cl.client_type_id
                                                   AND cl_type.is_deleted = 0
      WHERE      ig.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Num_From IS NULL
                       OR (inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To))
                 AND (@P_Batch_From IS NULL
                       OR (pb.batch_id BETWEEN @P_Batch_From AND @P_Batch_To))
                 AND (@P_Ssn_From IS NULL
                       OR (ps.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                 AND (@P_Office IS NULL
                       OR (office.office_id = @P_Office))
                 AND (@P_Client_Id IS NULL
                       OR (Cl.client_id IN (SELECT *
                                            FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (ig.pay_date >= @P_Invoice_Date_From
                           AND ig.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Work_Date_From IS NULL
                       OR (tch.start_of_week BETWEEN @P_Work_Date_From AND @P_Work_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (ig.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To))
                 AND (ig.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Num_From IS NOT NULL
                                AND @P_Invoice_Num_From = @P_Invoice_Num_To)
                            OR (@P_Batch_From IS NOT NULL
                                AND @P_Batch_From = @P_Batch_To)))
                 AND ig.is_deleted = 0

      SELECT k.pay_sheet_id,
             k.pay_date,
             tch.eor_employee_id,
             tcg.g_calc_pay_rate AS pay_rate,
             CAST(iif(isnull(tcg.g_mult, 0.0) = 0, 100.0, tcg.g_mult) AS DECIMAL(18, 6)) AS multiplier,
             CAST (((isnull(tcg.g_calc_pay_rate, 0) * iif(isnull(tcg.g_mult, 0) = 0, 100.0, tcg.g_mult)) / 100.0) AS DECIMAL(18, 6)) AS effective_pay_rate,
             -- (ISNULL(tcg.g_calc_pay_rate, 0) * IIF(ISNULL(tcg.g_mult, 0) = 0, 100.0, tcg.g_mult)) / 100.00) as effective_pay_rate,
             tcg.g_hours AS units,
             tcg.g_gross AS gross,
             tcg.pay_type_id,
             tcg.work_start_date,
             tcg.work_end_date,
             pt.pay_type,
             pt.description AS pay_type_description,
             tcg.schedule_occupation_id,
             socc.occ_code,
             socc.description AS JobTitle
      INTO   #pr_detail
      FROM   #tmpcrkeys k
      JOIN   [CapsPay].Ps_Pay_Sheet ps (Nolock) ON k.pay_sheet_id = ps.pay_sheet_id
                                                   AND ps.is_deleted = 0
      JOIN   [CapsPay].Tc_Timecard_Header tch (Nolock) ON ps.pay_sheet_id = tch.pay_sheet_id
                                                          AND tch.is_deleted = 0
      JOIN   [CapsPay].Tc_Timecard_Gross tcg (Nolock) ON tch.timecard_header_id = tcg.timecard_header_id
                                                         AND tcg.is_deleted = 0
      JOIN   [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON ps.eor_employee_id = eor_emp.eor_employee_id
                                                           AND eor_emp.is_deleted = 0
      JOIN   [CapsPay].Pr_Pay_Type pt (Nolock) ON pt.pay_type_id = tcg.pay_type_id
                                                  AND pt.is_deleted = 0
      JOIN   [CapsPay].Hg_Schedule_Occupation socc ON socc.schedule_occupation_id = tcg.schedule_occupation_id
                                                      AND socc.is_deleted = 0

      SELECT -- pay_sheet_id, 
      MIN(pay_date) AS PaycheckDate,
      eor_employee_id,
      MAX(pay_rate) HourlyRate,
      MAX(effective_pay_rate) effective_pay_rate,
      SUM(units) Hours,
      SUM(gross) Wages,
      -- pay_type_id,
      MIN(work_start_date) PayPeriodStartDate,
      MAX(work_end_date) PayPeriodEndDate,
      DATEDIFF(D, MIN(work_start_date), MAX(work_end_date))
      + 1 AS work_days,
      SPACE(10) AS PayCode,
      SPACE(10) AS ApplicantID,
      -- pay_type,
      -- pay_type_description,
      -- schedule_occupation_id,
      MAX(occ_code) occ_code,
      MAX(jobtitle) JobTitle,
      'PT' AS EmploymentType,
      'H' AS WageType
      INTO   #pr_agg
      FROM   #pr_detail
      GROUP  BY --pay_sheet_id, 
        eor_employee_id -- effective_pay_rate, pay_rate, pay_type_id, pay_type, pay_type_description, schedule_occupation_id, 
      -- occ_code, job_description
      ORDER  BY
        eor_employee_id

      UPDATE #pr_agg
      SET    employmenttype = 'FT'
      WHERE  work_days BETWEEN 1 AND 7
             AND hours > 30;

      UPDATE #pr_agg
      SET    employmenttype = 'FT'
      WHERE  work_days BETWEEN 8 AND 14
             AND hours > 60;

      UPDATE #pr_agg
      SET    employmenttype = 'FT'
      WHERE  work_days BETWEEN 15 AND 21
             AND hours > 90;

      UPDATE #pr_agg
      SET    employmenttype = 'FT'
      WHERE  work_days BETWEEN 22 AND 28
             AND hours > 120;

      UPDATE #pr_agg
      SET    employmenttype = 'FT'
      WHERE  work_days BETWEEN 29 AND 31
             AND hours > 130;

      UPDATE #pr_agg
      SET    wagetype = 'S'
      WHERE  hours = 1
             AND work_days > 4
             AND ((wages / (CASE
                              WHEN hours = 0 THEN
                                1
                              ELSE
                                hours
                            END)) > 14)

      SELECT DISTINCT
             k.eor_employee_id,
             em.ssn,
             isnull(em.birth_date, CAST('1900-01-01' AS DATE)) AS DateOfBirth,
             isnull(em.first_name, SPACE(45)) AS FirstName,
             isnull(em.last_name, SPACE(45)) AS LastName,
             isnull(em.middle_initial, SPACE(2)) AS MiddleName,
             LTRIM(RTRIM(isnull(ea.addr_line_1, SPACE(45))))
             + CASE WHEN LEN(LTRIM(RTRIM(isnull(ea.addr_line_2, SPACE(45))))) > 1 THEN ', ' ELSE '' END
             + LTRIM(RTRIM(isnull(ea.addr_line_2, SPACE(45)))) AS Street,
             isnull(ea.city, SPACE(45)) AS city,
             isnull(ea.state, SPACE(2)) AS state,
             isnull(ea.zip, SPACE(5)) AS PostalCode,
             CAST('1900-01-01' AS DATE) AS OriginalHireDate,
             CAST('1900-01-01' AS DATE) AS RehireDate,
             CAST('1900-01-01' AS DATE) AS TerminationDate,
             isnull(em.home_department, SPACE(10)) AS DepartmentNumber,
             SPACE(50) AS DepartmentName,
             k.employerlocationid,
             k.fein
      INTO   #ee_info
      FROM   #tmpcrkeys k
      JOIN   Capspay.Eo_Eor_Employee ee ON k.eor_employee_id = ee.eor_employee_id
                                           AND ee.is_deleted = 0
      JOIN   Capspay.Eo_Eor_Employee_Address ea ON ee.eor_employee_id = ea.eor_employee_id
                                                   AND ea.is_deleted = 0
                                                   AND ea.is_latest = 1
                                                   AND ea.addr_type = 'P'
      JOIN   Capspay.Eo_Eor_Employee_Master em ON ee.eor_employee_master_id = em.eor_employee_master_id
                                                  AND em.is_deleted = 0

      UPDATE #ee_info
      SET    departmentname = p.proj_name
      FROM   #tmpcrkeys k
             JOIN #ee_info e ON k.eor_employee_id = e.eor_employee_id
             JOIN Capspay.Ps_Pay_Sheet ps ON k.pay_sheet_id = ps.pay_sheet_id
                                             AND ps.is_deleted = 0
             JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                 AND ig.is_deleted = 0
             JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                            AND inv.is_deleted = 0
             JOIN Capspay.Pa_Batch ba ON ba.invoice_id = inv.invoice_id
                                         AND ba.is_deleted = 0
             JOIN Capspay.Cl_Project p ON ba.project_id = p.project_id
                                          AND p.is_deleted = 0

      UPDATE #ee_info
      SET    originalhiredate = COALESCE(rh.client_hire_date, ee.[eor_hire_date]),
             rehiredate = rh.rehire_date,
             terminationdate = ee.term_date
      FROM   #tmpcrkeys K
             JOIN #ee_info e ON e.eor_employee_id = k.eor_employee_id
             JOIN Capspay.Eo_Eor_Employee ee ON e.eor_employee_id = ee.eor_employee_id
                                                AND ee.is_deleted = 0
             LEFT JOIN [CapsPay].[Eo_Eor_Employee_Client_Rehire] rh ON rh.eor_employee_id = e.eor_employee_id
                                                                       AND rh.client_id = k.client_id

      SELECT e.eor_employee_id AS EmployeeID,
             e.ssn,
             e.dateofbirth,
             e.firstname,
             e.lastname,
             e.middlename,
             e.street,
             e.city,
             e.state,
             e.postalcode,
             e.originalhiredate,
             e.rehiredate,
             e.terminationdate,
             e.departmentnumber,
             e.departmentname,
             e.fein,
             e.employerlocationid,
             pr.*,
             1200000000
             + row_number() OVER (ORDER BY ssn, paycheckdate) AS Sort_Order
      INTO   #employeepayroll
      FROM   #ee_info e
      JOIN   #pr_agg pr ON e.eor_employee_id = pr.eor_employee_id

      CREATE TABLE #output
        (
           file_type     VARCHAR(20) NOT NULL DEFAULT '',
           file_location VARCHAR(250) NOT NULL DEFAULT '',
           file_name     VARCHAR(250) NOT NULL DEFAULT '',
           sort_order    BIGINT NOT NULL DEFAULT 0,
           data          VARCHAR(Max) NOT NULL DEFAULT ''
        );

      INSERT INTO #output
                  (file_type,
                   file_location,
                   file_name,
                   sort_order,
                   data)
      SELECT 'LOCATION',
             '\\colodata.capsop.local\sftp\LAFC\WOTC\',
             REPLACE(@V_File_Name, '{FILE_TYPE}', 'LOCATION'),
             1,
'EmployerLocationID|FEIN|SEIN|EntityName|InternalLocationName|ExternalLocationName|LocationType|DateOpened|DateClosed|Street|City|State|PostalCode|PhoneNumber|FaxNumber|EmailAddress|ContactName|ContactStreet|ContactCity|ContactState|ContactPostalCode|ContactPhoneNumber|ContactFaxNumber|ContactEmailAddress'

    INSERT INTO #output
                (file_type,
                 file_location,
                 file_name,
                 sort_order,
                 data)
    SELECT TOP 1 'LOCATION',
                 '\\colodata.capsop.local\sftp\LAFC\WOTC\',
                 REPLACE(@V_File_Name, '{FILE_TYPE}', 'LOCATION'),
                 2,
                 concat(employerlocationid, '|', fein, '|', sein, '|', entityname, '|', internallocationname, '|', externallocationname, '|', locationtype, '|', dateopened, '|', dateclosed, '|',
                 street,
                 '|', city, '|'
                 , state, '|', LEFT(postalcode, 5), '|', phonenumber, '|', faxnumber, '|', emailaddress, '|', contactname, '|', contactstreet, '|', contactcity, '|', contactstate, '|', LEFT(
                 contactpostalcode, 5), '|',
                 contactphonenumber, '|', contactfaxnumber, '|', contactemailaddress)
    FROM   #tmpcrkeys

    INSERT INTO #output
                (file_type,
                 file_location,
                 file_name,
                 sort_order,
                 data)
    SELECT 'EMPLOYEEPAYROLL',
           '\\colodata.capsop.local\sftp\LAFC\WOTC\',
           REPLACE(@V_File_Name, '{FILE_TYPE}', 'EMPLOYEEPAYROLL'),
           1000000000,
'SSN|EmployeeID|DateOfBirth|FirstName|MiddleName|LastName|Street|City|State|PostalCode|OriginalHireDate|RehireDate|TerminationDate|JobTitle|DepartmentNumber|DepartmentName|EmployerLocationID|FEIN|PayPeriodStartDate|PayPeriodEndDate|PaycheckDate|Hours|Wages|HourlyRate|EmploymentType|PayCode|ApplicantId|WageType'

    INSERT INTO #output
                (file_type,
                 file_location,
                 file_name,
                 sort_order,
                 data)
    SELECT 'EMPLOYEEPAYROLL',
           '\\colodata.capsop.local\sftp\LAFC\WOTC\',
           REPLACE(@V_File_Name, '{FILE_TYPE}', 'EMPLOYEEPAYROLL'),
           sort_order,
           concat(ssn, '|', employeeid, '|', format(dateofbirth, 'yyyyMMdd'), '|', LTRIM(firstname), '|', LTRIM(middlename), '|', LTRIM(lastname), '|', street, '|', city, '|', state, '|',
           LEFT(postalcode, 5),
           '|', format(originalhiredate, 'yyyyMMdd'), '|', format(rehiredate, 'yyyyMMdd'), '|', format(terminationdate, 'yyyyMMdd'), '|', jobtitle, '|', LTRIM(departmentnumber), '|', departmentname,
           '|',
           employerlocationid, '|', fein, '|', format(payperiodstartdate, 'yyyyMMdd'), '|', format(payperiodenddate, 'yyyyMMdd'), '|', format(paycheckdate, 'yyyyMMdd'), '|', hours, '|', wages, '|',
           hourlyrate,
           '|', employmenttype, '|', LTRIM(paycode), '|', LTRIM(applicantid), '|', wagetype)
    FROM   #employeepayroll

    SELECT *
    FROM   #output;

    --  cleanup
    IF OBJECT_ID('tempdb..#tmpCRKeys') IS NOT NULL
      DROP TABLE #tmpcrkeys;

    IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
      DROP TABLE #tmp_client_id;

    IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
      DROP TABLE #tmp_project_id;

    IF OBJECT_ID('tempdb..#output') IS NOT NULL
      DROP TABLE #output;

    IF OBJECT_ID('tempdb..#pr_detail') IS NOT NULL
      DROP TABLE #pr_detail;

    IF OBJECT_ID('tempdb..#pr_agg') IS NOT NULL
      DROP TABLE #pr_agg;

    IF OBJECT_ID('tempdb..#ee_info') IS NOT NULL
      DROP TABLE #ee_info;

    IF OBJECT_ID('tempdb..#employeepayroll') IS NOT NULL
      DROP TABLE #employeepayroll;
END;

Go

GRANT EXECUTE ON [Capspay].[rp_wotc_tax_credit_company] TO [db_executor]

Go 
