SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [CapsPay].[rp_newhire_aeg] 
                                       @P_Client_Id     VARCHAR(MAX),
                                       @P_Project_Id	VARCHAR(MAX),
                                       @P_HireDate_From VARCHAR(50),
                                       @P_HireDate_To   VARCHAR(50),
                                       @P_PrintParams   SMALLINT,
                                       @P_UserId        BIGINT,
                                       @P_Eor           BIGINT
AS


SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN

----------------------------------------------------------------------------------
--  NOTES:
--  -----------------------------------
-- Target DB:   CAPS_PAY_PAYROLL
-- Description: Returns newly hired employees by date range
-- Params:      see above. 
-- Test: 2747 lines returned
/*
rp_newhire_aeg 
NULL, --  pClient_Id VARCHAR(max),
NULL, --  pProject_ID VARCHAR(max),
'2015-01-01', --  pHireDate_from VARCHAR(50),
'2015-01-15', --  pHireDate_to VARCHAR(50),
NULL, --  pPrintParams SMALLINT,   
NULL, --  pUserId BIGINT,
1  --  peor BIGINT 
*/
-- History: started conversion for new CapsPay on 2016-08-08 by T.Velasquez
----------------------------------------------------------------------------------


--  -----------------------------------
-- Drop temp tables if they exist
--  -----------------------------------
IF OBJECT_ID('tempdb..#nHire') IS NOT NULL
DROP TABLE #nHire

IF OBJECT_ID('tempdb..#tmpPaySheet') IS NOT NULL
DROP TABLE #tmpPaySheet

IF OBJECT_ID('tempdb..#tmpPaySum') IS NOT NULL
DROP TABLE #tmpPaySum
      
IF OBJECT_ID('tempdb..#tReport') IS NOT NULL
DROP TABLE #tReport

IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
DROP TABLE #tmp_client_id

IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
DROP TABLE #tmp_project_id


--  -----------------------------------
-- Development
--  -----------------------------------
DECLARE @ParamStr VARCHAR(8000)

IF isnull(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from CR, not Application

BEGIN
    SET @P_Eor = NULL --'57' -- set to 57 when finished Dev - used for faster 'Database Verify'    
    SET @P_Client_Id = NULL
    SET @P_Project_Id = NULL
    SET @P_HireDate_From = NULL --'2013-11-01'
    SET @P_HireDate_To = NULL --'2013-11-08'
    SET @P_UserId = 8
    SET @P_PrintParams = 0
END


--  -----------------------------------
--  Parameter/criteria string
--  -----------------------------------
SET @ParamStr = ''


IF @P_Eor IS NOT NULL
SET @ParamStr = concat(@ParamStr, 'Corp: ', (SELECT corp_name
                                                        FROM   capspay.aa_eor
                                                        WHERE  eor_id = @P_Eor), ';    ')


IF @P_Client_Id IS NOT NULL
BEGIN
    SET @ParamStr = concat(@ParamStr, 'Client: ', @P_Client_Id)

    IF @P_Client_Id IS NOT NULL
        AND @P_Client_Id != @P_Client_Id
        SET @ParamStr = concat(@ParamStr, ' to ', @P_Client_Id, ';   ')
    ELSE
        SET @ParamStr = concat(@ParamStr, ';    ')
END


IF @P_Project_Id IS NOT NULL
BEGIN
    SET @ParamStr = concat(@ParamStr, 'Project: ', @P_Project_Id)

    IF @P_Project_Id IS NOT NULL
        AND @P_Project_Id != @P_Project_Id
        SET @ParamStr = concat(@ParamStr, ' to ', @P_Project_Id, ';   ')
    ELSE
        SET @ParamStr =concat(@ParamStr, ';    ')
END


IF @P_HireDate_From IS NOT NULL
BEGIN
    SET @ParamStr = concat(@ParamStr, 'Hire Date: ', format(CONVERT(DATE, @P_HireDate_From), 'MM/dd/yyyy'))

    IF @P_HireDate_To IS NOT NULL
        AND @P_HireDate_To != @P_HireDate_From
        SET @ParamStr = concat(@ParamStr, ' to ', format(CONVERT(DATE, @P_HireDate_To), 'MM/dd/yyyy'), ';    ')
    ELSE
        SET @ParamStr = concat(@ParamStr, ';    ')
END


--  -----------------------------------
--  Temp Tables
--  -----------------------------------

-- Client/Project ID Temp Tables
DECLARE @Sql NVARCHAR(MAX)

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

--  -----------------------------------

CREATE TABLE #nHire
    (
        ideor_employee BIGINT,
        idClient       BIGINT,
        idProject      BIGINT,
        ccustno        VARCHAR(50),
        ccompany       VARCHAR(100),
        CustState      VARCHAR(10)
    )


CREATE INDEX ix_nHire_ideor_employee
ON #nHire(ideor_employee);


INSERT INTO #nHire
SELECT 
	paysht.eor_employee_id as ideor_employee
    ,cli.Client_id as idclient
    ,MAX(proj.Project_id) AS idproject
    ,MAX(cli.am_customer_num) AS ccustno
    ,MAX(cli.client_name) AS ccompany
    ,isnull(MAX(cadd.state), '') AS CustState
FROM   
	capspay.pr_invoice_group igrp
INNER JOIN 
	capspay.ps_pay_sheet paysht 
		ON paysht.Invoice_group_id = igrp.Invoice_group_id
        AND igrp.is_deleted = 0
		AND igrp.is_sent_to_accounting = 1
		and igrp.is_error = 0
INNER JOIN 
	capspay.eo_eor_employee emp 
		ON paysht.eor_employee_id = emp.eor_employee_id
INNER JOIN 
	capspay.cl_client cli 
		ON igrp.Client_id = cli.Client_id
        AND cli.is_deleted = 0
INNER JOIN 
	capspay.cl_project proj 
		ON igrp.Project_id = proj.Project_id
        AND proj.is_deleted = 0
LEFT JOIN 
	capspay.cl_client_billing_contact cadd 
		ON cli.Client_id = cadd.Client_id
        AND cadd.addr_type = 'P'
        AND cadd.is_deleted = 0
WHERE  
	igrp.eor_id = @P_Eor
	AND (@P_Client_Id IS NULL
            OR (cli.client_id IN (SELECT *
                                FROM   #tmp_client_id)))
    AND (@P_Project_Id IS NULL
            OR (Proj.project_id IN (SELECT *
                                    FROM   #tmp_project_id)))
	AND (@P_HireDate_From IS NULL
		OR (emp.eor_hire_date >= @P_HireDate_From
			AND emp.eor_hire_date <= @P_HireDate_To))        
GROUP  BY
	paysht.eor_employee_id
    ,cli.Client_id


--	most recent payment
SELECT 
	#nHire.ideor_employee
    ,#nHire.idClient
    ,MAX(CASE
        WHEN isnull(tcg.hourly_pay_rate, 0) != 0 THEN
            tcg.hourly_pay_rate
        ELSE
            CASE
            WHEN isnull(hed.hourly_pay_rate, 0) != 0 THEN
                hed.hourly_pay_rate
            ELSE
                CASE
                WHEN isnull(tcg.hourly_scale_rate, 0) != 0 THEN
                    tcg.hourly_scale_rate
                ELSE
                    isnull(tcg.benefit_hourly_scale_rate, 0)
                END
            END
        END) AS npayrate
    ,MAX(occ.description) AS cperftypes
    ,MAX(tcg.work_state) AS work_state
    ,MAX(paysht.SSN) AS SSN
    ,MAX(corp.corp_name) AS cempyco
    ,MAX(corp.fed_id) AS cfedid
INTO #tmpPaySheet
FROM 
	#nHire
INNER JOIN
	(
	SELECT 
		igrp.Client_id as idClient
		,#nHire.ideor_employee
		,MAX(paysht.pay_sheet_id) as max_idPay_sheet
	FROM   #nHire
		INNER JOIN capspay.ps_pay_sheet paysht 
			ON #nHire.ideor_employee = paysht.eor_employee_id
			AND paysht.is_deleted = 0
		INNER JOIN capspay.pr_invoice_group igrp 
			on paysht.invoice_group_id = igrp.invoice_group_id
			and igrp.is_deleted = 0
			and igrp.is_error = 0
			and igrp.is_sent_to_accounting = 1
	WHERE  
		paysht.pay_date <= @P_HireDate_To
	GROUP  BY
		igrp.Client_id
		,#nHire.ideor_employee
	) last_pay 
		ON #nHire.ideor_employee = last_pay.ideor_employee
		AND #nHire.idClient = last_pay.idClient
LEFT JOIN 
	capspay.ps_pay_sheet paysht 
		ON last_pay.max_idPay_sheet = paysht.pay_sheet_id
INNER JOIN 
	capspay.tc_timecard_header hed 
		ON paysht.Pay_sheet_id = hed.pay_sheet_id
		AND hed.is_deleted = 0
INNER JOIN 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
LEFT JOIN 
	capspay.pr_pay_type payty 
		ON tcg.Pay_type_id = payty.Pay_type_id
INNER JOIN 
	capspay.hg_schedule_occupation occ
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
LEFT JOIN 
	capspay.eo_eor_loan_out_corp corp 
		ON paysht.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
WHERE  
	(payty.is_expense = 0
    AND 
	payty.is_misc = 0)
GROUP  BY
	#nHire.ideor_employee
	,#nHire.idClient


--	sum of units for period
SELECT 
	#nHire.ideor_employee
    ,#nHire.idClient
    ,SUM(tcg.g_hours) AS units
INTO #tmpPaySum
FROM 
	#nHire
INNER JOIN 
	capspay.ps_pay_sheet paysht 
		ON #nHire.ideor_employee = paysht.eor_employee_id
		AND paysht.is_deleted = 0
INNER JOIN 
	capspay.pr_invoice_group igrp 
		ON paysht.Invoice_group_id = igrp.Invoice_group_id
        AND #nHire.idClient = igrp.Client_id
        AND igrp.is_deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
INNER JOIN 
	capspay.tc_timecard_header hed 
		ON paysht.Pay_sheet_id = hed.pay_sheet_id
		AND hed.is_deleted = 0
INNER JOIN 
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
WHERE  
	(paysht.pay_date >= @P_HireDate_From 
	AND 
	paysht.pay_date <= @P_HireDate_To)
GROUP  BY
	#nHire.ideor_employee
	,#nHire.idClient


--  -----------------------------------
--  Build Report Table
--  -----------------------------------

CREATE TABLE #treport
(
    ccustno        VARCHAR(50),
    ccompany       VARCHAR(100),
    CustState      VARCHAR(15),
    cHirePeriod    VARCHAR(50),
    cempno         VARCHAR(50),
    cssn           VARCHAR(15),
    cempname       VARCHAR(150),
    cfedid         VARCHAR(20),
    cempyco        VARCHAR(150),
    dhire          DATE,
    dterminate     DATE,
    npayrate       VARCHAR(50),
    cperftypes     VARCHAR(4000),
    units          DECIMAL(10, 2),
    cEmpAddress    VARCHAR(250),
    caddr1         VARCHAR(50),
    caddr2         VARCHAR(50),
    ccity          VARCHAR(50),
    cstate         VARCHAR(2),
    czip           VARCHAR(10),
    -- additional columns for AM variables
    AM_cReportUser VARCHAR(50),
    AM_cCompany    VARCHAR(100),
    AM_cTitle      VARCHAR(50),
    paramStr       VARCHAR(255)
)

INSERT INTO #treport
        (ccustno,
        ccompany,
        CustState,
        cHirePeriod,
        cempno,
        cssn,
        cempname,
        cfedid,
        cempyco,
        dhire,
        dterminate,
        npayrate,
        cperftypes,
        units,
        cEmpAddress,
        caddr1,
        caddr2,
        ccity,
        cstate,
        czip,
        -- additional columns for AM variables    
        AM_cReportUser,
        AM_cCompany,
        AM_cTitle,
        paramStr)
SELECT 
	#nHire.ccustno AS ccustno
	,#nHire.ccompany AS ccompany
	,#nHire.CustState AS CustState
	,concat(
		isnull(CONVERT(VARCHAR,format(CONVERT(DATE, @P_HireDate_From),'MM/dd/yyyy')), '')
		,' - '
		,isnull(CONVERT(VARCHAR, format(CONVERT(DATE, @P_HireDate_To), 'MM/dd/yyyy')), '')
		) AScHirePeriod
	,emas.ssn as cempno
	,concat('xxx-xx-', SUBSTRING(isnull(#tmpPaySheet.ssn, emas.SSN), 6, 4)) AS cssn
	,concat(
		(isnull(concat(emas.last_name, ', '), ''))
		,isnull(emas.first_name, '')
		,(isnull(concat(' ', emas.middle_initial), ''))
		) AS cempname
	,#tmpPaySheet.cfedid AS cfedid
	,#tmpPaySheet.cempyco AS cempyco
	,format(emp.eor_hire_date, 'MM/dd/yyyy') AS dhire
	,emp.term_date AS dterminate
	,CAST(#tmpPaySheet.npayrate AS VARCHAR(50)) AS npayrate
	,#tmpPaySheet.cperftypes AS cperftypes
	,#tmpPaySum.units AS units
	,concat(
		isnull(eadd.addr_line_1, NULL)
		,(CASE
			WHEN (isnull(eadd.addr_line_2, '') = '') 
			THEN ', '
			ELSE concat(' ', eadd.addr_line_2, ', ')
			END)
		,isnull(eadd.city, '')
		,', '
		,isnull(eadd.state, '')
		,' '
		,isnull(eadd.zip, '')
		,' '
		,isnull(eadd.country, '')
		) AS cEmpAddress
	,eadd.addr_line_1 AS caddr1
	,eadd.addr_line_2 AS caddr2
	,eadd.city AS ccity
	,eadd.state AS cstate
	,eadd.zip AS czip
	,concat(
		isnull(ss_user.first_Name, '')
		,' '
		,isnull(ss_user.last_name, '')
		) AS AM_cReportUser
	,eor.corp_name AS AM_cCompany
	,'New Hire Report' AS AM_cTitle
	,CASE @P_PrintParams
		WHEN 1 THEN @ParamStr
		ELSE ''
		END
FROM 
	#nHire
INNER JOIN 
	capspay.eo_eor_employee emp 
		ON #nHire.ideor_employee = emp.eor_employee_id
INNER JOIN 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
INNER JOIN 
	capspay.aa_eor eor 
		ON emp.eor_id = eor.eor_id
--  address
LEFT JOIN 
	capspay.eo_eor_employee_address eadd 
		ON #nhire.ideor_employee = eadd.eor_employee_id
        AND eadd.addr_type = 'P'
        AND eadd.is_deleted = 0
		and eadd.is_latest = 1
--	most recent pay rate
LEFT JOIN 
	#tmpPaySheet 
		ON #nHire.ideor_employee = #tmpPaySheet.ideor_employee
        AND #nHire.idClient = #tmpPaySheet.idClient
--	sum of units
LEFT JOIN 
	#tmpPaySum 
		ON #nHire.ideor_employee = #tmpPaySum.ideor_employee
        AND #nHire.idClient = #tmpPaySum.idClient
LEFT JOIN 
	capspay.sys_security_user ss_user 
		ON ss_user.Security_user_id = @P_UserId
		AND ss_user.is_deleted = 0
LEFT JOIN 
	capspay.aa_employee_type etype
		ON etype.Employee_type_id = emp.Employee_type_id
		AND etype.is_Deleted = 0


--  -----------------------------------
--  Query from Report Table
--  -----------------------------------
SELECT
	ccustno,
	ccompany,
	CustState,
	cHirePeriod,
	cempno,
	cssn,
	cempname,
	cfedid,
	cempyco,
	FORMAT(dhire,'MM/dd/yyyy') AS dhire,
	dterminate,
	npayrate,
	cperftypes,
	units,
	cEmpAddress,
	caddr1,
	caddr2,
	ccity,
	cstate,
	czip,
	AM_cReportUser,
	AM_cCompany,
	AM_cTitle,
	paramStr 
FROM 
	#treport
ORDER  BY
	ccustno
	,cempname


--  -----------------------------------
-- Drop temp tables if they exist
--  -----------------------------------
IF OBJECT_ID('tempdb..#nHire') IS NOT NULL
DROP TABLE #nHire

IF OBJECT_ID('tempdb..#tmpPaySheet') IS NOT NULL
DROP TABLE #tmpPaySheet

IF OBJECT_ID('tempdb..#tmpPaySum') IS NOT NULL
DROP TABLE #tmpPaySum
      
IF OBJECT_ID('tempdb..#tReport') IS NOT NULL
DROP TABLE #tReport

IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
DROP TABLE #tmp_client_id

IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
DROP TABLE #tmp_project_id

--  -----------------------------------


END



GO
