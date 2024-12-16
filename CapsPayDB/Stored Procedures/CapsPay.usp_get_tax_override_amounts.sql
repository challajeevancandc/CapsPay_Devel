SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE CapsPay.usp_get_tax_override_amounts @P_Timecard_Header_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DROP TABLE IF EXISTS #taxamount;
    SELECT ISNULL(tax.Tax_Type_Id, 0) AS Tax_Type_Id,
           SUM(ISNULL(tax.Amount, 0.00)) AS Amount
    INTO #taxamount
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Ps_Eor_Tax tax
            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tax.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND tax.Timecard_Header_Id = @P_Timecard_Header_Id
          AND tax.Tax_Type_Id IN ( 4529, 4535, 4575, 4573, 4579, 4583, 4600, 4611, 4615, 4721, 4619, 4621, 4626, 4724,
                                   4726, 4964, 4998, 4969, 4967, 5000, 5027, 5034, 5030, 5040, 5077, 5079, 5042, 5059,
                                   5064, 5073, 5075, 5741, 6354, 6363, 6367, 9012, 9015, 9027, 9032, 9030, 4606, 9051,
                                   9042,4596
                                 )
    GROUP BY ISNULL(tax.Tax_Type_Id, 0);


    DECLARE @Net_Amount DECIMAL(18, 2);
    DECLARE @Pay_Sheet_Id BIGINT,
            @Is_Errored BIT;


    SELECT @Net_Amount = ISNULL(ps.Net_Amount, 0.00),
           @Pay_Sheet_Id = ps.Pay_Sheet_Id,
           @Is_Errored = IIF(ig.Status = 'Errored', 1, 0)
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND tch.Timecard_Header_Id = @P_Timecard_Header_Id;


    SELECT DISTINCT
           ISNULL(overtc.Tc_Tax_Override_Id, 0) AS tcTaxOverrideId,
           ISNULL(tax.Tax_Type_Id, 0) AS taxTypeId,
           ISNULL(tax.Description, '') AS description,
           overtc.Tax_Override_Amount AS taxOverrideAmount,
           ISNULL(overtc.Timecard_Header_Id, 0) AS timecardHeaderId,
           overtc.Calculated_Tax AS gtnTaxAmount,
           @Net_Amount AS netAmount,
           @Pay_Sheet_Id AS paySheetId,
           @Is_Errored AS isErrored
    FROM CapsPay.Tc_Tax_Override overtc
        JOIN CapsPay.Pr_Tax_Type tax
            ON tax.Tax_Type_Id = overtc.Tax_Type_Id
               AND tax.Is_Deleted = 0
    WHERE overtc.Is_Deleted = 0
          AND overtc.Timecard_Header_Id = @P_Timecard_Header_Id
    UNION ALL
    SELECT 0 AS tcTaxOverrideId,
           ISNULL(tax.Tax_Type_Id, 0) AS taxTypeId,
           ISNULL(tax.Description, '') AS description,
           NULL AS taxOverrideAmount,
           @P_Timecard_Header_Id AS timecardHeaderId,
           am.Amount AS gtnTaxAmount,
           @Net_Amount AS netAmount,
           @Pay_Sheet_Id AS paySheetId,
           @Is_Errored AS isErrored
    FROM CapsPay.Pr_Tax_Type tax
        LEFT JOIN #taxamount am
            ON tax.Tax_Type_Id = am.Tax_Type_Id
    WHERE tax.Tax_Type_Id IN ( 4529, 4535, 4575, 4573, 4579, 4583, 4600, 4611, 4615, 4721, 4619, 4621, 4626, 4724,
                               4726, 4964, 4998, 4969, 4967, 5000, 5027, 5034, 5030, 5040, 5077, 5079, 5042, 5059,
                               5064, 5073, 5075, 5741, 6354, 6363, 6367, 9012, 9015, 9027, 9032, 9030, 4606, 9051,
                               9042,4596
                             )
          AND tax.Is_Deleted = 0
          AND NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Tc_Tax_Override tc
        WHERE tax.Tax_Type_Id = tc.Tax_Type_Id
              AND tc.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tc.Is_Deleted = 0
    );



END;