SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROC [CapsPay].[rp_exception_rpt_ss_fica_wages_exceed_wage_base]
AS
/*
rp_ss_fica_wages_exceed_wage_base.sql
SDI Wages Exceed Limit
select * from capspay.pr_tax_type where is_deleted = 0 tax_type like '%sdi%';
*/
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN


DECLARE @RawData TABLE
(
[Corp Code] VARCHAR(8),
[Last Name] VARCHAR(50),
[First Name] VARCHAR(50),
[masked_SSN] VARCHAR(11),
[Employee Type] VARCHAR(5),
[Citizen Status] VARCHAR(2),
[Description] VARCHAR(255),
[SDI Wages]  DECIMAL(38,2),
[SDI Amount] DECIMAL(38,2),
[CA SDI Acutal Rate] NUMERIC(5,3),
[CA SDI Effective Rate] DECIMAL(38,6)
)
INSERT INTO @RawData
(
    [Corp Code],
    [Last Name],
    [First Name],
    masked_SSN,
    [Employee Type],
    [Citizen Status],
    Description,
    [SDI Wages],
    [SDI Amount],
    [CA SDI Acutal Rate],
    [CA SDI Effective Rate]
)
--DECLARE @sdi_wage_limit DECIMAL(18, 2) = 145600.00, @sdi_limit DECIMAL (18,2) =  1601.60;-- 1.1%
SELECT aa_eor.corp_code AS 'Corp Code', 
        mast.last_name AS 'Last Name', 
        mast.first_name AS 'First Name', 
        CONCAT('xxx-xx-', SUBSTRING(mast.ssn, 6, 4)) AS 'masked_SSN', 
        empType.employee_type AS 'Employee Type', 
        mast.citizen_status AS 'Citizen Status', 
        prtax.description AS 'Description', 
        SUM(tcbil.Amount_calculated_on) AS 'SDI Wages', 
        SUM(tcbil.amount) AS 'SDI Amount',
	0.011 AS 'CA SDI Acutal Rate',
	ROUND(SUM(tcbil.amount)/SUM(tcbil.Amount_calculated_on),3) AS 'CA SDI Effective Rate'
--		INTO #temo
FROM CapsPay.pr_invoice_group prgroup
        INNER JOIN CapsPay.ps_pay_sheet paysht ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
                                                AND paysht.Is_Deleted = 0
                                                AND prgroup.Is_Deleted = 0
                                                AND prgroup.is_error = 0
                                                AND prgroup.is_sent_to_accounting = 1
        INNER JOIN CapsPay.tc_timecard_header tched ON paysht.Pay_Sheet_Id = tched.Pay_Sheet_Id
                                                    AND tched.Is_Deleted = 0
        INNER JOIN CapsPay.ps_eor_tax tcbil ON tched.Timecard_Header_Id = tcbil.Timecard_Header_Id
                                            AND tcbil.Is_Deleted = 0
        INNER JOIN CapsPay.eo_eor_employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
        INNER JOIN CapsPay.Eo_eor_employee_master mast ON eor.Eor_Employee_master_Id = mast.Eor_Employee_Master_id
        INNER JOIN CapsPay.Aa_Employee_Type empType ON eor.Employee_Type_Id = empType.Employee_Type_Id
        INNER JOIN CapsPay.pr_tax_type prtax ON tcbil.Tax_Type_Id = prtax.Tax_Type_Id
        INNER JOIN CapsPay.aa_eor ON prgroup.Eor_id = aa_eor.Eor_id
WHERE YEAR(prgroup.pay_date) = DATEPART(YYYY, DATEADD(WEEK, -2, GETDATE()))
        AND tcbil.Tax_Type_id = 4578
        AND eor.Employee_Type_id = 1
        AND RTRIM(LTRIM(LEN(mast.ssn))) = 9
        AND LEFT(mast.ssn, 3) != '000'
        AND LEFT(mast.ssn, 3) != '666'
        AND SUBSTRING(mast.ssn, 4, 2) != '00'
        AND RIGHT(mast.ssn, 4) != '0000'
        AND mast.ssn NOT LIKE '9%'
	--AND ROUND(SUM(tcbil.amount)/SUM(tcbil.Amount_calculated_on),3) <> 0.011 
GROUP BY aa_eor.corp_code, 
            mast.last_name, 
            mast.first_name, 
            mast.ssn, 
            empType.employee_type, 
            mast.citizen_status, 
            prtax.description
HAVING SUM(ISNULL(tcbil.Amount_calculated_on, 0)) > 0--@sdi_wage_limit 
AND SUM(ISNULL(tcbil.amount, 0)) > 0--@sdi_limit
--AND ROUND(SUM(tcbil.amount)/SUM(tcbil.Amount_calculated_on),3) <> 0.011 

SELECT [Corp Code],
       [Last Name],
       [First Name],
       masked_SSN,
       [Employee Type],
       [Citizen Status],
       Description,
       [SDI Wages],
       [SDI Amount],
       [CA SDI Acutal Rate],
       [CA SDI Effective Rate] 
FROM @RawData
WHERE [CA SDI Acutal Rate] <> [CA SDI Effective Rate]

END
GO
