SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_get_client_coi_errors]
(@P_Timecard_Header_Id BIGINT,
@User_Id INT )
AS
  BEGIN
  
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	  BEGIN TRY

	  SELECT batch_id,timecard_header_id,Compute_Msg
	  FROM CapsPay.Tc_Timecard_Msgs
	  WHERE 1=2 AND Timecard_Header_Id=@P_Timecard_Header_Id

	  END TRY

      BEGIN CATCH
          THROW;
      END CATCH
	  END;
	  GO
      