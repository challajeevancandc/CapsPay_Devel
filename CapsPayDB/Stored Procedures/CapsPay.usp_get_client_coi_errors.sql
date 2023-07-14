SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_get_client_coi_errors]
(@P_Timecard_Header_Id BIGINT,
@User_Id INT,
@P_Batch_Id BIGINT)
AS
  BEGIN
  
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	  BEGIN TRY

	  SELECT tchm.batch_id,tch.timecard_header_id,
	  tchm.Compute_Msg AS coiWarningMsg, tch.COI_Expire_Email_sent_on AS coiExpireMailSent
	  FROM CapsPay.Tc_Timecard_Msgs tchm
	  JOIN CapsPay.Tc_Timecard_Header tch  ON tch.Timecard_Header_Id = tchm.Timecard_Header_Id AND tch.Is_Deleted=0
	  WHERE 1=2 AND tchm.Timecard_Header_Id=@P_Timecard_Header_Id
	   AND tchm.Batch_Id=@P_Batch_Id
	  AND tch.COI_Expire_Email_sent_on IS NOT NULL
	 

	  END TRY

      BEGIN CATCH
          THROW;
      END CATCH
	  END;
	  GO
      
	