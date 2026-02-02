SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [CapsPay].[rp_w2_tax_export_2_wide] 
													(@P_Eor_Id      VARCHAR(50) = 1,
                                                      @P_Client_Id   VARCHAR(50) = NULL,
                                                      @P_Project_Id  VARCHAR(50) = NULL,
                                                      @P_Ssn_From    VARCHAR(12) = NULL,
                                                      @P_Ssn_To      VARCHAR(12) = NULL,
                                                      @P_Year        CHAR(4) = NULL,
                                                      @P_Rpt_Fmt     VARCHAR(50) = 'PDF',
                                                      @P_User_Id     VARCHAR(50) = 707,
                                                      @P_Is_Reissued VARCHAR(10) = '1',
                                                      @P_Is_Static   VARCHAR(10) = '0'
													  -- ,@P_W2_Type  VARCHAR(10) = '1'
													)
AS
BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	  DECLARE @P_W2_Type  VARCHAR(10) = '0' --  SET TO '1' for federal only wages


      INSERT INTO CapsPay.API_Log
      (
          Method_Name,
          Step,
          Msg,
          Created_On,
          Created_By
      )
      VALUES
      (   'rp_w2_tax_export_2_wide', -- Method_Name - varchar(1000)
          'Parameters', -- Step - varchar(1000)
          CONCAT('@P_Eor_Id : ',CONVERT(VARCHAR(500),@P_Eor_Id),
          '@P_Client_Id : ',CONVERT(VARCHAR(500),@P_Client_Id),
          '@P_Project_Id : ',CONVERT(VARCHAR(500),@P_Project_Id),
          '@P_Ssn_From : ', CONVERT(VARCHAR(500),@P_Ssn_From),
          '@P_Ssn_To : ',CONVERT(VARCHAR(500),@P_Ssn_To),
          '@P_Year : ',CONVERT(VARCHAR(500),@P_Year),
          '@P_Rpt_Fmt : ',CONVERT(VARCHAR(500),@P_Rpt_Fmt),
          '@P_User_Id : ',CONVERT(VARCHAR(500),@P_User_Id),
          '@P_Is_Reissued : ',CONVERT(VARCHAR(500),@P_Is_Reissued),
          '@P_Is_Static : ',CONVERT(VARCHAR(500),@P_Is_Static)), -- Msg - varchar(max)
          GETDATE(), -- Created_On - datetime
          @P_User_Id  -- Created_By - varchar(50)
          )
BEGIN TRY
/*

DECLARE @RC int
DECLARE @P_Eor_Id varchar(50) = '1'
DECLARE @P_Client_Id varchar(50) 
DECLARE @P_Project_Id varchar(50) 
DECLARE @P_Ssn_From varchar(12) = '000000000'
DECLARE @P_Ssn_To varchar(12) = '999999999'
DECLARE @P_Year char(4) = '2022'
DECLARE @P_Rpt_Fmt varchar(50) = 'TXT'
DECLARE @P_User_Id varchar(50)  = '707'
DECLARE @P_Is_Reissued varchar(10) = '1'
DECLARE @P_Is_Static varchar(10) = '0'
DECLARE @P_W2_Type varchar(10) = '0'

EXECUTE @RC = capspay.rp_w2_tax_export_2_wide
   @P_Eor_Id
  ,@P_Client_Id
  ,@P_Project_Id
  ,@P_Ssn_From
  ,@P_Ssn_To
  ,@P_Year
  ,@P_Rpt_Fmt
  ,@P_User_Id
  ,@P_Is_Reissued
  ,@P_Is_Static
--  ,@P_W2_Type
GO


	  */
      DECLARE
        @Ppaydate_From DATETIME = '2022-01-01 00:00:00',
        @Ppaydate_To   DATETIME = '2022-12-31 23:59:59';

		IF @P_Year IS NULL
			SET @P_Year = CONVERT(CHAR(4), YEAR(GETDATE()) - 1)

		IF @P_Year IS NOT NULL
		BEGIN
			SET @pPayDate_From = CONCAT(@P_Year,'-', '01', '-', '01 00:00:00');
			SET @pPayDate_To = CONCAT(@P_Year,'-', '12', '-', '31 23:59:59')
		END

      DECLARE
        @Ee_Record_Number INT,
        @Record_Number    INT,
        @Is_First_State   SMALLINT,
        @Is_Second_State  SMALLINT,
        @Box15_State_1    VARCHAR(15),
        @Box15_State_Id_1 VARCHAR(25),
        @Er_Sui_Id_1      VARCHAR(25),
        @Box16_1          DECIMAL(16, 2),
        @Box17_1          DECIMAL(16, 2);
      DECLARE
        @Ideor_Employee        INT,
        @Box18_1               DECIMAL(16, 2),
        @Box19_1               DECIMAL(16, 2),
        @Box20_1               VARCHAR(20),
        @State_Record_Number_2 INT;
      DECLARE
        @L_Ee_Record_Number INT,
        @L_Record_Number    INT,
        @L_Is_First_State   SMALLINT,
        @L_Is_Second_State  SMALLINT,
        @L_Box15_State_1    VARCHAR(15),
        @L_Box15_State_Id_1 VARCHAR(25),
        @L_Er_Sui_Id_1      VARCHAR(25),
        @L_Box16_1          DECIMAL(16, 2),
        @L_Box17_1          DECIMAL(16, 2);
      DECLARE
        @L_Ideor_Employee        INT,
        @L_Box18_1               DECIMAL(16, 2),
        @L_Box19_1               DECIMAL(16, 2),
        @L_Box20_1               VARCHAR(20),
        @L_State_Record_Number_2 INT;
      DECLARE @Sql NVARCHAR(MAX)


        DROP TABLE IF EXISTS #tmp_ee_taxes;
        DROP TABLE IF EXISTS #tmp_canadian_deductions;
        DROP TABLE IF EXISTS #tmp_deductions;
        DROP TABLE IF EXISTS #tmp_garnishments;
        DROP TABLE IF EXISTS #tmp_mtf;
        DROP TABLE IF EXISTS #tmp_all_keys;
        DROP TABLE IF EXISTS #union_employee_list;
        DROP TABLE IF EXISTS #tmp_gross_wages;
        DROP TABLE IF EXISTS #tmp_w2_raw;
        DROP TABLE IF EXISTS #tmp_w2_federal;
        DROP TABLE IF EXISTS #tmp_w2_state;
        DROP TABLE IF EXISTS #tmp_w2_sdi;
        DROP TABLE IF EXISTS #tmp_w2_local;
        DROP TABLE IF EXISTS #tmp_w2_final;
        DROP TABLE IF EXISTS #tmppayrollcompanyinfo;
        DROP TABLE IF EXISTS #tmppayrollofficeinfo;
        DROP TABLE IF EXISTS #tmp_ee_resident_address;
        DROP TABLE IF EXISTS #tmp_ee_address;
        DROP TABLE IF EXISTS #tmpkeys;
        DROP TABLE IF EXISTS #tmpkeys2;
        DROP TABLE IF EXISTS #tmpkeys3;
        DROP TABLE IF EXISTS #tmp_box14_items;
        DROP TABLE IF EXISTS #tmp_box12_items;
        DROP TABLE IF EXISTS #tmp_box10_items;
        DROP TABLE IF EXISTS #tmp_ee_mail_address;
        DROP TABLE IF EXISTS #tmp_nqdc_wages;
        DROP TABLE IF EXISTS #tmpkeysssn;
        DROP TABLE IF EXISTS #tmp_client_project_list;
        DROP TABLE IF EXISTS #w2_export_static;
        DROP TABLE IF EXISTS #w2_export_static_final;
        DROP TABLE IF EXISTS #sick_pay_adjustments;
        DROP TABLE IF EXISTS #california_work_dates;
        DROP TABLE IF EXISTS #any_work_dates;
        DROP TABLE IF EXISTS #tmp_w2_final;
        DROP TABLE IF EXISTS #tmp_client_id;
        DROP TABLE IF EXISTS #tmp_project_id;
        DROP TABLE IF EXISTS #tmp_eor_employee_id;
        DROP TABLE IF EXISTS #tmp_pay_sheet_id
DROP TABLE IF EXISTS #federal_tax
DROP TABLE IF EXISTS #state_tax
DROP TABLE IF EXISTS #tmp_fed_tax_list
DROP TABLE IF EXISTS #tmp_foreign_gross_wages
DROP TABLE IF EXISTS #tmp_foreign_taxable_wages
DROP TABLE IF EXISTS #tmp_la_sit
DROP TABLE IF EXISTS #tmp_la_sit_exclude
DROP TABLE IF EXISTS #l6_wages
DROP TABLE IF EXISTS #la_sit_tax_id
DROP TABLE IF EXISTS #tmp_la_sit_projects
DROP TABLE IF EXISTS #tmp_ee_taxes_raw
DROP TABLE IF EXISTS #tmp_resident_state
DROP TABLE IF EXISTS #tmp_res_state_adjustment

      CREATE TABLE #tmp_all_keys
        (
           ideor          INT,
           idpay_sheet    INT,
           idclient       INT,
           idproject      INT,
           ideor_employee INT,
           ssn            VARCHAR(12),
           tax_year       INT
        );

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

      CREATE TABLE #tmp_eor_employee_id
        (
           ideor_employee INT
        );

      CREATE TABLE #tmp_pay_sheet_id
        (
           idpay_sheet INT
        );

      CREATE TABLE #tmp_client_project_list
        (
           idclient  INT,
           idproject INT
        );

      INSERT INTO #tmp_client_project_list
                  (idclient,
                   idproject)
      SELECT     DISTINCT
                 cp.client_id AS idClient,
                 cp.project_id AS idProject
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
      INNER JOIN Capspay.Cl_Project cp ON pb.project_id = cp.project_id
                                          AND cp.is_deleted = 0
      INNER JOIN Capspay.Cl_Client c ON cp.client_id = c.client_id
                                        AND c.is_deleted = 0
      WHERE      ig.is_sent_to_accounting = 1
                 AND ig.is_finalized = 1
                 -- AND YEAR(ig.pay_date) = @P_Year
				 AND ig.pay_date BETWEEN @Ppaydate_From AND @Ppaydate_to
                 AND (@P_Client_Id IS NULL
                       OR (c.client_id IN (SELECT *
                                           FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (cp.project_id IN (SELECT *
                                             FROM   #tmp_project_id)))

      INSERT INTO #tmp_all_keys
                  (ideor,
                   idpay_sheet,
                   idclient,
                   idproject,
                   ideor_employee,
                   ssn,
                   tax_year)
      SELECT     DISTINCT
                 ig.eor_id,
                 ps.pay_sheet_id,
                 CONVERT(INT, 0) AS idClient,
                 CONVERT(INT, 0) AS idProject,
                 ee.eor_employee_id,
                 emp_master.ssn,
                 YEAR(ps.pay_date) AS tax_year
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch ba ON ba.invoice_id = inv.invoice_id
                                        AND ba.is_deleted = 0
                                        AND ig.is_deleted = 0
                                        AND ig.eor_id = @P_Eor_Id
                                        AND ig.is_sent_to_accounting = 1
                                        -- AND ig.is_finalized = 1
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee ee ON ps.eor_employee_id = ee.eor_employee_id
                                               AND ee.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      INNER JOIN Capspay.Aa_Employee_Type et ON et.employee_type_id = ps.employee_type_id
                                                AND et.is_deleted = 0
		INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
											AND proj.is_deleted = 0
		INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
											AND cli.is_deleted = 0
      WHERE      ig.eor_id = @P_Eor_Id
                 -- AND ig.is_finalized = 1
                 AND ig.is_sent_to_accounting = 1
                 -- AND YEAR(ps.pay_date) = @P_Year
				 AND ps.pay_date between @Ppaydate_From AND @Ppaydate_To
				 AND ps.is_deleted = 0
				 AND ig.is_deleted = 0
                 AND ig.eor_id = @P_Eor_Id
                 AND et.employee_type NOT LIKE '%CORP%'
                 AND ((@P_Ssn_From IS NULL
                       OR (emp_master.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                AND (@P_Client_Id IS NULL
                    OR (cli.client_id IN (SELECT *
                                            FROM   #tmp_client_id)))
                AND (@P_Project_Id IS NULL
                    OR (Proj.project_id IN (SELECT *
                                            FROM   #tmp_project_id)))
			  )
              AND (ps.SSN NOT LIKE '8888%' OR ps.SSN NOT LIKE '999%') --CPY-3562 exclude fake ssns

				 GROUP      BY
        ig.eor_id,
        ps.pay_sheet_id,
        ee.eor_employee_id,
        emp_master.ssn,
        YEAR(ps.pay_date);

      SELECT DISTINCT
             ideor,
             ideor_employee,
             ssn
      INTO   #tmpkeys
      FROM   #tmp_all_keys;

      SELECT DISTINCT
             ideor_employee
      INTO   #tmpkeys2
      FROM   #tmp_all_keys;

      SELECT DISTINCT
             ideor_employee
      INTO   #tmpkeys3
      FROM   #tmp_all_keys;

      CREATE INDEX Idx_idpay_sheet
        ON #tmp_all_keys (idpay_sheet);

      CREATE INDEX Idx_ideor_employee
        ON #tmp_all_keys (ideor_employee);

      INSERT INTO #tmp_eor_employee_id
                  (ideor_employee)
      SELECT DISTINCT
             ideor_employee
      FROM   #tmp_all_keys;


      INSERT INTO #tmp_pay_sheet_id
                  (idpay_sheet)
      SELECT DISTINCT
             idpay_sheet
      FROM   #tmp_all_keys;

      CREATE INDEX Idx_idpay_sheet
        ON #tmp_pay_sheet_id (idpay_sheet);

      CREATE INDEX Idx_ideor_employee
        ON #tmp_eor_employee_id (ideor_employee);

      IF ISNULL(@P_Is_Static, '1') = '1'
         AND ISNULL(@P_Year, '2014') = '2014'
        BEGIN
            SELECT w.ideor,
                   w.ideor_employee,
                   w.cssn AS ssn,
                   w.first_name,
                   w.last_name,
                   w.cinitial,
                   w.ee_address_1,
                   w.ee_address_2,
                   w.ee_city,
                   w.ee_state,
                   w.ee_zip,
                   w.ee_country,
                   w.ee_phone,
                   w.ee_address_1 AS mail_address_1,
                   w.ee_address_2 AS mail_address_2,
                   w.ee_city AS mail_city,
                   w.ee_state AS mail_state,
                   w.ee_zip AS mail_zip,
                   w.ee_country AS mail_country,
                   w.ee_phone AS mail_phone,
                   w.cfedid AS fed_id,
                   w.cstateid AS state_id,
                   w.er_sui_id AS er_sui_id,
                   w.er_legal_name,
                   w.er_corp_name,
                   w.er_dba_name,
                   w.er_address_1,
                   w.er_address_2,
                   w.er_city,
                   w.er_state,
                   w.er_zip,
                   w.er_country,
                   w.er_office_id,
                   w.er_office_address_1,
                   w.er_office_address_2,
                   w.er_office_city,
                   w.er_office_state,
                   w.er_office_zip,
                   w.er_office_country,
                   w.er_office_phone,
                   w.er_office_fax,
                   w.ccontname AS contact_name,
                   w.ccontemail AS contact_e_mail,
                   w.nfwtgr AS box1,
                   w.nfwt AS box2,
                   w.nficagr AS box3,
                   w.nfica AS box4,
                   w.nmedigr AS box5,
                   w.nmedi AS box6,
                   w.nficatips AS box7,
                   w.nalloctips AS box8,
                   w.neic AS box9,
                   w.ndepcare AS box10,
                   w.nnqplans AS box11,
                   w.ccode1 AS box12a_code,
                   w.ncode1 AS box12a_amount,
                   w.ccode2 AS box12b_code,
                   w.ncode2 AS box12b_amount,
                   w.ccode3 AS box12c_code,
                   w.ncode3 AS box12c_amount,
                   w.ccode4 AS box12d_code,
                   w.ncode4 AS box12d_amount,
                   SPACE(10) AS box12e_code,
                   CONVERT(DECIMAL(34, 2), 0.00) AS box12e_amount,
                   SPACE(3) AS box13,
                   CASE
                     WHEN w.nsdi <> 0 THEN
                       CONCAT(w.ctaxstate, CASE
                                             WHEN w.ctaxstate = 'WA' THEN
                                               'II'
                                             ELSE
                                               'SDI'
                                           END)
                     ELSE
                       SPACE(15)
                   END AS box14a_code,
                   w.nsdi AS box14a_amount,
                   w.cstaxcd1 AS box14b_code,
                   w.nstax1 AS box14b_amount,
                   w.cstaxcd2 AS box14c_code,
                   w.nstax2 AS box14c_amount,
                   w.cstaxcd3 AS box14d_code,
                   w.nstax3 AS box14d_amount,
                   w.box14_1_code AS box14e_code,
                   w.box14_1_amount AS box14e_amount,
                   CASE
                     WHEN w.nsdi2 <> 0 THEN
                       CONCAT(w.ctaxstate2, CASE
                                              WHEN w.ctaxstate2 = 'WA' THEN
                                                'II'
                                              ELSE
                                                'SDI'
                                            END)
                     ELSE
                       SPACE(15)
                   END AS box14f_code,
                   w.nsdi2 AS box14f_amount,
                   w.cstaxcd3 AS box14g_code,
                   CONVERT(DECIMAL(16, 2), 0.00) AS box14g_amount,
                   w.cstaxcd3 AS box14h_code,
                   CONVERT(DECIMAL(16, 2), 0.00) AS box14h_amount,
                   SPACE(20) AS box14i_code,
                   CONVERT(DECIMAL(16, 2), 0.00) AS box14i_amount,
                   SPACE(20) AS box14j_code,
                   CONVERT(DECIMAL(16, 2), 0.00) AS box14j_amount,
                   SPACE(20) AS box14k_code,
                   CONVERT(DECIMAL(16, 2), 0.00) AS box14k_amount,
                   SPACE(20) AS box14l_code,
                   CONVERT(DECIMAL(16, 2), 0.00) AS box14l_amount,
                   w.ctaxstate AS box15_state_1,
                   w.cstateid AS box15_state_id_1,
                   w.nswtgr AS box16_1,
                   w.nswt AS box17_1,
                   w.nlwtgr AS box18_1,
                   w.nlwt AS box19_1,
                   w.clocality AS box20_1,
                   w.ctaxstate2 AS box15_state_2,
                   w.cstateid2 AS box15_state_id_2,
                   w.nswtgr2 AS box16_2,
                   w.nswt2 AS box17_2,
                   w.nlwtgr2 AS box18_2,
                   w.nlwt2 AS box19_2,
                   w.clocality2 AS box20_2,
                   cw2year AS w2_year,
                   CONVERT(CHAR(1), @P_Is_Reissued) AS is_reissued,
                   CONVERT(CHAR(1), @P_Is_Static) AS is_static,
                   lpensplan AS is_retirement_plan,
                   lstatemp AS is_statutory_employee,
                   ltrdpart AS is_third_party_sick_pay,
                   w.is_first_state,
                   w.is_second_state,
                   w.ee_record_number,
                   w.state_index AS state_record_number,
                   CONVERT(DATETIME, NULL) AS first_worked,
                   CONVERT(DATETIME, NULL) AS first_worked_in_california
            INTO   #w2_export_static
            FROM   W2_Static w
            JOIN   #tmpkeys2 ON w.ideor_employee = #tmpkeys2.ideor_employee
                                AND w.cw2year = @P_Year
            ORDER  BY
              w.cssn,
              w.last_name,
              w.first_name,
              w.ctaxstate,
              w.ee_record_number;

            UPDATE #w2_export_static
            SET    is_reissued = @P_Is_Reissued;

            SELECT *
            FROM   #w2_export_static
            ORDER  BY
              ssn,
              last_name,
              first_name,
              box15_state_1,
              ee_record_number;

            IF OBJECT_ID('tempdb..#w2_export_static') IS NOT NULL
              DROP TABLE #w2_export_static;
        END
      ELSE IF ISNULL(@P_Is_Static, '1') = '1'
         AND @P_Year != '2014'
        BEGIN
			
            SELECT w.[ideor],
                   w.[ideor_employee],
                   [ssn],
                   [first_name],
                   [last_name],
                   [cinitial],
                   [ee_address_1],
                   [ee_address_2],
                   [ee_city],
                   [ee_state],
                   [ee_zip],
                   [ee_country],
                   [ee_phone],
                   [mail_address_1],
                   [mail_address_2],
                   [mail_city],
                   [mail_state],
                   [mail_zip],
                   [mail_country],
                   [mail_phone],
                   [fed_id],
                   [er_corp_name],
                   [er_legal_name],
                   [er_dba_name],
                   [er_address_1],
                   [er_address_2],
                   [er_city],
                   [er_state],
                   [er_zip],
                   [er_country],
                   [er_office_id],
                   [er_office_address_1],
                   [er_office_address_2],
                   [er_office_city],
                   [er_office_state],
                   [er_office_zip],
                   [er_office_country],
                   [er_office_phone],
                   [er_office_fax],
                   [contact_name],
                   [contact_e_mail],
                   [box1],
                   [box2],
                   [box3],
                   [box4],
                   [box5],
                   [box6],
                   [box7],
                   [box8],
                   [box9],
                   [box10],
                   [box11],
                   [box12a_code],
                   [box12a_amount],
                   [box12b_code],
                   [box12b_amount],
                   [box12c_code],
                   [box12c_amount],
                   [box12d_code],
                   [box12d_amount],
                   [box12e_code],
                   [box12e_amount],
                   [box13],
                   [box14a_code],
                   [box14a_amount],
                   [box14b_code],
                   [box14b_amount],
                   [box14c_code],
                   [box14c_amount],
                   [box14d_code],
                   [box14d_amount],
                   [box14e_code],
                   [box14e_amount],
                   [box14f_code],
                   [box14f_amount],
                   [box14g_code],
                   [box14g_amount],
                   [box14h_code],
                   [box14h_amount],
                   [box14i_code],
                   [box14i_amount],
                   [box14j_code],
                   [box14j_amount],
                   [box14k_code],
                   [box14k_amount],
                   [box14l_code],
                   [box14l_amount],
                   [box15_state_1],
                   [box15_state_id_1],
                   [box16_1],
                   [box17_1],
                   [box18_1],
                   [box19_1],
                   [box20_1],
                   [box15_state_2],
                   [box15_state_id_2],
                   [box16_2],
                   [box17_2],
                   [box18_2],
                   [box19_2],
                   [box20_2],
                   [w2_year],
                   [is_reissued],
                   [is_static],
                   [is_retirement_plan],
                   [is_statutory_employee],
                   [is_third_party_sick_pay],
                   [is_first_state],
                   [is_second_state],
                   [ee_record_number],
                   [state_record_number],
                   [first_worked],
                   [first_worked_in_california]
            INTO   #w2_export_static_final
            FROM   [dbo].[W2_Static_Data] w
            JOIN   #tmpkeys2 ON w.ideor_employee = #tmpkeys2.ideor_employee
                                AND w.w2_year = @P_Year
            ORDER  BY
              w.ssn,
              w.last_name,
              w.first_name,
              w.box15_state_id_1,
              w.ee_record_number;

            UPDATE #w2_export_static_final
            SET    is_reissued = @P_Is_Reissued;

            SELECT *
            FROM   #w2_export_static_final
            ORDER  BY
              ssn,
              last_name,
              first_name,
              box15_state_1,
              ee_record_number;

            IF OBJECT_ID('tempdb..#w2_export_static_final') IS NOT NULL
              DROP TABLE #w2_export_static_final;
        END
      ELSE
        BEGIN
            SELECT     ee.eor_employee_id AS ideor_employee,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'GROSS WAGES     ' AS record_type,
                       pcg.work_state,
                       SUM(CASE
                             WHEN pcg.is_taxable = 1 THEN
                               pcg.g_gross
                             ELSE
                               0
                           END) AS taxable_gross_wages,
					  ISNULL(loc.country, 'US') AS country
            INTO       #tmp_gross_wages
            FROM       #tmp_all_keys k
            JOIN       Capspay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            JOIN       Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
            JOIN       CapsPay.vw_tc_timecard_gross pcg ON tch.timecard_header_id = pcg.timecard_header_id
                                                        AND pcg.is_deleted = 0
            JOIN       Capspay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
			LEFT JOIN  Capspay.Su_Location loc ON pcg.location_id = loc.location_id
				AND loc.is_deleted = 0
            GROUP      BY
              pcg.work_state,
              ee.eor_employee_id,
              emp_master.ssn,
              YEAR(ps.pay_date),
			  ISNULL(loc.country, 'US') 


              DROP TABLE IF EXISTS #tips_details
CREATE TABLE #tips_details
(Eor_Employee_Id INT, tips_amount DECIMAL(18,6))

INSERT INTO #tips_details
(
    Eor_Employee_Id,
    tips_amount
)
SELECT ps.Eor_Employee_Id,tcg.G_Gross AS tips_amount
FROM #tmp_all_keys tmp
JOIN CapsPay.Ps_Pay_Sheet ps ON tmp.idpay_sheet=ps.Pay_Sheet_Id AND ps.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Pr_Pay_Type pt ON tcg.Pay_Type_Id = pt.Pay_Type_Id AND pt.Is_Deleted=0
WHERE pt.Pay_Type IN ('825','237','255')

INSERT INTO #tips_details
(
    Eor_Employee_Id,
    tips_amount
)
SELECT ps.Eor_Employee_Id,tcg.Expense_Amount
FROM #tmp_all_keys tmp
JOIN CapsPay.Ps_Pay_Sheet ps ON tmp.idpay_sheet=ps.Pay_Sheet_Id AND ps.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Expense tcg ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Pr_Pay_Type pt ON tcg.Pay_Type_Id = pt.Pay_Type_Id AND pt.Is_Deleted=0
WHERE pt.Pay_Type IN ('825','237','255')


INSERT INTO #tips_details
(
    Eor_Employee_Id,
    tips_amount
)
SELECT ps.Eor_Employee_Id,tcg.Other_Pay_Total_Gross
FROM #tmp_all_keys tmp
JOIN CapsPay.Ps_Pay_Sheet ps ON tmp.idpay_sheet=ps.Pay_Sheet_Id AND ps.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Other_Pay tcg ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Pr_Pay_Type pt ON tcg.Pay_Type_Id = pt.Pay_Type_Id AND pt.Is_Deleted=0
WHERE pt.Pay_Type IN ('825','237','255')

			  
              DROP TABLE IF EXISTS #tips
CREATE TABLE #tips
(Eor_Employee_Id INT, tips_amount DECIMAL(18,6))

INSERT INTO #tips
(
    Eor_Employee_Id,
    tips_amount
)
SELECT Eor_Employee_Id,SUM(tips_amount) AS tips_amount
FROM #tips_details
GROUP BY Eor_Employee_Id



DROP TABLE IF EXISTS #CAPaysheets;
SELECT DISTINCT ps.Eor_Employee_Id,ps.Pay_Sheet_Id
INTO #CAPaysheets
FROM #tmp_all_keys ig
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = ig.idpay_sheet AND ps.Is_Deleted=0
AND EXISTS(SELECT 1
FROM CapsPay.Eo_Eor_Employee_Address addr
WHERE addr.Eor_Employee_Address_Id=ps.Eor_Employee_Address_Res_Id AND addr.Is_Deleted=0
AND addr.State='CA' AND addr.Country='US')



DROP TABLE IF EXISTS #iscapartialresident
SELECT DISTINCT ca.Eor_Employee_Id,
       resaddr.State,
       0 AS isCAPartialResident
       INTO #iscapartialresident
FROM #CAPaysheets ca
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = ca.Eor_Employee_Id AND ps.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Employee_Address resaddr ON resaddr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id AND resaddr.Is_Deleted=0

UPDATE f SET f.isCAPartialResident=1
FROM #iscapartialresident f
WHERE EXISTS(SELECT 1
FROM #CAPaysheets ica
WHERE ica.Eor_Employee_Id=f.Eor_Employee_Id
AND f.State!='CA')


DROP TABLE IF EXISTS #otwages;

SELECT ps.Pay_Sheet_Id,
       ps.Eor_Employee_Id,
       ps.Ssn,
       tcg.G_Hours,
       pt.Scale,
       tcg.Hourly_Pay_Rate,
       pt.Is_Overtime_Pay,
       CASE
           WHEN tch.Timecard_Type_Id IN ( 1, 5 ) THEN
               DATEADD(DAY, 7 - DATEPART(WEEKDAY, tcg.Work_Start_Date), tcg.Work_Start_Date)
           ELSE
               DATEADD(DAY, 6, tch.Start_Of_Week)
       END AS Week_Ending_Date,
       0 AS isQualifiedOTPrem
INTO #otwages
FROM #tmp_all_keys t
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id=t.idpay_sheet
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
WHERE pt.is_worked_hours = 1


DELETE ot
FROM #otwages ot
WHERE NOT EXISTS
(
    SELECT 1
    FROM #otwages iot
    WHERE ot.Pay_Sheet_Id = iot.Pay_Sheet_Id
          AND iot.Is_Overtime_Pay = 1
);

DROP TABLE IF EXISTS #qualifiedpaysheets;
SELECT Pay_Sheet_Id,
       Eor_Employee_Id,
       Week_Ending_Date,
       SUM(G_Hours) AS totalHours
INTO #qualifiedpaysheets
FROM #otwages
WHERE Is_Overtime_Pay = 1
GROUP BY Eor_Employee_Id,
         Week_Ending_Date,
         Pay_Sheet_Id
HAVING SUM(G_Hours) > 40;

/*
DROP TABLE IF EXISTS #uniquepayrate
SELECT ot.Pay_Sheet_Id,ot.Eor_Employee_Id,ot.Week_Ending_Date
INTO #uniquepayrate
FROM #qualifiedpaysheets q
JOIN #otwages ot ON ot.Pay_Sheet_Id = q.Pay_Sheet_Id
AND ot.Eor_Employee_Id = q.Eor_Employee_Id
AND ot.Week_Ending_Date = q.Week_Ending_Date
GROUP BY ot.Pay_Sheet_Id,ot.Eor_Employee_Id,ot.Week_Ending_Date
HAVING COUNT(DISTINCT ot.Hourly_Pay_Rate)=1

*/

UPDATE ot
SET ot.isQualifiedOTPrem = 1
FROM #otwages ot
    JOIN #qualifiedpaysheets q
        ON q.Pay_Sheet_Id = ot.Pay_Sheet_Id
           AND q.Eor_Employee_Id = ot.Eor_Employee_Id
           AND q.Week_Ending_Date = ot.Week_Ending_Date
           AND ot.Is_Overtime_Pay = 1;

DROP TABLE IF EXISTS #otprem;
SELECT Eor_Employee_Id,
       Ssn,
       SUM(G_Hours * Hourly_Pay_Rate * Scale) otWages,
       SUM(G_Hours * Hourly_Pay_Rate * Scale) * 0.5 AS otPrem
       INTO #otprem
FROM #otwages
WHERE isQualifiedOTPrem = 1
GROUP BY Eor_Employee_Id,
         ssn;

         DROP TABLE IF EXISTS #alOTHoursData
SELECT ps.Eor_Employee_Id,
       ps.Pay_Sheet_Id,
       tcg.G_Hours,
       tcg.G_Mult,
       pt.Scale,
       addr.State AS residentState,
       CASE
           WHEN addr.State = 'AL' THEN
               1
           ELSE
               0
       END AS isAlabamaResident,
       ps.Ssn,
       CASE
           WHEN tch.Timecard_Type_Id IN ( 1, 5 ) THEN
               DATEADD(DAY, 7 - DATEPART(WEEKDAY, tcg.Work_Start_Date), tcg.Work_Start_Date)
           ELSE
               DATEADD(DAY, 6, tch.Start_Of_Week)
       END AS Week_Ending_Date,
       CASE
           WHEN addr.State != 'AL'
                AND tcg.Work_State = 'AL' THEN
               tcg.G_Hours
           WHEN addr.State = 'AL'
                AND tcg.Work_State IN ( 'AL', 'AK', 'FL', 'NV', 'SD', 'TN', 'TX', 'WA', 'WY', 'NH', 'DC' ) THEN
               tcg.G_Hours
           ELSE
               0
       END AS relevantHours,
       CASE
           WHEN addr.State != 'AL'
                AND tcg.Work_State = 'AL' THEN
               tcg.G_Gross
           WHEN addr.State = 'AL'
                AND tcg.Work_State IN ( 'AL', 'AK', 'FL', 'NV', 'SD', 'TN', 'TX', 'WA', 'WY', 'NH', 'DC' ) THEN
               tcg.G_Gross
           ELSE
               0
       END AS relevantGross
INTO #alOTHoursData
FROM #tmp_all_keys t
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id=t.idpay_sheet
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Address addr
        ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
           AND addr.Is_Deleted = 0
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
WHERE ps.Pay_Date <= '06/30/2025'
      AND pt.is_worked_hours = 1
      AND
      (
          addr.State = 'AL'
          OR EXISTS
(
    SELECT 1 WHERE tcg.Work_State = 'AL'
)
      );


DROP TABLE IF EXISTS #qualifiedalotwages;
SELECT aloh.Eor_Employee_Id,
       aloh.Ssn,
       aloh.Pay_Sheet_Id,
       aloh.Week_Ending_Date,
       SUM(aloh.relevantGross) otWages
INTO #qualifiedalotwages
FROM #alOTHoursData aloh
GROUP BY aloh.Eor_Employee_Id,
         aloh.Ssn,
         aloh.Pay_Sheet_Id,
         aloh.Week_Ending_Date
HAVING SUM(aloh.relevantHours) > 40;
DROP TABLE IF EXISTS #finalalotwages
SELECT q.Eor_Employee_Id,
       q.Ssn,
       'ALDOR' AS description,
       'ALDOR' AS mastertax_code,
       SUM(q.otWages) AS otWages
       INTO #finalalotwages
FROM #qualifiedalotwages q
GROUP BY q.Eor_Employee_Id,
         q.Ssn;


              DROP TABLE IF EXISTS #federal_tax
 				select ps.pay_sheet_id, sum(tax.amount_calculated_on) federal_calculated_on
				into #federal_tax
			    FROM #tmp_all_keys k
				JOIN capspay.ps_pay_sheet ps
					on k.idpay_sheet = ps.pay_sheet_id
				JOIN capspay.tc_timecard_header tch
					ON ps.pay_sheet_id = tch.pay_sheet_id
					and tch.is_deleted = 0
					and ps.is_deleted = 0
				JOIN capspay.ps_eor_tax tax
					on tax.timecard_header_id = tch.timecard_header_id
					and tax.is_deleted = 0
				JOIN capspay.pr_tax_type tt
					on tax.tax_type_id = tt.tax_type_id
					and tt.is_deleted = 0
					and tt.is_fed = 1
					and tt.is_employer = 0
					and tt.description like '% Income Tax'
				JOIN capspay.aa_employee_type et on ps.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
				group by ps.pay_sheet_id
			
            DROP TABLE IF EXISTS #state_tax
				select ps.pay_sheet_id, sum(tax.amount_calculated_on) state_calculated_on,
                CONVERT(INT,0) AS isCAResident,
                ps.Eor_Employee_Id
				into #state_tax
			    FROM #tmp_all_keys k
				JOIN capspay.ps_pay_sheet ps
					on k.idpay_sheet = ps.Pay_Sheet_Id
				JOIN capspay.tc_timecard_header tch
					ON ps.pay_sheet_id = tch.pay_sheet_id
					and tch.is_deleted = 0
					and ps.is_deleted = 0
				JOIN capspay.ps_eor_tax tax
					on tax.timecard_header_id = tch.timecard_header_id
					and tax.is_deleted = 0
				JOIN capspay.pr_tax_type tt
					on tax.tax_type_id = tt.tax_type_id
					and tt.is_deleted = 0
					and tt.is_state = 1
					and tt.is_employer = 0
					and tt.description like '% State Tax'
					-- and tt.state not in ('PR', 'VI')
				JOIN capspay.aa_employee_type et on ps.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
				group by ps.pay_sheet_id,ps.Eor_Employee_Id

                UPDATE s SET isCAResident=1
                FROM #state_tax s
                JOIN #CAPaysheets ca ON ca.Pay_Sheet_Id = s.Pay_Sheet_Id

                DROP TABLE IF EXISTS #cawages
                SELECT s.Eor_Employee_Id,SUM(s.state_calculated_on) AS state_calculated_on
                into #cawages
                FROM #state_tax s
                GROUP BY s.Eor_Employee_Id

                DROP TABLE IF EXISTS #tmp_fed_tax_list
				select f.pay_sheet_id 
				into #tmp_fed_tax_list
				from #federal_tax f 
				left join #state_tax s on f.pay_sheet_id = s.pay_sheet_id
				where ISNULL(f.federal_calculated_on, 0) > ISNULL(s.state_calculated_on, 0)

				-- select * from #tmp_fed_tax_list
                DROP TABLE IF EXISTS #tmp_foreign_gross_wages
		  SELECT     k.Pay_Sheet_Id,
						ee.eor_employee_id AS ideor_employee,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'FOREIGN GROSS WAGES     ' AS record_type,
                       pcg.work_state,
                       SUM(CASE
                             WHEN pcg.is_taxable = 1 THEN
                               pcg.g_gross
                             ELSE
                               0
                           END) AS taxable_gross_wages,
					  ISNULL(loc.country, 'US') AS country
            INTO       #tmp_foreign_gross_wages
            FROM       #tmp_fed_tax_list k
            JOIN       Capspay.Ps_Pay_Sheet ps ON k.pay_sheet_id = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            JOIN       Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
            JOIN       CapsPay.vw_tc_timecard_gross pcg ON tch.timecard_header_id = pcg.timecard_header_id
                                                        AND pcg.is_deleted = 0
            JOIN       Capspay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
			LEFT JOIN  Capspay.Su_Location loc ON pcg.location_id = loc.location_id
				AND loc.is_deleted = 0
			WHERE ISNULL(loc.country, 'US') != 'US'
            GROUP      BY
				k.Pay_Sheet_Id, 
              pcg.work_state,
              ee.eor_employee_id,
              emp_master.ssn,
              YEAR(ps.pay_date),
			  ISNULL(loc.country, 'US') 
              DROP TABLE IF EXISTS #tmp_foreign_taxable_wages
			  SELECT ideor_employee, 
				SUM(taxable_gross_wages) foreign_gross_wages
			  INTO #tmp_foreign_taxable_wages
			  FROM #tmp_foreign_gross_wages
			  GROUP BY ideor_employee
			  

            SELECT     ee.eor_employee_id AS ideor_employee,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'NQDC     ' AS record_type,
                       SUM(ISNULL(pcg.g_gross, 0)) AS nqdc_wages
            INTO       #tmp_nqdc_wages
            FROM       #tmp_all_keys k
            INNER JOIN Capspay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
            INNER JOIN CapsPay.vw_tc_timecard_gross pcg ON tch.timecard_header_id = pcg.timecard_header_id
                                                        AND pcg.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type pt ON pcg.pay_type_id = pt.pay_type_id
                                                 AND pt.is_deleted = 0
                                                 AND pt.pay_type = 'NQDC'
            INNER JOIN Capspay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
            GROUP      BY
              ee.eor_employee_id,
              emp_master.ssn,
              YEAR(ps.pay_date);


/* louisiana sit tax fit */
DROP TABLE IF EXISTS #tmp_la_sit
			SELECT tax_type_id, tax_type
			INTO #tmp_la_sit
			FROM capspay.pr_tax_type 
			WHERE is_deleted = 0
				AND state = 'LA'
				AND Mastertax_Code = 'LASIT'
				AND is_employer = 0;

                DROP TABLE IF EXISTS #tmp_la_sit_exclude
            SELECT DISTINCT tax.ps_eor_tax_id
			INTO #tmp_la_sit_exclude
            FROM       #tmp_all_keys k
				join capspay.ps_pay_sheet ps  (NOLOCK)
					on k.idpay_sheet = ps.pay_sheet_id
				join capspay.tc_timecard_header tch (NOLOCK)
					ON tch.pay_sheet_id = ps.pay_sheet_id
					AND tch.is_deleted = 0
				join capspay.tc_timecard_deduction d (NOLOCK)
					on tch.timecard_header_id = d.timecard_header_id
					and d.is_deleted = 0
				JOIN capspay.pr_deduction_type dt (NOLOCK)
					ON d.deduction_type_id = dt.deduction_type_id
					and dt.is_deleted = 0 
					and dt.deduction_type = 'TAX-LOUISIANA-W2'
				JOIN capspay.ps_eor_tax tax (NOLOCK)
					ON tax.timecard_header_id = tch.timecard_header_id
						AND tax.is_deleted = 0
				JOIN #tmp_la_sit ON #tmp_la_sit.tax_type_id = tax.tax_type_id
					AND tax.amount = 0
					AND ps.pay_date BETWEEN @pPayDate_From AND @pPayDate_TO;
DROP TABLE IF EXISTS #l6_wages
select 
coalesce(ded.deduction_ssn, ssn) as deduction_ssn, 
coalesce(ded.deduction_payee, payee) as deduction_payee, 
coalesce(deduction_timecard_header_id, tax.timecard_header_id) as deduction_timecard_header_id,
coalesce(deduction_amount, 0) as deduction_amount,
coalesce(deduction_wages, tax.sit_wages) as deduction_wages,
coalesce(tax.Ssn, ded.deduction_ssn) as ssn,
coalesce(tax.Timecard_Header_Id, ded.deduction_timecard_header_id) timecard_header_id,
coalesce(tax.Description, 'Louisiana State Tax') as description,
coalesce(tax.Tax_Type, '22-000-0000-SIT-000') as tax_type,
coalesce(tax.sit_wages, deduction_wages) as sit_wages,
coalesce(tax.tax_amount, 0.00) as tax_amount
into #l6_wages
from
(
select ps.ssn as deduction_ssn, ps.payee as deduction_payee, tch.timecard_header_id as deduction_timecard_header_id, sum(d.amount) deduction_amount, sum(d.Amount_Calculated_On) deduction_wages
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_sent_to_accounting = 1
join 
capspay.tc_timecard_header tch (NOLOCK)
on ps.pay_sheet_id = tch.pay_sheet_id
and ps.is_deleted = 0
and tch.is_deleted = 0
and ps.pay_date between @pPayDate_From and @pPayDate_To
JOIN capspay.pa_batch ba (NOLOCK)
	ON ba.batch_id = tch.batch_id
		AND ba.is_deleted = 0
		AND ba.project_id IN (41883, 43757, 43832, 44401, 45010, 45512, 50181, 50182, 53327) AND ba.is_deleted = 0
JOIN capspay.tc_timecard_deduction d (NOLOCK)
	on tch.timecard_header_id = d.Timecard_Header_Id
		and d.is_deleted = 0
				JOIN capspay.pr_deduction_type dt (NOLOCK)
					ON d.deduction_type_id = dt.deduction_type_id
					and dt.is_deleted = 0 
					and dt.deduction_type = 'TAX-LOUISIANA-W2'
group by ps.ssn, ps.payee, tch.timecard_header_id, ps.check_number
) ded
full join		
(
select ps.ssn, ps.payee, tch.timecard_header_id, tt.description, tt.tax_type, sum(TAX.amount) tax_amount, sum(tax.Amount_Calculated_On) sit_wages
from capspay.pr_invoice_group ig  (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_sent_to_accounting = 1
join 
capspay.tc_timecard_header tch (NOLOCK)
on ps.pay_sheet_id = tch.pay_sheet_id
and ps.is_deleted = 0
and tch.is_deleted = 0
and ps.pay_date between @pPayDate_From and @pPayDate_To
JOIN capspay.pa_batch ba (NOLOCK)
	ON ba.batch_id = tch.batch_id
		AND ba.is_deleted = 0
		AND ba.project_id IN (41883, 43757, 43832, 44401, 45010, 45512, 50181, 50182, 53327) AND ba.is_deleted = 0
join capspay.ps_eor_tax tax (NOLOCK)
	on tax.Timecard_Header_Id=tch.Timecard_Header_Id
	and tax.is_deleted = 0
join capspay.pr_tax_type tt (NOLOCK)
	on tax.tax_type_id = tt.tax_type_id
		and tt.is_deleted = 0
		and tt.state='LA'
		AND tt.Is_Employer = 0
		and tt.tax_type like '%SIT%'
group by ps.ssn, ps.payee, tch.timecard_header_id, tt.description, tt.tax_type
) tax
on ded.deduction_Timecard_Header_Id = tax.Timecard_Header_Id

DROP TABLE IF EXISTS #la_sit_tax_id		
select distinct tax.Ps_Eor_Tax_Id
into #la_sit_tax_id
from capspay.pr_invoice_group ig  (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_sent_to_accounting = 1
join 
capspay.tc_timecard_header tch (NOLOCK)
on ps.pay_sheet_id = tch.pay_sheet_id
and ps.is_deleted = 0
and tch.is_deleted = 0
and ps.pay_date between @pPayDate_From and @pPayDate_To
JOIN capspay.pa_batch ba (NOLOCK)
	ON ba.batch_id = tch.batch_id
		AND ba.is_deleted = 0
		AND ba.project_id IN (41883, 43757, 43832, 44401, 45010, 45512, 50181, 50182, 53327) AND ba.is_deleted = 0
join capspay.ps_eor_tax tax (NOLOCK)
	on tax.Timecard_Header_Id=tch.Timecard_Header_Id
	and tax.is_deleted = 0
join capspay.pr_tax_type tt (NOLOCK)
	on tax.tax_type_id = tt.tax_type_id
		and tt.is_deleted = 0
		and tt.state='LA'
		AND tt.Is_Employer = 0
		and tt.tax_type like '%SIT%'
        DROP TABLE IF EXISTS #tmp_la_sit_projects
            SELECT DISTINCT k.ideor_employee, tch.timecard_header_id
			INTO #tmp_la_sit_projects
            FROM       #tmp_all_keys k
				JOIN capspay.ps_pay_sheet ps  (NOLOCK)
					ON k.idpay_sheet = ps.pay_sheet_id
				JOIN capspay.tc_timecard_header tch (NOLOCK)
					ON tch.pay_sheet_id = ps.pay_sheet_id
					AND tch.is_deleted = 0
				JOIN capspay.pa_batch ba (NOLOCK)
					ON ba.batch_id = tch.batch_id
						AND ba.is_deleted = 0
						AND ba.project_id IN (41883, 43757, 43832, 44401, 45010, 45512, 50181, 50182, 53327) AND ba.is_deleted = 0
				JOIN CapsPay.tc_timecard_gross tcg
					on tcg.Timecard_Header_Id = tch.Timecard_Header_Id
					and tcg.is_deleted = 0
				join capspay.Su_Location loc
					on loc.Location_Id = tcg.Location_Id
					and loc.is_deleted = 0
					and loc.Loc_State = 'LA'
					AND ps.pay_date BETWEEN @pPayDate_From AND @pPayDate_To;


                    DROP TABLE IF EXISTS #tmp_ee_taxes_raw
            SELECT     ee.eor_employee_id,
                       emp_master.ssn,
                       ps.pay_date,
                       'TAXES     ' AS record_type,
                       ISNULL(tax.state, SPACE(2)) AS state,
                       ISNULL(tax.country, SPACE(10)) AS country,
                       tt.tax_type,
                       ISNULL(tt.W2_Local,tt.mastertax_code) AS mastertax_code,
                       CONCAT(CASE
                                WHEN tt.is_employer = 1 THEN
                                  'ER-'
                                ELSE
                                  'EE-'
                              END, CASE
                                     WHEN tt.is_fed = 1 THEN
                                       'FEDERAL'
                                     WHEN tt.is_state = 1 THEN
                                       'STATE'
                                     WHEN tt.is_local = 1 THEN
                                       'LOCAL'
                                     ELSE
                                       'OTHER'
                                   END) AS tax_class,
                       tt.description,
                       ISNULL(tax.amount_calculated_on, 0) amount_calculated_on,
                       ISNULL(tax.taxable_amount, 0) taxable_amount,
                       ISNULL(tax.amount, 0) AS amount,
	                  is_employer,
					  is_employee_tax,
					  is_fed,
					  is_state,
					  is_local
            INTO       #tmp_ee_taxes_raw
            FROM       #tmp_all_keys k
            JOIN       Capspay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND tch.is_deleted = 0
            INNER JOIN Capspay.Ps_Eor_Tax tax ON tax.timecard_header_id = tch.timecard_header_id
                                                 AND tax.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
            INNER JOIN Capspay.Pr_Tax_Type tt ON tax.tax_type_id = tt.tax_type_id
                                                 AND tt.is_deleted = 0
                                                 AND tax.is_employee_tax = 1
            WHERE      ISNULL(tax.country, '') = 'US'
				AND tax.ps_eor_tax_id NOT IN (SELECT ps_eor_tax_id FROM #la_sit_tax_id)
				AND ISNULL(tax.state, '') NOT IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY')
			
  		     IF (ISNULL(@P_W2_Type, ' ') = '1')
			 	DELETE FROM #tmp_ee_taxes_raw WHERE (ISNULL(is_fed, 0) <> 1) OR state IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY');
  		     IF (ISNULL(@P_W2_Type, ' ') = '2')
			 	DELETE FROM #tmp_ee_taxes_raw WHERE (ISNULL(is_local, 0) = 1)
  		     IF (ISNULL(@P_W2_Type, ' ') = '3')
			 	DELETE FROM #tmp_ee_taxes_raw WHERE (ISNULL(is_local, 0) = 1)
			
			-- 2019-01-10
			DELETE FROM #tmp_ee_taxes_raw WHERE state in ('VI', 'PR');


            SELECT     eor_employee_id AS ideor_employee,
                       ssn,
                       YEAR(pay_date) AS tax_year,
                       'TAXES     ' AS record_type,
                       ISNULL(state, SPACE(2)) AS tax_state,
                       ISNULL(country, SPACE(10)) AS tax_country,
                       tax_type,
                       mastertax_code,
                       CONCAT(CASE
                                WHEN is_employer = 1 THEN
                                  'ER-'
                                ELSE
                                  'EE-'
                              END, CASE
                                     WHEN is_fed = 1 THEN
                                       'FEDERAL'
                                     WHEN is_state = 1 THEN
                                       'STATE'
                                     WHEN is_local = 1 THEN
                                       'LOCAL'
                                     ELSE
                                       'OTHER'
                                   END) AS tax_class,
                       description AS tax_description,
                       SUM(ISNULL(amount_calculated_on, 0)) AS taxable_wages,
                       SUM(ISNULL(taxable_amount, 0)) AS gross_wages,
                       SUM(ISNULL(amount, 0)) AS tax_amount
            INTO       #tmp_ee_taxes
            FROM       #tmp_ee_taxes_raw
            GROUP      BY
              ISNULL(state, SPACE(2)),
              country,
              eor_employee_id,
              ssn,
              YEAR(pay_date),
              tax_type,
              description,
              mastertax_code,
              is_employer,
              is_employee_tax,
              is_fed,
              is_state,
              is_local
          
			  -- 2020-01-02
			  -- SELECT * FROM #tmp_ee_taxes;



			  /*
		IF ISNULL(@P_W2_Type, '0') = '0'					
		BEGIN
            INSERT INTO       #tmp_ee_taxes
				(ideor_employee,
                 ssn,
                 tax_year,
                 record_type,
                 tax_state,
                 tax_country,
                 tax_type,
                 mastertax_code,
				 tax_class,
                 tax_description,
                 taxable_wages,
                 gross_wages,
                 tax_amount
				)
            SELECT     ps.eor_employee_id AS ideor_employee,
                       ps.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'TAXES     ' AS record_type,
                       ISNULL('L6', SPACE(2)) AS tax_state,
                       ISNULL('US', SPACE(10)) AS tax_country,
                       LEFT(CONCAT('SIT-', ISNULL('TAX-LOUISIANA-W2', '')), 50) as tax_type,
                       LEFT(ISNULL('TAX-LOUISIANA-W2', ''), 30) as mastertax_code,
                       'EE-STATE' AS tax_class,
                       #l6_wages.description AS tax_description,
                       SUM(case when ABS(#l6_wages.sit_wages) > ABS(#l6_wages.deduction_wages) THEN #l6_wages.sit_wages ELSE #l6_wages.deduction_wages END) AS taxable_wages,
                       SUM(case when ABS(#l6_wages.sit_wages) > ABS(#l6_wages.deduction_wages) THEN #l6_wages.sit_wages ELSE #l6_wages.deduction_wages END) AS gross_wages,
                       SUM(ISNULL(#l6_wages.deduction_amount, 0)) + SUM(ISNULL(#l6_wages.tax_amount, 0)) AS tax_amount
            FROM     #l6_wages
			JOIN capspay.tc_timecard_header tch 
				on #l6_wages.timecard_header_id = tch.timecard_header_id
			JOIN capspay.Ps_Pay_Sheet ps
				on tch.Pay_Sheet_Id = ps.pay_sheet_id
				group by ps.eor_employee_id, ps.ssn, YEAR(ps.pay_date), #l6_wages.description
		END;
		*/
/* end Louisiana tax incentive 2016 fix */

            SELECT     ee.eor_employee_id AS ideor_employee,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'DEDUCTIONS     ' AS record_type,
                       CASE WHEN dc.description = 'S125' THEN dc.description ELSE ISNULL(dt.w2_code, '14') END AS w2_code,
                       dc.description AS deduction_class_description,
                       CASE WHEN dc.description = 'S125' THEN dc.description ELSE dt.description END AS deduction_description,
                       SUM(tcd.amount_calculated_on) deduction_wages,
                       SUM(tcd.amount) deduction_amount
            INTO       #tmp_deductions
            FROM       #tmp_all_keys k
            JOIN       CapsPay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            JOIN       CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
            JOIN       CapsPay.Tc_Timecard_Deduction tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
                                                            AND tcd.is_not_taken = 0
            JOIN       CapsPay.Pr_Deduction_Type dt ON tcd.deduction_type_id = dt.deduction_type_id
                                                       AND dt.is_deleted = 0
            JOIN       CapsPay.Pr_Deduction_Class dc ON dt.deduction_class_id = dc.deduction_class_id
            JOIN       CapsPay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
            WHERE      (((LEN(RTRIM(dt.w2_code)) > 0) or dc.Description = 'S125'))
            GROUP      BY
              ee.eor_employee_id,
              emp_master.ssn,
              YEAR(ps.pay_date),
              dc.deduction_class_id,
              dt.w2_code,
              dt.description,
              dc.description
			HAVING SUM(tcd.amount) != 0









			/*
            UNION ALL
            SELECT     ee.eor_employee_id AS ideor_employee,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'DEDUCTIONS     ' AS record_type,
                       ISNULL(dt.w2_code, '14') AS w2_code,
                       CASE
                         WHEN dc.description IN ('HSA', 'FSA') THEN
                           'S125'
                         ELSE
                           dc.description
                       END AS deduction_class_description,
                       CASE
                         WHEN dc.description IN ('HSA', 'FSA') THEN
                           'S125'
                         ELSE
                           dc.description
                       END AS deduction_description,
                       SUM(tcd.amount_calculated_on) deduction_wages,
                       SUM(tcd.amount) deduction_amount
            FROM       #tmp_all_keys k
            JOIN       CapsPay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            JOIN       CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
            JOIN       CapsPay.Tc_Timecard_Deduction tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
                                                            AND tcd.is_not_taken = 0
            JOIN       CapsPay.Pr_Deduction_Type dt ON tcd.deduction_type_id = dt.deduction_type_id
                                                       AND dt.is_deleted = 0
            JOIN       CapsPay.Pr_Deduction_Class dc ON dt.deduction_class_id = dc.deduction_class_id
            JOIN       CapsPay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
            WHERE      (dc.description IN ('S125', 'FSA', 'HSA'))
                       AND (dt.w2_code IN ('14')
                             OR dt.w2_code IS NULL)
            GROUP      BY
              ee.eor_employee_id,
              emp_master.ssn,
              YEAR(ps.pay_date),
              dc.deduction_class_id,
              ISNULL(dt.w2_code, '14'),
              dc.description
			  HAVING SUM(tcd.amount) != 0
			  */

            SELECT     ee.eor_employee_id,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       garn_type.garnishment_type AS record_type,
                       ISNULL(eg.state, SPACE(10)) AS garnishment_state,
                       pd.amount_calculated_on,
                       pd.amount
            INTO       #tmp_garnishments
            FROM       #tmp_all_keys k
            JOIN       CapsPay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
                                                  AND ps.pay_date BETWEEN @Ppaydate_From AND @Ppaydate_To
            JOIN       CapsPay.Ps_Deduction pd ON ps.pay_sheet_id = pd.pay_sheet_id
                                                  AND pd.is_deleted = 0
                                                  AND pd.is_not_taken = 0
            JOIN       CapsPay.Eo_Eor_Employee_Garnishment eg ON eg.eor_employee_garnishment_id = pd.eor_employee_garnishment_id
                                                                 AND pd.is_deleted = 0
            INNER JOIN CapsPay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = eg.credit_garnishment_type_id
                                                                AND garn_type.is_deleted = 0
            JOIN       CapsPay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
            WHERE pd.amount != 0;

            SELECT     ee.eor_employee_id,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'MINOR_TRUST_FUND     ' AS record_type,
                       ISNULL(mtf.state, SPACE(10)) AS mtf_state,
                       pd.amount_calculated_on,
                       pd.amount
            INTO       #tmp_mtf
            FROM       #tmp_all_keys k
            JOIN       CapsPay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            JOIN       CapsPay.Ps_Deduction pd ON ps.pay_sheet_id = pd.pay_sheet_id
                                                  AND pd.is_deleted = 0
                                                  AND pd.is_not_taken = 0
            JOIN       CapsPay.Eo_Eor_Employee_Minor_Trust_Fund mtf ON mtf.eor_employee_minor_trust_fund_id = pd.eor_employee_minor_trust_fund_id
                                                                       AND mtf.is_deleted = 0
            JOIN       CapsPay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
		    WHERE pd.amount != 0




            SELECT ideor_employee,
                   ssn,
                   tax_description,
                   mastertax_code,
                   CASE
                     WHEN tax_type LIKE '%FIT%' THEN
                       taxable_wages
                   END AS box1,
                   CASE
                     WHEN tax_type LIKE '%FIT%' THEN
                       tax_amount
                   END AS box2,
                   CASE
                     WHEN tax_type LIKE '%FICA%' THEN
                       taxable_wages
                   END AS box3,
                   CASE
                     WHEN tax_type LIKE '%FICA%' THEN
                       tax_amount
                   END AS box4,
                   CASE
                     WHEN tax_type LIKE '%MEDI-%' THEN
                       taxable_wages
                   END AS box5,
                   CASE
                     WHEN tax_type LIKE '%MEDI%' THEN
                       tax_amount
                   END AS box6,
                   CASE
                     WHEN tax_type LIKE '%SIT%' THEN
                       tax_state
                   END AS box15,
                   CASE
                     WHEN tax_type LIKE '%SIT%' THEN
                       taxable_wages
                   END AS box16,
                   CASE
                     WHEN tax_type LIKE '%SIT%' THEN
                       tax_amount
                   END AS box17,
                   CASE
                     WHEN tax_type LIKE '%SDI%' THEN
                       tax_amount
                   END AS sdi_amount,
                   CASE
                     WHEN tax_type LIKE '%SDI%' THEN
                       taxable_wages
                   END AS sdi_wages,
                   CASE
                     WHEN tax_type LIKE '%SDI%' THEN
                       tax_state
                   END AS sdi_state,
                   CASE
                     WHEN tax_type LIKE '%SUI%' THEN
                       tax_amount
                   END AS sui_amount,
                   CASE
                     WHEN tax_type LIKE '%SUI%' THEN
                       taxable_wages
                   END AS sui_wages,
                   CASE
                     WHEN tax_type LIKE '%SUI%' THEN
                       tax_state
                   END AS sui_state,
                   CASE
                     WHEN tax_type LIKE '%WC%' THEN
                       tax_amount
                   END AS wc_amount,
                   CASE
                     WHEN tax_type LIKE '%WC%' THEN
                       taxable_wages
                   END AS wc_wages,
                   CASE
                     WHEN tax_type LIKE '%WC%' THEN
                       tax_state
                   END AS wc_state,
                   CASE
                     WHEN tax_type LIKE '%FLI%' THEN
                       tax_amount
                   END AS fli_amount,
                   CASE
                     WHEN tax_type LIKE '%FLI%' THEN
                       taxable_wages
                   END AS fli_wages,
                   CASE
                     WHEN tax_type LIKE '%FLI%' THEN
                       tax_state
                   END AS fli_state,
                   CASE
                     WHEN tax_type LIKE '%HCSF%' THEN
                       tax_amount
                   END AS hcsf_amount,
                   CASE
                     WHEN tax_type LIKE '%HCSF%' THEN
                       taxable_wages
                   END AS hcsf_wages,
                   CASE
                     WHEN tax_type LIKE '%HCSF%' THEN
                       tax_state
                   END AS hcsf_state,
                   CASE
                     WHEN tax_type LIKE '%EIC%' THEN
                       tax_amount
                   END AS eic_amount,
                   CASE
                     WHEN tax_type LIKE '%EIC%' THEN
                       taxable_wages
                   END AS eic_wages,
                   CASE
                     WHEN tax_type LIKE '%EIC%' THEN
                       tax_state
                   END AS eic_state,
                   CASE
                     WHEN tax_class LIKE '%LOCAL%' AND tax_type NOT LIKE '%TRANS%' THEN
                       taxable_wages
                   END AS box18,
                   CASE
                     WHEN tax_class LIKE '%LOCAL%' AND tax_type NOT LIKE '%TRANS%'THEN
                       tax_amount
                   END AS box19,
                   CASE
                     WHEN tax_class LIKE '%LOCAL%' AND tax_type NOT LIKE '%TRANS%'  THEN
                       tax_state
                   END AS box20,
                   CASE
                     WHEN tax_type LIKE '%TRANS%' THEN
                       tax_amount
                   END AS transit_amount,
                   CASE
                     WHEN tax_type LIKE '%TRANS%' THEN
                       taxable_wages
                   END AS transit_wages,
                   CASE
                     WHEN tax_type LIKE '%TRANS%' THEN
                       tax_state
                   END AS transit_state
            INTO   #tmp_w2_raw
            FROM   #tmp_ee_taxes
            
            UPDATE te SET te.box16=b1.box1
            FROM #tmp_w2_raw te
            JOIN #tmp_w2_raw b1 ON te.ideor_employee=b1.ideor_employee AND b1.Mastertax_Code='FIT'
            AND te.box15='CA'
            WHERE NOT EXISTS(SELECT 1
            FROM #iscapartialresident ca
            WHERE te.ideor_employee=ca.Eor_Employee_Id AND ca.isCAPartialResident=1)
            AND EXISTS(SELECT 1
            FROM #iscapartialresident ca
            WHERE te.ideor_employee=ca.Eor_Employee_Id)            
            
            UPDATE te SET te.box16=s.state_calculated_on
            FROM #tmp_w2_raw te
            JOIN #tmp_w2_raw b1 ON te.ideor_employee=b1.ideor_employee AND b1.Mastertax_Code='FIT'
            AND te.box15='CA'
            JOIN #cawages AS s ON te.ideor_employee=s.Eor_Employee_Id
            WHERE EXISTS(SELECT 1
            FROM #iscapartialresident ca
            WHERE te.ideor_employee=ca.Eor_Employee_Id AND ca.isCAPartialResident=1)
			-- 2020-01-02
			-- select * from #tmp_w2_raw;


            SELECT ideor_employee,
                   ssn,
                   SUM(box1) box1,
                   SUM(box2) box2,
                   SUM(box3) box3,
                   SUM(box4) box4,
                   SUM(box5) box5,
                   SUM(box6) box6
            INTO   #tmp_w2_federal
            FROM   #tmp_w2_raw
            GROUP  BY
              ideor_employee,
              ssn;


				SELECT ideor_employee,
					   ssn,
					   box15,
					   box16,
					   box17,
					   ROW_NUMBER()
						 OVER (
						   PARTITION BY ssn, ideor_employee
						   ORDER BY ssn, ideor_employee, box15) AS state_record_number
				INTO   #tmp_w2_state
				FROM   (SELECT ideor_employee,
							   ssn,
							   box15,
							   SUM(box16) box16,
							   SUM(box17) box17
						FROM   #tmp_w2_raw
						WHERE  box15 IS NOT NULL
						GROUP  BY
						  ideor_employee,
						  ssn,
						  box15
						UNION ALL
						SELECT ideor_employee,
							   ssn,
							   work_state AS box15,
							   taxable_gross_wages AS box16,
							   CONVERT(DECIMAL(16, 2), 0.00) AS box17
						FROM   #tmp_gross_wages
						WHERE  work_state IN ('AK', 'FL', 'NV', 'NH',
											  'SD', 'TN', 'TX', 'WA', 'WY') AND @P_W2_Type IN ('0', '2', '3') ) t_state_wages
				ORDER  BY
				  ssn,
				  ideor_employee,
				  box15;
			  

--			  IF (ISNULL(@P_W2_Type, '0') = '1')
--				TRUNCATE TABLE #tmp_w2_state;
/* puerto rico */

			  -- DELETE FROM #tmp_w2_state WHERE box15 !='PR'
			  -- DELETE FROM #tmp_w2_state WHERE box15 !='L6'
              DROP TABLE IF EXISTS #tmp_resident_state
			  SELECT keys.ideor_employee, a.state
			  INTO #tmp_resident_state
			  FROM 
			  (
			  SELECT k.ideor_employee, 
				MAX(idpay_sheet) idpay_sheet
			  FROM #tmp_all_keys k
			  GROUP BY ideor_employee
			  ) keys
			  JOIN capspay.ps_pay_sheet ps
				on keys.idpay_sheet = ps.pay_sheet_id
				and ps.is_deleted = 0
			  JOIN capspay.eo_eor_employee_address a
				on a.eor_employee_address_id = ps.eor_employee_address_res_id
			  
              DROP TABLE IF EXISTS #tmp_res_state_adjustment
			  -- SELECT SSN FROM capspay.Ps_Pay_Sheet where pay_sheet_id = 2581824;
				  SELECT #fed.ideor_employee, #fed.box1, #state.box16, (ISNULL(#fed.box1, 0) - ISNULL(#state.box16, 0)) as maximum_adjustment
				  INTO #tmp_res_state_adjustment
				  FROM
				  #tmp_w2_federal #fed
				  LEFT JOIN
				  (
				  SELECT ideor_employee, SUM(ISNULL(box16, 0)) as box16
				  FROM #tmp_w2_state 
				  GROUP BY ideor_employee
				  ) #state
				  on #state.ideor_employee = #fed.ideor_employee
				  -- WHERE #state.box16 < #fed.box1;
				  -- 2020-01-17
				  -- select * from #tmp_foreign_taxable_wages;
				  -- select * from #tmp_res_state_adjustment where maximum_adjustment != 0;

				  UPDATE #tmp_w2_state
					SET #tmp_w2_state.box16 = #tmp_w2_state.box16 + (CASE WHEN #tmp_foreign_taxable_wages.foreign_gross_wages > #tmp_res_state_adjustment.maximum_adjustment THEN #tmp_res_state_adjustment.maximum_adjustment ELSE #tmp_foreign_taxable_wages.foreign_gross_wages END)
				  FROM #tmp_w2_state
				  JOIN #tmp_resident_state
					on #tmp_w2_state.box15 = #tmp_resident_state.State
					and #tmp_w2_state.ideor_employee = #tmp_resident_state.ideor_employee
				  JOIN #tmp_foreign_taxable_wages
					ON #tmp_foreign_taxable_wages.ideor_employee = #tmp_w2_state.ideor_employee
				  JOIN #tmp_res_state_adjustment 
					on #tmp_w2_state.ideor_employee = #tmp_res_state_adjustment.ideor_employee;
            SELECT ideor_employee,
                   ssn,
                   tax_description,
                   mastertax_code,
                   amount,
                   wages,
                   ROW_NUMBER()
                     OVER (
                       PARTITION BY ssn, ideor_employee
                       ORDER BY ssn, ideor_employee, amount DESC, mastertax_code, tax_description) AS box14_record_number
            INTO   #tmp_box14_items
            FROM   (SELECT ideor_employee,
                           ssn,
                           LEFT(CONCAT(sdi_state, 'SDI', SPACE(30)), 20) AS tax_description,
                           LEFT(mastertax_code, 20) AS mastertax_code,
                           SUM(sdi_amount) amount,
                           SUM(sdi_wages) wages
                    FROM   #tmp_w2_raw
                    WHERE  sdi_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      mastertax_code,
                      tax_description,
                      sdi_state
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           tax_description,
                           mastertax_code,
                           SUM(ISNULL(sui_amount, 0)) amount,
                           SUM(ISNULL(sui_wages, 0)) wages
                    FROM   #tmp_w2_raw
                    WHERE  sui_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      tax_description,
                      mastertax_code,
                      sui_state
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           tax_description,
                           mastertax_code,
                           SUM(ISNULL(wc_amount, 0)) amount,
                           SUM(ISNULL(wc_wages, 0)) wages
                    FROM   #tmp_w2_raw
                    WHERE  wc_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      tax_description,
                      mastertax_code,
                      wc_state
                    UNION ALL
					SELECT ideor_employee,
                           ssn,
                           tax_description,  -- 2019-01-09
                           CONCAT(RTRIM(LTRIM(transit_state)), ' TRANS TAX WAGES') AS mastertax_code,
                           SUM(ISNULL(transit_wages, 0)) amount,
                           SUM(ISNULL(transit_wages, 0)) wages
                    FROM   #tmp_w2_raw
                    WHERE  transit_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      tax_description,
                      mastertax_code,
                      transit_state
                    UNION ALL
					SELECT ideor_employee,
                           ssn,
                           tax_description,
                           CONCAT(RTRIM(LTRIM(transit_state)), ' TRANS TAX AMOUNT') AS mastertax_code,
                           SUM(ISNULL(transit_amount, 0)) amount,
                           SUM(ISNULL(transit_amount, 0)) wages
                    FROM   #tmp_w2_raw
                    WHERE  transit_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      tax_description,
                      mastertax_code,
                      transit_state
				    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           tax_description,
                           mastertax_code,
                           SUM(ISNULL(fli_amount, 0)) amount,
                           SUM(ISNULL(fli_wages, 0)) wages
                    FROM   #tmp_w2_raw
                    WHERE  fli_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      tax_description,
                      mastertax_code,
                      fli_state
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           tax_description,
                           mastertax_code,
                           SUM(ISNULL(hcsf_amount, 0)) amount,
                           SUM(ISNULL(hcsf_wages, 0)) wages
                    FROM   #tmp_w2_raw
                    WHERE  hcsf_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      tax_description,
                      mastertax_code,
                      hcsf_state
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           tax_description,
                           mastertax_code,
                           SUM(ISNULL(eic_amount, 0)) amount,
                           SUM(ISNULL(eic_wages, 0)) wages
                    FROM   #tmp_w2_raw
                    WHERE  eic_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      tax_description,
                      mastertax_code,
                      eic_state
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           LEFT(CONCAT(deduction_description, SPACE(35)), 20) AS tax_description,
                           LEFT(CONCAT(deduction_class_description, SPACE(30)), 20) AS mastertax_code,
                           SUM(ISNULL(deduction_amount, 0)) amount,
                           SUM(ISNULL(deduction_wages, 0)) wages
                    FROM   #tmp_deductions
                    WHERE  deduction_amount IS NOT NULL
                           AND ISNUMERIC(w2_code) = 1
                           AND ISNULL(w2_code, '') != '10'
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      deduction_description,
                      deduction_class_description
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           LEFT(CONCAT(deduction_description, SPACE(35)), 20) AS tax_description,
                           LEFT(CONCAT(deduction_class_description, SPACE(30)), 20) AS mastertax_code,
                           SUM(ISNULL(deduction_amount, 0)) amount,
                           SUM(ISNULL(deduction_wages, 0)) wages
                    FROM   #tmp_deductions
                    WHERE  deduction_amount IS NOT NULL
                           AND ISNULL(w2_code, '') = 'S125'
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      deduction_description,
                      deduction_class_description
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           'NY Wages' AS tax_description,
                           'NY Wages' AS mastertax_code,
                           SUM(ISNULL(taxable_gross_wages, 0)) amount,
                           SUM(ISNULL(taxable_gross_wages, 0)) wages
                    FROM   #tmp_gross_wages
                    WHERE  work_state = 'NY'
                           AND taxable_gross_wages IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn
                    HAVING
                      SUM(taxable_gross_wages) > 0
					  union all
						select k.ideor_employee,
							ps.ssn,
							'Medical Fringe Benefit' as description, 
							LEFT('Medical Fringe Benefit', 20) as mastertax_code,
							SUM(ISNULL(tcg.g_gross, 0)) AS amount,
							0 AS wages
						FROM   #tmp_all_keys k
								Join capspay.ps_pay_sheet ps  (NOLOCK)
								on k.idpay_sheet = ps.pay_sheet_id
							join capspay.tc_timecard_header tch (NOLOCK)
								ON tch.pay_sheet_id = ps.pay_sheet_id
								AND tch.is_deleted = 0
							join CapsPay.vw_tc_timecard_gross tcg (NOLOCK)
								on tch.timecard_header_id = tcg.timecard_header_id
								and tcg.is_deleted = 0
							JOIN capspay.pr_pay_type pt (NOLOCK)
								ON tcg.pay_type_id = pt.pay_type_id
								and pt.is_deleted = 0 
								and pt.pay_type = '413'
							group by k.ideor_employee, 
								ps.ssn, 
								pt.description,
								YEAR(ps.pay_date)
					  
					  union all
						select k.ideor_employee,
							ps.ssn,
							'Medical Fringe Benefit' as description, 
							LEFT('Medical Fringe Benefit', 20) as mastertax_code,
							SUM(ISNULL(tcg.g_gross, 0)) AS amount,
							0 AS wages
						FROM   #tmp_all_keys k
								Join capspay.ps_pay_sheet ps  (NOLOCK)
								on k.idpay_sheet = ps.pay_sheet_id
							join capspay.tc_timecard_header tch (NOLOCK)
								ON tch.pay_sheet_id = ps.pay_sheet_id
								AND tch.is_deleted = 0
							join CapsPay.vw_tc_timecard_gross tcg (NOLOCK)
								on tch.timecard_header_id = tcg.timecard_header_id
								and tcg.is_deleted = 0
							JOIN capspay.pr_pay_type pt (NOLOCK)
								ON tcg.pay_type_id = pt.pay_type_id
								and pt.is_deleted = 0 
								and pt.pay_type = '426'
							group by k.ideor_employee, 
								ps.ssn, 
								pt.description,
								YEAR(ps.pay_date)
					  union all
						select k.ideor_employee,
							ps.ssn,
							'Medical Fringe Benefit' as description, 
							LEFT('Medical Fringe Benefit', 20) as mastertax_code,
							SUM(ISNULL(tcg.g_gross, 0)) AS amount,
							0 AS wages
						FROM   #tmp_all_keys k
								Join capspay.ps_pay_sheet ps  (NOLOCK)
								on k.idpay_sheet = ps.pay_sheet_id
							join capspay.tc_timecard_header tch (NOLOCK)
								ON tch.pay_sheet_id = ps.pay_sheet_id
								AND tch.is_deleted = 0
							join CapsPay.vw_tc_timecard_gross tcg (NOLOCK)
								on tch.timecard_header_id = tcg.timecard_header_id
								and tcg.is_deleted = 0
							JOIN capspay.pr_pay_type pt (NOLOCK)
								ON tcg.pay_type_id = pt.pay_type_id
								and pt.is_deleted = 0 
								and pt.pay_type IN ('192')
							JOIN capspay.pa_batch ba
								ON tch.batch_id = ba.batch_id
								AND ba.is_deleted = 0
							JOIN capspay.cl_project p
								ON ba.project_id = p.project_id
								AND p.is_deleted = 0
							JOIN CAPSPAY.cl_client c
								ON p.client_id = c.client_id
								AND c.is_deleted = 0
								AND (c.client_name like '%green day%' OR c.client_name like '%EBPM%')
							group by k.ideor_employee, 
								ps.ssn, 
								pt.description,
								YEAR(ps.pay_date)
                        UNION ALL
                        SELECT Eor_Employee_Id,Ssn,'OT Wages' AS description,'OT Wages' as mastertax_code,
                        ot.otPrem AS amount,
                        0 AS wages
                        FROM #otprem ot
                        UNION ALL
                        SELECT Eor_Employee_Id,Ssn,description,mastertax_code,otWages AS amount,otWages AS wages
                        FROM #finalalotwages
					 ) t_box14_items
								
            ORDER  BY
              ssn,
              ideor_employee,
              mastertax_code,
              tax_description;


			  /* 2020-01-07 original is below */
			  /*
            SELECT     ee.eor_employee_id AS ideor_employee,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'DEDUCTIONS     ' AS record_type,
					   'CANADIAN DEDUCTIONS' AS description,
                       SUM(tcd.amount_calculated_on) deduction_wages,
                       SUM(tcd.amount) deduction_amount
            INTO       #tmp_canadian_deductions
            FROM       #tmp_all_keys k
            JOIN       CapsPay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            JOIN       CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
            JOIN       CapsPay.Tc_Timecard_Deduction tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
                                                            AND tcd.is_not_taken = 0
            JOIN       CapsPay.Pr_Deduction_Type dt ON tcd.deduction_type_id = dt.deduction_type_id
                                                       AND dt.is_deleted = 0
            JOIN       CapsPay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
            WHERE      dt.Deduction_Type like 'can-%'
            GROUP      BY
              ee.eor_employee_id,
              emp_master.ssn,
              YEAR(ps.pay_date)
			HAVING SUM(tcd.amount) != 0;	        
			*/
		SELECT COALESCE(wages.ideor_employee, ded.ideor_employee) ideor_employee, 
		   ISNULL(wages.deduction_type, 'Gross Wages') as deduction_type, 
		   ISNULL(wages.description, '') AS description, 
		   COALESCE(wages.ssn, ded.ssn) ssn, 
		   COALESCE(wages.record_type, ded.record_type) as record_type, 
		   COALESCE(wages.tax_year, ded.tax_year) tax_year, 
		   COALESCE(wages.deduction_wages, ded.deduction_wages, 0) AS deduction_wages, 
		   ISNULL(ded.deduction_amount, 0) AS deduction_amount
		   INTO       #tmp_canadian_deductions
		   FROM
		   (
            SELECT     ee.eor_employee_id AS ideor_employee,
                       emp_master.ssn,
					  -- pt.Pay_Type as deduction_type,
					  'Gross Wages' as deduction_type,
					--   tcg.Timecard_Header_Id,
                       YEAR(ps.pay_date) AS tax_year,
                       'DEDUCTIONS     ' AS record_type,
					   'CANADIAN DEDUCTIONS' AS description,
                       sum(tcg.g_gross) deduction_wages
            FROM       #tmp_all_keys k
            JOIN       CapsPay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
			JOIN		CapsPay.eo_eor_employee_address a on ps.[Eor_Employee_Address_Res_Id] = a.eor_employee_address_id
            JOIN       CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
            JOIN       CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                            AND tcg.is_deleted = 0
			JOIN       CapsPay.pr_pay_type pt on tcg.pay_type_id = pt.pay_type_id
												and pt.is_deleted = 0
            JOIN       CapsPay.su_location su ON tcg.Location_Id = su.Location_Id
                                                       AND su.is_deleted = 0
													   and su.Country = 'CA'
            JOIN       CapsPay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
		    WHERE a.state = 'NY' and su.Country = 'CA'
            GROUP      BY
              ee.eor_employee_id,
              emp_master.ssn,
              YEAR(ps.pay_date)
			HAVING SUM(tcg.g_gross) != 0     
			) wages
			FULL OUTER JOIN
			(
            SELECT     ee.eor_employee_id AS ideor_employee,
                       emp_master.ssn,
					   -- dt.Deduction_Type,
					   -- tcd.Timecard_Header_Id,
                       YEAR(ps.pay_date) AS tax_year,
                       'DEDUCTIONS     ' AS record_type,
					   'CANADIAN DEDUCTIONS' AS description,
                       sum(tcd.amount_calculated_on) deduction_wages,
                       sum(tcd.amount) deduction_amount
            FROM       #tmp_all_keys k
            JOIN       CapsPay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
			JOIN		CapsPay.eo_eor_employee_address a on ps.[Eor_Employee_Address_Res_Id] = a.eor_employee_address_id
            JOIN       CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
            JOIN       CapsPay.Tc_Timecard_Deduction tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
                                                            AND tcd.is_not_taken = 0
            JOIN       CapsPay.Pr_Deduction_Type dt ON tcd.deduction_type_id = dt.deduction_type_id
                                                       AND dt.is_deleted = 0
            JOIN       CapsPay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
            WHERE      dt.Deduction_Type like 'can-%' and a.state = 'NY'
            GROUP      BY
              ee.eor_employee_id,
              emp_master.ssn,
              YEAR(ps.pay_date)
			HAVING SUM(tcd.amount) != 0	        
			) ded
			on wages.ideor_employee = ded.ideor_employee
			and wages.SSN = ded.SSN
			and wages.tax_year = ded.tax_year
			order by wages.ssn

			-- 2020-01-05
--			select * from #tmp_canadian_deductions;
--			select * from #tmp_box14_items


			UPDATE box14
			SET box14.wages = box14.wages + cd.deduction_wages,
				box14.amount = box14.amount + cd.deduction_wages
			FROM #tmp_box14_items box14
			JOIN #tmp_canadian_deductions cd
			ON box14.ideor_employee = cd.ideor_employee
			WHERE mastertax_code = 'NY Wages'
			AND box14.ideor_employee = cd.ideor_employee;


            SELECT ideor_employee,
                   ssn,
                   deduction_class_description,
                   w2_code,
                   amount,
                   wages,
                   ROW_NUMBER()
                     OVER (
                       PARTITION BY ssn, ideor_employee
                       ORDER BY ssn, ideor_employee, sort_order, w2_code, deduction_class_description) AS box12_record_number
            INTO   #tmp_box12_items
            FROM   (SELECT ideor_employee,
                           ssn,
                           w2_code,
                           deduction_class_description,
                           SUM(ISNULL(deduction_amount, 0)) amount,
                           SUM(ISNULL(deduction_wages, 0)) wages,
                           CASE
                             WHEN w2_code = 'D' THEN
                               CONCAT('0000', w2_code)
                             ELSE
                               CONCAT('0001', w2_code)
                           END AS sort_order
                    FROM   #tmp_deductions
                    WHERE  deduction_amount IS NOT NULL
                           AND ISNUMERIC(w2_code) = 0
						   AND (w2_code != 'S125')
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      deduction_description,
                      deduction_class_description,
                      w2_code
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           w2_code,
                           LEFT(ISNULL(description, SPACE(20)), 20) AS deduction_class_description,
                           SUM(ISNULL(amount, 0)) AS amount,
                           CONVERT(DECIMAL(16, 2), 0) wages,
                           CASE
                             WHEN w2_code = 'D' THEN
                               CONCAT('0000', w2_code)
                             ELSE
                               CONCAT('0001', w2_code)
                           END AS sort_order
                    FROM   dbo.W2_External_Reporting_Item
                    WHERE  amount IS NOT NULL
                           AND ISNUMERIC(w2_code) = 0
                           -- AND CONVERT(CHAR(4), YEAR(pay_date)) = @P_Year
						   AND pay_date BETWEEN @Ppaydate_From AND @Ppaydate_To
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      description,
                      w2_code
					  union all
						select k.ideor_employee,
							ps.ssn,
							'FF' as w2_code, 
							LEFT(ISNULL(pt.Description, 'ICHRA REIMBURSEMENT - NON-TAXABLE'), 20) as deduction_class_description,
							SUM(ISNULL(tcg.g_gross, 0)) AS amount,
							SUM(ISNULL(tcg.g_gross, 0)) AS wages,
                            CONCAT('0001', '') AS sort_order
						FROM   #tmp_all_keys k
								Join capspay.ps_pay_sheet ps  (NOLOCK)
								on k.idpay_sheet = ps.pay_sheet_id
							join capspay.tc_timecard_header tch (NOLOCK)
								ON tch.pay_sheet_id = ps.pay_sheet_id
								AND tch.is_deleted = 0
							join CapsPay.vw_tc_timecard_gross tcg (NOLOCK)
								on tch.timecard_header_id = tcg.timecard_header_id
								and tcg.is_deleted = 0
							JOIN capspay.pr_pay_type pt (NOLOCK)
								ON tcg.pay_type_id = pt.pay_type_id
								and pt.is_deleted = 0 
								and pt.pay_type = '594'
							group by k.ideor_employee, 
								ps.ssn, 
								pt.description,
								YEAR(ps.pay_date)
					  ) t_box12_items
            ORDER  BY
              ssn,
              ideor_employee,
              w2_code,
              deduction_class_description;

            SELECT ideor_employee,
                   ssn,
                   box20,
                   -- tax_description,
				   mastertax_code AS tax_description,
                   mastertax_code,
                   SUM(box18) box18,
                   SUM(box19) box19,
                   ROW_NUMBER()
                     OVER (
                       PARTITION BY ssn, ideor_employee
                       ORDER BY ssn, ideor_employee, box20) AS local_record_number
            INTO   #tmp_w2_local
            FROM   #tmp_w2_raw
            WHERE  box18 IS NOT NULL
            GROUP  BY
              ssn,
              ideor_employee,
              -- tax_description,
              box20,
              mastertax_code
            HAVING
              SUM(box18) > 0
            ORDER  BY
              ssn,
              ideor_employee,
              box20,
              -- tax_description,
              mastertax_code


--		IF (ISNULL(@P_W2_Type, '0') = '2')
--			TRUNCATE TABLE #tmp_w2_local;

            SELECT eor_id,
                   corp_name AS er_corp_name,
                   dba_name AS er_dba_name,
                   fed_id,
                   sui_id,
                   addr_line_1 AS er_address_1,
                   addr_line_2 AS er_address_2,
                   city AS er_city,
                   state AS er_state,
                   zip AS er_zip,
                   country AS er_country,
                   export_path,
                   employer_number,
                   legal_name AS er_legal_name
            INTO   #tmppayrollcompanyinfo
            FROM   CapsPay.Aa_Eor
            WHERE  is_deleted = 0
                   AND is_active = 1;

            SELECT @P_Eor_Id AS ideor,
                   addr_line_1 AS er_office_address_1,
                   addr_line_2 AS er_office_address_2,
                   addr_city AS er_office_city,
                   addr_state AS er_office_state,
                   addr_zip AS er_office_zip,
                   addr_country AS er_office_country,
                   office_abrev AS er_office_id,
                   --phone AS er_office_phone,
                   '818-848-6022' AS er_office_phone,
                   fax AS er_office_fax
            INTO   #tmppayrollofficeinfo
            FROM   CapsPay.Ax_Office
            WHERE  office_abrev = 'LA';

            SELECT addr.ideor_employee,
                   ee.eor_id,
                   addr.ideor_employee_address,
                   a.addr_line_1 AS mail_address_1,
                   a.addr_line_2 AS mail_address_2,
                   a.city AS mail_city,
                   a.state AS mail_state,
                   a.zip AS mail_zip,
                   a.country AS mail_country,
                   ISNULL(a.phone, SPACE(20)) AS mail_phone
            INTO   #tmp_ee_mail_address
            FROM   (SELECT          ISNULL(mail.ideor_employee, res.ideor_employee) ideor_employee,
                                    ISNULL(mail_address, res_address) AS ideor_employee_address
                    FROM            (SELECT     #tmpkeys.ideor_employee,
                                                MAX(ee.eor_employee_address_id) AS res_address
                                     FROM       #tmpkeys
                                     INNER JOIN CapsPay.Eo_Eor_Employee_Address ee ON #tmpkeys.ideor_employee = ee.eor_employee_id
                                                                                      AND ee.is_deleted = 0
                                                                                      AND (ISNULL(ee.addr_line_1, '') != ''
                                                                                           AND ee.addr_type = 'P')
                                     GROUP      BY
                                      #tmpkeys.ideor_employee) res
                    LEFT OUTER JOIN (SELECT     #tmpkeys2.ideor_employee,
                                                MAX(ee.eor_employee_address_id) AS mail_address
                                     FROM       #tmpkeys2
                                     INNER JOIN CapsPay.Eo_Eor_Employee_Address ee ON #tmpkeys2.ideor_employee = ee.eor_employee_id
                                                                                      AND ee.is_deleted = 0
                                                                                      AND (ISNULL(ee.addr_line_1, '') != ''
                                                                                           AND ee.addr_type = 'M'
																						   AND ee.is_latest = 1
																						   AND ee.is_mailing_active = 1
																						   )
                                     GROUP      BY
                                      #tmpkeys2.ideor_employee) mail ON res.ideor_employee = mail.ideor_employee) addr
            JOIN   #tmpkeys3 ON #tmpkeys3.ideor_employee = addr.ideor_employee
            JOIN   CapsPay.Eo_Eor_Employee_Address a ON a.eor_employee_address_id = addr.ideor_employee_address
            JOIN   CapsPay.Eo_Eor_Employee ee ON #tmpkeys3.ideor_employee = ee.eor_employee_id;

            SELECT     res_address.ideor_employee,
                       emp_master.last_name,
                       emp_master.first_name,
                       ISNULL(emp_master.middle_initial, ' ') cinitial,
                       ISNULL(a.addr_line_1, SPACE(50)) AS ee_address_1,
                       ISNULL(a.addr_line_2, SPACE(50)) AS ee_address_2,
                       a.city AS ee_city,
                       a.state AS ee_state,
                       a.zip AS ee_zip,
                       a.country AS ee_country,
                       ISNULL(a.phone, SPACE(20)) AS ee_phone
            INTO       #tmp_ee_resident_address
            FROM       CapsPay.Eo_Eor_Employee ee
            JOIN       CapsPay.Eo_Eor_Employee_Address a ON ee.eor_employee_id = a.eor_employee_id
                                                            AND ee.is_deleted = 0
                                                            AND a.is_deleted = 0
            JOIN       (SELECT #tmpkeys.ideor_employee,
                               MAX(a.eor_employee_address_id) ideor_employee_address
                        FROM   #tmpkeys
                        JOIN   CapsPay.Eo_Eor_Employee_Address a ON #tmpkeys.ideor_employee = a.eor_employee_id
                                                                    AND a.is_deleted = 0
                                                                    AND a.addr_type = 'P'
                        GROUP  BY
                         #tmpkeys.ideor_employee) res_address ON a.eor_employee_address_id = res_address.ideor_employee_address
            INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = a.eor_employee_id
                                                      AND emp.is_deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0;



			INSERT INTO #tmp_w2_state (ideor_employee, box15, box16, box17)
			SELECT ideor_employee, box20, 0, 0
			FROM
			(
			SELECT l.ideor_employee, l.box20, 
				s.box15, s.ideor_employee as eor_employee_id
			FROM #tmp_w2_local l 
			LEFT JOIN #tmp_w2_state s
			ON l.ideor_employee = s.ideor_employee
				AND l.box20 = s.box15
			) no_state_wages
			WHERE no_state_wages.eor_employee_id IS NULL;



            SELECT    k.ideor,
                      k.ideor_employee,
                      f.ssn,
                      pa.last_name,
                      pa.first_name,
                      pa.cinitial,
                      ISNULL(ma.mail_address_1, SPACE(50)) AS mail_address_1 ,
                      ISNULL(ma.mail_address_2, SPACE(50)) AS mail_address_2,
                      ISNULL(ma.mail_city, SPACE(50)) AS mail_city,
                      ISNULL(ma.mail_state, SPACE(10)) as mail_state,
                      ISNULL(ma.mail_zip, SPACE(15)) as mail_zip,
                      ISNULL(ma.mail_country, SPACE(10)) as mail_country,
                      ISNULL(ma.mail_phone, SPACE(15)) as mail_phone,
                      ee_address_1,
                      ee_address_2,
                      ee_city,
                      ee_state,
                      ee_zip,
                      ee_country,
                      ee_phone,
                      ISNULL(f.box1, 0) AS box1,
                      ISNULL(f.box2, 0) AS box2,
                      ISNULL(f.box3, 0) AS box3,
                      ISNULL(f.box4, 0) AS box4,
                      ISNULL(f.box5, 0) AS box5,
                      ISNULL(f.box6, 0) AS box6,
                      CONVERT(DECIMAL(16, 2), t.tips_amount) AS box7,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box8,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box9,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box10,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box11,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box12a_amount,
                      SPACE(10) AS box12a_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box12b_amount,
                      SPACE(10) AS box12b_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box12c_amount,
                      SPACE(10) AS box12c_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box12d_amount,
                      SPACE(10) AS box12d_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box12e_amount,
                      SPACE(10) AS box12e_code,
                      SPACE(3) AS box13,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14a_amount,
                      SPACE(20) AS box14a_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14b_amount,
                      SPACE(20) AS box14b_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14c_amount,
                      SPACE(20) AS box14c_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14d_amount,
                      SPACE(20) AS box14d_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14e_amount,
                      SPACE(20) AS box14e_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14f_amount,
                      SPACE(20) AS box14f_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14g_amount,
                      SPACE(20) AS box14g_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14h_amount,
                      SPACE(20) AS box14h_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14i_amount,
                      SPACE(20) AS box14i_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14j_amount,
                      SPACE(20) AS box14j_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14k_amount,
                      SPACE(20) AS box14k_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14l_amount,
                      SPACE(20) AS box14l_code,
                      ISNULL(s.box15, SPACE(15)) AS box15_state_1,
                      SPACE(25) AS box15_state_id_1,
                      SPACE(25) AS er_sui_id_1,
                      ISNULL(s.box16, 0) AS box16_1,
                      ISNULL(s.box17, 0) AS box17_1,
                      ISNULL(s.state_record_number, 0) AS state_record_number,
                      CASE
                        WHEN s.state_record_number = 1 THEN
                          1
                        ELSE
                          0
                      END AS is_first_state,
                      CASE
                        WHEN (s.state_record_number % 2) = 0 THEN
                          1
                        ELSE
                          0
                      END AS is_second_state,
                      ISNULL(l.box18, 0) AS box18_1,
                      ISNULL(l.box19, 0) AS box19_1,
                      ISNULL(mastertax_code, SPACE(20)) AS box20_1,
                      SPACE(15) AS box15_state_2,
                      SPACE(25) AS box15_state_id_2,
                      SPACE(25) AS er_sui_id_2,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box16_2,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box17_2,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box18_2,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box19_2,
                      SPACE(20) AS box20_2,
                      ISNULL(l.mastertax_code, SPACE(20)) AS mastertax_code,
                      ISNULL(l.local_record_number, 0) AS local_record_number,
                      ROW_NUMBER()
                        OVER (
                          PARTITION BY k.ssn, k.ideor_employee
                          ORDER BY k.ssn, k.ideor_employee, s.box15, l.box20) AS ee_record_number,
                      CONVERT(INT, 0) AS ee_record_number_2,
                      SPACE(10) AS fed_id,
                      SPACE(10) AS er_office_id,
                      SPACE(45) AS er_office_address_2,
                      SPACE(45) AS er_office_address_1,
                      SPACE(45) AS er_office_city,
                      SPACE(15) AS er_office_state,
                      SPACE(10) AS er_office_zip,
                      SPACE(25) AS er_office_country,
                      SPACE(20) AS er_office_phone,
                      SPACE(20) AS er_office_fax,
                      SPACE(45) AS er_dba_name,
                      SPACE(45) AS er_corp_name,
                      SPACE(45) AS er_legal_name,
                      SPACE(45) AS er_address_2,
                      SPACE(45) AS er_address_1,
                      SPACE(45) AS er_city,
                      SPACE(15) AS er_state,
                      SPACE(10) AS er_zip,
                      SPACE(25) AS er_country,
                      CONVERT(DATETIME, NULL) AS first_worked,
                      CONVERT(DATETIME, NULL) AS first_worked_in_california,
                      CONVERT(CHAR(1), @P_Is_Reissued) AS is_reissued,
                      CONVERT(CHAR(1), @P_Is_Static) AS is_static,
                      CONVERT(INT, ' ') AS is_retirement_plan,
                      CONVERT(INT, ' ') AS is_statutory_employee,
                      CONVERT(INT, ' ') AS is_third_party_sick_pay
            INTO      #tmp_w2_final
            FROM      #tmpkeys k
            LEFT JOIN #tmp_w2_federal f ON k.ideor_employee = f.ideor_employee
            LEFT JOIN #tmp_w2_state s ON f.ideor_employee = s.ideor_employee
            LEFT JOIN #tmp_w2_local l ON s.ideor_employee = l.ideor_employee
                                         AND s.box15 = l.box20
            JOIN      CapsPay.Eo_Eor_Employee ee ON f.ideor_employee = ee.eor_employee_id
            JOIN      #tmp_ee_mail_address ma ON f.ideor_employee = ma.ideor_employee
            JOIN      #tmp_ee_resident_address pa ON f.ideor_employee = pa.ideor_employee
            LEFT JOIN #tips t ON t.Eor_Employee_Id = ee.Eor_Employee_Id
            ORDER     BY
              f.ssn,
              s.state_record_number,
              s.box15;

            DELETE FROM #tmp_w2_final
            WHERE  ISNULL(box1, 0) + ISNULL(box2, 0)
                   + ISNULL(box3, 0) + ISNULL(box4, 0)
                   + ISNULL(box5, 0) + ISNULL(box6, 0)
                   + ISNULL(box16_1, 0) + ISNULL(box17_1, 0)
                   + ISNULL(box18_1, 0) + ISNULL(box19_1, 0)
                   + ISNULL(box16_2, 0) + ISNULL(box17_2, 0)
                   + ISNULL(box18_2, 0) + ISNULL(box19_2, 0) <= 0;

			DELETE FROM #tmp_w2_final WHERE LEFT(SSN, 5) = '99999';


            ALTER TABLE #tmp_w2_final
              ADD record_number INT IDENTITY(1, 1) PRIMARY KEY;

            UPDATE #tmp_w2_final
            SET    is_first_state = (ee_record_number % 2);

            UPDATE #tmp_w2_final
            SET    is_second_state = CASE
                                       WHEN is_first_state = 1 THEN
                                         0
                                       ELSE
                                         1
                                     END;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box11 = #tmp_Nqdc_Wages.nqdc_wages
            FROM   #tmp_w2_final
                   JOIN #tmp_nqdc_wages ON #tmp_W2_Final.ideor_employee = #tmp_Nqdc_Wages.ideor_employee;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box15_state_id_1 = eor_state.employer_state_id_number,
                   #tmp_w2_final.er_sui_id_1 = eor_state.state_unemployment_number
            FROM   #tmp_w2_final
                   JOIN CapsPay.Aa_Eor_State eor_state ON #tmp_W2_Final.box15_state_1 = eor_state.state
                                                          AND #tmp_W2_Final.ideor = eor_state.eor_id;
            
			-- UPDATE #tmp_w2_final SET box15_state_id_1 = '7699853002', box15_state_1 = 'LA' WHERE box15_state_1 = 'L6';
			-- UPDATE #tmp_w2_final SET box15_state_id_2 = '7699853002', box15_state_2 = 'LA' WHERE box15_state_2 = 'L6';
            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box12a_amount = #tmp_Box12_Items.amount,
                   #tmp_w2_final.box12a_code = #tmp_Box12_Items.w2_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box12_items ON #tmp_W2_Final.ideor_employee = #tmp_Box12_Items.ideor_employee
                                            AND box12_record_number = 1;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box12b_amount = #tmp_Box12_Items.amount,
                   #tmp_w2_final.box12b_code = #tmp_Box12_Items.w2_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box12_items ON #tmp_W2_Final.ideor_employee = #tmp_Box12_Items.ideor_employee
                                            AND box12_record_number = 2;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box12c_amount = #tmp_Box12_Items.amount,
                   #tmp_w2_final.box12c_code = #tmp_Box12_Items.w2_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box12_items ON #tmp_W2_Final.ideor_employee = #tmp_Box12_Items.ideor_employee
                                            AND box12_record_number = 3;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box12d_amount = #tmp_Box12_Items.amount,
                   #tmp_w2_final.box12d_code = #tmp_Box12_Items.w2_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box12_items ON #tmp_W2_Final.ideor_employee = #tmp_Box12_Items.ideor_employee
                                            AND box12_record_number = 4;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box12e_amount = #tmp_Box12_Items.amount,
                   #tmp_w2_final.box12e_code = #tmp_Box12_Items.w2_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box12_items ON #tmp_W2_Final.ideor_employee = #tmp_Box12_Items.ideor_employee
                                            AND box12_record_number = 5;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box13 = '0X0',
                   #tmp_w2_final.is_retirement_plan = 1
            FROM   #tmp_w2_final
                   JOIN #tmp_box12_items ON #tmp_W2_Final.ideor_employee = #tmp_Box12_Items.ideor_employee
                                            AND #tmp_Box12_Items.w2_code IN ('D', 'E', 'F', 'G',
                                                                             'H', 'Y', 'AA', 'BB', 'EE');

			IF OBJECT_ID('tempdb..#box13_checked') IS NOT NULL
				DROP TABLE #box13_checked;
			CREATE TABLE #box13_checked (eor_employee_id BIGINT, SSN VARCHAR(10), EOR_ID INT, PAY_DATE DATE);
			INSERT INTO #box13_checked (SSN, EOR_ID, PAY_DATE) VALUES ('231255431',1, '2018-12-31');
			INSERT INTO #box13_checked (SSN, EOR_ID, PAY_DATE) VALUES ('081781187',1, '2018-12-31');
			INSERT INTO #box13_checked (SSN, EOR_ID, PAY_DATE) VALUES ('136841418',1, '2018-12-31');
			INSERT INTO #box13_checked (SSN, EOR_ID, PAY_DATE) VALUES ('097989376',1, '2018-12-31');
			INSERT INTO #box13_checked (SSN, EOR_ID, PAY_DATE) VALUES ('541377041',1, '2018-12-31');
			INSERT INTO #box13_checked (SSN, EOR_ID, PAY_DATE) VALUES ('474821587',1, '2018-12-31');
			INSERT INTO #box13_checked (SSN, EOR_ID, PAY_DATE) VALUES ('150764382',1, '2018-12-31');
			INSERT INTO #box13_checked (SSN, EOR_ID, PAY_DATE) VALUES ('208560851',1, '2018-12-31');
			INSERT INTO #box13_checked (SSN, EOR_ID, PAY_DATE) VALUES ('581830924',1, '2018-12-31');
			INSERT INTO #box13_checked (SSN, EOR_ID, PAY_DATE) VALUES ('056807041',1, '2018-12-31');
			INSERT INTO #box13_checked (SSN, EOR_ID, PAY_DATE) VALUES ('120662279',1, '2018-12-31');
			INSERT INTO #box13_checked (SSN, EOR_ID, PAY_DATE) VALUES ('060624892',1, '2018-12-31');
			INSERT INTO #box13_checked (SSN, EOR_ID, PAY_DATE) VALUES ('158880212',1, '2018-12-31');
			UPDATE #box13_checked
			SET #box13_checked.eor_employee_id = ee.eor_employee_id
			FROM capspay.eo_eor_employee_master eem
			join capspay.eo_eor_employee ee
			on eem.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
			and eem.is_deleted = 0
			and ee.is_deleted = 0
			join #box13_checked b13
			on b13.ssn = eem.ssn
			and eem.is_deleted = 0
			and ee.Employee_Type_Id = 1
			and ee.Eor_Id = b13.eor_id
			and b13.eor_employee_id is null;

			UPDATE #box13_checked
			SET #box13_checked.eor_employee_id = ee.eor_employee_id
			FROM capspay.eo_eor_employee_master eem
			join capspay.eo_eor_employee ee
			on eem.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
			and eem.is_deleted = 0
			and ee.is_deleted = 0
			join #box13_checked b13
			on b13.ssn = eem.ssn
			and eem.is_deleted = 0
			and ee.Employee_Type_Id not in (1, 2)
			and ee.Eor_Id = b13.eor_id
			and b13.eor_employee_id is null

			UPDATE #box13_checked
			SET #box13_checked.eor_employee_id = ee.eor_employee_id
			FROM capspay.eo_eor_employee_master eem
			join capspay.eo_eor_employee ee
			on eem.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
			and eem.is_deleted = 0
			and ee.is_deleted = 0
			join #box13_checked b13
			on b13.ssn = eem.ssn
			and eem.is_deleted = 0
			and ee.Employee_Type_Id in (2)
			and ee.Eor_Id = b13.eor_id
			and b13.eor_employee_id is null


            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box13 = '0X0',
                   #tmp_w2_final.is_retirement_plan = 1
            FROM   #tmp_w2_final
                   JOIN #box13_checked ON #tmp_W2_Final.ideor_employee = #box13_checked.eor_employee_id
                                            AND YEAR(#box13_checked.pay_date) = YEAR(@P_YEAR)

			SELECT DISTINCT tch.Eor_Employee_Id
			INTO #union_employee_list
			FROM #tmp_all_keys ps
			JOIN capspay.Tc_Timecard_Header tch (NOLOCK)
				ON ps.idpay_sheet = tch.Pay_Sheet_Id
				AND tch.is_deleted = 0
			JOIN CapsPay.tc_timecard_gross tcg (NOLOCK)
				ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
				AND tcg.is_deleted = 0
			JOIN capspay.Hg_Schedule_Occupation hso (NOLOCK)
				ON tcg.Schedule_Occupation_Id = hso.Schedule_Occupation_Id
				AND hso.is_deleted = 0
			JOIN capspay.Hg_Schedule sch (nolock)
				ON hso.Schedule_Id = sch.Schedule_Id
				AND sch.is_deleted = 0
			JOIN CapsPay.Hg_Union_Contract ucon (nolock)
				ON sch.Union_Contract_Id = ucon.Union_Contract_Id
				and ucon.is_deleted = 0
			JOIN capspay.Ax_Union_Local uloc (nolock)
			on ucon.Union_Local_Id  = uloc.Union_Local_Id
			AND uloc.is_deleted = 0
			and (uloc.Is_Non_Union = 0 AND uloc.Union_Id NOT IN ('NON', 'NON-OTHER', 'NONE'))
			--GROUP BY tch.Eor_Employee_Id;
			-- select * from capspay.Ax_Union_Local where is_deleted = 0 and Is_Non_Union = 0 order by union_id
			-- select * from capspay.Ax_Union_Local where is_deleted = 0 and (Union_Id NOT IN ('NON', 'NON-OTHER', 'NONE') AND Is_Non_Union = 0) order by union_id
			-- select * from capspay.Ax_Union_Local where is_deleted = 0 and (Union_Id IN ('NON', 'NON-OTHER', 'NONE') OR Is_Non_Union = 1) order by union_id

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box13 = '0X0',
                   #tmp_w2_final.is_retirement_plan = 1
            FROM   #tmp_w2_final
                   JOIN #union_employee_list ON #tmp_W2_Final.ideor_employee = #union_employee_list.eor_employee_id;

            SELECT ideor_employee,
                   SUM(deduction_amount) box10_amount
            INTO   #tmp_box10_items
            FROM   #tmp_deductions
            WHERE  w2_code = '10'
            GROUP  BY
              ideor_employee;


			IF OBJECT_ID('tempdb..#box10_item') IS NOT NULL
				DROP TABLE #box10_item;
				CREATE TABLE #box10_item (SSN VARCHAR(10), eor_employee_id BIGINT, eor_id INT, amount DECIMAL(18, 2), pay_year DATE);
				INSERT INTO #box10_item (SSN, eor_id, amount, pay_year) VALUES ('559673794', 1,3700, '2018-12-31');
				UPDATE #box10_item
				SET #box10_item.eor_employee_id = ee.eor_employee_id
				FROM capspay.eo_eor_employee_master eem
				join capspay.eo_eor_employee ee
				on eem.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
				and eem.is_deleted = 0
				and ee.is_deleted = 0
				join #box10_item b10
				on b10.ssn = eem.ssn
				and eem.is_deleted = 0
				and ee.Employee_Type_Id = 1
				and ee.Eor_Id = b10.eor_id
				and b10.eor_employee_id is null;

				UPDATE #box10_item
				SET #box10_item.eor_employee_id = ee.eor_employee_id
				FROM capspay.eo_eor_employee_master eem
				join capspay.eo_eor_employee ee
				on eem.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
				and eem.is_deleted = 0
				and ee.is_deleted = 0
				join #box10_item b10
				on b10.ssn = eem.ssn
				and eem.is_deleted = 0
				and ee.Employee_Type_Id not in ( 1, 2)
				and ee.Eor_Id = b10.eor_id
				and b10.eor_employee_id is null;

				UPDATE #box10_item
				SET #box10_item.eor_employee_id = ee.eor_employee_id
				FROM capspay.eo_eor_employee_master eem
				join capspay.eo_eor_employee ee
				on eem.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
				and eem.is_deleted = 0
				and ee.is_deleted = 0
				join #box10_item b10
				on b10.ssn = eem.ssn
				and eem.is_deleted = 0
				and ee.Employee_Type_Id = (2)
				and ee.Eor_Id = b10.eor_id
				and b10.eor_employee_id is null;

            INSERT INTO    #tmp_box10_items
            ( ideor_employee,
              box10_amount
		    )
			SELECT eor_employee_id,
			SUM(amount) as amount
            FROM   #box10_item
            WHERE  YEAR(#box10_item.pay_year) = YEAR(@P_Year)
            GROUP  BY
              eor_employee_id;



            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box10 = #tmp_Box10_Items.box10_amount
            FROM   #tmp_w2_final
                   JOIN #tmp_box10_items ON #tmp_W2_Final.ideor_employee = #tmp_Box10_Items.ideor_employee;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14a_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14a_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 1;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14b_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14b_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 2;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14c_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14c_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 3;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14d_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14d_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 4;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14e_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14e_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 5;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14f_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14f_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 6;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14g_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14g_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 7;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14h_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14h_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 8;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14i_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14i_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 9;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14j_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14j_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 10;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14k_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14k_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 11;
            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14l_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14l_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 12;


            UPDATE #tmp_w2_final
            SET    box16_1 = box1
            WHERE  box15_state_1 = 'NY';


			-- 2019-01-11
			-- SELECT * FROM #tmp_w2_final;
			-- ROLL-UP


            DECLARE C_rollup CURSOR FOR
              SELECT ideor_employee,
                     ee_record_number,
                     record_number,
                     is_first_state,
                     is_second_state,
                     box15_state_1,
                     box15_state_id_1,
                     er_sui_id_1,
                     box16_1,
                     box17_1,
                     box18_1,
                     box19_1,
                     box20_1
              FROM   #tmp_w2_final
              ORDER  BY
                ideor_employee,
                ee_record_number;

            OPEN C_rollup;

            FETCH NEXT FROM C_rollup INTO @Ideor_Employee,
                                          @Ee_Record_Number,
                                          @Record_Number,
                                          @Is_First_State,
                                          @Is_Second_State,
                                          @Box15_State_1,
                                          @Box15_State_Id_1,
                                          @Er_Sui_Id_1,
                                          @Box16_1,
                                          @Box17_1,
                                          @Box18_1,
                                          @Box19_1,
                                          @Box20_1;

            WHILE @@FETCH_STATUS = 0
              BEGIN
                  IF (@Ee_Record_Number = 1
                       OR @Is_First_State = 1)
                    BEGIN
                        SET @L_Ideor_Employee = @Ideor_Employee;
                        SET @L_Ee_Record_Number = @Ee_Record_Number;
                        SET @L_Record_Number = @Record_Number;
                        SET @L_Is_First_State = @Is_First_State;
                        SET @L_Is_Second_State = @Is_Second_State;
                        SET @L_Box15_State_1 = @Box15_State_1;
                        SET @L_Box15_State_Id_1 = @Box15_State_Id_1;
                        SET @L_Er_Sui_Id_1 = @Er_Sui_Id_1;
                        SET @L_Box16_1 = @Box16_1;
                        SET @L_Box17_1 = @Box17_1;
                        SET @L_Box18_1 = @Box18_1;
                        SET @L_Box19_1 = @Box19_1;
                        SET @L_Box20_1 = @Box20_1;
                    END

                  IF @Is_Second_State = 1
                    BEGIN
                        UPDATE #tmp_w2_final
                        SET    box15_state_2 = @Box15_State_1,
                               box15_state_id_2 = @Box15_State_Id_1,
                               er_sui_id_2 = @Er_Sui_Id_1,
                               box16_2 = @Box16_1,
                               box17_2 = @Box17_1,
                               box18_2 = @Box18_1,
                               box19_2 = @Box19_1,
                               box20_2 = @Box20_1,
                               ee_record_number_2 = @Ee_Record_Number
                        WHERE  record_number = @L_Record_Number;
                    END;

                  SET @L_Ideor_Employee = @Ideor_Employee;
                  SET @L_Ee_Record_Number = @Ee_Record_Number;
                  SET @L_Record_Number = @Record_Number;
                  SET @L_Is_First_State = @Is_First_State;
                  SET @L_Is_Second_State = @Is_Second_State;
                  SET @L_Box15_State_1 = @Box15_State_1;
                  SET @L_Box15_State_Id_1 = @Box15_State_Id_1;
                  SET @L_Er_Sui_Id_1 = @Er_Sui_Id_1;
                  SET @L_Box16_1 = @Box16_1;
                  SET @L_Box17_1 = @Box17_1;
                  SET @L_Box18_1 = @Box18_1;
                  SET @L_Box19_1 = @Box19_1;
                  SET @L_Box20_1 = @Box20_1;

                  FETCH NEXT FROM C_rollup INTO @Ideor_Employee,
                                                @Ee_Record_Number,
                                                @Record_Number,
                                                @Is_First_State,
                                                @Is_Second_State,
                                                @Box15_State_1,
                                                @Box15_State_Id_1,
                                                @Er_Sui_Id_1,
                                                @Box16_1,
                                                @Box17_1,
                                                @Box18_1,
                                                @Box19_1,
                                                @Box20_1;
              END;

            CLOSE C_rollup;

            DEALLOCATE C_rollup;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.er_office_address_2 = #tmppayrollofficeinfo.er_office_address_2,
                   #tmp_w2_final.er_office_address_1 = #tmppayrollofficeinfo.er_office_address_1,
                   #tmp_w2_final.er_office_city = #tmppayrollofficeinfo.er_office_city,
                   #tmp_w2_final.er_office_state = #tmppayrollofficeinfo.er_office_state,
                   #tmp_w2_final.er_office_zip = #tmppayrollofficeinfo.er_office_zip,
                   #tmp_w2_final.er_office_country = #tmppayrollofficeinfo.er_office_country,
                   #tmp_w2_final.er_office_phone = #tmppayrollofficeinfo.er_office_phone,
                   #tmp_w2_final.er_office_fax = #tmppayrollofficeinfo.er_office_fax,
                   #tmp_w2_final.er_office_id = #tmppayrollofficeinfo.er_office_id
            FROM   #tmp_w2_final
                   JOIN #tmppayrollofficeinfo ON #tmp_W2_Final.ideor = #tmppayrollofficeinfo.ideor;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.fed_id = #tmppayrollcompanyinfo.fed_id,
                   #tmp_w2_final.er_legal_name = #tmppayrollcompanyinfo.er_legal_name,
                   #tmp_w2_final.er_corp_name = #tmppayrollcompanyinfo.er_corp_name,
                   #tmp_w2_final.er_dba_name = #tmppayrollcompanyinfo.er_dba_name,
                   #tmp_w2_final.er_address_2 = #tmppayrollcompanyinfo.er_address_2,
                   #tmp_w2_final.er_address_1 = #tmppayrollcompanyinfo.er_address_1,
                   #tmp_w2_final.er_city = #tmppayrollcompanyinfo.er_city,
                   #tmp_w2_final.er_state = #tmppayrollcompanyinfo.er_state,
                   #tmp_w2_final.er_zip = #tmppayrollcompanyinfo.er_zip,
                   #tmp_w2_final.er_country = #tmppayrollcompanyinfo.er_country
            FROM   #tmp_w2_final
                   JOIN #tmppayrollcompanyinfo ON #tmp_W2_Final.ideor = #tmppayrollcompanyinfo.eor_id;

            CREATE TABLE #sick_pay_adjustments
              (
                 ideor            INT,
                 pay_date         DATETIME,
                 ssn              VARCHAR(10),
                 ideor_employee   BIGINT,
                 box1_adjustment  DECIMAL(16, 2),
                 box2_adjustment  DECIMAL(16, 2),
                 box3_adjustment  DECIMAL(16, 2),
                 box4_adjustment  DECIMAL(16, 2),
                 box5_adjustment  DECIMAL(16, 2),
                 box6_adjustment  DECIMAL(16, 2),
                 box13_checked    CHAR(3),
                 box15            CHAR(2),
                 box16_adjustment DECIMAL(16, 2),
                 box17_adjustment DECIMAL(16, 2)
              );


			IF @P_Year = '2015'
			BEGIN

				INSERT INTO #sick_pay_adjustments
							(ideor,
							 pay_date,
							 ssn,
							 box1_adjustment,
							 box2_adjustment,
							 box3_adjustment,
							 box4_adjustment,
							 box5_adjustment,
							 box6_adjustment,
							 box13_checked,
							 box15,
							 box16_adjustment,
							 box17_adjustment)
				VALUES      (1,
							 '2015-12-31 00:00:00',
							 '011488864',
							 612,
							 0,
							 612,
							 37.94,
							 612,
							 8.88,
							 'X',
							 'NY',
							 612,
							 0);

				INSERT INTO #sick_pay_adjustments
							(ideor,
							 pay_date,
							 ssn,
							 box1_adjustment,
							 box2_adjustment,
							 box3_adjustment,
							 box4_adjustment,
							 box5_adjustment,
							 box6_adjustment,
							 box13_checked,
							 box15,
							 box16_adjustment,
							 box17_adjustment)
				VALUES      (1,
							 '2015-12-31 00:00:00',
							 '097800387',
							 1054,
							 0,
							 1054,
							 65.35,
							 1054,
							 15.30,
							 'X',
							 'NY',
							 1054,
							 0);

				INSERT INTO #sick_pay_adjustments
							(ideor,
							 pay_date,
							 ssn,
							 box1_adjustment,
							 box2_adjustment,
							 box3_adjustment,
							 box4_adjustment,
							 box5_adjustment,
							 box6_adjustment,
							 box13_checked,
							 box15,
							 box16_adjustment,
							 box17_adjustment)
				VALUES      (1,
							 '2015-12-31 00:00:00',
							 '146466287',
							 1224,
							 0,
							 1224,
							 75.89,
							 1224,
							 17.75,
							 'X',
							 'NY',
							 1224,
							 0);
			END;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box1 = #tmp_W2_Final.box1 + a.box1_adjustment,
                   #tmp_w2_final.box2 = #tmp_W2_Final.box2 + a.box2_adjustment,
                   #tmp_w2_final.box3 = #tmp_W2_Final.box3 + a.box3_adjustment,
                   #tmp_w2_final.box4 = #tmp_W2_Final.box4 + a.box4_adjustment,
                   #tmp_w2_final.box5 = #tmp_W2_Final.box5 + a.box5_adjustment,
                   #tmp_w2_final.box6 = #tmp_W2_Final.box6 + a.box6_adjustment,
                   #tmp_w2_final.box13 = LEFT(STUFF(RTRIM(#tmp_W2_Final.box13) + '000', 3, 1, 'X'), 3),
                   #tmp_w2_final.is_third_party_sick_pay = 1
            FROM   #tmp_w2_final
                   JOIN #sick_pay_adjustments a ON #tmp_W2_Final.ideor = a.ideor
                                                   AND #tmp_W2_Final.ssn = a.ssn

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box16_1 = #tmp_W2_Final.box16_1 + a.box16_adjustment,
                   #tmp_w2_final.box17_1 = #tmp_W2_Final.box17_1 + a.box17_adjustment
            FROM   #tmp_w2_final
                   JOIN #sick_pay_adjustments a ON #tmp_W2_Final.ideor = a.ideor
                                                   AND #tmp_W2_Final.ssn = a.ssn
                                                   AND #tmp_W2_Final.box15_state_1 = a.box15;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box16_2 = #tmp_W2_Final.box16_2 + a.box16_adjustment,
                   #tmp_w2_final.box17_2 = #tmp_W2_Final.box17_2 + a.box17_adjustment
            FROM   #tmp_w2_final
                   JOIN #sick_pay_adjustments a ON #tmp_W2_Final.ideor = a.ideor
                                                   AND #tmp_W2_Final.ssn = a.ssn
                                                   AND #tmp_W2_Final.box15_state_2 = a.box15;

            SELECT k.ideor_employee,
                   MIN(pcg.work_start_date) work_start_date,
                   MIN(pcg.work_end_date) work_end_date
            INTO   #california_work_dates
            FROM   #tmp_eor_employee_id k
            JOIN   CapsPay.Ps_Pay_Sheet ps ON k.ideor_employee = ps.eor_employee_id
                                              AND ps.is_deleted = 0
            JOIN   CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                     AND tch.is_deleted = 0
            JOIN   (SELECT tcg.timecard_header_id AS Timecard_Header_Id,
                           tcg.work_start_date AS Work_Start_Date,
                           tcg.work_end_date AS Work_End_Date
                    FROM   CapsPay.tc_timecard_gross tcg
                    WHERE  tcg.work_state = 'CA'
                           -- AND tcg.timecard_header_id = tch.timecard_header_id
                           AND tcg.is_deleted = 0
                    UNION ALL
                    SELECT tce.timecard_header_id,
                           tce.expense_date,
                           tce.expense_date
                    FROM   CapsPay.tc_expense tce
                    WHERE  tce.work_state = 'CA'
                           AND tce.is_deleted = 0
                    --AND tce.timecard_header_id = tch.timecard_header_id
                    UNION ALL
                    SELECT tco.timecard_header_id,
                           tco.other_pay_date,
                           tco.other_pay_date
                    FROM   CapsPay.Tc_Other_Pay tco
                    WHERE  tco.work_state = 'CA'
                           AND tco.is_deleted = 0
                   --AND tco.timecard_header_id = tch.timecard_header_id
                   ) pcg ON tch.timecard_header_id = pcg.timecard_header_id
            GROUP  BY
              k.ideor_employee;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.first_worked_in_california = CASE
                                                                WHEN work_start_date < work_end_date THEN
                                                                  work_start_date
                                                                ELSE
                                                                  work_end_date
                                                              END
            FROM   #tmp_w2_final
                   JOIN #california_work_dates ON #tmp_W2_Final.ideor_employee = #california_Work_Dates.ideor_employee
                                                  AND #tmp_W2_Final.ee_state = 'CA';

            SELECT k.ideor_employee,
                   MIN(pcg.work_start_date) work_start_date,
                   MIN(pcg.work_end_date) work_end_date
            INTO   #any_work_dates
            FROM   #tmp_eor_employee_id k
            JOIN   CapsPay.Ps_Pay_Sheet ps ON k.ideor_employee = ps.eor_employee_id
                                              AND ps.is_deleted = 0
            JOIN   CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                     AND tch.is_deleted = 0
            JOIN   (SELECT tcg.timecard_header_id AS Timecard_Header_Id,
                           tcg.work_start_date AS Work_Start_Date,
                           tcg.work_end_date AS Work_End_Date
                    FROM   CapsPay.tc_timecard_gross tcg
                    WHERE  tcg.is_deleted = 0
                    UNION ALL
                    SELECT tce.timecard_header_id,
                           tce.expense_date,
                           tce.expense_date
                    FROM   CapsPay.tc_expense tce
                    WHERE  tce.is_deleted = 0
                    UNION ALL
                    SELECT tco.timecard_header_id,
                           tco.other_pay_date,
                           tco.other_pay_date
                    FROM   CapsPay.Tc_Other_Pay tco
                    WHERE  tco.is_deleted = 0) pcg ON pcg.timecard_header_id = tch.timecard_header_id
            GROUP  BY
              k.ideor_employee;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.first_worked = CASE
                                                  WHEN work_start_date < work_end_date THEN
                                                    work_start_date
                                                  ELSE
                                                    work_end_date
                                                END
            FROM   #tmp_w2_final
                   JOIN #any_work_dates ON #tmp_W2_Final.ideor_employee = #any_Work_Dates.ideor_employee;

			UPDATE #tmp_w2_final SET box3 = 117000.00 WHERE (box3 between 116900 and 117100) and (box4 = 7254.00) AND @p_year = 2014;
			UPDATE #tmp_w2_final SET box3 = 118500.00 WHERE (box3 between 118400 and 118600) and (box4 = 7347.00) AND @p_year = 2015;
			UPDATE #tmp_w2_final SET box3 = 118500.00 WHERE (box3 between 118400 and 118600) and (box4 = 7347.00) AND @p_year = 2016;
			UPDATE #tmp_w2_final SET box3 = 127200.00 WHERE (box3 between 127100 and 127300) and (box4 = 7886.40) AND @p_year = 2017;
			UPDATE #tmp_w2_final SET box3 = 128400.00 WHERE (box3 between 128300 and 128500) and (box4 = 7960.80) AND @p_year = 2018;
			UPDATE #tmp_w2_final SET box3 = 132900.00 WHERE (box3 between 132800 and 133000) and (box4 = 8239.80) AND @p_year = 2019;
			UPDATE #tmp_w2_final SET box3 = 137700.00 WHERE (box3 > 137700) AND @p_year = 2020;
			UPDATE #tmp_w2_final SET box3 = 137700.00 WHERE (box4 >= 8537.40) AND @p_year = 2020;
			UPDATE #tmp_w2_final SET box4 = 8537.40 WHERE (box4 > 8537.40) AND @p_year = 2020;
			UPDATE #tmp_w2_final SET box3 = 142800.00 WHERE (box3 > 142800) AND @p_year = 2021;
			UPDATE #tmp_w2_final SET box3 = 142800.00 WHERE (box4 >= 8853.60) AND @p_year = 2021;
			UPDATE #tmp_w2_final SET box4 = 8853.60 WHERE (box4 > 8853.60) AND @p_year = 2021;
			UPDATE #tmp_w2_final SET box3 = 147000.00 WHERE (box3 > 147000) AND @p_year = 2022;
			UPDATE #tmp_w2_final SET box3 = 147000.00 WHERE (box4 >= 9114.00) AND @p_year = 2022;
			UPDATE #tmp_w2_final SET box4 =   9114.00 WHERE (box4 > 9114.00) AND @p_year = 2022;


			DELETE 
			FROM #tmp_w2_final
			WHERE (
				ISNULL(box15_state_1, '') IN ('VI')
				AND ISNULL(box15_state_2, '') IN  ('')
			);
			
			DELETE 
			FROM #tmp_w2_final
			WHERE (
				ISNULL(box15_state_1, '') IN ('PR')
				AND ISNULL(box15_state_2, '') IN  ('')
			);
			
			UPDATE #tmp_w2_final 
			SET 
				box14a_amount = 0, box14a_code = '',
				box14b_amount = 0, box14b_code = '',
				box14c_amount = 0, box14c_code = '',
				box14d_amount = 0, box14d_code = '',
				box14e_amount = 0, box14e_code = '',
				box14f_amount = 0, box14f_code = '',
				box14g_amount = 0, box14g_code = '',
				box14h_amount = 0, box14h_code = ''
			WHERE ee_record_number != 1;

			UPDATE #tmp_w2_final 
			SET 
				box14a_amount = box14i_amount, box14a_code = box14i_code,
				box14b_amount = box14j_amount, box14b_code = box14j_code,
				box14c_amount = box14k_amount, box14c_code = box14k_code,
				box14d_amount = box14l_amount, box14d_code = box14l_code,
				box14e_amount = 0, box14e_code = '',
				box14f_amount = 0, box14f_code = '',
				box14g_amount = 0, box14g_code = '',
				box14h_amount = 0, box14h_code = ''
			WHERE ee_record_number = 3;

			UPDATE #tmp_w2_final 
			SET 
				box14i_amount = 0, box14i_code = '',
				box14j_amount = 0, box14j_code = '',
				box14k_amount = 0, box14k_code = '',
				box14l_amount = 0, box14l_code = ''
			;

			DELETE 
			FROM #tmp_w2_final
			WHERE ee_state = 'PR'
			AND ISNULL(box15_state_1, '') = 'PR'
			AND ISNULL(box15_state_2, '') = '';

			DELETE 
			FROM #tmp_w2_final
			WHERE ee_state = 'VI'
			AND box15_state_1 = 'VI'
			AND ISNULL(box15_state_2, '') = '';

			DELETE 
			FROM #tmp_w2_final
			WHERE ee_state = 'PR'
			AND box15_state_2 = 'PR'
			AND ISNULL(box15_state_1, '') = '';

			DELETE 
			FROM #tmp_w2_final
			WHERE ee_state = 'VI'
			AND box15_state_2 = 'VI'
			AND ISNULL(box15_state_1, '') = '';

			/*
			SELECT DISTINCT ideor_employee INTO #ca_ee_list FROM #tmp_gross_wages WHERE work_state = 'CA';
			*/
			
			/* non-CA wages */
			/*
			SELECT DISTINCT ideor_employee 
			into #ee_remove_list
			from #tmp_w2_final
			WHERE (box15_state_1 = 'CA' OR box15_state_2 = 'CA')

			DELETE 
			FROM #tmp_w2_final
			FROM #tmp_w2_final 
			JOIN #ee_remove_list on #tmp_w2_final.ideor_employee = #ee_remove_list.ideor_employee;
			*/
			/*  CA only wages */
/*			
			SELECT DISTINCT ideor_employee 
			into #ee_remove_list
			from #tmp_w2_final
			WHERE (box15_state_1 = 'CA' OR box15_state_2 = 'CA')

			DELETE 
			FROM #tmp_w2_final WHERE ideor_employee NOT IN (SELECT DISTINCT ideor_employee FROM #ee_remove_list);
			SELECT * FROM capspay.eo_eor_employee_address where eor_employee_id = 1562736;


			update capspay.eo_eor_employee_address set state = 'PR' where eor_employee_id = 1562736;	
			*/
/* puerto rico */
		    -- DELETE FROM #tmp_w2_final WHERE ISNULL(ee_state, '') != 'PR';

			UPDATE #tmp_w2_final set box16_1 = 536099.31 WHERE ssn = '546537115' and @P_Year = '2018' AND box15_state_1 = 'HI';
			UPDATE #tmp_w2_final set box16_2 = 536099.31 WHERE ssn = '546537115' and @P_Year = '2018' AND box15_state_2 = 'HI';
			UPDATE #tmp_w2_final set box16_1 = 1569064.13 WHERE ssn = '563252383' and @P_Year = '2018' AND box15_state_1 = 'CO';
			UPDATE #tmp_w2_final set box16_2 = 1569064.13 WHERE ssn = '563252383' and @P_Year = '2018' AND box15_state_2 = 'CO';
            IF NOT EXISTS(SELECT 1 FROM dbo.w2_static_data WHERE w2_year = @P_Year)
            BEGIN
            BEGIN TRAN insertIntoW2_Static_Data;

            INSERT INTO dbo.w2_static_data
            (
                ideor,
                ideor_employee,
                ssn,
                first_name,
                last_name,
                cinitial,
                ee_address_1,
                ee_address_2,
                ee_city,
                ee_state,
                ee_zip,
                ee_country,
                ee_phone,
                mail_address_1,
                mail_address_2,
                mail_city,
                mail_state,
                mail_zip,
                mail_country,
                mail_phone,
                fed_id,
                er_corp_name,
                er_legal_name,
                er_dba_name,
                er_address_1,
                er_address_2,
                er_city,
                er_state,
                er_zip,
                er_country,
                er_office_id,
                er_office_address_1,
                er_office_address_2,
                er_office_city,
                er_office_state,
                er_office_zip,
                er_office_country,
                er_office_phone,
                er_office_fax,
                contact_name,
                contact_e_mail,
                box1,
                box2,
                box3,
                box4,
                box5,
                box6,
                box7,
                box8,
                box9,
                box10,
                box11,
                box12a_code,
                box12a_amount,
                box12b_code,
                box12b_amount,
                box12c_code,
                box12c_amount,
                box12d_code,
                box12d_amount,
                box12e_code,
                box12e_amount,
                box13,
                box14a_code,
                box14a_amount,
                box14b_code,
                box14b_amount,
                box14c_code,
                box14c_amount,
                box14d_code,
                box14d_amount,
                box14e_code,
                box14e_amount,
                box14f_code,
                box14f_amount,
                box14g_code,
                box14g_amount,
                box14h_code,
                box14h_amount,
                box14i_code,
                box14i_amount,
                box14j_code,
                box14j_amount,
                box14k_code,
                box14k_amount,
                box14l_code,
                box14l_amount,
                box15_state_1,
                box15_state_id_1,
                box16_1,
                box17_1,
                box18_1,
                box19_1,
                box20_1,
                box15_state_2,
                box15_state_id_2,
                box16_2,
                box17_2,
                box18_2,
                box19_2,
                box20_2,
                w2_year,
                is_reissued,
                is_static,
                is_retirement_plan,
                is_statutory_employee,
                is_third_party_sick_pay,
                is_first_state,
                is_second_state,
                ee_record_number,
                state_record_number,
                first_worked,
                first_worked_in_california
            )
           SELECT ideor AS ideor,
                   ideor_employee AS ideor_employee,
                   ssn AS ssn,
                   UPPER(first_name) AS first_name,
                   UPPER(last_name) AS last_name,
                   UPPER(cinitial) AS cinitial,
                   UPPER(ee_address_1) AS ee_address_1,
                   UPPER(ee_address_2) AS ee_address_2,
                   UPPER(ee_city) AS ee_city,
                   UPPER(ee_state) AS ee_state,
                   UPPER(ee_zip) AS ee_zip,
                   UPPER(ee_country) AS ee_country,
                   ee_phone AS ee_phone,
                   UPPER(mail_address_1) AS mail_address_1,
                   UPPER(mail_address_2) AS mail_address_2,
                   UPPER(mail_city) AS mail_city,
                   UPPER(mail_state) AS mail_state,
                   UPPER(mail_zip) AS mail_zip,
                   UPPER(mail_country) AS mail_country,
                   mail_phone AS mail_phone,
                   fed_id AS fed_id,
                   UPPER(er_corp_name) AS er_corp_name,
                   UPPER(er_legal_name) AS er_legal_name,
                   UPPER(er_dba_name) AS er_dba_name,
                   UPPER(er_address_1) AS er_address_1,
                   UPPER(er_address_2) AS er_address_2,
                   UPPER(er_city) AS er_city,
                   UPPER(er_state) AS er_state,
                   UPPER(er_zip) AS er_zip,
                   UPPER(er_country) AS er_country,
                   er_office_id AS er_office_id,
                   UPPER(er_office_address_1) AS er_office_address_1,
                   UPPER(er_office_address_2) AS er_office_address_2,
                   UPPER(er_office_city) AS er_office_city,
                   UPPER(er_office_state) AS er_office_state,
                   UPPER(er_office_zip) AS er_office_zip,
                   UPPER(er_office_country) AS er_office_country,
                   er_office_phone AS er_office_phone,
                   er_office_fax AS er_office_fax,
                   UPPER('Bethany Suarez                               ') AS contact_name,
                   UPPER('bethany.suarez@castandcrew.com               ') AS contact_e_mail,
                   box1 AS box1,
                   box2 AS box2,
                   box3 AS box3,
                   box4 AS box4,
                   box5 AS box5,
                   box6 AS box6,
                   box7 AS box7,
                   box8 AS box8,
                   box9 AS box9,
                   box10 AS box10,
                   box11 AS box11,
                   box12a_code AS box12a_code,
                   box12a_amount AS box12a_amount,
                   box12b_code AS box12b_code,
                   box12b_amount AS box12b_amount,
                   box12c_code AS box12c_code,
                   box12c_amount AS box12c_amount,
                   box12d_code AS box12d_code,
                   box12d_amount AS box12d_amount,
                   box12e_code AS box12e_code,
                   box12e_amount AS box12e_amount,
                   box13 AS box13,
                   box14a_code AS box14a_code,
                   box14a_amount AS box14a_amount,
                   box14b_code AS box14b_code,
                   box14b_amount AS box14b_amount,
                   box14c_code AS box14c_code,
                   box14c_amount AS box14c_amount,
                   box14d_code AS box14d_code,
                   box14d_amount AS box14d_amount,
                   box14e_code AS box14e_code,
                   box14e_amount AS box14e_amount,
                   box14f_code AS box14f_code,
                   box14f_amount AS box14f_amount,
                   box14g_code AS box14g_code,
                   box14g_amount AS box14g_amount,
                   box14h_code AS box14h_code,
                   box14h_amount AS box14h_amount,
                   box14i_code AS box14i_code,
                   box14i_amount AS box14i_amount,
                   box14j_code AS box14j_code,
                   box14j_amount AS box14j_amount,
                   box14k_code AS box14k_code,
                   box14k_amount AS box14k_amount,
                   box14l_code AS box14l_code,
                   box14l_amount AS box14l_amount,
                   box15_state_1 AS box15_state_1,
                   box15_state_id_1 AS box15_state_id_1,
                   box16_1 AS box16_1,
                   box17_1 AS box17_1,
                   box18_1 AS box18_1,
                   box19_1 AS box19_1,
                   box20_1 AS box20_1,
                   box15_state_2 AS box15_state_2,
                   box15_state_id_2 AS box15_state_id_2,
                   box16_2 AS box16_2,
                   box17_2 AS box17_2,
                   box18_2 AS box18_2,
                   box19_2 AS box19_2,
                   box20_2 AS box20_2,
                   @P_Year AS w2_year,
                   is_reissued AS is_reissued,
                   is_static AS is_static,
                   is_retirement_plan AS is_retirement_plan,
                   is_statutory_employee AS is_statutory_employee,
                   is_third_party_sick_pay AS is_third_party_sick_pay,
                   is_first_state AS is_first_state,
                   is_second_state AS is_second_state,
                   ee_record_number AS ee_record_number,
                   state_record_number AS state_record_number,
                   first_worked AS first_worked,
                   first_worked_in_california AS first_worked_in_california
            FROM   #tmp_w2_final w2
            WHERE  (w2.ee_record_number % 2) = 1
            ORDER  BY
              w2.ssn,
              w2.ideor_employee,
              w2.ee_record_number;

              COMMIT TRAN insertIntoW2_Static_Data;
              END

              SELECT ideor AS ideor,
                   ideor_employee AS ideor_employee,
                   ssn AS ssn,
                   UPPER(first_name) AS first_name,
                   UPPER(last_name) AS last_name,
                   UPPER(cinitial) AS cinitial,
                   UPPER(ee_address_1) AS ee_address_1,
                   UPPER(ee_address_2) AS ee_address_2,
                   UPPER(ee_city) AS ee_city,
                   UPPER(ee_state) AS ee_state,
                   UPPER(ee_zip) AS ee_zip,
                   UPPER(ee_country) AS ee_country,
                   ee_phone AS ee_phone,
                   UPPER(mail_address_1) AS mail_address_1,
                   UPPER(mail_address_2) AS mail_address_2,
                   UPPER(mail_city) AS mail_city,
                   UPPER(mail_state) AS mail_state,
                   UPPER(mail_zip) AS mail_zip,
                   UPPER(mail_country) AS mail_country,
                   mail_phone AS mail_phone,
                   fed_id AS fed_id,
                   UPPER(er_corp_name) AS er_corp_name,
                   UPPER(er_legal_name) AS er_legal_name,
                   UPPER(er_dba_name) AS er_dba_name,
                   UPPER(er_address_1) AS er_address_1,
                   UPPER(er_address_2) AS er_address_2,
                   UPPER(er_city) AS er_city,
                   UPPER(er_state) AS er_state,
                   UPPER(er_zip) AS er_zip,
                   UPPER(er_country) AS er_country,
                   er_office_id AS er_office_id,
                   UPPER(er_office_address_1) AS er_office_address_1,
                   UPPER(er_office_address_2) AS er_office_address_2,
                   UPPER(er_office_city) AS er_office_city,
                   UPPER(er_office_state) AS er_office_state,
                   UPPER(er_office_zip) AS er_office_zip,
                   UPPER(er_office_country) AS er_office_country,
                   er_office_phone AS er_office_phone,
                   er_office_fax AS er_office_fax,
                   UPPER('Bethany Suarez                               ') AS contact_name,
                   UPPER('bethany.suarez@castandcrew.com               ') AS contact_e_mail,
                   box1 AS box1,
                   box2 AS box2,
                   box3 AS box3,
                   box4 AS box4,
                   box5 AS box5,
                   box6 AS box6,
                   box7 AS box7,
                   box8 AS box8,
                   box9 AS box9,
                   box10 AS box10,
                   box11 AS box11,
                   box12a_code AS box12a_code,
                   box12a_amount AS box12a_amount,
                   box12b_code AS box12b_code,
                   box12b_amount AS box12b_amount,
                   box12c_code AS box12c_code,
                   box12c_amount AS box12c_amount,
                   box12d_code AS box12d_code,
                   box12d_amount AS box12d_amount,
                   box12e_code AS box12e_code,
                   box12e_amount AS box12e_amount,
                   box13 AS box13,
                   box14a_code AS box14a_code,
                   box14a_amount AS box14a_amount,
                   box14b_code AS box14b_code,
                   box14b_amount AS box14b_amount,
                   box14c_code AS box14c_code,
                   box14c_amount AS box14c_amount,
                   box14d_code AS box14d_code,
                   box14d_amount AS box14d_amount,
                   box14e_code AS box14e_code,
                   box14e_amount AS box14e_amount,
                   box14f_code AS box14f_code,
                   box14f_amount AS box14f_amount,
                   box14g_code AS box14g_code,
                   box14g_amount AS box14g_amount,
                   box14h_code AS box14h_code,
                   box14h_amount AS box14h_amount,
                   box14i_code AS box14i_code,
                   box14i_amount AS box14i_amount,
                   box14j_code AS box14j_code,
                   box14j_amount AS box14j_amount,
                   box14k_code AS box14k_code,
                   box14k_amount AS box14k_amount,
                   box14l_code AS box14l_code,
                   box14l_amount AS box14l_amount,
                   box15_state_1 AS box15_state_1,
                   box15_state_id_1 AS box15_state_id_1,
                   box16_1 AS box16_1,
                   box17_1 AS box17_1,
                   box18_1 AS box18_1,
                   box19_1 AS box19_1,
                   box20_1 AS box20_1,
                   box15_state_2 AS box15_state_2,
                   box15_state_id_2 AS box15_state_id_2,
                   box16_2 AS box16_2,
                   box17_2 AS box17_2,
                   box18_2 AS box18_2,
                   box19_2 AS box19_2,
                   box20_2 AS box20_2,
                   @P_Year AS w2_year,
                   is_reissued AS is_reissued,
                   is_static AS is_static,
                   is_retirement_plan AS is_retirement_plan,
                   is_statutory_employee AS is_statutory_employee,
                   is_third_party_sick_pay AS is_third_party_sick_pay,
                   is_first_state AS is_first_state,
                   is_second_state AS is_second_state,
                   ee_record_number AS ee_record_number,
                   state_record_number AS state_record_number,
                   first_worked AS first_worked,
                   first_worked_in_california AS first_worked_in_california
            FROM   #tmp_w2_final w2
            WHERE  (w2.ee_record_number % 2) = 1
            ORDER  BY
              w2.ssn,
              w2.ideor_employee,
              w2.ee_record_number;

        END
INSERT INTO CapsPay.API_Log
      (
          Method_Name,
          Step,
          Msg,
          Created_On,
          Created_By
      )
      VALUES
      (   'rp_w2_tax_export_2_wide', -- Method_Name - varchar(1000)
          'end', -- Step - varchar(1000)
          'completed', -- Msg - varchar(max)
          GETDATE(), -- Created_On - datetime
          @P_User_Id  -- Created_By - varchar(50)
          )


        DROP TABLE IF EXISTS #tmp_ee_taxes;
        DROP TABLE IF EXISTS #tmp_canadian_deductions;
        DROP TABLE IF EXISTS #tmp_deductions;
        DROP TABLE IF EXISTS #tmp_garnishments;
        DROP TABLE IF EXISTS #tmp_mtf;
        DROP TABLE IF EXISTS #tmp_all_keys;
        DROP TABLE IF EXISTS #union_employee_list;
        DROP TABLE IF EXISTS #tmp_gross_wages;
        DROP TABLE IF EXISTS #tmp_w2_raw;
        DROP TABLE IF EXISTS #tmp_w2_federal;
        DROP TABLE IF EXISTS #tmp_w2_state;
        DROP TABLE IF EXISTS #tmp_w2_sdi;
        DROP TABLE IF EXISTS #tmp_w2_local;
        DROP TABLE IF EXISTS #tmp_w2_final;
        DROP TABLE IF EXISTS #tmppayrollcompanyinfo;
        DROP TABLE IF EXISTS #tmppayrollofficeinfo;
        DROP TABLE IF EXISTS #tmp_ee_resident_address;
        DROP TABLE IF EXISTS #tmp_ee_address;
        DROP TABLE IF EXISTS #tmpkeys;
        DROP TABLE IF EXISTS #tmpkeys2;
        DROP TABLE IF EXISTS #tmpkeys3;
        DROP TABLE IF EXISTS #tmp_box14_items;
        DROP TABLE IF EXISTS #tmp_box12_items;
        DROP TABLE IF EXISTS #tmp_box10_items;
        DROP TABLE IF EXISTS #tmp_ee_mail_address;
        DROP TABLE IF EXISTS #tmp_nqdc_wages;
        DROP TABLE IF EXISTS #tmpkeysssn;
        DROP TABLE IF EXISTS #tmp_client_project_list;
        DROP TABLE IF EXISTS #w2_export_static;
        DROP TABLE IF EXISTS #w2_export_static_final;
        DROP TABLE IF EXISTS #sick_pay_adjustments;
        DROP TABLE IF EXISTS #california_work_dates;
        DROP TABLE IF EXISTS #any_work_dates;
        DROP TABLE IF EXISTS #tmp_w2_final;
        DROP TABLE IF EXISTS #tmp_client_id;
        DROP TABLE IF EXISTS #tmp_project_id;
        DROP TABLE IF EXISTS #tmp_eor_employee_id;
        DROP TABLE IF EXISTS #tmp_pay_sheet_id
DROP TABLE IF EXISTS #federal_tax
DROP TABLE IF EXISTS #state_tax
DROP TABLE IF EXISTS #tmp_fed_tax_list
DROP TABLE IF EXISTS #tmp_foreign_gross_wages
DROP TABLE IF EXISTS #tmp_foreign_taxable_wages
DROP TABLE IF EXISTS #tmp_la_sit
DROP TABLE IF EXISTS #tmp_la_sit_exclude
DROP TABLE IF EXISTS #l6_wages
DROP TABLE IF EXISTS #la_sit_tax_id
DROP TABLE IF EXISTS #tmp_la_sit_projects
DROP TABLE IF EXISTS #tmp_ee_taxes_raw
DROP TABLE IF EXISTS #tmp_resident_state
DROP TABLE IF EXISTS #tmp_res_state_adjustment

END TRY
BEGIN CATCH
ROLLBACK TRAN insertIntoW2_Static_Data;
INSERT INTO CapsPay.API_Log
      (
          Method_Name,
          Step,
          Msg,
          Created_On,
          Created_By
      )
      VALUES
      (   'rp_w2_tax_export_2_wide', -- Method_Name - varchar(1000)
          'catch', -- Step - varchar(1000)
          'exception', -- Msg - varchar(max)
          GETDATE(), -- Created_On - datetime
          @P_User_Id  -- Created_By - varchar(50)
          );
THROW
END CATCH

  END 