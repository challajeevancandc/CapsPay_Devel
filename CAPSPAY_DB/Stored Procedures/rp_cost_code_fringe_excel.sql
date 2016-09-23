SET QUOTED_IDENTIFIER OFF;
GO
SET ANSI_NULLS ON;
GO



CREATE  PROCEDURE [CapsPay].[rp_cost_code_fringe_excel]
    @pOffice VARCHAR(50),
    @pClient_from VARCHAR(50),
    @pClient_to VARCHAR(50),
    @pProject_from VARCHAR(50),
    @pProject_to VARCHAR(50),
    @pInvoiceGroup_from VARCHAR(50),
    @pInvoiceGroup_to VARCHAR(50),
    @pInvoice_from VARCHAR(50),
    @pInvoice_to VARCHAR(50),
    @pBatch_from VARCHAR(50),
    @pBatch_to VARCHAR(50),
    @pWorkState VARCHAR(50),
    @pResState VARCHAR(50),
    @pInvoiceDate_from VARCHAR(50),
    @pInvoiceDate_to VARCHAR(50),
    @pWorkDate_from VARCHAR(50),
    @pWorkDate_to VARCHAR(50),
    @pAggregateBy VARCHAR(50),
    @pPrintParams VARCHAR(1),
    @pRadioButton VARCHAR(1),	-- suppress subtotals    
    @peor VARCHAR(50),
    @pUserId VARCHAR(50)
AS
    sproc:
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
-- This procedure was converted on Wed Feb 18 17:03:03 2015 using Ispirer SQLWays 6.0 Build 2631 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).
 
-- --------------------------------------------------------------------------------
-- Description: Optimized for Excel data output
--
-- Params:     
--
/* 
	
	EXEC CAPSPAY.rp_cost_code_fringe_excel
    NULL, -- pOffice VARCHAR(50),
	'6652', -- pClient_from VARCHAR(50),
	'6652', -- pClient_to VARCHAR(50),
	NULL, -- pProject_from VARCHAR(50),
	NULL, -- pProject_to VARCHAR(50),
	NULL, -- pInvoiceGroup_from VARCHAR(50),
	NULL, -- pInvoiceGroup_to VARCHAR(50),
	NULL, -- pInvoice_from VARCHAR(50),
	NULL, -- pInvoice_to VARCHAR(50),
	NULL, -- pBatch_from VARCHAR(50),
	NULL, -- pBatch_to VARCHAR(50),
	NULL, -- pWorkState VARCHAR(50),
	NULL, -- pResState VARCHAR(50),
	'2014-01-01', -- pInvoiceDate_from VARCHAR(50),
	'2014-01-10', -- pInvoiceDate_to VARCHAR(50),
	NULL, -- pWorkDate_from VARCHAR(50),
	NULL, -- pWorkDate_to VARCHAR(50),
	'Invoice', -- pAggregateBy VARCHAR(50),
	1, -- pPrintParams VARCHAR(1),
	NULL, -- pRadioButton VARCHAR(1),	
	1, -- peor VARCHAR(50),
	6737 -- pUserId VARCHAR(50) 
*/
--
-- History:     3/24/2014 - Manus - Created SP
--					execute the main cost code fringe sp and output resultset for Excel
--
-- --------------------------------------------------------------------------------
        DECLARE @Swgv_Paramstr VARCHAR(8000);
        DECLARE @V_User_Name VARCHAR(8000);
        DECLARE @Swgv_Logo_Path VARCHAR(8000);
        DECLARE @V_Eor_Name VARCHAR(8000);
	   DECLARE @Sql NVARCHAR(MAX);

	   CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@Pclient_From, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

	   CREATE TABLE #tmp_project_id
        (
           project_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_project_id Select '
                 + REPLACE(@pProject_from, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

        IF ISNULL(@peor, '') = ''
            SET @peor = '57';

        IF ISNULL(@pAggregateBy, '') = ''
            SET @pAggregateBy = 'Invoice';

        IF OBJECT_ID('tempdb..#tOutput') IS NOT NULL
            DROP TABLE   #tOutput;
   
        IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
            DROP TABLE   #tResult;

        SET @Swgv_Paramstr = ''; 
        IF @pOffice IS NOT NULL
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Office: ', (SELECT ofc.Process_Center_Name FROM CapsPay.Ax_Office ofc WHERE ofc.Office_Id = @pOffice),
                                        ';    ');  
        IF @pClient_from IS NOT NULL
            BEGIN
                SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                           CONCAT(';', icl.am_customer_num)
                                                                                    FROM   Capspay.Cl_Client icl
                                                                                    JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                    ORDER  BY
                                                                                     CONCAT(';', icl.am_customer_num)
                                                                                    FOR XML PATH ('')), 1, 1, '') AS Client_name), ';   '); 
            END; 
        IF @pProject_from IS NOT NULL
            BEGIN
                SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, (SELECT STUFF((SELECT DISTINCT
                                                                                           CONCAT(';', icl.Job_Number)
                                                                                    FROM   Capspay.Cl_Project icl
                                                                                    JOIN   #tmp_project_id tc ON tc.project_id = icl.Project_Id
                                                                                    ORDER  BY CONCAT(';', icl.Job_Number)
                                                                                    FOR XML PATH ('')), 1, 1, '') AS Project_name), ';    ');  
            END; 
        IF @pInvoiceGroup_from IS NOT NULL
            BEGIN
                SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Invoice Group: ',
                                            @pInvoiceGroup_from);  
                IF @pInvoiceGroup_to IS NOT NULL
                    AND @pInvoiceGroup_to != @pInvoiceGroup_from
                    SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ',
                                                @pInvoiceGroup_to, ';    ');  
                ELSE
                    SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');  
            END; 
        IF @pInvoice_from IS NOT NULL
            BEGIN
                SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Invoice Number: ',
                                            @pInvoice_from); 
                IF @pInvoice_to IS NOT NULL
                    AND @pInvoice_to != @pInvoice_from
                    SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ',
                                                @pInvoice_to, ';    ');  
                ELSE
                    SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');   
            END; 
        IF @pBatch_from IS NOT NULL
            BEGIN
                SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Batch: ',
                                            @pBatch_from);   
                IF @pBatch_to IS NOT NULL
                    AND @pBatch_to != @pBatch_from
                    SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ',
                                                @pBatch_to, ';    ');   
                ELSE
                    SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');   
            END; 
        IF @pWorkState IS NOT NULL
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Work State: ',
                                        @pWorkState, ';    ');   
        IF @pResState IS NOT NULL
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Resident State: ',
                                        @pResState, ';    ');   
        IF @pInvoiceDate_from IS NOT NULL
            BEGIN
                SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Invoice Date: ',
                                            FORMAT(CONVERT(DATE, @pInvoiceDate_from),
                                                   'MM/dd/yyyy'));  
                IF @pInvoiceDate_to IS NOT NULL
                    AND @pInvoiceDate_to != @pInvoiceDate_from
                    SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ',
                                                FORMAT(CONVERT(DATE, @pInvoiceDate_to),
                                                       'MM/dd/yyyy'), ';    ');   
                ELSE
                    SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');   
            END; 
        IF @pWorkDate_from IS NOT NULL
            BEGIN
                SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Work Date: ',
                                            FORMAT(CONVERT(DATE, @pWorkDate_from),
                                                   'MM/dd/yyyy'));   
                IF @pWorkDate_to IS NOT NULL
                    AND @pWorkDate_to != @pWorkDate_from
                    SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ',
                                                FORMAT(CONVERT(DATE, @pWorkDate_to),
                                                       'MM/dd/yyyy'), ';    ');   
                ELSE
                    SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');   
            END; 
        IF @pAggregateBy IS NOT NULL
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Aggregate By: ',
                                        @pAggregateBy, ';    ');   
        SET @V_User_Name = ( SELECT CONCAT(ISNULL(First_Name, ''), ' ',
                                           ISNULL(Last_Name, ''))
                             FROM   CapsPay.Sys_Security_User
                             WHERE  is_deleted = 0
                                    AND Security_User_Id = @pUserId
                           ); 				
        SET @Swgv_Logo_Path = ( SELECT  Logo_Path
                                FROM    CapsPay.Aa_Eor
                                WHERE   is_deleted = 0
                                        AND Eor_Id = @peor
                              ); 				
        SET @V_Eor_Name = ( SELECT  ISNULL(Corp_Name, '')
                            FROM    CapsPay.Aa_Eor
                            WHERE   is_deleted = 0
                                    AND Eor_Id = @peor
                          ); 
   
	
        CREATE TABLE #tResult
            (
              caggregate VARCHAR(100),
              batch_number VARCHAR(255),
              invoice_number VARCHAR(255),
              client_name VARCHAR(100),
              TK1_name VARCHAR(15),
              TK2_name VARCHAR(15),
              TK3_name VARCHAR(15),
              TK4_name VARCHAR(15),
              TK5_name VARCHAR(15),
              TK6_name VARCHAR(15),
              TK7_name VARCHAR(15),
              TK8_name VARCHAR(15),
              TK9_name VARCHAR(15),
              TK10_name VARCHAR(15),
              project_name VARCHAR(50),
              job_number VARCHAR(255),
              invoice_date DATETIME,
--	work_date DATE,
              min_invoice_work_date DATE,
              max_invoice_work_date DATE,
              work_date_first DATETIME,
              work_date_last DATETIME,
              cost_code VARCHAR(100),
              tk1_val VARCHAR(15),
              tk2_val VARCHAR(15),
              tk3_val VARCHAR(15),
              tk4_val VARCHAR(15),
              tk5_val VARCHAR(15),
              tk6_val VARCHAR(15),
              tk7_val VARCHAR(15),
              tk8_val VARCHAR(15),
              tk9_val VARCHAR(15),
              tk10_val VARCHAR(15),
              tk1_val_fringe VARCHAR(20),
              occupation VARCHAR(50),
              union_name VARCHAR(50),
              is_corp SMALLINT,
              ideor_employee BIGINT,
              employee_name VARCHAR(100),
              social_security VARCHAR(15),
              regular_unit DECIMAL(18, 2) DEFAULT 0,
              regular_amount DECIMAL(18, 2) DEFAULT 0,
              overtime_unit DECIMAL(18, 2) DEFAULT 0,
              overtime_amount DECIMAL(18, 2) DEFAULT 0,
              other_unit DECIMAL(18, 2) DEFAULT 0,
              other_amount DECIMAL(18, 2) DEFAULT 0,
              reimbursable_unit DECIMAL(18, 2) DEFAULT 0,
              reimbursable_amount DECIMAL(18, 2) DEFAULT 0,
              fica DECIMAL(18, 2) DEFAULT 0,
              medicare DECIMAL(18, 2) DEFAULT 0,
              fui DECIMAL(18, 2) DEFAULT 0,
              sui DECIMAL(18, 2) DEFAULT 0,
              wc DECIMAL(18, 2) DEFAULT 0,
              other DECIMAL(18, 2) DEFAULT 0,
              phw DECIMAL(18, 2) DEFAULT 0,
              vacation DECIMAL(18, 2) DEFAULT 0,
              vacation_paid DECIMAL(18, 2) DEFAULT 0,
              holiday DECIMAL(18, 2) DEFAULT 0,
              holiday_paid DECIMAL(18, 2) DEFAULT 0,
              other2 DECIMAL(18, 2) DEFAULT 0,
              handling_fee DECIMAL(18, 2) DEFAULT 0,
              TotalWagesHours DECIMAL(18, 2) DEFAULT 0,
              TotalWagesDollars DECIMAL(18, 2) DEFAULT 0,
              TotalWagesHours2 DECIMAL(18, 2) DEFAULT 0,
              TotalWagesDollars2 DECIMAL(18, 2) DEFAULT 0,
              FringeTotal DECIMAL(18, 2) DEFAULT 0,
              FringeTotal2 DECIMAL(18, 2) DEFAULT 0,
              LineTotal DECIMAL(18, 2) DEFAULT 0,
              eff_rate_numerator FLOAT DEFAULT 0,
              eff_rate_denominator FLOAT DEFAULT 0,
              lbilldedu SMALLINT,
              ccattype VARCHAR(50),
              ccatdesc VARCHAR(50),
              cpono VARCHAR(20),
              ccustprdno VARCHAR(50),
              cprddesc VARCHAR(50),
              ccostdesc VARCHAR(50),
              cempyco VARCHAR(50),
              cfedid VARCHAR(20),
              logo_path VARCHAR(200),
              eor_name VARCHAR(50),
              user_name VARCHAR(50),
              process_center_name VARCHAR(50),
              pc_addr_line_1 VARCHAR(50),
              pc_addr_line_2 VARCHAR(50),
              pc_addr_city VARCHAR(50),
              pc_addr_state VARCHAR(50),
              pc_addr_zip VARCHAR(50),
              pc_country VARCHAR(50),
              pc_phone VARCHAR(50),
              parameters VARCHAR(500)
            );
        EXEC capspay.rp_cost_code_fringe_1 @pOffice, @pClient_from, @pClient_to,
            @pProject_from, @pProject_to, @pInvoiceGroup_from,
            @pInvoiceGroup_to, @pInvoice_from, @pInvoice_to, @pBatch_from,
            @pBatch_to, @pWorkState, @pResState, @pInvoiceDate_from,
            @pInvoiceDate_to, @pWorkDate_from, @pWorkDate_to, @pAggregateBy,
            @pPrintParams, @peor, @pUserId, 2;	-- only want the table created (tResult), not the SELECT

        SELECT  eor_name,
                client_name AS ClientName,
                CASE WHEN @pAggregateBy = 'Job' THEN 'Project'
                     ELSE @pAggregateBy
                END AS AggregateBy,
                project_name AS ProjectName,
                job_number AS JobNumber,
                caggregate AS AgregatedByValue,
                batch_number AS Batch,
                invoice_number AS InvoiceNumber,
                invoice_date AS InvoiceDate,
                ccattype AS CategoryType,
                ccatdesc AS Category,
                ccustprdno AS CPJN,
                cprddesc AS CPJNDesc,
                tk1_val_fringe AS FringeCode,
                occupation AS Occupation,
                union_name AS UnionID,
                employee_name AS Employee,
                social_security AS SSN,
                cempyco AS CorpName,
                cfedid AS FEIN,
                work_date_first AS WorkDateBegin,
                work_date_last AS WorkDateEnd,
                fica AS FICA,
                medicare AS MED,
                fui AS FUI,
                sui AS SUI,
                wc AS WC,
                other AS OtherTax,
                phw AS PHW,
                vacation + vacation_paid AS VAC,
                holiday + holiday_paid AS HOL,
                other2 AS OtherFee,
                handling_fee AS HandlingFee,
                FringeTotal,
                LineTotal,
                TotalWagesDollars AS GrossWages,
                reimbursable_amount AS Reimb,
                eff_rate_numerator,
                eff_rate_denominator,
                CASE WHEN eff_rate_denominator <= 0 THEN 0
                     ELSE 

                          CONVERT(DECIMAL(18, 2), ( eff_rate_numerator
                                                    / eff_rate_denominator ))
                END AS eff_rate,
                parameters
        INTO    #tOutput
        FROM    #tResult;
        SELECT  *
        FROM    #tOutput
        ORDER BY ClientName,
                AgregatedByValue,
                Batch,
                CPJN,
                CPJNDesc,
                CategoryType,
                FringeCode,
                Employee;

        IF OBJECT_ID('tempdb..#tOutput') IS NOT NULL
            DROP TABLE   #tOutput;
   
        IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
            DROP TABLE   #tResult;
    END;



