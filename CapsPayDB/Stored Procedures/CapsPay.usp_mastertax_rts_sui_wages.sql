SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_mastertax_rts_sui_wages]
(
    @P_Quarter_Start_Date DATETIME,
    @P_Quarter_End_Date DATETIME,
    @P_E_Mail_List VARCHAR(MAX),
    @P_User_Id BIGINT
)
AS
BEGIN
    /* step #5 
    exec [CapsPay].[usp_mastertax_rts_sui_wages] '2023-01-01', '2023-03-31 23:59:59', 'dwayne.bilka@castandcrew.com', 707
    exec #usp_mastertax_rts_sui_wages '2023-01-01', '2023-03-31 23:59:59', 'dwayne.bilka@castandcrew.com', 707
    */
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    /*
    
    EXEC CapsPay.usp_mastertax_rts_sui_wages @P_Quarter_Start_Date = '2025-10-01', -- datetime
                                     @P_Quarter_End_Date = '2025-10-31',   -- datetime
                                     @P_E_Mail_List = '',                           -- varchar(max)
                                     @P_User_Id = 10347                                 -- bigint
    */

    DECLARE @Month1_Start DATETIME,
            @Month1_End DATETIME;
    DECLARE @Month2_Start DATETIME,
            @Month2_End DATETIME;
    DECLARE @Month3_Start DATETIME,
            @Month3_End DATETIME;
    DECLARE @Month1 SMALLINT,
            @Month2 SMALLINT,
            @Month3 SMALLINT;
    DECLARE @Eor SMALLINT,
            @Mastercode VARCHAR(20);
    DECLARE @Pay_Year CHAR(4),
            @Which_Quarter INT;

    SET @Eor = NULL;
    SET @Month1_Start = @P_Quarter_Start_Date;

    SELECT @Mastercode = Mastertax_Code
    FROM [CapsPay].Aa_Eor (NOLOCK)
    WHERE Eor_Id = @Eor;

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
    SET @Pay_Year = CONVERT(CHAR(4), DATEPART(YEAR, @Month1_Start));
    SET @Which_Quarter = DATEPART(QUARTER, @Month1_Start);

    DROP TABLE IF EXISTS #allemps_details;

    CREATE TABLE #allemps_details
    (
        eor_id TINYINT,
        Invoice_Group_Id BIGINT,
        mastertax_eor VARCHAR(10),
        state VARCHAR(2),
        mastertax_code VARCHAR(50),
        Eor_Employee_Id INT,
        ssn VARCHAR(10),
        tax_type_id SMALLINT
    );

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
    SELECT inv_grp.Eor_Id,
           inv_grp.Invoice_Group_Id,
           Aa_Eor.Mastertax_Code AS mastertax_eor,
           eor_tax.State AS state,
           CONCAT(SUBSTRING(taxType.Mastertax_Code, 1, 2), 'SUTA') AS mastertax_code,
           eor_emp.Eor_Employee_Id AS Eor_Employee_Id,
           eemast.SSN,
           taxType.Tax_Type_Id
    FROM [CapsPay].Pr_Invoice_Group inv_grp (NOLOCK)
        INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (NOLOCK)
            ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id
               AND sheet.Is_Deleted = 0
               AND inv_grp.Is_Deleted = 0
        INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader (NOLOCK)
            ON tcHeader.Pay_Sheet_Id = sheet.Pay_Sheet_Id
               AND sheet.Is_Deleted = 0
               AND tcHeader.Is_Deleted = 0
        INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (NOLOCK)
            ON eor_tax.Timecard_Header_Id = tcHeader.Timecard_Header_Id
               AND eor_tax.Is_Deleted = 0
        INNER JOIN [CapsPay].Pr_Tax_Type taxType (NOLOCK)
            ON eor_tax.Tax_Type_Id = taxType.Tax_Type_Id
               AND taxType.Is_State = 1
               AND taxType.Is_Deleted = 0
        INNER JOIN [CapsPay].Aa_Eor (NOLOCK)
            ON inv_grp.Eor_Id = Aa_Eor.Eor_Id
               AND Aa_Eor.Is_Deleted = 0
        INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (NOLOCK)
            ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
               AND eor_emp.Is_Deleted = 0
        INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (NOLOCK)
            ON eor_emp.Eor_Employee_Master_Id = eemast.Eor_Employee_Master_Id
               AND eemast.Is_Deleted = 0
        LEFT JOIN [CapsPay].Aa_Employee_Type emp_type (NOLOCK)
            ON sheet.Employee_Type_Id = emp_type.Employee_Type_Id
               AND emp_type.Is_Deleted = 0
    WHERE eor_tax.Is_Deleted = 0
          AND inv_grp.Is_Sent_To_Accounting = 1
          AND
          (
              taxType.Tax_Type LIKE '%SUTA-0%'
              OR taxType.Mastertax_Code LIKE '%SIT%'
              OR taxType.Tax_Type = '35-000-0000-WC-000'
          )
          AND sheet.Pay_Date
          BETWEEN @Month1_Start AND @Month3_End
          AND emp_type.Employee_Type != 'CORP';

    DROP TABLE IF EXISTS #allemps;
    CREATE TABLE #allemps
    (
        eor_id TINYINT,
        Invoice_Group_Id BIGINT,
        mastertax_eor VARCHAR(10),
        state VARCHAR(2),
        mastertax_code VARCHAR(50),
        Eor_Employee_Id INT,
        ssn VARCHAR(10),
        tax_type_id SMALLINT
    );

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
    SELECT eor_id,
           Invoice_Group_Id,
           mastertax_eor,
           state,
           mastertax_code,
           MAX(Eor_Employee_Id) AS Eor_Employee_Id,
           ssn,
           tax_type_id
    FROM #allemps_details
    GROUP BY eor_id,
             Invoice_Group_Id,
             mastertax_eor,
             state,
             mastertax_code,
             ssn,
             tax_type_id;

    CREATE INDEX #tmp_allemps ON #allemps (Eor_Employee_Id, tax_type_id);

    DROP TABLE IF EXISTS #tmpkeys;
    CREATE TABLE #tmpkeys
    (
        eor_employee_id INT
    );

    INSERT INTO #tmpkeys
    (
        eor_employee_id
    )
    SELECT DISTINCT
           Eor_Employee_Id
    FROM #allemps;

    DROP TABLE IF EXISTS #tmpig;
    CREATE TABLE #tmpig
    (
        eor_id TINYINT,
        invoice_group_id BIGINT
    );

    INSERT INTO #tmpig
    (
        eor_id,
        invoice_group_id
    )
    SELECT DISTINCT
           eor_id,
           Invoice_Group_Id
    FROM #allemps;

    DROP TABLE IF EXISTS #suta_data_details;

    CREATE TABLE #suta_data_details
    (
        eor_id TINYINT,
        mastertax_eor VARCHAR(10),
        tax_type VARCHAR(50),
        tax_type_id SMALLINT,
        mastertax_code VARCHAR(50),
        Eor_Employee_Id INT,
        ssn VARCHAR(10),
        state VARCHAR(2),
        employee_type VARCHAR(5),
        suta_taxable_wages DECIMAL(18, 6),
        suta_Amount_Calculated_On DECIMAL(18, 6),
        suta_tax DECIMAL(18, 6)
    );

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
    SELECT inv_grp.eor_id,
           Aa_Eor.Mastertax_Code AS mastertax_eor,
           taxType.Tax_Type,
           taxType.Tax_Type_Id,
           ISNULL(taxType.Mastertax_Code, taxType.Tax_Type) AS mastertax_code,
           eor_emp.Eor_Employee_Id AS Eor_Employee_Id,
           eemast.SSN,
           eor_tax.State,
           emp_type.Employee_Type AS employee_type,
           eor_tax.Taxable_Amount AS suta_taxable_wages,
           eor_tax.Amount_Calculated_On AS suta_Amount_Calculated_On,
           eor_tax.Amount AS suta_tax
    FROM #tmpig inv_grp (NOLOCK)
        INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (NOLOCK)
            ON inv_grp.invoice_group_id = sheet.Invoice_Group_Id
               AND sheet.Is_Deleted = 0
        -- AND inv_grp.is_deleted = 0
        INNER JOIN [CapsPay].Tc_Timecard_Header tch (NOLOCK)
            ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
               AND sheet.Is_Deleted = 0
        INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (NOLOCK)
            ON eor_tax.Timecard_Header_Id = tch.Timecard_Header_Id
               AND eor_tax.Is_Deleted = 0
               AND tch.Is_Deleted = 0
        INNER JOIN [CapsPay].Pr_Tax_Type taxType (NOLOCK)
            ON eor_tax.Tax_Type_Id = taxType.Tax_Type_Id
               AND taxType.Is_State = 1
               AND taxType.Is_Deleted = 0
        INNER JOIN [CapsPay].Aa_Eor (NOLOCK)
            ON inv_grp.eor_id = Aa_Eor.Eor_Id
               AND Aa_Eor.Is_Deleted = 0
        INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (NOLOCK)
            ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
               AND eor_emp.Is_Deleted = 0
        INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (NOLOCK)
            ON eor_emp.Eor_Employee_Master_Id = eemast.Eor_Employee_Master_Id
               AND eemast.Is_Deleted = 0
        JOIN [CapsPay].Aa_Employee_Type emp_type (NOLOCK)
            ON sheet.Employee_Type_Id = emp_type.Employee_Type_Id
               AND emp_type.Is_Deleted = 0
        JOIN
        (SELECT DISTINCT Eor_Employee_Id, tax_type_id FROM #allemps) AS allemps
            ON allemps.Eor_Employee_Id = eor_emp.Eor_Employee_Id
               AND allemps.tax_type_id = eor_tax.Tax_Type_Id
               AND (taxType.Tax_Type LIKE '%SUTA-0%')
    WHERE eor_tax.Is_Deleted = 0
          AND emp_type.Employee_Type != 'CORP';

    DROP TABLE IF EXISTS #suta_data;

    CREATE TABLE #suta_data
    (
        eor_id TINYINT,
        mastertax_eor VARCHAR(10),
        tax_type VARCHAR(50),
        tax_type_id SMALLINT,
        mastertax_code VARCHAR(50),
        Eor_Employee_Id INT,
        ssn VARCHAR(10),
        state VARCHAR(2),
        employee_type VARCHAR(5),
        suta_taxable_wages DECIMAL(18, 6),
        suta_Amount_Calculated_On DECIMAL(18, 6),
        suta_tax DECIMAL(18, 6)
    );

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
    SELECT eor_id,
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
    FROM #suta_data_details
    GROUP BY eor_id,
             mastertax_eor,
             tax_type,
             tax_type_id,
             state,
             mastertax_code,
             ssn;


    CREATE INDEX #tmp_sui_data ON #suta_data (Eor_Employee_Id, tax_type_id);

    DROP TABLE IF EXISTS #sit_data_details;

    CREATE TABLE #sit_data_details
    (
        eor_id TINYINT,
        mastertax_eor VARCHAR(10),
        tax_type VARCHAR(50),
        tax_type_id SMALLINT,
        mastertax_code VARCHAR(50),
        Eor_Employee_Id INT,
        ssn VARCHAR(10),
        state VARCHAR(2),
        SIT_taxable_wages DECIMAL(18, 6),
        SIT_Amount_Calculated_On DECIMAL(18, 6),
        SIT_tax DECIMAL(18, 6)
    );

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
    SELECT inv_grp.eor_id,
           Aa_Eor.Mastertax_Code AS mastertax_eor,
           taxType.Tax_Type,
           taxType.Tax_Type_Id,
           ISNULL(taxType.Mastertax_Code, taxType.Tax_Type) AS mastertax_code,
           eor_emp.Eor_Employee_Id AS Eor_Employee_Id,
           eemast.SSN,
           eor_tax.State,
           eor_tax.Taxable_Amount AS SIT_taxable_wages,
           eor_tax.Amount_Calculated_On AS SIT_Amount_Calculated_On,
           eor_tax.Amount AS SIT_tax
    FROM #tmpig inv_grp (NOLOCK)
        INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (NOLOCK)
            ON sheet.Invoice_Group_Id = inv_grp.invoice_group_id
               AND sheet.Is_Deleted = 0
        INNER JOIN [CapsPay].Tc_Timecard_Header tch (NOLOCK)
            ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
               AND sheet.Is_Deleted = 0
        INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (NOLOCK)
            ON eor_tax.Timecard_Header_Id = tch.Timecard_Header_Id
               AND sheet.Is_Deleted = 0
        INNER JOIN [CapsPay].Pr_Tax_Type taxType (NOLOCK)
            ON eor_tax.Tax_Type_Id = taxType.Tax_Type_Id
               AND taxType.Is_State = 1
               AND taxType.Is_Deleted = 0
        INNER JOIN [CapsPay].Aa_Eor (NOLOCK)
            ON inv_grp.eor_id = Aa_Eor.Eor_Id
               AND Aa_Eor.Is_Deleted = 0
        INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (NOLOCK)
            ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
               AND eor_emp.Is_Deleted = 0
        INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (NOLOCK)
            ON eor_emp.Eor_Employee_Master_Id = eemast.Eor_Employee_Master_Id
               AND eemast.Is_Deleted = 0
        INNER JOIN [CapsPay].Aa_Employee_Type emp_type (NOLOCK)
            ON sheet.Employee_Type_Id = emp_type.Employee_Type_Id
               AND emp_type.Is_Deleted = 0
        JOIN
        (SELECT DISTINCT Eor_Employee_Id, tax_type_id FROM #allemps) allemps
            ON allemps.Eor_Employee_Id = sheet.Eor_Employee_Id
               AND allemps.tax_type_id = eor_tax.Tax_Type_Id
               AND taxType.Mastertax_Code LIKE '%SIT%'
    WHERE eor_tax.Is_Deleted = 0
          AND emp_type.Employee_Type != 'CORP';


    DROP TABLE IF EXISTS #sit_data;

    CREATE TABLE #sit_data
    (
        eor_id TINYINT,
        mastertax_eor VARCHAR(10),
        tax_type VARCHAR(50),
        tax_type_id SMALLINT,
        mastertax_code VARCHAR(50),
        Eor_Employee_Id INT,
        ssn VARCHAR(10),
        state VARCHAR(2),
        SIT_taxable_wages DECIMAL(18, 6),
        SIT_Amount_Calculated_On DECIMAL(18, 6),
        SIT_tax DECIMAL(18, 6)
    );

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
    SELECT eor_id,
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
    FROM #sit_data_details
    GROUP BY eor_id,
             mastertax_eor,
             tax_type,
             tax_type_id,
             mastertax_code,
             state,
             ssn;

    CREATE INDEX #tmp_sit_data ON #sit_data (Eor_Employee_Id, tax_type_id);

    DROP TABLE IF EXISTS #wc_data_details;

    CREATE TABLE #wc_data_details
    (
        eor_id TINYINT,
        mastertax_eor VARCHAR(10),
        tax_type VARCHAR(50),
        tax_type_id SMALLINT,
        mastertax_code VARCHAR(50),
        Eor_Employee_Id INT,
        ssn VARCHAR(10),
        state VARCHAR(2),
        wc_taxable_wages DECIMAL(18, 6),
        wc_Amount_Calculated_On DECIMAL(18, 6),
        wc_tax DECIMAL(18, 6)
    );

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
    SELECT inv_grp.eor_id,
           Aa_Eor.Mastertax_Code AS mastertax_eor,
           taxType.Tax_Type,
           taxType.Tax_Type_Id,
           ISNULL(taxType.Mastertax_Code, eor_tax.Tax_Type) AS mastertax_code,
           eor_emp.Eor_Employee_Id AS Eor_Employee_Id,
           eemast.SSN,
           eor_tax.State,
           eor_tax.Taxable_Amount AS wc_taxable_wages,
           eor_tax.Amount_Calculated_On AS wc_Amount_Calculated_On,
           eor_tax.Amount AS wc_tax
    FROM #tmpig inv_grp (NOLOCK)
        INNER JOIN [CapsPay].Ps_Pay_Sheet sheet (NOLOCK)
            ON sheet.Invoice_Group_Id = inv_grp.invoice_group_id
               AND sheet.Is_Deleted = 0
        INNER JOIN [CapsPay].Tc_Timecard_Header tch (NOLOCK)
            ON tch.Pay_Sheet_Id = sheet.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
               AND sheet.Is_Deleted = 0
        INNER JOIN [CapsPay].Ps_Eor_Tax eor_tax (NOLOCK)
            ON eor_tax.Timecard_Header_Id = tch.Timecard_Header_Id
               AND sheet.Is_Deleted = 0
        INNER JOIN [CapsPay].Pr_Tax_Type taxType (NOLOCK)
            ON eor_tax.Tax_Type_Id = taxType.Tax_Type_Id
               AND taxType.Is_State = 1
               AND taxType.Is_Deleted = 0
        INNER JOIN [CapsPay].Aa_Eor (NOLOCK)
            ON inv_grp.eor_id = Aa_Eor.Eor_Id
               AND Aa_Eor.Is_Deleted = 0
        INNER JOIN [CapsPay].Eo_Eor_Employee eor_emp (NOLOCK)
            ON sheet.Eor_Employee_Id = eor_emp.Eor_Employee_Id
               AND eor_emp.Is_Deleted = 0
        INNER JOIN [CapsPay].Eo_Eor_Employee_Master eemast (NOLOCK)
            ON eor_emp.Eor_Employee_Master_Id = eemast.Eor_Employee_Master_Id
               AND eemast.Is_Deleted = 0
        INNER JOIN [CapsPay].Aa_Employee_Type emp_type (NOLOCK)
            ON sheet.Employee_Type_Id = emp_type.Employee_Type_Id
               AND emp_type.Is_Deleted = 0
        JOIN #tmpkeys (NOLOCK)
            ON #tmpkeys.eor_employee_id = sheet.Eor_Employee_Id
    WHERE eor_tax.Is_Deleted = 0
          AND taxType.Tax_Type = '35-000-0000-WC-000'
          AND emp_type.Employee_Type != 'CORP';


    DROP TABLE IF EXISTS #wc_data;

    CREATE TABLE #wc_data
    (
        eor_id TINYINT,
        mastertax_eor VARCHAR(10),
        tax_type VARCHAR(50),
        tax_type_id SMALLINT,
        mastertax_code VARCHAR(50),
        Eor_Employee_Id INT,
        ssn VARCHAR(10),
        state VARCHAR(2),
        wc_taxable_wages DECIMAL(18, 6),
        wc_Amount_Calculated_On DECIMAL(18, 6),
        wc_tax DECIMAL(18, 6)
    );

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
    SELECT eor_id,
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
    FROM #wc_data_details
    GROUP BY eor_id,
             mastertax_eor,
             tax_type,
             tax_type_id,
             mastertax_code,
             ssn,
             state;

    CREATE INDEX #tmp_wc_data ON #wc_data (Eor_Employee_Id, tax_type_id);

    DROP TABLE IF EXISTS #tmp;
    CREATE TABLE #tmp
    (
        eor_id TINYINT,
        eor_employee_id INT,
        ssn VARCHAR(10),
        state VARCHAR(2),
        mastertax_eor VARCHAR(50),
        Tax_Type_Id SMALLINT
    );

    INSERT INTO #tmp
    (
        eor_id,
        eor_employee_id,
        ssn,
        state,
        mastertax_eor,
        Tax_Type_Id
    )
    SELECT DISTINCT
           eor_id,
           Eor_Employee_Id,
           ssn,
           state,
           mastertax_eor,
           tax_type_id
    FROM #allemps;

    IF @Which_Quarter = 1
    BEGIN
        INSERT INTO Zz_tables.Sui_Wages
        (
            eor_id,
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
            qtr_1_wc_tax
        )
        SELECT -- DISTINCT
            eor_id,
            mastertax_eor,
            Eor_Employee_Id AS Eor_Employee_Id,
            state,
            @Pay_Year AS pay_year,
            ssn,
            suta_taxable_wages,
            suta_Amount_Calculated_On,
            suta_tax,
            sit_taxable_wages,
            sit_Amount_Calculated_On,
            sit_tax,
            wc_taxable_wages,
            wc_Amount_Calculated_On,
            wc_tax
        FROM
        (
            SELECT allemps.eor_id,
                   allemps.mastertax_eor,
                   allemps.eor_employee_id AS Eor_Employee_Id,
                   allemps.ssn,
                   allemps.state,
                   SUM(ISNULL(suta_data.suta_taxable_wages, 0)) AS suta_taxable_wages,
                   SUM(ISNULL(suta_data.suta_Amount_Calculated_On, 0)) AS suta_Amount_Calculated_On,
                   SUM(ISNULL(sit_data.SIT_taxable_wages, 0)) AS sit_taxable_wages,
                   SUM(ISNULL(sit_data.SIT_Amount_Calculated_On, 0)) AS sit_Amount_Calculated_On,
                   SUM(ISNULL(suta_data.suta_tax, 0)) AS suta_tax,
                   SUM(ISNULL(sit_data.SIT_tax, 0)) AS sit_tax,
                   SUM(ISNULL(wc_data.wc_taxable_wages, 0)) AS wc_taxable_wages,
                   SUM(ISNULL(wc_data.wc_Amount_Calculated_On, 0)) AS wc_Amount_Calculated_On,
                   SUM(ISNULL(wc_data.wc_tax, 0)) AS wc_tax
            FROM #tmp allemps
                LEFT JOIN #suta_data suta_data (NOLOCK)
                    ON allemps.eor_employee_id = suta_data.Eor_Employee_Id
                       AND allemps.Tax_Type_Id = suta_data.tax_type_id
                LEFT JOIN #sit_data sit_data (NOLOCK)
                    ON allemps.eor_employee_id = sit_data.Eor_Employee_Id
                       AND allemps.Tax_Type_Id = sit_data.tax_type_id
                LEFT JOIN #wc_data wc_data (NOLOCK)
                    ON allemps.eor_employee_id = wc_data.Eor_Employee_Id
                       AND allemps.Tax_Type_Id = wc_data.tax_type_id
                LEFT JOIN Zz_tables.Sui_Stats sui (NOLOCK)
                    ON allemps.eor_employee_id = sui.eor_employee_id
                       AND allemps.state = sui.state
            GROUP BY allemps.eor_id,
                     allemps.eor_employee_id,
                     allemps.ssn,
                     allemps.state,
                     allemps.mastertax_eor
        ) rec601
        WHERE (ISNULL(suta_taxable_wages, 0) + ISNULL(sit_Amount_Calculated_On, 0) + ISNULL(sit_tax, 0)
               + ISNULL(wc_taxable_wages, 0) + ISNULL(wc_tax, 0)
              ) > 0
        --	AND state IN ('CA','ME','MA','NM') 
        ORDER BY state,
                 ssn;
    END;
    ELSE IF @Which_Quarter = 2
    BEGIN
        INSERT INTO Zz_tables.Sui_Wages
        (
            eor_id,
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
            qtr_2_wc_tax
        )
        SELECT -- DISTINCT
            eor_id,
            mastertax_eor,
            Eor_Employee_Id AS Eor_Employee_Id,
            state,
            @Pay_Year AS pay_year,
            ssn,
            suta_taxable_wages,
            suta_Amount_Calculated_On,
            suta_tax,
            sit_taxable_wages,
            sit_Amount_Calculated_On,
            sit_tax,
            wc_taxable_wages,
            wc_Amount_Calculated_On,
            wc_tax
        FROM
        (
            SELECT allemps.eor_id,
                   allemps.mastertax_eor,
                   allemps.eor_employee_id AS Eor_Employee_Id,
                   allemps.ssn,
                   allemps.state,
                   SUM(ISNULL(suta_data.suta_taxable_wages, 0)) AS suta_taxable_wages,
                   SUM(ISNULL(suta_data.suta_Amount_Calculated_On, 0)) AS suta_Amount_Calculated_On,
                   SUM(ISNULL(sit_data.SIT_taxable_wages, 0)) AS sit_taxable_wages,
                   SUM(ISNULL(sit_data.SIT_Amount_Calculated_On, 0)) AS sit_Amount_Calculated_On,
                   SUM(ISNULL(suta_data.suta_tax, 0)) AS suta_tax,
                   SUM(ISNULL(sit_data.SIT_tax, 0)) AS sit_tax,
                   SUM(ISNULL(wc_data.wc_taxable_wages, 0)) AS wc_taxable_wages,
                   SUM(ISNULL(wc_data.wc_Amount_Calculated_On, 0)) AS wc_Amount_Calculated_On,
                   SUM(ISNULL(wc_data.wc_tax, 0)) AS wc_tax
            FROM #tmp allemps
                LEFT JOIN #suta_data suta_data (NOLOCK)
                    ON allemps.eor_employee_id = suta_data.Eor_Employee_Id
                       AND allemps.Tax_Type_Id = suta_data.tax_type_id
                LEFT JOIN #sit_data sit_data (NOLOCK)
                    ON allemps.eor_employee_id = sit_data.Eor_Employee_Id
                       AND allemps.Tax_Type_Id = sit_data.tax_type_id
                LEFT JOIN #wc_data wc_data (NOLOCK)
                    ON allemps.eor_employee_id = wc_data.Eor_Employee_Id
                       AND allemps.Tax_Type_Id = wc_data.tax_type_id
                LEFT JOIN Zz_tables.Sui_Stats sui (NOLOCK)
                    ON allemps.eor_employee_id = sui.eor_employee_id
                       AND allemps.state = sui.state
            GROUP BY allemps.eor_id,
                     allemps.eor_employee_id,
                     allemps.ssn,
                     allemps.state,
                     allemps.mastertax_eor
        ) rec601
        WHERE (ISNULL(suta_taxable_wages, 0) + ISNULL(sit_Amount_Calculated_On, 0) + ISNULL(sit_tax, 0)
               + ISNULL(wc_taxable_wages, 0) + ISNULL(wc_tax, 0)
              ) > 0
        --	AND state IN ('CA','ME','MA','NM') 
        ORDER BY state,
                 ssn;
    END;
    ELSE IF @Which_Quarter = 3
    BEGIN
        INSERT INTO Zz_tables.Sui_Wages
        (
            eor_id,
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
            qtr_3_wc_tax
        )
        SELECT -- DISTINCT
            eor_id,
            mastertax_eor,
            Eor_Employee_Id AS Eor_Employee_Id,
            state,
            @Pay_Year AS pay_year,
            ssn,
            suta_taxable_wages,
            suta_Amount_Calculated_On,
            suta_tax,
            sit_taxable_wages,
            sit_Amount_Calculated_On,
            sit_tax,
            wc_taxable_wages,
            wc_Amount_Calculated_On,
            wc_tax
        FROM
        (
            SELECT allemps.eor_id,
                   allemps.mastertax_eor,
                   allemps.eor_employee_id AS Eor_Employee_Id,
                   allemps.ssn,
                   allemps.state,
                   SUM(ISNULL(suta_data.suta_taxable_wages, 0)) AS suta_taxable_wages,
                   SUM(ISNULL(suta_data.suta_Amount_Calculated_On, 0)) AS suta_Amount_Calculated_On,
                   SUM(ISNULL(sit_data.SIT_taxable_wages, 0)) AS sit_taxable_wages,
                   SUM(ISNULL(sit_data.SIT_Amount_Calculated_On, 0)) AS sit_Amount_Calculated_On,
                   SUM(ISNULL(suta_data.suta_tax, 0)) AS suta_tax,
                   SUM(ISNULL(sit_data.SIT_tax, 0)) AS sit_tax,
                   SUM(ISNULL(wc_data.wc_taxable_wages, 0)) AS wc_taxable_wages,
                   SUM(ISNULL(wc_data.wc_Amount_Calculated_On, 0)) AS wc_Amount_Calculated_On,
                   SUM(ISNULL(wc_data.wc_tax, 0)) AS wc_tax
            FROM #tmp allemps
                LEFT JOIN #suta_data suta_data (NOLOCK)
                    ON allemps.eor_employee_id = suta_data.Eor_Employee_Id
                       AND allemps.Tax_Type_Id = suta_data.tax_type_id
                LEFT JOIN #sit_data sit_data (NOLOCK)
                    ON allemps.eor_employee_id = sit_data.Eor_Employee_Id
                       AND allemps.Tax_Type_Id = sit_data.tax_type_id
                LEFT JOIN #wc_data wc_data (NOLOCK)
                    ON allemps.eor_employee_id = wc_data.Eor_Employee_Id
                       AND allemps.Tax_Type_Id = wc_data.tax_type_id
                LEFT JOIN Zz_tables.Sui_Stats sui (NOLOCK)
                    ON allemps.eor_employee_id = sui.eor_employee_id
                       AND allemps.state = sui.state
            GROUP BY allemps.eor_id,
                     allemps.eor_employee_id,
                     allemps.ssn,
                     allemps.state,
                     allemps.mastertax_eor
        ) rec601
        WHERE (ISNULL(suta_taxable_wages, 0) + ISNULL(sit_Amount_Calculated_On, 0) + ISNULL(sit_tax, 0)
               + ISNULL(wc_taxable_wages, 0) + ISNULL(wc_tax, 0)
              ) > 0
        ORDER BY state,
                 ssn;
    END;
    ELSE IF @Which_Quarter = 4
    BEGIN
        INSERT INTO Zz_tables.Sui_Wages
        (
            eor_id,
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
            qtr_4_wc_tax
        )
        SELECT -- DISTINCT
            eor_id,
            mastertax_eor,
            Eor_Employee_Id AS Eor_Employee_Id,
            state,
            @Pay_Year AS pay_year,
            ssn,
            suta_taxable_wages,
            suta_Amount_Calculated_On,
            suta_tax,
            sit_taxable_wages,
            sit_Amount_Calculated_On,
            sit_tax,
            wc_taxable_wages,
            wc_Amount_Calculated_On,
            wc_tax
        FROM
        (
            SELECT allemps.eor_id,
                   allemps.mastertax_eor,
                   allemps.eor_employee_id AS Eor_Employee_Id,
                   allemps.ssn,
                   allemps.state,
                   SUM(ISNULL(suta_data.suta_taxable_wages, 0)) AS suta_taxable_wages,
                   SUM(ISNULL(suta_data.suta_Amount_Calculated_On, 0)) AS suta_Amount_Calculated_On,
                   SUM(ISNULL(sit_data.SIT_taxable_wages, 0)) AS sit_taxable_wages,
                   SUM(ISNULL(sit_data.SIT_Amount_Calculated_On, 0)) AS sit_Amount_Calculated_On,
                   SUM(ISNULL(suta_data.suta_tax, 0)) AS suta_tax,
                   SUM(ISNULL(sit_data.SIT_tax, 0)) AS sit_tax,
                   SUM(ISNULL(wc_data.wc_taxable_wages, 0)) AS wc_taxable_wages,
                   SUM(ISNULL(wc_data.wc_Amount_Calculated_On, 0)) AS wc_Amount_Calculated_On,
                   SUM(ISNULL(wc_data.wc_tax, 0)) AS wc_tax
            FROM #tmp allemps
                LEFT JOIN #suta_data suta_data (NOLOCK)
                    ON allemps.eor_employee_id = suta_data.Eor_Employee_Id
                       AND allemps.Tax_Type_Id = suta_data.tax_type_id
                LEFT JOIN #sit_data sit_data (NOLOCK)
                    ON allemps.eor_employee_id = sit_data.Eor_Employee_Id
                       AND allemps.Tax_Type_Id = sit_data.tax_type_id
                LEFT JOIN #wc_data wc_data (NOLOCK)
                    ON allemps.eor_employee_id = wc_data.Eor_Employee_Id
                       AND allemps.Tax_Type_Id = wc_data.tax_type_id
                LEFT JOIN Zz_tables.Sui_Stats sui (NOLOCK)
                    ON allemps.eor_employee_id = sui.eor_employee_id
                       AND allemps.state = sui.state
            GROUP BY allemps.eor_id,
                     allemps.eor_employee_id,
                     allemps.ssn,
                     allemps.state,
                     allemps.mastertax_eor
        ) rec601
        WHERE (ISNULL(suta_taxable_wages, 0) + ISNULL(sit_Amount_Calculated_On, 0) + ISNULL(sit_tax, 0)
               + ISNULL(wc_taxable_wages, 0) + ISNULL(wc_tax, 0)
              ) > 0
        ORDER BY state,
                 ssn;
    END;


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
END;
GO
