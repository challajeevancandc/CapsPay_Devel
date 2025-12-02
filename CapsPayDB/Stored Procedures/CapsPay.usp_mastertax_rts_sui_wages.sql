SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_mastertax_rts_sui_wages] 
(
														  @P_Quarter_Start_Date DATETIME,
                                                          @P_Quarter_End_Date   DATETIME,
                                                          @P_E_Mail_List        VARCHAR(MAX),
                                                          @P_User_Id            BIGINT
)
AS
  BEGIN
  /* step #5 
  exec [CapsPay].[usp_mastertax_rts_sui_wages] '2023-01-01', '2023-03-31 23:59:59', 'dwayne.bilka@castandcrew.com', 707
  exec #usp_mastertax_rts_sui_wages '2023-01-01', '2023-03-31 23:59:59', 'dwayne.bilka@castandcrew.com', 707
  */
      SET NOCOUNT ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

        /*
        
        EXEC CapsPay.usp_mastertax_rts_sui_wages @P_Quarter_Start_Date = '2025-10-01', -- datetime
                                         @P_Quarter_End_Date = '2025-10-31',   -- datetime
                                         @P_E_Mail_List = '',                           -- varchar(max)
                                         @P_User_Id = 10347                                 -- bigint
        */

      DECLARE
        @Month1_Start DATETIME,
        @Month1_End   DATETIME;
      DECLARE
        @Month2_Start DATETIME,
        @Month2_End   DATETIME;
      DECLARE
        @Month3_Start DATETIME,
        @Month3_End   DATETIME;
      DECLARE
        @Month1 SMALLINT,
        @Month2 SMALLINT,
        @Month3 SMALLINT;
      DECLARE
        @Eor        SMALLINT,
        @Mastercode VARCHAR(20);
      DECLARE
        @Pay_Year      CHAR(4),
        @Which_Quarter INT;

      SET @Eor = NULL;
      SET @Month1_Start = @P_Quarter_Start_Date

      SELECT @Mastercode = mastertax_code
      FROM   [CapsPay].Aa_Eor (Nolock)
      WHERE  eor_id = @Eor;

      SET @Month1_End = DATEADD(M, 1, @Month1_Start);
      SET @Month1_End = DATEADD(Ms, -10, @Month1_End);
      SET @Month1 = MONTH(@Month1_Start);
      SET @Month2_Start = DATEADD(M, 1, @Month1_Start);
      SET @Month2_End = DATEADD(M, 1, @Month1_End);
      SET @Month2_End = DATEADD(Ms, -10, @Month2_End);
      SET @Month2 = MONTH(@Month2_Start);
      SET @Month3_Start = DATEADD(M, 2, @Month1_Start);
      SET @Month3_End = DATEADD(M, 2, @Month1_End);
      SET @Month3_End = DATEADD(Ms, -10, @Month3_End);
      SET @Month3 = MONTH(@Month3_Start);
      SET @Pay_Year = CONVERT(CHAR(4), DATEPART(Year, @Month1_Start));
      SET @Which_Quarter = DATEPART(Quarter, @Month1_Start);

      DROP TABLE IF EXISTS #allemps_details;

      CREATE TABLE #allemps_details(eor_id TINYINT,
				 Invoice_Group_Id BIGINT,
                 mastertax_eor VARCHAR(10),
                 state VARCHAR(2),
                 mastertax_code VARCHAR(50),
                 Eor_Employee_Id INT,
                 ssn VARCHAR(10),
                 tax_type_id SMALLINT)

      INSERT INTO #allemps_details
      (
          eor_id,
          Invoice_Group_Id,
          mastertax_eor,
          state,
          mastertax_code,
          Eor_Employee_Id,
          ssn,
          tax_type_id
      )
      SELECT     inv_grp.eor_id,
				 inv_grp.Invoice_Group_Id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 eor_tax.state AS state,
                 concat(SUBSTRING(taxType.mastertax_code, 1, 2), 'SUTA') AS mastertax_code,
                 eor_emp.eor_employee_id AS Eor_Employee_Id,
                 eemast.ssn,
                 taxType.tax_type_id
      FROM       [CapsPay].Pr_Invoice_Group inv_grp (Nolock)
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                          AND sheet.is_deleted = 0
                                                          AND inv_grp.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader (Nolock) ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                                                   AND sheet.is_deleted = 0
                                                                   AND tcHeader.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON eor_tax.timecard_header_id = tcHeader.timecard_header_id
                                                          AND eor_tax.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                           AND taxType.is_state = 1
                                                           AND taxType.is_deleted = 0
      INNER JOIN [CapsPay].Aa_Eor (Nolock) ON inv_grp.eor_id = Aa_Eor.eor_id
                                              AND Aa_Eor.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                               AND eor_emp.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                     AND eemast.is_deleted = 0
      LEFT JOIN  [CapsPay].Aa_Employee_Type emp_type (Nolock) ON sheet.employee_type_id = emp_type.employee_type_id
                                                                 AND emp_type.is_deleted = 0
      WHERE
        eor_tax.is_deleted = 0
        AND inv_grp.is_sent_to_accounting = 1
        AND (taxType.tax_type LIKE '%SUTA-0%'
              OR taxType.mastertax_code LIKE '%SIT%'
              OR taxType.tax_type = '35-000-0000-WC-000')
        AND sheet.pay_date BETWEEN @Month1_Start AND @Month3_End
        AND emp_type.employee_type != 'CORP'

        DROP TABLE IF EXISTS #allemps;
      CREATE TABLE #allemps(eor_id TINYINT,
				 Invoice_Group_Id BIGINT,
                 mastertax_eor VARCHAR(10),
                 state VARCHAR(2),
                 mastertax_code VARCHAR(50),
                 Eor_Employee_Id INT,
                 ssn VARCHAR(10),
                 tax_type_id SMALLINT)

      INSERT INTO #allemps
      (
          eor_id,
          Invoice_Group_Id,
          mastertax_eor,
          state,
          mastertax_code,
          Eor_Employee_Id,
          ssn,
          tax_type_id
      )
    SELECT     eor_id,
				 Invoice_Group_Id,
                 mastertax_eor,
                 state,
                 mastertax_code,
                 MAX(Eor_Employee_Id) AS Eor_Employee_Id,
                 ssn,
                 tax_type_id
      FROM #allemps_details
      GROUP      BY
        eor_id,
				 Invoice_Group_Id,
                 mastertax_eor,
                 state,
                 mastertax_code,
                 ssn,
                 tax_type_id
		
		CREATE INDEX #tmp_allemps ON #allemps (eor_employee_id, tax_type_id);

        DROP TABLE IF EXISTS #tmpkeys;
        CREATE TABLE #tmpkeys(eor_employee_id INT)

      INSERT INTO #tmpkeys
      (
          eor_employee_id
      )
      SELECT DISTINCT
             eor_employee_id
      FROM   #allemps;

      DROP TABLE IF EXISTS #tmpig;
      CREATE TABLE #tmpig(eor_id TINYINT,invoice_group_id BIGINT)

      INSERT INTO #tmpig
      (
          eor_id,
          invoice_group_id
      )
      SELECT DISTINCT
			 eor_id,
             invoice_group_id
      FROM   #allemps;

      DROP TABLE IF EXISTS #suta_data_details;
      
      CREATE TABLE #suta_data_details
      (eor_id TINYINT,
                 mastertax_eor VARCHAR(10),
                 tax_type VARCHAR(50),
                 tax_type_id SMALLINT,
                 mastertax_code VARCHAR(50),
                 Eor_Employee_Id INT,
                 ssn VARCHAR(10),
                 state VARCHAR(2),
                 employee_type VARCHAR(5),
                 suta_taxable_wages DECIMAL(18,6),
                 suta_Amount_Calculated_On  DECIMAL(18,6),
                 suta_tax  DECIMAL(18,6))

        INSERT INTO #suta_data_details
        (
            eor_id,
            mastertax_eor,
            tax_type,
            tax_type_id,
            mastertax_code,
            Eor_Employee_Id,
            ssn,
            state,
            employee_type,
            suta_taxable_wages,
            suta_Amount_Calculated_On,
            suta_tax
        )
      SELECT     inv_grp.eor_id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 taxType.tax_type,
                 taxType.tax_type_id,
                 ISNULL(taxType.mastertax_code, taxType.tax_type) AS mastertax_code,
                 eor_emp.eor_employee_id AS Eor_Employee_Id,
                 eemast.ssn,
                 eor_tax.state,
                 emp_type.employee_type AS employee_type,
                 eor_tax.taxable_amount AS suta_taxable_wages,
                 eor_tax.amount_calculated_on AS suta_Amount_Calculated_On,
                 eor_tax.amount AS suta_tax
      FROM       #tmpig inv_grp (Nolock)
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                                          AND sheet.is_deleted = 0
                                                          -- AND inv_grp.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                              AND tch.is_deleted = 0
                                                              AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON eor_tax.timecard_header_id = tch.timecard_header_id
                                                          AND eor_tax.is_deleted = 0
                                                          AND tch.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                           AND taxType.is_state = 1
                                                           AND taxType.is_deleted = 0
      INNER JOIN [CapsPay].Aa_Eor (Nolock) ON inv_grp.eor_id = Aa_Eor.eor_id
                                              AND Aa_Eor.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                               AND eor_emp.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                     AND eemast.is_deleted = 0
      JOIN       [CapsPay].Aa_Employee_Type emp_type (Nolock) ON sheet.employee_type_id = emp_type.employee_type_id
                                                                 AND emp_type.is_deleted = 0
      JOIN       (SELECT DISTINCT Eor_Employee_Id,Tax_Type_Id  from #allemps) as allemps  ON allemps.eor_employee_id = eor_emp.eor_employee_id
                                              AND allemps.tax_type_id = eor_tax.tax_type_id
                                              AND (taxtype.tax_type LIKE '%SUTA-0%')
      WHERE      eor_tax.is_deleted = 0
                 AND emp_type.employee_type != 'CORP'

      DROP TABLE IF EXISTS #suta_data;
      
      CREATE TABLE #suta_data
      (eor_id TINYINT,
                 mastertax_eor VARCHAR(10),
                 tax_type VARCHAR(50),
                 tax_type_id SMALLINT,
                 mastertax_code VARCHAR(50),
                 Eor_Employee_Id INT,
                 ssn VARCHAR(10),
                 state VARCHAR(2),
                 employee_type VARCHAR(5),
                 suta_taxable_wages DECIMAL(18,6),
                 suta_Amount_Calculated_On  DECIMAL(18,6),
                 suta_tax  DECIMAL(18,6))

        INSERT INTO #suta_data
        (
            eor_id,
            mastertax_eor,
            tax_type,
            tax_type_id,
            mastertax_code,
            Eor_Employee_Id,
            ssn,
            state,
            employee_type,
            suta_taxable_wages,
            suta_Amount_Calculated_On,
            suta_tax
        )
      SELECT     eor_id,
                 mastertax_eor,
                 tax_type,
                 tax_type_id,
                 mastertax_code,
                 MAX(Eor_Employee_Id) AS Eor_Employee_Id,
                 ssn,
                 state,
                 MIN(employee_type) AS employee_type,
                 SUM(suta_taxable_wages) AS suta_taxable_wages,
                 SUM(suta_Amount_Calculated_On) AS suta_Amount_Calculated_On,
                 SUM(suta_tax) AS suta_tax
      FROM       #suta_data_details
      GROUP      BY
        eor_id,
        mastertax_eor,
        tax_type,
        tax_type_id,
        state,
        mastertax_code,
        ssn

		
		CREATE INDEX #tmp_sui_data ON #suta_data (eor_employee_id, tax_type_id);

        DROP TABLE IF EXISTS #sit_data_details;

      CREATE TABLE #sit_data_details
      (eor_id TINYINT,
                 mastertax_eor VARCHAR(10),
                 tax_type VARCHAR(50),
                 tax_type_id SMALLINT,
                 mastertax_code VARCHAR(50),
                 Eor_Employee_Id INT,
                 ssn VARCHAR(10),
                 state VARCHAR(2),
                 SIT_taxable_wages DECIMAL(18,6),
                 SIT_Amount_Calculated_On  DECIMAL(18,6),
                 SIT_tax  DECIMAL(18,6))

        INSERT INTO #sit_data_details
        (
            eor_id,
            mastertax_eor,
            tax_type,
            tax_type_id,
            mastertax_code,
            Eor_Employee_Id,
            ssn,
            state,
            SIT_taxable_wages,
            SIT_Amount_Calculated_On,
            SIT_tax
        )
        SELECT     inv_grp.eor_id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 taxType.tax_type,
                 taxType.tax_type_id,
                 ISNULL(taxType.mastertax_code, taxType.tax_type) AS mastertax_code,
                 eor_emp.eor_employee_id AS Eor_Employee_Id,
                 eemast.ssn,
                 eor_tax.state,
                 eor_tax.taxable_amount AS SIT_taxable_wages,
                 eor_tax.amount_calculated_on AS SIT_Amount_Calculated_On,
                 eor_tax.amount AS SIT_tax
      FROM       #tmpig inv_grp (Nolock)
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                          AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                              AND tch.is_deleted = 0
                                                              AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON eor_tax.timecard_header_id = tch.timecard_header_id
                                                          AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                           AND taxType.is_state = 1
                                                           AND taxType.is_deleted = 0
      INNER JOIN [CapsPay].Aa_Eor (Nolock) ON inv_grp.eor_id = Aa_Eor.eor_id
                                              AND Aa_Eor.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                               AND eor_emp.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                     AND eemast.is_deleted = 0
      INNER JOIN [CapsPay].Aa_Employee_Type emp_type (Nolock) ON sheet.employee_type_id = emp_type.employee_type_id
                                                                 AND emp_type.is_deleted = 0
      JOIN       (SELECT DISTINCT Eor_Employee_Id,Tax_Type_Id  from #allemps) allemps  ON allemps.eor_employee_id = sheet.eor_employee_id
                                              AND allemps.tax_type_id = eor_tax.tax_type_id
                                              AND taxtype.mastertax_code LIKE '%SIT%'
      WHERE      eor_tax.is_deleted = 0
                 AND emp_type.employee_type != 'CORP'


        DROP TABLE IF EXISTS #sit_data;

      CREATE TABLE #sit_data
      (eor_id TINYINT,
                 mastertax_eor VARCHAR(10),
                 tax_type VARCHAR(50),
                 tax_type_id SMALLINT,
                 mastertax_code VARCHAR(50),
                 Eor_Employee_Id INT,
                 ssn VARCHAR(10),
                 state VARCHAR(2),
                 SIT_taxable_wages DECIMAL(18,6),
                 SIT_Amount_Calculated_On  DECIMAL(18,6),
                 SIT_tax  DECIMAL(18,6))

        INSERT INTO #sit_data
        (
            eor_id,
            mastertax_eor,
            tax_type,
            tax_type_id,
            mastertax_code,
            Eor_Employee_Id,
            ssn,
            state,
            SIT_taxable_wages,
            SIT_Amount_Calculated_On,
            SIT_tax
        )
      SELECT     eor_id,
                 mastertax_eor,
                 tax_type,
                 tax_type_id,
                 mastertax_code,
                 MAX(Eor_Employee_Id) AS Eor_Employee_Id,
                 ssn,
                 state,
                 SUM(SIT_taxable_wages) AS SIT_taxable_wages,
                 SUM(SIT_Amount_Calculated_On) AS SIT_Amount_Calculated_On,
                 SUM(SIT_tax) AS SIT_tax
      FROM       #sit_data_details
      GROUP      BY
        eor_id,
        mastertax_eor,
        tax_type,
        tax_type_id,
        mastertax_code,
        state,
        ssn
		
		CREATE INDEX #tmp_sit_data ON #sit_data (eor_employee_id, tax_type_id);

        DROP TABLE IF EXISTS #wc_data_details;

      CREATE TABLE #wc_data_details
      (eor_id TINYINT,
                 mastertax_eor VARCHAR(10),
                 tax_type VARCHAR(50),
                 tax_type_id SMALLINT,
                 mastertax_code VARCHAR(50),
                 Eor_Employee_Id INT,
                 ssn VARCHAR(10),
                 state VARCHAR(2),
                 wc_taxable_wages DECIMAL(18,6),
                 wc_Amount_Calculated_On  DECIMAL(18,6),
                 wc_tax  DECIMAL(18,6))

        INSERT INTO #wc_data_details
        (
            eor_id,
            mastertax_eor,
            tax_type,
            tax_type_id,
            mastertax_code,
            Eor_Employee_Id,
            ssn,
            state,
            wc_taxable_wages,
            wc_Amount_Calculated_On,
            wc_tax
        )
      SELECT     inv_grp.eor_id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 taxType.tax_type,
                 taxType.tax_type_id,
                 ISNULL(taxType.mastertax_code, eor_tax.tax_type) AS mastertax_code,
                 eor_emp.eor_employee_id AS Eor_Employee_Id,
                 eemast.ssn,
                 eor_tax.state,
                 eor_tax.taxable_amount AS wc_taxable_wages,
                 eor_tax.amount_calculated_on AS wc_Amount_Calculated_On,
                 eor_tax.amount AS wc_tax
      FROM       #tmpig inv_grp (Nolock)
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (Nolock) ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                          AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                              AND tch.is_deleted = 0
                                                              AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (Nolock) ON eor_tax.timecard_header_id = tch.timecard_header_id
                                                          AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Tax_Type taxType (Nolock) ON eor_tax.tax_type_id = taxType.tax_type_id
                                                           AND taxType.is_state = 1
                                                           AND taxType.is_deleted = 0
      INNER JOIN [CapsPay].Aa_Eor (Nolock) ON inv_grp.eor_id = Aa_Eor.eor_id
                                              AND Aa_Eor.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (Nolock) ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                               AND eor_emp.is_deleted = 0
      INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (Nolock) ON eor_emp.eor_employee_master_id = eemast.eor_employee_master_id
                                                                     AND eemast.is_deleted = 0
      INNER JOIN [CapsPay].Aa_Employee_Type emp_type (Nolock) ON sheet.employee_type_id = emp_type.employee_type_id
                                                                 AND emp_type.is_deleted = 0
      JOIN       #tmpkeys (Nolock) ON #tmpkeys.eor_employee_id = sheet.eor_employee_id
      WHERE      eor_tax.is_deleted = 0
                 AND taxType.tax_type = '35-000-0000-WC-000'
                 AND emp_type.employee_type != 'CORP'


        DROP TABLE IF EXISTS #wc_data;

      CREATE TABLE #wc_data
      (eor_id TINYINT,
                 mastertax_eor VARCHAR(10),
                 tax_type VARCHAR(50),
                 tax_type_id SMALLINT,
                 mastertax_code VARCHAR(50),
                 Eor_Employee_Id INT,
                 ssn VARCHAR(10),
                 state VARCHAR(2),
                 wc_taxable_wages DECIMAL(18,6),
                 wc_Amount_Calculated_On  DECIMAL(18,6),
                 wc_tax  DECIMAL(18,6))

        INSERT INTO #wc_data
        (
            eor_id,
            mastertax_eor,
            tax_type,
            tax_type_id,
            mastertax_code,
            Eor_Employee_Id,
            ssn,
            state,
            wc_taxable_wages,
            wc_Amount_Calculated_On,
            wc_tax
        )

      SELECT     eor_id,
                 mastertax_eor,
                 tax_type,
                 tax_type_id,
                 mastertax_code,
                 MAX(Eor_Employee_Id) AS Eor_Employee_Id,
                 ssn,
                 state,
                 SUM(wc_taxable_wages) AS wc_taxable_wages,
                 SUM(wc_Amount_Calculated_On) AS wc_Amount_Calculated_On,
                 SUM(wc_tax) AS wc_tax
      FROM       #wc_data_details
      GROUP      BY
        eor_id,
                 mastertax_eor,
                 tax_type,
                 tax_type_id,
                 mastertax_code,
                 ssn,
                 state

		CREATE INDEX #tmp_wc_data ON #wc_data (eor_employee_id, tax_type_id);

		DROP TABLE IF EXISTS #tmp
        CREATE TABLE #tmp(
        eor_id TINYINT,
                     eor_employee_id INT,
                     ssn VARCHAR(10),
                     state VARCHAR(2),
                     mastertax_eor VARCHAR(50),Tax_Type_Id SMALLINT)

        INSERT INTO #tmp
        (
            eor_id,
            eor_employee_id,
            ssn,
            state,
            mastertax_eor,
            Tax_Type_Id
        )
        SELECT DISTINCT eor_id,
                     eor_employee_id,
                     ssn,
                     state,
                     mastertax_eor,Tax_Type_Id 
					 FROM #allemps

      IF @Which_Quarter = 1
        BEGIN
            INSERT INTO Zz_tables.Sui_Wages
                        (eor_id,
                         mastertax_eor,
                         eor_employee_id,
                         state,
                         pay_year,
                         ssn,
                         qtr_1_gross_sui_wages,
                         qtr_1_taxable_sui_wages,
                         qtr_1_suta_tax,
                         qtr_1_gross_sit_wages,
                         qtr_1_taxable_sit_wages,
                         qtr_1_sit_tax,
                         qtr_1_gross_wc_wages,
                         qtr_1_taxable_wc_wages,
                         qtr_1_wc_tax)
            SELECT -- DISTINCT
            eor_id,
            mastertax_eor,
            eor_employee_id AS Eor_Employee_Id,
            state,
            @Pay_Year AS pay_year,
            ssn,
            suta_taxable_wages,
            suta_amount_calculated_on,
            suta_tax,
            sit_taxable_wages,
            sit_amount_calculated_on,
            sit_tax,
            wc_taxable_wages,
            wc_amount_calculated_on,
            wc_tax
            FROM   (SELECT    allemps.eor_id,
                              allemps.mastertax_eor,
                              allemps.eor_employee_id AS Eor_Employee_Id,
                              allemps.ssn,
                              allemps.state,
                              SUM(isnull(suta_data.suta_taxable_wages, 0)) AS suta_taxable_wages,
                              SUM(isnull(suta_data.suta_amount_calculated_on, 0)) AS suta_Amount_Calculated_On,
                              SUM(isnull(sit_data.sit_taxable_wages, 0)) AS sit_taxable_wages,
                              SUM(isnull(sit_data.sit_amount_calculated_on, 0)) AS sit_Amount_Calculated_On,
                              SUM(isnull(suta_data.suta_tax, 0)) AS suta_tax,
                              SUM(isnull(sit_data.sit_tax, 0)) AS sit_tax,
                              SUM(isnull(wc_data.wc_taxable_wages, 0)) AS wc_taxable_wages,
                              SUM(isnull(wc_data.wc_amount_calculated_on, 0)) AS wc_Amount_Calculated_On,
                              SUM(isnull(wc_data.wc_tax, 0)) AS wc_tax
                    FROM      #tmp allemps
                    LEFT JOIN #suta_data suta_data (Nolock) ON allemps.eor_employee_id = suta_data.eor_employee_id
                                                               AND allemps.tax_type_id = suta_data.tax_type_id
                    LEFT JOIN #sit_data sit_data (Nolock) ON allemps.eor_employee_id = sit_data.eor_employee_id
                                                             AND allemps.tax_type_id = sit_data.tax_type_id
                    LEFT JOIN #wc_data wc_data (Nolock) ON allemps.eor_employee_id = wc_data.eor_employee_id
                                                           AND allemps.tax_type_id = wc_data.tax_type_id
                    LEFT JOIN Zz_tables.Sui_Stats sui (Nolock) ON allemps.eor_employee_id = sui.eor_employee_id
                                                                  AND allemps.state = sui.state
                    GROUP     BY
                     allemps.eor_id,
                     allemps.eor_employee_id,
                     allemps.ssn,
                     allemps.state,
                     allemps.mastertax_eor) rec601
            WHERE  (isnull(suta_taxable_wages, 0)
                    + isnull(sit_amount_calculated_on, 0)
                    + isnull(sit_tax, 0)
                    + isnull(wc_taxable_wages, 0)
                    + isnull(wc_tax, 0)) > 0
            --	AND state IN ('CA','ME','MA','NM') 
            ORDER  BY
              state,
              ssn
        END
      ELSE IF @Which_Quarter = 2
        BEGIN
            INSERT INTO Zz_tables.Sui_Wages
                        (eor_id,
                         mastertax_eor,
                         eor_employee_id,
                         state,
                         pay_year,
                         ssn,
                         qtr_2_gross_sui_wages,
                         qtr_2_taxable_sui_wages,
                         qtr_2_suta_tax,
                         qtr_2_gross_sit_wages,
                         qtr_2_taxable_sit_wages,
                         qtr_2_sit_tax,
                         qtr_2_gross_wc_wages,
                         qtr_2_taxable_wc_wages,
                         qtr_2_wc_tax)
            SELECT -- DISTINCT
            eor_id,
            mastertax_eor,
            eor_employee_id AS Eor_Employee_Id,
            state,
            @Pay_Year AS pay_year,
            ssn,
            suta_taxable_wages,
            suta_amount_calculated_on,
            suta_tax,
            sit_taxable_wages,
            sit_amount_calculated_on,
            sit_tax,
            wc_taxable_wages,
            wc_amount_calculated_on,
            wc_tax
            FROM   (SELECT    allemps.eor_id,
                              allemps.mastertax_eor,
                              allemps.eor_employee_id AS Eor_Employee_Id,
                              allemps.ssn,
                              allemps.state,
                              SUM(isnull(suta_data.suta_taxable_wages, 0)) AS suta_taxable_wages,
                              SUM(isnull(suta_data.suta_amount_calculated_on, 0)) AS suta_Amount_Calculated_On,
                              SUM(isnull(sit_data.sit_taxable_wages, 0)) AS sit_taxable_wages,
                              SUM(isnull(sit_data.sit_amount_calculated_on, 0)) AS sit_Amount_Calculated_On,
                              SUM(isnull(suta_data.suta_tax, 0)) AS suta_tax,
                              SUM(isnull(sit_data.sit_tax, 0)) AS sit_tax,
                              SUM(isnull(wc_data.wc_taxable_wages, 0)) AS wc_taxable_wages,
                              SUM(isnull(wc_data.wc_amount_calculated_on, 0)) AS wc_Amount_Calculated_On,
                              SUM(isnull(wc_data.wc_tax, 0)) AS wc_tax
                    FROM      #tmp allemps
                    LEFT JOIN #suta_data suta_data (Nolock) ON allemps.eor_employee_id = suta_data.eor_employee_id
                                                               AND allemps.tax_type_id = suta_data.tax_type_id
                    LEFT JOIN #sit_data sit_data (Nolock) ON allemps.eor_employee_id = sit_data.eor_employee_id
                                                             AND allemps.tax_type_id = sit_data.tax_type_id
                    LEFT JOIN #wc_data wc_data (Nolock) ON allemps.eor_employee_id = wc_data.eor_employee_id
                                                           AND allemps.tax_type_id = wc_data.tax_type_id
                    LEFT JOIN Zz_tables.Sui_Stats sui (Nolock) ON allemps.eor_employee_id = sui.eor_employee_id
                                                                  AND allemps.state = sui.state
                    GROUP     BY
                     allemps.eor_id,
                     allemps.eor_employee_id,
                     allemps.ssn,
                     allemps.state,
                     allemps.mastertax_eor) rec601
            WHERE  (isnull(suta_taxable_wages, 0)
                    + isnull(sit_amount_calculated_on, 0)
                    + isnull(sit_tax, 0)
                    + isnull(wc_taxable_wages, 0)
                    + isnull(wc_tax, 0)) > 0
            --	AND state IN ('CA','ME','MA','NM') 
            ORDER  BY
              state,
              ssn
        END
      ELSE IF @Which_Quarter = 3
        BEGIN
            INSERT INTO Zz_tables.Sui_Wages
                        (eor_id,
                         mastertax_eor,
                         eor_employee_id,
                         state,
                         pay_year,
                         ssn,
                         qtr_3_gross_sui_wages,
                         qtr_3_taxable_sui_wages,
                         qtr_3_suta_tax,
                         qtr_3_gross_sit_wages,
                         qtr_3_taxable_sit_wages,
                         qtr_3_sit_tax,
                         qtr_3_gross_wc_wages,
                         qtr_3_taxable_wc_wages,
                         qtr_3_wc_tax)
            SELECT -- DISTINCT
            eor_id,
            mastertax_eor,
            eor_employee_id AS Eor_Employee_Id,
            state,
            @Pay_Year AS pay_year,
            ssn,
            suta_taxable_wages,
            suta_amount_calculated_on,
            suta_tax,
            sit_taxable_wages,
            sit_amount_calculated_on,
            sit_tax,
            wc_taxable_wages,
            wc_amount_calculated_on,
            wc_tax
            FROM   (SELECT    allemps.eor_id,
                              allemps.mastertax_eor,
                              allemps.eor_employee_id AS Eor_Employee_Id,
                              allemps.ssn,
                              allemps.state,
                              SUM(isnull(suta_data.suta_taxable_wages, 0)) AS suta_taxable_wages,
                              SUM(isnull(suta_data.suta_amount_calculated_on, 0)) AS suta_Amount_Calculated_On,
                              SUM(isnull(sit_data.sit_taxable_wages, 0)) AS sit_taxable_wages,
                              SUM(isnull(sit_data.sit_amount_calculated_on, 0)) AS sit_Amount_Calculated_On,
                              SUM(isnull(suta_data.suta_tax, 0)) AS suta_tax,
                              SUM(isnull(sit_data.sit_tax, 0)) AS sit_tax,
                              SUM(isnull(wc_data.wc_taxable_wages, 0)) AS wc_taxable_wages,
                              SUM(isnull(wc_data.wc_amount_calculated_on, 0)) AS wc_Amount_Calculated_On,
                              SUM(isnull(wc_data.wc_tax, 0)) AS wc_tax
                    FROM      #tmp allemps
                    LEFT JOIN #suta_data suta_data (Nolock) ON allemps.eor_employee_id = suta_data.eor_employee_id
                                                               AND allemps.tax_type_id = suta_data.tax_type_id
                    LEFT JOIN #sit_data sit_data (Nolock) ON allemps.eor_employee_id = sit_data.eor_employee_id
                                                             AND allemps.tax_type_id = sit_data.tax_type_id
                    LEFT JOIN #wc_data wc_data (Nolock) ON allemps.eor_employee_id = wc_data.eor_employee_id
                                                           AND allemps.tax_type_id = wc_data.tax_type_id
                    LEFT JOIN Zz_tables.Sui_Stats sui (Nolock) ON allemps.eor_employee_id = sui.eor_employee_id
                                                                  AND allemps.state = sui.state
                    GROUP     BY
                     allemps.eor_id,
                     allemps.eor_employee_id,
                     allemps.ssn,
                     allemps.state,
                     allemps.mastertax_eor) rec601
            WHERE  (isnull(suta_taxable_wages, 0)
                    + isnull(sit_amount_calculated_on, 0)
                    + isnull(sit_tax, 0)
                    + isnull(wc_taxable_wages, 0)
                    + isnull(wc_tax, 0)) > 0
            ORDER  BY
              state,
              ssn
        END
      ELSE IF @Which_Quarter = 4
        BEGIN
            INSERT INTO Zz_tables.Sui_Wages
                        (eor_id,
                         mastertax_eor,
                         eor_employee_id,
                         state,
                         pay_year,
                         ssn,
                         qtr_4_gross_sui_wages,
                         qtr_4_taxable_sui_wages,
                         qtr_4_suta_tax,
                         qtr_4_gross_sit_wages,
                         qtr_4_taxable_sit_wages,
                         qtr_4_sit_tax,
                         qtr_4_gross_wc_wages,
                         qtr_4_taxable_wc_wages,
                         qtr_4_wc_tax)
            SELECT -- DISTINCT
            eor_id,
            mastertax_eor,
            eor_employee_id AS Eor_Employee_Id,
            state,
            @Pay_Year AS pay_year,
            ssn,
            suta_taxable_wages,
            suta_amount_calculated_on,
            suta_tax,
            sit_taxable_wages,
            sit_amount_calculated_on,
            sit_tax,
            wc_taxable_wages,
            wc_amount_calculated_on,
            wc_tax
            FROM   (SELECT    allemps.eor_id,
                              allemps.mastertax_eor,
                              allemps.eor_employee_id AS Eor_Employee_Id,
                              allemps.ssn,
                              allemps.state,
                              SUM(isnull(suta_data.suta_taxable_wages, 0)) AS suta_taxable_wages,
                              SUM(isnull(suta_data.suta_amount_calculated_on, 0)) AS suta_Amount_Calculated_On,
                              SUM(isnull(sit_data.sit_taxable_wages, 0)) AS sit_taxable_wages,
                              SUM(isnull(sit_data.sit_amount_calculated_on, 0)) AS sit_Amount_Calculated_On,
                              SUM(isnull(suta_data.suta_tax, 0)) AS suta_tax,
                              SUM(isnull(sit_data.sit_tax, 0)) AS sit_tax,
                              SUM(isnull(wc_data.wc_taxable_wages, 0)) AS wc_taxable_wages,
                              SUM(isnull(wc_data.wc_amount_calculated_on, 0)) AS wc_Amount_Calculated_On,
                              SUM(isnull(wc_data.wc_tax, 0)) AS wc_tax
                    FROM      #tmp allemps
                    LEFT JOIN #suta_data suta_data (Nolock) ON allemps.eor_employee_id = suta_data.eor_employee_id
                                                               AND allemps.tax_type_id = suta_data.tax_type_id
                    LEFT JOIN #sit_data sit_data (Nolock) ON allemps.eor_employee_id = sit_data.eor_employee_id
                                                             AND allemps.tax_type_id = sit_data.tax_type_id
                    LEFT JOIN #wc_data wc_data (Nolock) ON allemps.eor_employee_id = wc_data.eor_employee_id
                                                           AND allemps.tax_type_id = wc_data.tax_type_id
                    LEFT JOIN Zz_tables.Sui_Stats sui (Nolock) ON allemps.eor_employee_id = sui.eor_employee_id
                                                                  AND allemps.state = sui.state
                    GROUP     BY
                     allemps.eor_id,
                     allemps.eor_employee_id,
                     allemps.ssn,
                     allemps.state,
                     allemps.mastertax_eor) rec601
            WHERE  (isnull(suta_taxable_wages, 0)
                    + isnull(sit_amount_calculated_on, 0)
                    + isnull(sit_tax, 0)
                    + isnull(wc_taxable_wages, 0)
                    + isnull(wc_tax, 0)) > 0
            ORDER  BY
              state,
              ssn
        END
        

    DROP TABLE IF EXISTS #allemps_details;
    DROP TABLE IF EXISTS #allemps;
    DROP TABLE IF EXISTS #tmpkeys;
    DROP TABLE IF EXISTS #tmpig;
    DROP TABLE IF EXISTS #suta_data_details;
    DROP TABLE IF EXISTS #suta_data;
    DROP TABLE IF EXISTS #sit_data_details;
    DROP TABLE IF EXISTS #sit_data;
    DROP TABLE IF EXISTS #wc_data_details;
    DROP TABLE IF EXISTS #wc_data;
    DROP TABLE IF EXISTS #tmp;
  END 
GO
