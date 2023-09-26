SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE CapsPay.Timecard_Tax_Override @P_Timecard_Header_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


    SELECT DISTINCT
           overtc.Timecard_Header_Id,
           tax.Tax_Type_Id,
           tax.Description,
           overtc.Tax_Override_Amount
    FROM CapsPay.Tc_Tax_Override overtc
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = overtc.Timecard_Header_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Pr_Tax_Type tax
            ON tax.Tax_Type_Id = overtc.Tax_Type_Id
               AND tax.Is_Deleted = 0
    WHERE overtc.Is_Deleted = 0
          AND overtc.Timecard_Header_Id = @P_Timecard_Header_Id
    UNION ALL
    SELECT NULL AS Timecard_Header_Id,
           tax.Tax_Type_Id,
           tax.Description,
           NULL AS Tax_Override_Amount
    FROM CapsPay.Pr_Tax_Type tax
    WHERE Tax_Type_Id IN ( 4529, 4535, 4575, 4573, 4579, 4583, 4600, 4611, 4615, 4721, 4619, 4621, 4626, 4724, 4726,
                           4964, 4998, 4969, 4967, 5000, 5027, 5034, 5030, 5040, 5077, 5079, 5042, 5059, 5064, 5073,
                           5075, 5741, 6354, 6363, 6367, 9012, 9015, 9027, 9032, 9030, 9039, 9051, 9042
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
