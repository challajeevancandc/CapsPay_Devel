CREATE PROCEDURE Capspay.rp_forecast_report
AS
BEGIN
   
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	-- Temp table for exporting
	    CREATE TABLE #TempForecastReport (
        Invoice_ID VARCHAR(255),
        Client_Name VARCHAR(255),
        Client_Number VARCHAR(50),
        Producer_Name VARCHAR(255),
        Producer_Number VARCHAR(50),
        Production_Co_Name VARCHAR(255),
        Production_Co_Number VARCHAR(50),
        Title VARCHAR(255),
        Project_Number VARCHAR(50),
        Profile_Class VARCHAR(100),
        Batch_Number VARCHAR(50),
        Invoice_Number VARCHAR(50),
        Invoice_Type VARCHAR(50),
        Residuals DECIMAL(18,2),
        Payroll_Company VARCHAR(255),
        Invoice_Added DATETIME,
        Current_Status VARCHAR(50),
        Post_Date DATETIME,
        Invoice_Date DATETIME,
        Payment_Terms VARCHAR(50),
        ER_StateTax DECIMAL(18,2),
        ER_FederalTax DECIMAL(18,2),
        PHW DECIMAL(18,2),
        WCI DECIMAL(18,2),
        Handling DECIMAL(18,2),
        Other DECIMAL(18,2),
        Gross DECIMAL(18,2),
        Reimburesments DECIMAL(18,2),
        Invoicetotals DECIMAL(18,2),
		Gross1 DECIMAL(18,2),
        Reimburesments1 DECIMAL(18,2),
        EE_StateTax DECIMAL(18,2),
        City_County DECIMAL(18,2),
        EE_FederalTax DECIMAL(18,2),
        Garnishments DECIMAL(18,2),
        Work_Dues DECIMAL(18,2),
        Others DECIMAL(18,2),
        ER DECIMAL(18,2),
        Total_Net_LiveCkhs DECIMAL(18,2),
        Total_Net_DirDep DECIMAL(18,2),
        GrandTotalNet DECIMAL(18,2)
    )


    -- Declare table variables
    DECLARE @BatchesInfo TABLE (
        EOR VARCHAR(50),
        Client_Name VARCHAR(255),
        Client_Id INT,
        Producer_Name VARCHAR(255),
        Producer_Number VARCHAR(50),
        Production_Company_Name VARCHAR(255),
        cc_prodco VARCHAR(50),
        Proj_Name VARCHAR(255),
        Project_Id INT,
        ProfileClass VARCHAR(255),
        BatchNumber INT,
        Invoice_Group_Id INT,
        Invoice_Num VARCHAR(50),
		InvoiceCreatedDate DATETIME,
        Invoice_Type VARCHAR(50),
        BatchCreatedDate DATETIME,
        Batch_Status VARCHAR(50),
        Posted_Date DATETIME,
        PaymentTerm VARCHAR(50),
        ER_StateTax DECIMAL(18, 2),
        ER_FederalTax DECIMAL(18, 2),
        PH_W DECIMAL(18, 2),
        WCI_Handling DECIMAL(18, 2),
        Other DECIMAL(18, 2),
        Earnings DECIMAL(18, 2),
        NumberofTimecards INT,
        Invoicetotal DECIMAL(18, 2),
        EE_StateTax DECIMAL(18, 2),
        EE_FederalTax DECIMAL(18, 2),
        Garnishments DECIMAL(18, 2),
        Work_Dues DECIMAL(18, 2),
        Other_EE_deductions DECIMAL(18, 2),
        Total_Net_LiveCks INT,
        Total_Net_DirDep INT,
        GrandTotalNet DECIMAL(18, 2)
    );

    DECLARE @CheckandDD TABLE (
        Invoice_Group_Id INT,
        C_Count INT,
        D_Count INT,
        GrandTotalNet DECIMAL(18, 2)
    );

    DECLARE @DataExceptTaxes TABLE (
        EOR VARCHAR(50),
        Client_Name VARCHAR(255),
        Client_Id INT,
        Producer_Name VARCHAR(255),
        Producer_Number VARCHAR(50),
        Production_Company_Name VARCHAR(255),
        cc_prodco VARCHAR(50),
        Proj_Name VARCHAR(255),
        Project_Id INT,
        ProfileClass VARCHAR(255),
        BatchNumber INT,
        Invoice_Group_Id INT,
        Invoice_Num VARCHAR(50),
		Invoice_Added DATETIME,
        Invoice_Type VARCHAR(50),
        BatchCreatedDate DATETIME,
        Batch_Status VARCHAR(50),
        Posted_Date DATETIME,
        PaymentTerm VARCHAR(50),
        ER_StateTax DECIMAL(18, 2),
        ER_FederalTax DECIMAL(18, 2),
        PH_W DECIMAL(18, 2),
        WCI_Handling DECIMAL(18, 2),
        Other DECIMAL(18, 2),
        Earnings DECIMAL(18, 2),
        NumberofTimecards INT,
        Invoicetotal DECIMAL(18, 2),
        EE_StateTax DECIMAL(18, 2),
        EE_FederalTax DECIMAL(18, 2),
        Garnishments DECIMAL(18, 2),
        Work_Dues DECIMAL(18, 2),
        Other_EE_deductions DECIMAL(18, 2),
        Total_Net_LiveCks INT,
        Total_Net_DirDep INT,
        GrandTotalNet DECIMAL(18, 2)
    );

    DECLARE @ERFED TABLE (
        Batch_Id INT,
        ER_FederalTax DECIMAL(18, 2)
    );

    DECLARE @ERSTATE TABLE (
        Batch_Id INT,
        ER_StateTax DECIMAL(18, 2)
    );

    DECLARE @EEFED TABLE (
        Batch_Id INT,
        EE_FederalTax DECIMAL(18, 2)
    );

    DECLARE @EEState TABLE (
        Batch_Id INT,
        EE_StateTax DECIMAL(18, 2)
    );

	DECLARE @CityCounty TABLE (
        Batch_Id INT,
        EE_StateTax DECIMAL(18, 2)
    );

    DECLARE @HFees TABLE (
        Batch_Id INT,
        HFees DECIMAL(18, 2)
    );

    DECLARE @PHW TABLE (
        Batch_Id INT,
        PHW DECIMAL(18, 2)
    );

    DECLARE @WCFees TABLE (
        Batch_Id INT,
        WCFees DECIMAL(18, 2)
    );

    DECLARE @OtherFees TABLE (
        Batch_Id INT,
        OtherFees DECIMAL(18, 2)
    );

    DECLARE @Garn TABLE (
        Batch_Id INT,
        GarnFees DECIMAL(18, 2)
    );

    DECLARE @Deds TABLE (
        Batch_Id INT,
        Deds DECIMAL(18, 2)
    );

    DECLARE @Gross TABLE (
        Batch_Id INT,
        Gross DECIMAL(18, 2)
    );

    DECLARE @Reimb TABLE (
        Batch_Id INT,
        Gross DECIMAL(18, 2)
    );

    -- Insert data into BatchesInfo table variable
    INSERT INTO @BatchesInfo (
        EOR, Client_Name, Client_Id, Producer_Name, Producer_Number, Production_Company_Name, cc_prodco,
        Proj_Name, Project_Id, ProfileClass, BatchNumber, Invoice_Group_Id, Invoice_Num,InvoiceCreatedDate ,Invoice_Type,
        BatchCreatedDate, Batch_Status, Posted_Date, PaymentTerm, ER_StateTax, ER_FederalTax, PH_W,
        WCI_Handling, Other, Earnings, NumberofTimecards, Invoicetotal, EE_StateTax, EE_FederalTax,
        Garnishments, Work_Dues, Other_EE_deductions, Total_Net_LiveCks, Total_Net_DirDep, GrandTotalNet
    )
    SELECT 
        DISTINCT
        CASE
            WHEN ee.Eor_Id = 1 THEN 'CAPS'
            WHEN ee.Eor_Id = 3 THEN 'PAI'
        END AS EOR,
        cli.Client_Name,
        cli.Client_Id,
        aath.Producer_Name,
        aath.Producer_Number,
        aath.Production_Company_Name,
        aath.cc_prodco,
        proj.Proj_Name,
        ba.Project_Id,
        pl.Description AS ProfileClass,
        tch.Batch_Id AS BatchNumber,
        ig.Invoice_Group_Id,
        i.Invoice_Num,
		i.Created_On AS InvoiceCreatedDate,
        ba.Batch_Type AS Invoice_Type,
        ba.Created_On AS BatchCreatedDate,
        ba.Batch_Status,
        IG.Check_Print_Date AS Posted_Date,
        i.credit_terms AS PaymentTerm,
        NULL AS ER_StateTax,
        NULL AS ER_FederalTax,
        NULL AS PH_W,
        NULL AS WCI_Handling,
        NULL AS Other,
        NULL AS Earnings,
        COUNT(DISTINCT tch.Timecard_Header_Id) AS NumberofTimecards,
        IG.Invoice_Amount AS Invoicetotal,
        NULL AS EE_StateTax,
        NULL AS EE_FederalTax,
        NULL AS Garnishments,
        NULL AS Work_Dues,
        NULL AS Other_EE_deductions,
        NULL AS Total_Net_LiveCks,
        NULL AS Total_Net_DirDep,
        NULL AS GrandTotalNet
    FROM CapsPay.Tc_Timecard_Header tch (NOLOCK)
    JOIN CapsPay.Pa_Batch ba (NOLOCK)
        ON ba.Batch_Id = tch.Batch_Id
           AND ba.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee ee (NOLOCK)
        ON tch.Eor_Employee_Id = ee.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master eem (NOLOCK)
        ON ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
           AND eem.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Pay_Sheet ps (NOLOCK)
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
           AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Pr_Invoice_Group IG
        ON IG.Invoice_Group_Id = ps.Invoice_Group_Id
           AND IG.Is_Deleted = 0
    INNER JOIN CapsPay.Pr_Invoice i 
        ON i.Invoice_Group_Id = IG.Invoice_Group_Id
        AND i.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj (NOLOCK)
        ON ba.Project_Id = proj.Project_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cli (NOLOCK)
        ON proj.Client_Id = cli.Client_Id
           AND cli.Is_Deleted = 0
    JOIN CapsPay.Ax_Product_Line pl 
        ON pl.Product_Line_Id = ISNULL(proj.Product_Line_Id, cli.Product_Line_Id)
        AND pl.Is_Deleted = 0
    LEFT JOIN CapsPay.Aa_Tca_Hierarchy aath 
        ON aath.cc_prodco = cli.CC_ProdCo
        AND aath.Is_Deleted = 0
    WHERE ig.Is_Sent_To_Accounting = 0
    AND cli.Client_Id NOT IN (8289) -- TEST COMMERCIALS
    GROUP BY 
        tch.Batch_Id,
        ba.Created_On,
        ba.Batch_Status,
        cli.Client_Id,
        cli.Client_Name,
        ba.Project_Id,
        proj.Proj_Name,
        IG.Invoice_Group_Id,
        IG.Invoice_Amount,
        ee.Eor_Id,
        pl.Description,
        i.Invoice_Num,
		i.Created_On, 
        ba.Batch_Type,
        IG.Check_Print_Date,
        i.credit_terms,
        aath.Producer_Name,
        aath.Producer_Number,
        aath.Production_Company_Name,
        aath.cc_prodco;

    -- Insert data into CheckandDD table variable
    INSERT INTO @CheckandDD (Invoice_Group_Id, C_Count, D_Count, GrandTotalNet)
    SELECT 
        Invoice_Group_Id,
        SUM(ISNULL([C], 0)) AS C_Count,
        SUM(ISNULL([D], 0)) AS D_Count,
        SUM(GrandTotalNet) AS GrandTotalNet
    FROM
    (
        SELECT 
            ig.Invoice_Group_Id,
            py.Payment_Type,
            SUM(ps.Net_Amount) AS GrandTotalNet,
            COUNT(*) AS ChecksvsDD
        FROM CapsPay.Ps_Pay_Sheet ps
        INNER JOIN CapsPay.Ps_Payment py 
            ON py.Pay_Sheet_Id = ps.Pay_Sheet_Id
                AND ps.Is_Deleted = 0
                AND py.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig 
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                AND ig.Is_Deleted = 0 
        WHERE ig.Is_Sent_To_Accounting = 0
        GROUP BY py.Payment_Type, ig.Invoice_Group_Id
    ) AS SourceTable
    PIVOT
    (
        SUM(ChecksvsDD)
        FOR Payment_Type IN ([C], [D])
    ) AS PivotTable
    GROUP BY Invoice_Group_Id;

    -- Insert data into DataExceptTaxes table variable
    INSERT INTO @DataExceptTaxes (
        EOR, Client_Name, Client_Id, Producer_Name, Producer_Number, Production_Company_Name, cc_prodco,
        Proj_Name, Project_Id, ProfileClass, BatchNumber, Invoice_Group_Id, Invoice_Num,Invoice_Added, Invoice_Type,
        BatchCreatedDate, Batch_Status, Posted_Date, PaymentTerm, ER_StateTax, ER_FederalTax, PH_W,
        WCI_Handling, Other, Earnings, NumberofTimecards, Invoicetotal, EE_StateTax, EE_FederalTax,
        Garnishments, Work_Dues, Other_EE_deductions, Total_Net_LiveCks, Total_Net_DirDep, GrandTotalNet
    )
    SELECT DISTINCT 
        B.EOR,
        B.Client_Name,
        B.Client_Id,
        B.Producer_Name,
        B.Producer_Number,
        B.Production_Company_Name,
        B.cc_prodco,
        B.Proj_Name,
        B.Project_Id,
        B.ProfileClass,
        B.BatchNumber,
        B.Invoice_Group_Id,
        B.Invoice_Num,
		B.InvoiceCreatedDate AS Invoice_Added,
        B.Invoice_Type,
        B.BatchCreatedDate,
        B.Batch_Status,
        B.Posted_Date,
        B.PaymentTerm,
        B.ER_StateTax,
        B.ER_FederalTax,
        B.PH_W,
        B.WCI_Handling,
        B.Other,
        B.Earnings,
        B.NumberofTimecards,
        B.Invoicetotal,
        B.EE_StateTax,
        B.EE_FederalTax,
        B.Garnishments,
        B.Work_Dues,
        B.Other_EE_deductions,
        CDD.C_Count AS Total_Net_LiveCks,
        CDD.D_Count AS Total_Net_DirDep,
        CDD.GrandTotalNet AS GrandTotalNet
    FROM @BatchesInfo B
    LEFT JOIN @CheckandDD CDD ON b.Invoice_Group_Id = CDD.Invoice_Group_Id;

    -- Insert data into ERFED table variable (ER Federal)
    INSERT INTO @ERFED (Batch_Id, ER_FederalTax)
    SELECT  
        tch.Batch_Id,
        SUM(ISNULL(tax.Amount, 0)) AS ER_FederalTax
    FROM capspay.Tc_Timecard_Billing_Tax tax (NOLOCK)
    JOIN capspay.pr_tax_type tt (NOLOCK) 
        ON tax.tax_type_id = tt.tax_type_id
        AND tax.is_deleted = 0
        AND tt.Is_Deleted = 0
    JOIN capspay.tc_timecard_header tch (NOLOCK) 
        ON tax.timecard_header_id = tch.timecard_header_id
        AND tch.is_deleted = 0
        AND tax.is_deleted = 0
    JOIN @DataExceptTaxes DET 
        ON DET.BatchNumber = tch.Batch_Id
        AND tch.Is_Deleted = 0
    WHERE (tt.tax_type LIKE '%FUTA%' OR tt.tax_type LIKE '%FICA%' OR tt.tax_type LIKE '%MEDI%')
    AND tt.Is_Employer = 1
    AND tt.Is_Fed = 1
    GROUP BY tch.Batch_Id;

    -- Insert data into ERSTATE table variable (ER STATE)
    INSERT INTO @ERSTATE (Batch_Id, ER_StateTax)
    SELECT  
        tch.Batch_Id,
        SUM(ISNULL(tax.Amount, 0)) AS ER_StateTax
    FROM capspay.Tc_Timecard_Billing_Tax tax (NOLOCK)
    JOIN capspay.pr_tax_type tt (NOLOCK) 
        ON tax.tax_type_id = tt.tax_type_id
        AND tax.is_deleted = 0
        AND tt.Is_Deleted = 0
    JOIN capspay.tc_timecard_header tch (NOLOCK) 
        ON tax.timecard_header_id = tch.timecard_header_id
        AND tch.is_deleted = 0
        AND tax.is_deleted = 0
    JOIN @DataExceptTaxes DET 
        ON DET.BatchNumber = tch.Batch_Id
        AND tch.Is_Deleted = 0
    WHERE (tt.tax_type LIKE '%SUTA%' OR tt.tax_type LIKE '%SDI%' OR tt.tax_type LIKE '%FLI%' OR tt.tax_type LIKE '%TDI%' OR tt.tax_type LIKE '%CNTY%')
    AND tt.Is_Employer = 1
    AND tt.Is_State = 1
    GROUP BY tch.Batch_Id;

    -- Insert data into EEFED table variable (EE Federal)
    INSERT INTO @EEFED (Batch_Id, EE_FederalTax)
    SELECT  
        tch.Batch_Id,
        SUM(ISNULL(tax.Amount, 0)) AS EE_FederalTax
    FROM capspay.ps_eor_tax tax (NOLOCK)
    JOIN capspay.pr_tax_type tt (NOLOCK) 
        ON tax.tax_type_id = tt.tax_type_id
        AND tax.is_deleted = 0
        AND tt.Is_Deleted = 0
    JOIN capspay.tc_timecard_header tch (NOLOCK) 
        ON tax.timecard_header_id = tch.timecard_header_id
        AND tch.is_deleted = 0
        AND tax.is_deleted = 0
    JOIN @DataExceptTaxes DET 
        ON DET.BatchNumber = tch.Batch_Id
        AND tch.Is_Deleted = 0
    WHERE (tt.tax_type LIKE '%FIT%' OR tt.tax_type LIKE '%FICA%' OR tt.tax_type LIKE '%MEDI%')
    AND tt.Is_Employer = 0
    AND tt.Is_Fed = 1
    GROUP BY tch.Batch_Id;

    -- Insert data into EEState table variable (EE State)
    INSERT INTO @EEState (Batch_Id, EE_StateTax)
    SELECT  
        tch.Batch_Id,
        SUM(ISNULL(tax.Amount, 0)) AS EE_StateTax
    FROM capspay.ps_eor_tax tax (NOLOCK)
    JOIN capspay.pr_tax_type tt (NOLOCK) 
        ON tax.tax_type_id = tt.tax_type_id
        AND tax.is_deleted = 0
        AND tt.Is_Deleted = 0
    JOIN capspay.tc_timecard_header tch (NOLOCK) 
        ON tax.timecard_header_id = tch.timecard_header_id
        AND tch.is_deleted = 0
        AND tax.is_deleted = 0
    JOIN @DataExceptTaxes DET 
        ON DET.BatchNumber = tch.Batch_Id
        AND tch.Is_Deleted = 0
    WHERE (tt.tax_type LIKE '%SIT%' OR tt.tax_type LIKE '%SUI%' OR tt.tax_type LIKE '%SDI%')
    AND tt.Is_Employer = 0
    AND tt.Is_State = 1
    GROUP BY tch.Batch_Id;

	-- CityCounty
	INSERT INTO @CityCounty (Batch_Id, EE_StateTax)
	SELECT  tch.Batch_Id ,
			SUM(ISNULL(tax.Amount,0)) AS  EE_StateTax
	FROM capspay.ps_eor_tax tax(NOLOCK)
	JOIN capspay.pr_tax_type tt(NOLOCK) ON tax.tax_type_id = tt.tax_type_id
							AND tax.is_deleted = 0
							AND tt.Is_Deleted = 0
	JOIN capspay.tc_timecard_header tch(NOLOCK) ON tax.timecard_header_id = tch.timecard_header_id
							AND tch.is_deleted = 0
							AND tax.is_deleted = 0
	JOIN @DataExceptTaxes DET ON DET.BatchNumber = tch.Batch_Id
							AND tch.Is_Deleted = 0
	WHERE   Is_Local = 1
			AND tt.Is_State = 0
			AND tt.Is_Fed = 0
	--AND  tch.Batch_Id = 1774968
			AND tt.Is_Employer= 0
	GROUP BY tch.Batch_Id ;


    -- Insert data into HFees table variable
    INSERT INTO @HFees (Batch_Id, HFees)
    SELECT  
        tch.Batch_Id,
        SUM(ISNULL(tax.Amount, 0)) AS HFees
    FROM capspay.Tc_Timecard_Billing_Fee tax (NOLOCK)
    JOIN capspay.tc_timecard_header tch (NOLOCK) 
        ON tax.timecard_header_id = tch.timecard_header_id
        AND tch.is_deleted = 0
        AND tax.is_deleted = 0
    JOIN @DataExceptTaxes DET 
        ON DET.BatchNumber = tch.Batch_Id
        AND tch.Is_Deleted = 0
    GROUP BY tch.Batch_Id;

    -- Insert data into PHW table variable
    INSERT INTO @PHW (Batch_Id, PHW)
    SELECT  
        tch.Batch_Id,
        SUM(ISNULL(tax.Fringe_Amount, 0)) AS PHW
    FROM capspay.Tc_Fringe tax (NOLOCK)
    JOIN capspay.tc_timecard_header tch (NOLOCK) 
        ON tax.timecard_header_id = tch.timecard_header_id
        AND tch.is_deleted = 0
        AND tax.is_deleted = 0
    JOIN @DataExceptTaxes DET 
        ON DET.BatchNumber = tch.Batch_Id
        AND tch.Is_Deleted = 0
    GROUP BY tch.Batch_Id;

    -- Insert data into WCFees table variable
    INSERT INTO @WCFees (Batch_Id, WCFees)
    SELECT  
        tch.Batch_Id,
        SUM(ISNULL(tax.Amount, 0)) AS WCFees
    FROM capspay.[Tc_Timecard_Billing_Workers_Comp] tax (NOLOCK)
    JOIN capspay.tc_timecard_header tch (NOLOCK) 
        ON tax.timecard_header_id = tch.timecard_header_id
        AND tch.is_deleted = 0
        AND tax.is_deleted = 0
    JOIN @DataExceptTaxes DET 
        ON DET.BatchNumber = tch.Batch_Id
        AND tch.Is_Deleted = 0
    GROUP BY tch.Batch_Id;

	-------------------------------
    -- Insert data into OtherFees table variable
	-- OtherFees
	;WITH OTHERFEES AS
	(
	SELECT  DISTINCT tch.Batch_Id ,
			SUM(ISNULL(tax.Other_Pay_Total_Gross,0)) AS OtherFees

	FROM capspay.Tc_Other_Pay tax (NOLOCK)

	JOIN capspay.tc_timecard_header tch(NOLOCK) ON tax.timecard_header_id = tch.timecard_header_id
							AND tch.is_deleted = 0
							AND tax.is_deleted = 0
	JOIN @DataExceptTaxes DET ON DET.BatchNumber = tch.Batch_Id
							AND tch.Is_Deleted = 0
	GROUP BY tch.Batch_Id
	UNION
	SELECT DISTINCT batchfee.Batch_Id ,
					SUM(CASE
						WHEN NOT(ISNULL(OHType.overhead_type, 'OTHER') IN ('FICA', 'MED', 'FUI', 'SUI',
																			'WC', 'PW', 'VAC', 'HAND')) THEN
							ISNULL(batchfee.amount, 0)
						ELSE
							0
						END) AS OtherFees
	FROM       @DataExceptTaxes batch
	INNER JOIN Capspay.Pa_Batch_Billing batchfee ON batch.BatchNumber = batchfee.batch_id
													AND batchfee.is_deleted = 0
	INNER JOIN Capspay.Cf_Fee_Type feeType ON batchfee.fee_type_id = feeType.fee_type_id
	INNER JOIN Capspay.Cc_Overhead_Type OHType ON feeType.overhead_type_id = OHType.overhead_type_id
	GROUP BY batchfee.Batch_Id 
	UNION
	SELECT DISTINCT tch.Batch_Id ,
					SUM(CASE
						WHEN NOT(ISNULL(OHType.overhead_type, 'OTHER') IN ('FICA', 'MED', 'FUI', 'SUI',
																			'WC', 'PW', 'VAC', 'HAND')) THEN
							ISNULL(tax.amount, 0)
						ELSE
							0
						END) AS OtherFees
	FROM       @DataExceptTaxes batch
	INNER JOIN CapsPay.Tc_Timecard_Header tch ON batch.BatchNumber = tch.Batch_Id
												AND tch.Is_Deleted = 0
	INNER JOIN CapsPay.Tc_Timecard_Billing_fee tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
													AND tax.Is_Deleted = 0
	INNER JOIN Capspay.Cf_Fee_Type feeType ON tax.fee_type_id = feeType.fee_type_id
	INNER JOIN Capspay.Cc_Overhead_Type OHType ON feeType.overhead_type_id = OHType.overhead_type_id
	GROUP BY tch.Batch_Id 
	UNION 
	SELECT DISTINCT tch.Batch_Id ,
						 SUM(CASE
						   WHEN NOT (ISNULL(taxType.overhead_type, 'OTHER') IN ('FICA', 'MED', 'FUI', 'SUI')) THEN
							 ISNULL(tax.amount, 0)
						   ELSE
							 0
						 END) OtherFees
	FROM       @DataExceptTaxes batch
	INNER JOIN CapsPay.Tc_Timecard_Header tch ON batch.BatchNumber = tch.Batch_Id
												AND tch.Is_Deleted = 0
	INNER JOIN CapsPay.Tc_Timecard_Billing_tax tax ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
													AND tax.Is_Deleted = 0
	INNER JOIN Capspay.Pr_Tax_Type taxType ON tax.tax_type_id = taxType.tax_type_id
	--WHERE tch.batch_id = 1776891
	GROUP BY tch.Batch_Id 
	UNION
	SELECT DISTINCT batchfee.Batch_Id ,
					SUM(CASE
						WHEN ISNULL(OHType.overhead_type, 'OTHER') = 'SUI' THEN  ISNULL(batchfee.amount, 0)
						ELSE
							0
						END) AS OtherFees
	FROM       @DataExceptTaxes batch
	INNER JOIN Capspay.Pa_Batch_Billing batchfee ON batch.BatchNumber = batchfee.batch_id
													AND batchfee.is_deleted = 0
	INNER JOIN Capspay.Cf_Fee_Type feeType ON batchfee.fee_type_id = feeType.fee_type_id
	INNER JOIN Capspay.Cc_Overhead_Type OHType ON feeType.overhead_type_id = OHType.overhead_type_id
	GROUP BY batchfee.Batch_Id 
	)
	INSERT INTO @OtherFees (Batch_Id, OtherFees)
    SELECT  
        Batch_Id,
        SUM(ISNULL(OtherFees, 0)) AS OtherFees
	FROM OtherFees
	GROUP BY Batch_Id 



	----------------------------------------------
    -- Insert data into Garn table variable
    INSERT INTO @Garn (Batch_Id, GarnFees)
    SELECT  
        tch.Batch_Id,
        SUM(ISNULL(Pd.amount, 0)) AS GarnFees
    FROM @DataExceptTaxes DET 
    INNER JOIN capspay.tc_timecard_header tch 
        ON DET.BatchNumber = tch.Batch_Id
        AND tch.Is_Deleted = 0
    INNER JOIN Capspay.Ps_Pay_Sheet ps 
        ON tch.pay_sheet_id = Ps.pay_sheet_id
        AND Ps.is_deleted = 0
    INNER JOIN Capspay.Ps_Deduction pd 
        ON Ps.pay_sheet_id = Pd.pay_sheet_id
        AND Pd.is_deleted = 0
    INNER JOIN Capspay.Eo_Eor_Employee_Garnishment eo_garn 
        ON Pd.eor_employee_garnishment_id = Eo_garn.eor_employee_garnishment_id 
        AND eo_garn.Is_Deleted = 0 
    GROUP BY tch.Batch_Id;

    -- Insert data into Deds table variable
    INSERT INTO @Deds (Batch_Id, Deds)
    SELECT  
        tch.Batch_Id,
        SUM(ISNULL(tax.Amount, 0)) AS Deds
    FROM capspay.Tc_Timecard_Deduction tax (NOLOCK)
    JOIN capspay.tc_timecard_header tch (NOLOCK) 
        ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
        AND tch.is_deleted = 0
        AND tax.is_deleted = 0
    JOIN @DataExceptTaxes DET 
        ON DET.BatchNumber = tch.Batch_Id
        AND tch.Is_Deleted = 0
    GROUP BY tch.Batch_Id;

    -- Insert data into Gross table variable
    INSERT INTO @Gross (Batch_Id, Gross)
    SELECT  
        tch.Batch_Id,
        SUM(ISNULL(ROUND(tax.G_Gross, 2), 0)) AS Gross
    FROM capspay.Tc_Timecard_Gross tax (NOLOCK)
    JOIN capspay.tc_timecard_header tch (NOLOCK) 
        ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
        AND tch.is_deleted = 0
        AND tax.is_deleted = 0
    JOIN @DataExceptTaxes DET 
        ON DET.BatchNumber = tch.Batch_Id
        AND tch.Is_Deleted = 0
    GROUP BY tch.Batch_Id;

    -- Insert data into Reimb table variable
    INSERT INTO @Reimb (Batch_Id, Gross)
    SELECT  
        tch.Batch_Id,
        SUM(ISNULL(ROUND(tax.G_Gross, 2), 0)) AS Gross
    FROM capspay.Tc_Timecard_Gross tax (NOLOCK)
    JOIN capspay.tc_timecard_header tch (NOLOCK) 
        ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
        AND tch.is_deleted = 0
        AND tax.is_deleted = 0
    JOIN @DataExceptTaxes DET 
        ON DET.BatchNumber = tch.Batch_Id
        AND tch.Is_Deleted = 0
    JOIN capspay.Pr_Pay_Type pt (NOLOCK) 
        ON tax.Pay_Type_Id = pt.Pay_Type_Id
    WHERE pt.Status = 'A'
    AND pt.Description LIKE '%REIMBURSEMENT%'
    GROUP BY tch.Batch_Id;

    -- Final result set
    SELECT DET.Invoice_Group_Id AS Invoice_ID,
	   DET.Client_Name,
       DET.Client_Id AS Client_Number,
	   DET.Producer_Name,
	   DET.Producer_Number,
	   DET.Production_Company_Name AS Production_Co_Name,
	   DET.cc_prodco AS Production_Co_Number,
	   DET.Proj_Name AS Title,
       DET.Project_Id AS Project_Number,
       DET.ProfileClass AS Profile_Class,
       DET.BatchNumber AS Batch_Number,
       DET.Invoice_Num AS Invoice_Number,
       DET.Invoice_Type AS Invoice_Type,
	   NULL AS Residuals,
	   DET.EOR AS Payroll_Company,
	   DET.Invoice_Added,
	   DET.Batch_Status AS Current_Status,
	   DET.Posted_Date AS Post_Date,
	   DET.BatchCreatedDate Invoice_Date,
       DET.PaymentTerm AS Payment_Terms,
	   ISNULL(ERS.ER_StateTax,0) AS ER_StateTax,
	   ISNULL(ERF.ER_FederalTax,0) AS ER_FederalTax, 
	   ISNULL(PHW.PHW,0) AS PHW,
       ISNULL(WC.WCFees,0) AS WCI,
       ISNULL(HFees.HFees,0) AS Handling,
	   ISNULL(OTF.OtherFees,0) AS Other,
	   ISNULL(GRS.Gross,0) AS Gross,
	   ISNULL(Rei.Gross,0) AS Reimburesments,
	   ISNULL(DET.Invoicetotal,0) AS Invoicetotals,
	   NULL AS Gross1,
	   NULL AS Reimburesments1,
	   ISNULL(EES.EE_StateTax,0) AS EE_StateTax, 
	   ISNULL(CC.EE_StateTax,0) AS City_County,
	   ISNULL(EEF.EE_FederalTax,0) AS EE_FederalTax,
       ISNULL(GARN.GarnFees,0) AS Garnishments,
	   ISNULL(DEDS.Deds,0) AS Work_Dues,
	   NULL AS Others,
	   ISNULL(DET.Invoicetotal,0) - (ISNULL(ERS.ER_StateTax,0)+ISNULL(ERF.ER_FederalTax,0)+ISNULL(PHW.PHW,0)+ISNULL(WC.WCFees,0)+ISNULL(HFees.HFees,0)+ISNULL(GRS.Gross,0)+ISNULL(Rei.Gross,0)) AS [Other ER],
	   DET.Total_Net_LiveCks,
	   DET.Total_Net_DirDep,
	   ISNULL(DET.GrandTotalNet,0) AS GrandTotalNet
    FROM @DataExceptTaxes DET
    LEFT JOIN @ERFED ERF ON ERF.Batch_Id = DET.BatchNumber 
    LEFT JOIN @ERSTATE ERS ON ERS.Batch_Id = DET.BatchNumber
    LEFT JOIN @EEFED EEF ON EEF.Batch_Id = DET.BatchNumber
    LEFT JOIN @EEState EES ON EES.Batch_Id = DET.BatchNumber
    LEFT JOIN @PHW PHW ON PHW.Batch_Id = DET.BatchNumber
    LEFT JOIN @HFees HFees ON HFees.Batch_Id = DET.BatchNumber
    LEFT JOIN @WCFees WC ON WC.Batch_Id = DET.BatchNumber
    LEFT JOIN @OtherFees OTF ON OTF.Batch_Id = DET.BatchNumber
    LEFT JOIN @Garn GARN ON GARN.Batch_Id = DET.BatchNumber
    LEFT JOIN @Deds DEDS ON DEDS.Batch_Id = DET.BatchNumber
    LEFT JOIN @Gross GRS ON GRS.Batch_Id = DET.BatchNumber 
    LEFT JOIN @Reimb Rei ON Rei.Batch_Id = DET.BatchNumber
	LEFT JOIN @CityCounty CC ON cc.Batch_Id = DET.BatchNumber;

END;


