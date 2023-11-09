SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE CapsPay.usp_get_tax_override_amounts @P_Timecard_Header_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DROP TABLE IF EXISTS #calcTaxes;
    SELECT DISTINCT
           ISNULL(overtc.Tc_Tax_Override_Id, 0) AS Tc_Tax_Override_id,
           ISNULL(ps.Net_Amount, 0.00) AS netAmount
    INTO #calcTaxes
    FROM CapsPay.Tc_Tax_Override overtc
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = overtc.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
    WHERE overtc.Is_Deleted = 0
          AND overtc.Timecard_Header_Id = @P_Timecard_Header_Id;

    DROP TABLE IF EXISTS #taxWithHeld;		  
    SELECT DISTINCT
           ISNULL(overtc.Tc_Tax_Override_Id, 0) AS Tc_Tax_Override_id,
           ISNULL(tax.Amount, 0.00) AS taxWithHeld
    INTO #taxWithHeld
    FROM CapsPay.Tc_Tax_Override overtc
            JOIN CapsPay.Ps_Eor_Tax tax
           ON tax.Timecard_Header_Id = overtc.Timecard_Header_Id
		   AND tax.Tax_Type_Id = overtc.Tax_Type_Id
		   AND tax.Is_Deleted=0
    WHERE overtc.Is_Deleted = 0
          AND tax.Timecard_Header_Id = @P_Timecard_Header_Id;

	DROP TABLE IF EXISTS #taxamount;		  
    SELECT 
           ISNULL(tax.Tax_Type_Id, 0) AS Tax_Type_Id,
           SUM(ISNULL(tax.Amount, 0.00)) AS Amount
    INTO #taxamount
    FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Ps_Eor_Tax tax
           ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
		    AND tax.Is_Deleted=0
    WHERE tch.Is_Deleted = 0
          AND tax.Timecard_Header_Id = @P_Timecard_Header_Id
		  AND  tax.Tax_Type_Id IN ( 4529, 4535, 4575, 4573, 4579, 4583, 4600, 4611, 4615, 4721, 4619, 4621, 4626, 4724, 4726,
                           4964, 4998, 4969, 4967, 5000, 5027, 5034, 5030, 5040, 5077, 5079, 5042, 5059, 5064, 5073,
                           5075, 5741, 6354, 6363, 6367, 9012, 9015, 9027, 9032, 9030, 4606, 9051, 9042
                         )
    GROUP BY ISNULL(tax.Tax_Type_Id, 0);
		  

    SELECT DISTINCT
           ISNULL(overtc.Tc_Tax_Override_Id, 0) AS tcTaxOverrideId,
           ISNULL(tax.Tax_Type_Id, 0) AS taxTypeId,
           ISNULL(tax.Description, '') AS description,
           ISNULL(overtc.Tax_Override_Amount, 0) AS taxOverrideAmount,
           ISNULL(overtc.Timecard_Header_Id, 0) AS timecardHeaderId,
           ISNULL(overtc.Calculated_Tax, 0.00) AS gtnTaxAmount,
           ISNULL(ct.netAmount, 0.00) AS netAmount
    FROM CapsPay.Tc_Tax_Override overtc
        JOIN CapsPay.Pr_Tax_Type tax
            ON tax.Tax_Type_Id = overtc.Tax_Type_Id
               AND tax.Is_Deleted = 0
        LEFT JOIN #calcTaxes ct
            ON ct.Tc_Tax_Override_id = overtc.Tc_Tax_Override_Id
        LEFT JOIN #taxWithHeld taxWithHeld 
		ON taxWithHeld.Tc_Tax_Override_id = overtc.Tc_Tax_Override_Id
    WHERE overtc.Is_Deleted = 0
          AND overtc.Timecard_Header_Id = @P_Timecard_Header_Id
    UNION ALL
    SELECT 0 AS tcTaxOverrideId,
           ISNULL(tax.Tax_Type_Id, 0) AS taxTypeId,
           ISNULL(tax.Description, '') AS description,
           0 AS taxOverrideAmount,
           @P_Timecard_Header_Id AS timecardHeaderId,
		   am.Amount AS gtnTaxAmount,
            NULL  AS netAmount
    FROM CapsPay.Pr_Tax_Type tax
	 LEFT JOIN	 #taxamount  am
		ON tax.Tax_Type_Id = am.Tax_Type_Id
    WHERE tax.Tax_Type_Id IN ( 4529, 4535, 4575, 4573, 4579, 4583, 4600, 4611, 4615, 4721, 4619, 4621, 4626, 4724, 4726,
                           4964, 4998, 4969, 4967, 5000, 5027, 5034, 5030, 5040, 5077, 5079, 5042, 5059, 5064, 5073,
                           5075, 5741, 6354, 6363, 6367, 9012, 9015, 9027, 9032, 9030, 4606, 9051, 9042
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