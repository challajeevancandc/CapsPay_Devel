CREATE PROCEDURE CapsPay.usp_file_reference_id_by_check_number @P_SSN VARCHAR(9), @P_CHECK_NUMBER BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	  
	  Declare @V_SSN Varchar(9) = @P_SSN;
	  Declare @V_Check_Number BIGINT = @P_CHECK_NUMBER;

	  Select ps.file_reference_id
	  From CapsPay.Ps_Pay_Sheet ps
	  Where ps.is_deleted=0 and ps.check_number is not null
	  AND ps.SSN = @V_SSN
	  AND ps.check_number = @V_Check_Number;
END
