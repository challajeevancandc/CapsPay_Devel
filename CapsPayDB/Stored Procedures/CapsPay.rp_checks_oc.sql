SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO



CREATE PROCEDURE [CapsPay].[rp_checks_oc]
    @P_Combo VARCHAR(50),          -- Report Status: cancelled, outstanding
    @P_SSN_From VARCHAR(50),       -- Employee Number from
    @P_SSN_To VARCHAR(50),         -- Employee Number to
    @P_Bank_From VARCHAR(50),      -- Bank number from
    @P_Bank_To VARCHAR(50),        -- Bank number from
    @P_WComp_From VARCHAR(50),     -- Worker Comp from
    @P_WComp_To VARCHAR(50),       -- Worker Comp to
    @P_Check_From VARCHAR(50),     -- Check number from
    @P_Check_To VARCHAR(50),       -- Check number to
    @P_CheckDate_From VARCHAR(50), -- Date check issued from
    @P_CheckDate_To VARCHAR(50),   -- Date check issued from
    @P_Check_Type VARCHAR(50),     -- Check Type: Computer, All, or Direct Deposit
    @P_Sort_By VARCHAR(50),        -- Sort by
    @P_Eor BIGINT,                 -- peor
    @P_User_Id BIGINT,             -- User running report
    @P_Print_Params SMALLINT       -- Report parameters
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @ParamStr VARCHAR(8000);

    IF ISNULL(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from CR, not Application
    BEGIN
        SET @P_Combo = 'Cancelled';
        SET @P_SSN_From = NULL;
        SET @P_SSN_To = NULL;
        SET @P_WComp_From = 'CREW';
        SET @P_WComp_To = 'CREW';
        SET @P_Bank_From = NULL;
        SET @P_Bank_To = NULL;
        SET @P_Check_From = NULL;
        SET @P_Check_To = NULL;
        SET @P_CheckDate_From = '2015-10-01';
        SET @P_CheckDate_To = '2015-12-31';
        SET @P_Check_Type = 'C';
        SET @P_Sort_By = 'Last Name';
        SET @P_Eor = 1;
        SET @P_User_Id = 8;
    END;

    --  -----------------------------------
    --  Parameter/criteria string
    --  -----------------------------------
    SET @ParamStr = '';

    IF @P_Eor IS NOT NULL
        SET @ParamStr = CONCAT(   @ParamStr,
                                  'Corp: ',
                        (
                            SELECT Corp_Name FROM CapsPay.Aa_Eor WHERE Eor_Id = @P_Eor
                        ),
                                  ';    '
                              );

    IF @P_Combo IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr, 'Check Status: ', @P_Combo);
    ELSE
        SET @ParamStr = CONCAT(@ParamStr, ';    ');

    IF @P_SSN_From IS NOT NULL
    BEGIN
        SET @ParamStr = CONCAT(@ParamStr, 'SSN #: ', @P_SSN_From);

        IF @P_SSN_To IS NOT NULL
           AND @P_SSN_To != @P_SSN_From
            SET @ParamStr = CONCAT(@ParamStr, ' to ', @P_SSN_To, ';    ');
        ELSE
            SET @ParamStr = CONCAT(@ParamStr, ';    ');
    END;
	IF @P_Check_To IS NULL
   AND @P_Check_From IS NOT NULL
    SET @P_Check_To = @P_Check_From;
    IF @P_Bank_From IS NOT NULL
    BEGIN
        SET @ParamStr = CONCAT(@ParamStr, 'Bank #: ', @P_Bank_From);

        IF @P_Bank_To IS NOT NULL
           AND @P_Bank_To != @P_Bank_From
            SET @ParamStr = CONCAT(@ParamStr, ' to ', @P_Bank_To, ';    ');
        ELSE
            SET @ParamStr = CONCAT(@ParamStr, ';    ');
    END;

    IF @P_WComp_From IS NOT NULL
    BEGIN
        SET @ParamStr = CONCAT(@ParamStr, 'WComp #: ', @P_WComp_From);

        IF @P_WComp_To IS NOT NULL
           AND @P_WComp_To != @P_WComp_From
            SET @ParamStr = CONCAT(@ParamStr, ' to ', @P_WComp_To, ';    ');
        ELSE
            SET @ParamStr = CONCAT(@ParamStr, ';    ');
    END;

    IF @P_Check_From IS NOT NULL
    BEGIN
        SET @ParamStr = CONCAT(@ParamStr, 'Check #: ', @P_Check_From);

        IF @P_Check_To IS NOT NULL
           AND @P_Check_To != @P_Check_From
            SET @ParamStr = CONCAT(@ParamStr, ' to ', @P_Check_To, ';    ');
        ELSE
            SET @ParamStr = CONCAT(@ParamStr, ';    ');
    END;

    IF @P_CheckDate_From IS NOT NULL
    BEGIN
        SET @ParamStr = CONCAT(@ParamStr + 'Check Date: ', FORMAT(CAST(@P_CheckDate_From AS DATE), 'MM/dd/yyyy'));

        IF @P_CheckDate_To IS NOT NULL
           AND @P_CheckDate_To != @P_CheckDate_From
            SET @ParamStr = CONCAT(@ParamStr, ' to ', FORMAT(CAST(@P_CheckDate_To AS DATE), 'MM/dd/yyyy') + ';    ');
        ELSE
            SET @ParamStr = CONCAT(@ParamStr, ';    ');
    END;

    IF @P_Check_Type IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr, 'CheckType: ', @P_Check_Type);
    ELSE
        SET @ParamStr = CONCAT(@ParamStr, ';    ');

    IF @P_Sort_By IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr, 'Sort By: ', @P_Sort_By);
    ELSE
        SET @ParamStr = CONCAT(@ParamStr, ';    ');

    --  -----------------------------------
    --  Build Report Table
    --  -----------------------------------
    IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport;

    CREATE TABLE #treport
    (
        xsortby VARCHAR(30),
        cbankno VARCHAR(20),
        cchkno VARCHAR(20),
        cempno VARCHAR(20),
        clname VARCHAR(50),
        cfname VARCHAR(50),
        cdeptno VARCHAR(15),
        cchktype VARCHAR(1),
        dcheckclear DATE,
        dcheck DATE,
        nchkamt DECIMAL(28, 2),
        cdeptname VARCHAR(30),
        cbankname VARCHAR(78),
        cbankacc VARCHAR(20),
        cdescript VARCHAR(35),
        cdeptype VARCHAR(10),
        -- additional columns for AM variables
        AM_cReportUser VARCHAR(100),
        AM_cCompany VARCHAR(100),
        AM_cTitle VARCHAR(100),
        paramStr VARCHAR(255),
        am_ndetail SMALLINT,
        am_sortno SMALLINT
    );

    INSERT INTO #treport
    (
        xsortby,
        cbankno,
        cchkno,
        cempno,
        clname,
        cfname,
        cdeptno,
        cchktype,
        dcheckclear,
        dcheck,
        nchkamt,
        cdeptname,
        cbankname,
        cbankacc,
        cdescript,
        cdeptype,
        AM_cReportUser,
        AM_cCompany,
        AM_cTitle,
        paramStr,
        am_ndetail,
        am_sortno
    )
    SELECT DISTINCT
           @P_Sort_By,
           bank.Bank_No,
           pspa.Check_Number,
           mast.SSN,
           mast.Last_Name,
           mast.First_Name,
           clc.Wcomp_Type_Code cdeptno,
           pspa.Payment_Type,
           pspa.Cleared_Datetime,
           psps.Pay_Date,
           pspa.Amount,
           NULL AS cdeptname,
           bank.Bank_Name,
           bank.Bank_Account,
           NULL AS cdescript,
           NULL AS cdepttype,
           ISNULL(CONVERT(VARCHAR, [user].First_Name), '') + ' ' + ISNULL(CONVERT(VARCHAR, [user].Last_Name), '') AS AM_cReportUser,
           eor.Corp_Name AS AM_cCompany,
           CASE @P_Combo
               WHEN 'Cancelled' THEN
                   'Cancelled Checks Report'
               WHEN 'Outstanding' THEN
                   'Outstanding Checks Report'
               ELSE
                   'Cancelled Checks Reports'
           END AS AM_cTitle,
           CASE
               WHEN ISNULL(@P_Print_Params, 1) = 1 THEN
                   @ParamStr
               ELSE
                   ''
           END AS paramStr,
           1,
           1
    FROM CapsPay.Ps_Payment pspa
        INNER JOIN CapsPay.Ps_Pay_Sheet psps
            ON psps.Pay_Sheet_Id = pspa.Pay_Sheet_Id
               AND psps.Is_Deleted = 0
               AND pspa.Is_Deleted = 0
        INNER JOIN CapsPay.Eo_Eor_Employee eorem
            ON eorem.Eor_Employee_Id = psps.Eor_Employee_Id
        INNER JOIN CapsPay.Eo_Eor_Employee_Master mast
            ON eorem.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
        INNER JOIN CapsPay.Pr_Invoice_Group prig
            ON prig.Invoice_Group_Id = psps.Invoice_Group_Id
               AND prig.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project clp
            ON prig.Project_Id = clp.Project_Id
        INNER JOIN CapsPay.Cl_Client clc
            ON clp.Client_Id = clc.Client_Id
        LEFT JOIN CapsPay.Aa_Eor eor
            ON eor.Eor_Id = prig.Eor_Id
        LEFT JOIN CapsPay.Aa_Bank bank
            ON prig.Bank_Id = bank.Bank_Id
        LEFT JOIN CapsPay.Sys_Security_User [user]
            ON [user].Security_User_Id = @P_User_Id
    WHERE prig.Eor_Id = @P_Eor
          AND pspa.Payment_Status = CASE ISNULL(@P_Combo, 'Cancelled')
                                        WHEN 'Cancelled' THEN
                                            'C'
                                        WHEN 'Outstanding' THEN
                                            ''
                                        ELSE
                                            NULL
                                    END
          AND (@P_Check_From IS NULL OR psps.Check_Number >= @P_Check_From)AND(@P_Check_To IS NULL OR psps.Check_Number <= @P_Check_To)
          AND psps.Pay_Date
          BETWEEN ISNULL(@P_CheckDate_From, psps.Pay_Date) AND ISNULL(@P_CheckDate_To, psps.Pay_Date)
          AND CAST(bank.Bank_Id AS VARCHAR(10))
          BETWEEN ISNULL(@P_Bank_From, bank.Bank_No) AND ISNULL(@P_Bank_To, bank.Bank_No)
          AND mast.SSN
          BETWEEN ISNULL(@P_SSN_From, mast.SSN) AND ISNULL(@P_SSN_To, mast.SSN)
          AND pspa.Payment_Type = CASE ISNULL(@P_Check_Type, 'C')
                                      WHEN 'C' THEN
                                          'C'
                                      WHEN 'D' THEN
                                          'D'
                                      ELSE
                                          pspa.Payment_Type
                                  END;

    SELECT xsortby,
           cbankno,
           cchkno,
           cempno,
           clname,
           cfname,
           cdeptno,
           cchktype,
         --  CONVERT(VARCHAR(10), dcheckclear, 101) dcheckclear,
		   FORMAT(CAST(dcheckclear AS DATE), 'MM/dd/yyyy')dcheckclear,
		   FORMAT(CAST(dcheck AS DATE), 'MM/dd/yyyy')dcheck,
          -- CONVERT(VARCHAR(10), dcheck, 101) dcheck,
           nchkamt,
           cdeptname,
           cbankname,
           cbankacc,
           cdescript,
           cdeptype,
           AM_cReportUser,
           AM_cCompany,
           AM_cTitle,
           paramStr,
           am_ndetail,
           am_sortno
    FROM #treport
    ORDER BY CASE @P_Sort_By
                 WHEN 'Last Name' THEN
                     clname
                 WHEN 'Employee #' THEN
                     cempno
                 WHEN 'Bank # + Check #' THEN
                     cbankno
                 WHEN 'Bank # + Employee #' THEN
                     cbankno
                 WHEN 'Bank # + Last Name' THEN
                     cbankno
                 WHEN 'Dept # + Employee #' THEN
                     cdeptno
                 WHEN 'Dept # + Last Name' THEN
                     cdeptno
                 ELSE
                     cbankno
             END ASC,
             CASE @P_Sort_By
                 WHEN 'Last Name' THEN
                     clname
                 WHEN 'Employee #' THEN
                     cempno
                 WHEN 'Bank # + Check #' THEN
                     cchkno
                 WHEN 'Bank # + Employee #' THEN
                     cempno
                 WHEN 'Bank # + Last Name' THEN
                     clname
                 WHEN 'Dept # + Employee #' THEN
                     cempno
                 WHEN 'Dept # + Last Name' THEN
                     clname
                 ELSE
                     cchkno
             END ASC;

    IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport;
END;
GO













