CREATE PROCEDURE CapsPay.rp_auto_timecard_review @P_Batch_Id BIGINT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    SELECT COUNT(Timecard_Header_Id) AS total,
           SUM(ISNULL(IIF(pb.Batch_Status IN ('Submitted-ING','In Progress-ING','Error-ING','Open','Completed','Sent','InReview') AND  Is_Rework_Required=2,0,IIF(Is_Rework_Required=2,1,Is_Rework_Required)), 0)) rework,
           CONVERT(
                      DECIMAL(5, 2),
                      IIF(COUNT(Timecard_Header_Id) != 0,
                          CONVERT(DECIMAL(5, 2), SUM(ISNULL(IIF(pb.Batch_Status IN ('Submitted-ING','In Progress-ING','Error-ING','Open','Completed','Sent','InReview') AND  Is_Rework_Required=2,0,IIF(Is_Rework_Required=2,1,Is_Rework_Required)), 0)), 0)
                          / CONVERT(DECIMAL(5, 2), COUNT(Timecard_Header_Id)) * 100,
                          0)
                  ) AS reworkPercentage
    FROM CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
	JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
    WHERE tch.Batch_Id = @P_Batch_Id
          AND tch.Is_Deleted = 0;
END;