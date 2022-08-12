SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO 

CREATE PROCEDURE capspay.usp_process_review_timecard @P_Payroll_Input_Id BIGINT
AS
BEGIN


    DECLARE @json VARCHAR(MAX);
    EXEC @json = CapsPay.usp_get_timecards_review_details @P_Batch_Id = 1323462; -- bigint=

	PRINT @json

    SELECT *
    FROM
        OPENJSON(@json, '$.capspayTimecardHeader')
        WITH
        (
            timecardTrackingId VARCHAR(100) '$.TimecardTrackingId',
            timecardVendorTrackingId INT '$.timecardVendorTrackingId',
            tcDocumentPageNumbers NVARCHAR(10) '$.TcDocumentPageNumbers',
            payrollCompany INT '$.payrollCompany',
            employee NVARCHAR(MAX) '$.Employee' AS JSON,
            weekEndingDate DATE '$.weekEndingDate',
            productionCompany VARCHAR(100) '$.productionCompany',
            project VARCHAR(45) '$.project',
            UNIONid VARCHAR(100) '$.Union',
            occupation NVARCHAR(MAX) '$.Occupation' AS JSON,
            schedule VARCHAR(200) '$.Schedule',
            payRate DECIMAL(32, 6) '$.PayRate',
            contractType NVARCHAR(MAX) '$.contractType',
            contract NVARCHAR(MAX) '$.Contract' AS JSON,
            dealmemo NVARCHAR(MAX) '$.DealMemo' AS JSON,
            comment VARCHAR(1000) '$.Comment',
            account VARCHAR(20) '$.account',
            fringeAccount INT '$.fringeAccount',
            location VARCHAR(45) '$.location',
            onProd INT '$.onProd',
            offProd INT '$.offProd',
            isReworkRequired BIT '$.isReworkRequired'
        ) AS tch
        CROSS APPLY
        OPENJSON(tch.employee)
        WITH
        (
            ssn VARCHAR(20) '$.Code',
            employeeName VARCHAR(200) '$.Name',
            taxId VARCHAR(50) '$.TaxId',
            loanOutCorporation VARCHAR(200) '$.LoanOut',
            email VARCHAR(100),
            gender VARCHAR(1)
        )
        CROSS APPLY
        OPENJSON(tch.occupation)
        WITH
        (
            occCode VARCHAR(200) '$.Code',
            jobtitle VARCHAR(500) '$.Name'
        )
        CROSS APPLY
        OPENJSON(tch.contract)
        WITH
        (
            contractcode VARCHAR(1000) '$.Code',
            contractName VARCHAR(1000) '$.Name'
        )
        CROSS APPLY
        OPENJSON(tch.dealmemo)
        WITH
        (
            dmGuaranteedGross DECIMAL(32, 6) '$.GuaranteedGross',
            dmFrequency VARCHAR(20) '$.Frequency',
            dmRate DECIMAL(18, 6) '$.Rate',
            dmGuaranteedHours DECIMAL(18, 6) '$.GuaranteedHours',
            dmGuaranteedDays INT '$.GuaranteedDays'
        );
END;
GO