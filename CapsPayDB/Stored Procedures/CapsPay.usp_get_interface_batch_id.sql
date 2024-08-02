CREATE PROCEDURE [CapsPay].[usp_get_interface_batch_id]

AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN

SELECT DISTINCT TOP 100
       Interface_Batch_Id
FROM CapsPay.Vi_Interface_Timecard WITH (NOLOCK)
WHERE Interface_Batch_Id IS NOT NULL
      AND Is_Deleted = 0
ORDER BY Interface_Batch_Id DESC
END