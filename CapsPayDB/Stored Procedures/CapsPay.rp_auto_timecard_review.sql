CREATE PROCEDURE CapsPay.rp_auto_timecard_review @P_Batch_Id BIGINT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    SELECT COUNT(Timecard_Header_Id) AS total,
           SUM(ISNULL(IIF(Is_Rework_Required=2,1,Is_Rework_Required), 0)) rework,
           CONVERT(
                      DECIMAL(5, 2),
                      IIF(COUNT(Timecard_Header_Id) != 0,
                          CONVERT(DECIMAL(5, 2), SUM(ISNULL(IIF(Is_Rework_Required=2,1,Is_Rework_Required), 0)))
                          / CONVERT(DECIMAL(5, 2), COUNT(Timecard_Header_Id)) * 100,
                          0)
                  ) AS reworkPercentage
    FROM CapsPay.Tc_Timecard_Header WITH (NOLOCK)
    WHERE Batch_Id = @P_Batch_Id
          AND Is_Deleted = 0;
END;