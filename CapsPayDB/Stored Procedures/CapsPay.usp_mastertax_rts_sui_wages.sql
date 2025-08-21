SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_mastertax_rts_sui_wages] 
(
														  @P_Quarter_Start_Date DATETIME,
                                                          @P_Quarter_End_Date   DATETIME,
                                                          @P_E_Mail_List        VARCHAR(Max),
                                                          @P_User_Id            BIGINT
)
AS
  BEGIN
  /* step #5 
  exec [CapsPay].[usp_mastertax_rts_sui_wages] '2023-01-01', '2023-03-31 23:59:59', 'dwayne.bilka@castandcrew.com', 707
  exec #usp_mastertax_rts_sui_wages '2023-01-01', '2023-03-31 23:59:59', 'dwayne.bilka@castandcrew.com', 707
  */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      IF OBJECT_ID('tempdb..#tmpig') IS NOT NULL
        DROP TABLE #tmpig

      IF OBJECT_ID('tempdb..#allemps') IS NOT NULL
        DROP TABLE #allemps

      IF OBJECT_ID('tempdb..#suta_data') IS NOT NULL
        DROP TABLE #suta_data

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#wc_data') IS NOT NULL
        DROP TABLE #wc_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data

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

      PRINT concat('110 now  : ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('115 month 1 start  : ', format(@Month1_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('120 month 1 end    : ', format(@Month1_End, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('125 month 2 start  : ', format(@Month2_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('130 month 2 end    : ', format(@Month2_End, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('135 month 3 start  : ', format(@Month3_Start, 'yyyy-MM-dd HH:mm:ss'));

      PRINT concat('140 month 3 end    : ', format(@Month3_End, 'yyyy-MM-dd HH:mm:ss'));

	  print concat('part #1 begin	: ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));
      SELECT     inv_grp.eor_id,
				 inv_grp.Invoice_Group_Id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 eor_tax.state AS state,
                 concat(SUBSTRING(taxType.mastertax_code, 1, 2), 'SUTA') AS mastertax_code,
                 MAX(eor_emp.eor_employee_id) AS Eor_Employee_Id,
                 eemast.ssn,
                 taxType.tax_type_id
      INTO       #allemps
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
      GROUP      BY
        inv_grp.eor_id,
		inv_grp.Invoice_Group_Id,
        Aa_Eor.mastertax_code,
        eor_tax.state,
        taxType.mastertax_code,
        taxType.tax_type_id,
        COALESCE(taxType.mastertax_code, taxType.tax_type),
        eemast.ssn;
		
		CREATE INDEX #tmp_allemps ON #allemps (eor_employee_id, tax_type_id);
		print concat('part #1 end	: ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));
		print concat('part #2 begin	: ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

      SELECT DISTINCT
             eor_employee_id
      INTO   #tmpkeys
      FROM   #allemps;

      SELECT DISTINCT
			 eor_id,
             invoice_group_id
      INTO   #tmpig
      FROM   #allemps;


      SELECT     inv_grp.eor_id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 taxType.tax_type,
                 taxType.tax_type_id,
                 COALESCE(taxType.mastertax_code, taxType.tax_type) AS mastertax_code,
                 MAX(eor_emp.eor_employee_id) AS Eor_Employee_Id,
                 eemast.ssn,
                 eor_tax.state,
                 MIN(emp_type.employee_type) AS employee_type,
                 SUM(eor_tax.taxable_amount) AS suta_taxable_wages,
                 SUM(eor_tax.amount_calculated_on) AS suta_Amount_Calculated_On,
                 SUM(eor_tax.amount) AS suta_tax
      INTO       #suta_data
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
      GROUP      BY
        inv_grp.eor_id,
        Aa_Eor.mastertax_code,
        taxType.tax_type,
        taxType.tax_type_id,
        eor_tax.state,
        taxType.mastertax_code,
        eemast.ssn

		
		CREATE INDEX #tmp_sui_data ON #suta_data (eor_employee_id, tax_type_id);
		print concat('part #2 end	: ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));
		print concat('part #3 begin	: ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));
      SELECT     inv_grp.eor_id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 taxType.tax_type,
                 taxType.tax_type_id,
                 COALESCE(taxType.mastertax_code, taxType.tax_type) AS mastertax_code,
                 MAX(eor_emp.eor_employee_id) AS Eor_Employee_Id,
                 eemast.ssn,
                 eor_tax.state,
                 SUM(eor_tax.taxable_amount) AS SIT_taxable_wages,
                 SUM(eor_tax.amount_calculated_on) AS SIT_Amount_Calculated_On,
                 SUM(eor_tax.amount) AS SIT_tax
      INTO       #sit_data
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
      GROUP      BY
        inv_grp.eor_id,
        Aa_Eor.mastertax_code,
        taxType.tax_type,
        taxType.tax_type_id,
        taxType.mastertax_code,
        eor_tax.state,
        eemast.ssn
		
		CREATE INDEX #tmp_sit_data ON #sit_data (eor_employee_id, tax_type_id);
		print concat('part #3 end	: ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));
		print concat('part #4 begin	: ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));
      SELECT     inv_grp.eor_id,
                 Aa_Eor.mastertax_code AS mastertax_eor,
                 taxType.tax_type,
                 taxType.tax_type_id,
                 COALESCE(taxType.mastertax_code, eor_tax.tax_type) AS mastertax_code,
                 MAX(eor_emp.eor_employee_id) AS Eor_Employee_Id,
                 eemast.ssn,
                 eor_tax.state,
                 SUM(eor_tax.taxable_amount) AS wc_taxable_wages,
                 SUM(eor_tax.amount_calculated_on) AS wc_Amount_Calculated_On,
                 SUM(eor_tax.amount) AS wc_tax
      INTO       #wc_data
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
      GROUP      BY
        inv_grp.eor_id,
        Aa_Eor.mastertax_code,
        taxType.tax_type,
        taxType.tax_type_id,
        COALESCE(taxType.mastertax_code, eor_tax.tax_type),
        taxType.mastertax_code,
        eor_tax.state,
        eemast.ssn

		CREATE INDEX #tmp_wc_data ON #wc_data (eor_employee_id, tax_type_id);
		print concat('part #4 end	: ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));
		print concat('part #5 begin	: ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

		DROP TABLE IF EXISTS #tmp
SELECT DISTINCT eor_id,
                     eor_employee_id,
                     ssn,
                     state,
                     mastertax_eor,Tax_Type_Id 
					 INTO #tmp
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
		print concat('part #5 end	: ', format(GETDATE(), 'yyyy-MM-dd HH:mm:ss'));

      IF OBJECT_ID('tempdb..#tmpig') IS NOT NULL
        DROP TABLE #tmpig

      IF OBJECT_ID('tempdb..#allemps') IS NOT NULL
        DROP TABLE #allemps

      IF OBJECT_ID('tempdb..#suta_data') IS NOT NULL
        DROP TABLE #suta_data

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#wc_data') IS NOT NULL
        DROP TABLE #wc_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data
  END 
GO
