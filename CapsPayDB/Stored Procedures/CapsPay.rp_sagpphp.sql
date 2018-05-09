CREATE PROCEDURE [CapsPay].[rp_sagpphp] @Poffice                  TINYINT,
                                        @P_Client_Id              VARCHAR(MAX),
                                        @P_Union_Local_Id         VARCHAR(MAX),
                                        @P_Contract_Id            VARCHAR(MAX),
                                        @P_Project_Id             VARCHAR(MAX),
                                        @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
                                        @P_Invoice_From           BIGINT,
                                        @P_Invoice_To             BIGINT,
                                        @P_Batch_From             BIGINT,
                                        @P_Batch_To               BIGINT,
                                        @P_Invoicedate_From       DATE,
                                        @P_Invoicedate_To         DATE,
                                        @P_Checkdate_From         DATE,
                                        @P_Checkdate_To           DATE,
                                        @P_Period_End_Date        DATE,
                                        @P_Rptfmt                 VARCHAR(50),
                                        @P_User_Id                BIGINT,
                                        @P_Eor_Id                 TINYINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- Development
      DECLARE @V_Field_Delimiter VARCHAR(8000)
      DECLARE @Sql NVARCHAR(MAX);

      IF ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        BEGIN
            SET @Poffice = NULL
            SET @P_Client_Id = NULL
            SET @P_Union_Local_Id = NULL
            SET @P_Contract_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Client_Prod_Job_Num_Id = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Batch_From = NULL
            SET @P_Batch_To = NULL
            SET @P_Invoicedate_From = '2013-02-01'
            SET @P_Invoicedate_To = '2013-03-31'
            SET @P_Checkdate_From = NULL
            SET @P_Checkdate_To = NULL
            SET @P_Period_End_Date = NULL
            --    SET pShowAdjustment = 1;    -- 0 - exclude, 1 - include (default), 2 - adjustments only
            SET @P_Eor_Id = 57 -- set to 57 when finished Dev - used for faster 'Database Verify'    
            SET @P_User_Id = 8
        END

      --  ---------------------------------
      --  check parameters/variables
      --  ---------------------------------
      IF UPPER(@P_Rptfmt) = 'CSV'
        SET @V_Field_Delimiter = '|'
      ELSE
        SET @V_Field_Delimiter = ''

      IF @P_Period_End_Date IS NULL
        SET @P_Period_End_Date = GETDATE()

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#fringe_data') IS NOT NULL
        DROP TABLE #fringe_data

      IF OBJECT_ID('tempdb..#tmpData') IS NOT NULL
        DROP TABLE #tmpdata

      IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL
        DROP TABLE #tmpexport

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_Client_Prod_Job_Num_Id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id BIGINT
        )

      SET @Sql='INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
               + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      /*Read union*/
      CREATE TABLE #tmp_union_id
        (
           union_local_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_union_id Select '
                 + REPLACE(@P_Union_Local_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      /*Read Contract*/
      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_contract_id Select '
                 + REPLACE(@P_Contract_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmpdata
        (
           bene_employer_code VARCHAR(50),
           photo_start_date   DATETIME,
           payroll_end_date   DATETIME,
           batch_number       CHAR(5) DEFAULT '',-- sag use only
           ssn                VARCHAR(10),
           last_name          VARCHAR(50),
           first_name         VARCHAR(50),
           middle_name        VARCHAR(50),
           fedid              VARCHAR(40),
           corp_name          VARCHAR(50),
           union_code         VARCHAR(20),
           activity_code      CHAR(1) DEFAULT '3',
           gross_wages        DECIMAL(18, 2),
           rate_used          DECIMAL(20, 6),
           filler_1           CHAR(1) DEFAULT '',
           earning_type       CHAR(1) DEFAULT '',
           prod_name          VARCHAR(50),
           prod_number        VARCHAR(50),
           episode_name       VARCHAR(50),
           episode_number     VARCHAR(50),
           prod_length        CHAR(1),
           category_code      CHAR(3) DEFAULT '',
           camera_code        CHAR(1) DEFAULT '',
           other_rate         CHAR(1) DEFAULT '',
           project_type       VARCHAR(3) DEFAULT '',
           project_subtype    VARCHAR(3),
           idbenefit_group    BIGINT,
           idclient           BIGINT,
           idproject          BIGINT
        )

      --  output table
      CREATE TABLE #tmpexport
        (
           record_order      INT NOT NULL,
           record_sort_field VARCHAR(100) DEFAULT '' NOT NULL,
           output_record     VARCHAR(1000) DEFAULT '' NOT NULL
        )

      --  ----------------------------------
      --  look for fringe transactions based
      --  on check date, invoice, batch...
      --  ----------------------------------
      SELECT     MAX(cli.client_id) AS idClient,
                 MAX(proj.project_id) AS idProject,
                 ig.invoice_group_id,
                 MAX(pb.work_start_date) AS Work_Start_Date,
                 ps.pay_sheet_id,
                 fr.timecard_header_id,
                 ISNULL(MAX(unLocal.union_local_id), 0) AS idUnionLocal,
                 ISNULL(COALESCE(fr.schedule_occupation_id, tcd.schedule_occupation_id), 0) AS idScheduleOccupation,
                 MAX(ig.pay_date) AS payroll_end_date,
                 ISNULL(CONVERT(VARCHAR, MAX(unContBenefit.union_code)), '') AS union_code,
                 SUM(ISNULL(fr.fringe_quantity, 0)) AS gross_wages,
                 ISNULL(CASE
                          WHEN MAX(lu.description) = '%' THEN
                            (fr.fringe_rate * 100)
                          ELSE
                            fr.fringe_rate
                        END, 0) AS fringe_rate,
                 SPACE(20) AS production_code,
                 ISNULL(CONVERT(VARCHAR, MAX(hgScheduleOcc.occ_code)), '') AS occ_code,
                 MAX(tcd.g_date) AS work_date,
                 CASE
                   WHEN ISNULL(SUM(tcd.hourly_pay_rate), 0.00) != 0 THEN
                     SUM(tcd.hourly_pay_rate)
                   WHEN ISNULL(SUM(tcd.pay_rate), 0.00) != 0 THEN
                     SUM(tcd.pay_rate)
                   WHEN ISNULL(SUM(tch.hourly_pay_rate), 0.00) != 0 THEN
                     SUM(tch.hourly_pay_rate)
                   ELSE
                     SUM(tch.pay_rate)
                 END AS hourlypay_rate,
                 SUM(ISNULL(fr.fringe_amount, 0)) AS fringe_amount,
                 MAX(unContBenefit.benefit_group_id) AS idbenefit_group
      INTO       #fringe_data
      FROM       Capspay.Ps_Pay_Sheet ps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
                                                   AND ps.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
      INNER JOIN Capspay.Tc_Timecard_Day tcd ON tch.timecard_header_id = tcd.timecard_header_id
                                                AND tcd.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe fr ON tcd.timecard_header_id = fr.timecard_header_id
                                         AND tcd.timecard_day_id = fr.timecard_day_id
                                         AND fr.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON fr.fr_fringe_line_id = frLine.fr_fringe_line_id
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON COALESCE(fr.schedule_occupation_id, tcd.schedule_occupation_id) = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      LEFT JOIN  Capspay.Hg_Union_Contract_Benefit_Group unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
                                                                          AND unContBenefit.is_deleted = 0
                                                                          AND unContBenefit.benefit_group_id IN (SELECT DISTINCT
                                                                                                                        benefit_group_id
                                                                                                                 FROM   Capspay.Cc_Benefit_Group
                                                                                                                 WHERE  benefit_group = 'SAGPPHP'
                                                                                                                         OR benefit_group = 'AFTRA'
                                                                                                                            AND is_deleted = 0)
      LEFT JOIN  Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = fr.calc_by
      WHERE      ig.eor_id = @P_Eor_Id
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_From IS NULL
                       OR (tch.batch_id >= @P_Batch_From
                           AND tch.batch_id <= @P_Batch_To))
                 AND (@P_Invoicedate_From IS NULL
                       OR (ig.pay_date >= @P_Invoicedate_From
                           AND ig.pay_date <= @P_Invoicedate_To))
                 AND (@P_Checkdate_From IS NULL
                       OR (ps.pay_date >= @P_Checkdate_From
                           AND ps.pay_date <= @P_Checkdate_To))
                 AND (@P_Union_Local_Id IS NULL
                       OR (unLocal.union_id >= @P_Union_Local_Id))
                 AND (@P_Contract_Id IS NULL
                       OR (cont.contract_name >= @P_Contract_Id))
                 AND ig.is_sent_to_accounting = 1
                 AND (cont.contract_name LIKE '%SAG%'
                       OR unLocal.description LIKE '%SAG%'
                       OR unLocal.union_id LIKE '%SAG%')
      GROUP      BY
        ig.invoice_group_id,
        ps.pay_sheet_id,
        tch.timecard_header_id,
        fr.timecard_header_id,
        COALESCE(fr.schedule_occupation_id, tcd.schedule_occupation_id),
        fr.fringe_rate

      --  ---------------------------------
      --  initial resultset
      --  ---------------------------------
      INSERT INTO #tmpdata
                  (bene_employer_code,
                   photo_start_date,
                   payroll_end_date,
                   batch_number,
                   ssn,
                   last_name,
                   first_name,
                   middle_name,
                   fedid,
                   corp_name,
                   union_code,
                   activity_code,
                   gross_wages,
                   rate_used,
                   filler_1,
                   earning_type,
                   prod_name,
                   prod_number,
                   episode_name,
                   episode_number,
                   prod_length,
                   category_code,
                   camera_code,
                   other_rate,
                   project_type,
                   project_subtype,
                   idbenefit_group,
                   idclient,
                   idproject)
      SELECT     ISNULL(CONVERT(VARCHAR, MAX(#fringe_Data.production_code)), '') AS bene_employer_code,
                 ISNULL(CONVERT(VARCHAR, COALESCE(MAX(proj.principal_photo_start_date), MAX(#fringe_Data.work_start_date))), '') AS photo_start_date,
                 ISNULL(CONVERT(VARCHAR, (MAX(#fringe_Data.payroll_end_date))), '') AS payroll_end_date,
                 '',
                 ISNULL(emp.ssn, ''),
                 ISNULL(MAX(emp.last_name), ''),
                 ISNULL(MAX(emp.first_name), ''),
                 ISNULL(MAX(emp.middle_initial), ''),
                 ISNULL(CONVERT(VARCHAR, loan_out.fed_id), ''),
                 ISNULL(MAX(loan_out.corp_name), ''),
                 #fringe_Data.union_code,
                 '',
                 SUM(ISNULL(#fringe_Data.gross_wages, 0)),
                 #fringe_Data.fringe_rate,
                 '',
                 '1',
                 ISNULL(proj.proj_name, ''),
                 ISNULL(CONVERT(VARCHAR, proj.job_number), ''),
                 '',
                 '',
                 /* 2014-10-28: remove cartesian product */
                 --    IFNULL(pbg.picture_length,''),
                 SPACE(5) AS picture_length,
                 '',
                 '',
                 /* 2014-10-28: remove cartesian product */
                 --    IFNULL(pbg.other_rate,''),
                 SPACE(5) AS other_rate,
                 /* 2014-10-28: remove cartesian product */
                 --    IFNULL(pbg.benefit_project,''),
                 SPACE(5) AS benefit_project,
                 /* 2014-10-28: remove cartesian product */
                 --    IFNULL(pbg.benefit_sub_project,''),
                 SPACE(5) AS benefit_sub_project,
                 MAX(#fringe_Data.idbenefit_group),
                 MAX(#fringe_Data.idclient),
                 MAX(#fringe_Data.idproject)
      FROM       #fringe_data
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #fringe_Data.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON ig.office_id = office.office_id
      -- *D            AND office.Deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON #fringe_Data.idproject = proj.project_id
      -- *D            AND proj.Deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON #fringe_Data.idclient = cli.client_id
      -- *D            AND cli.Deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON ps.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp ON emp.eor_employee_master_id = eor_emp.eor_employee_master_id
      -- *D            AND eor_emp.Deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON ps.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
      -- *D            AND loan_out.Deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON ps.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
      -- *D            AND eor_emp_addr.Deleted = 0
      WHERE      office.office_id = ISNULL(@Poffice, office.office_id)
                 AND (@P_Client_Id IS NULL
                       OR (cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Client_Prod_Job_Num_Id IS NULL
                       OR (proj.job_number IN (SELECT client_prod_job_num_id
                                               FROM   #tmp_client_prod_job_num_id)))
      GROUP      BY
        emp.ssn,
        proj.proj_name,
        proj.job_number,
        loan_out.fed_id,
        #fringe_Data.union_code,
        #fringe_Data.fringe_rate,
        #fringe_Data.payroll_end_date
      ORDER      BY
        MAX(cli.client_name),
        proj.proj_name,
        emp.ssn,
        MAX(ps.eor_employee_id),
        #fringe_Data.payroll_end_date

      /* 2014-10-28: cartesian product fix */
      UPDATE #tmpdata
      SET    bene_employer_code = COALESCE(pbg.benefit_grp_id, cbg.benefit_grp_id),
             prod_length = ISNULL(CONVERT(VARCHAR, pbg.picture_length), ''),
             other_rate = ISNULL(CONVERT(VARCHAR, pbg.other_rate), ''),
             project_type = ISNULL(CONVERT(VARCHAR, cbp.benefit_project), ''),
             project_subtype = ISNULL(CONVERT(VARCHAR, csbp.benefit_sub_project), '')
      FROM   #tmpdata
             LEFT JOIN Capspay.Cl_Client_Benefit_Grp cbg ON #tmpdata.idclient = cbg.client_id
                                                            AND cbg.benefit_group_id IN (SELECT DISTINCT
                                                                                                benefit_group_id
                                                                                         FROM   Capspay.Cc_Benefit_Group
                                                                                         WHERE  benefit_group = 'SAGPPHP'
                                                                                                 OR benefit_group = 'AFTRA'
                                                                                                    AND is_deleted = 0)
                                                            AND cbg.is_deleted = 0
             LEFT JOIN Capspay.Cl_Project_Benefit_Grp pbg ON #tmpdata.idproject = pbg.project_id
                                                             AND pbg.benefit_group_id IN (SELECT DISTINCT
                                                                                                 benefit_group_id
                                                                                          FROM   Capspay.Cc_Benefit_Group
                                                                                          WHERE  benefit_group = 'SAGPPHP'
                                                                                                  OR benefit_group = 'AFTRA'
                                                                                                     AND is_deleted = 0)
                                                             AND pbg.is_deleted = 0
             LEFT JOIN Capspay.Cl_Benefit_Project_Mapping cbp ON cbp.benefit_project_id = pbg.benefit_project_id
             LEFT JOIN Capspay.Cl_Benefit_Sub_Project_Mapping csbp ON csbp.benefit_sub_project_id = pbg.benefit_sub_project_id

      --  ---------------------------------
      --  output table
      --  ---------------------------------
      --  detail record
      INSERT #tmpexport
             (record_order,
              record_sort_field,
              output_record)
      SELECT 2 AS record_order,
             ssn AS record_sort_field,
             CONCAT(Capspay.rpad(bene_employer_code, 6, ' '), @V_Field_Delimiter, Capspay.rpad(FORMAT(photo_start_date, 'yyyyMMdd'), 8, ' '), @V_Field_Delimiter,
             Capspay.rpad(FORMAT(payroll_end_date, 'yyyyMMdd'), 8, ' '), @V_Field_Delimiter, Capspay.rpad('', 5, ' '), @V_Field_Delimiter, Capspay.rpad(ssn, 9, ' '), @V_Field_Delimiter,
             Capspay.rpad(last_name, 17, ' '), @V_Field_Delimiter, Capspay.rpad(first_name, 10, ' '), @V_Field_Delimiter, Capspay.rpad(middle_name, 1, ' '), @V_Field_Delimiter,
             Capspay.rpad(fedid, 9, ' '),
             @V_Field_Delimiter, Capspay.rpad(corp_name, 20, ' '), @V_Field_Delimiter, Capspay.rpad(union_code, 2, ' '), @V_Field_Delimiter, '3', @V_Field_Delimiter,
             Capspay.lpad(REPLACE(ABS(gross_wages), '.', ''), 9, '0'), @V_Field_Delimiter, --'WELECOMR',
             Capspay.rpad(REPLACE(CAST(ROUND(ABS(rate_used) * 100000, 0) AS CHAR), '.', ' '), 5, '0'), @V_Field_Delimiter, Capspay.rpad('', 1, ' '), @V_Field_Delimiter,
             Capspay.rpad(earning_type, 1, ' '),
             @V_Field_Delimiter, Capspay.rpad(prod_name, 50, ' '), @V_Field_Delimiter, Capspay.rpad(prod_number, 12, ' '), @V_Field_Delimiter, Capspay.rpad(episode_name, 20, ' '), @V_Field_Delimiter,
             Capspay.rpad(episode_number, 12, ' '), @V_Field_Delimiter, Capspay.rpad(prod_length, 1, ' '), @V_Field_Delimiter, Capspay.rpad(category_code, 3, ' '), @V_Field_Delimiter,
             Capspay.rpad(camera_code, 1, ' '),
             @V_Field_Delimiter, Capspay.rpad(other_rate, 1, ' '), @V_Field_Delimiter, Capspay.rpad(project_subtype, 3, ' '), @V_Field_Delimiter, Capspay.rpad(project_type, 3, ' '), @V_Field_Delimiter
             ,
             Capspay.rpad('', 2, ' ')) AS output_record
      FROM   #tmpdata
      ORDER  BY
        record_sort_field

      --  replace any commas with space, then replace any '|' with comma (for CSV/Excel)
      SELECT REPLACE((REPLACE(output_record, ',', ' ')), '|', ',') AS output_record
      FROM   #tmpexport
      ORDER  BY
        record_order,
        record_sort_field

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#fringe_data') IS NOT NULL
        DROP TABLE #fringe_data

      IF OBJECT_ID('tempdb..#tmpData') IS NOT NULL
        DROP TABLE #tmpdata

      IF OBJECT_ID('tempdb..#tmpExport') IS NOT NULL
        DROP TABLE #tmpexport
  ----------------------------------------------------------------------------------------------------
  END 
