

CREATE PROCEDURE [CapsPay].[usp_validate_authentication]
 @P_App_Property_Id         BIGINT, 
 @P_App_Name                VARCHAR(10),
 @P_App_Id                  INT  ,
 @P_App_Property_Value	   	VARCHAR(MAX), 
 @P_Requested_By           	VARCHAR(100), 
 @P_Hours					INT
AS  
    SET NOCOUNT ON;  
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  
	 
  BEGIN  
	BEGIN TRY
   DECLARE @V_Exp_Time DateTime2='';
  
       
   SET @V_Exp_Time = 
        (
           SELECT DATEADD(HOUR,@P_Hours,GETUTCDATE())
        )
        
  IF exists (select 1 from capspay.external_app_properties
				where External_App_Name=@P_App_Name
				AND External_App_Id=@P_App_Id
				AND Is_Deleted=0)
BEGIN
update capspay.external_app_properties
   SET Property_Value=@P_App_Property_Value,Expiry_Date_Time=@V_Exp_Time,Requested_By=@P_Requested_By
WHERE External_App_Name=@P_App_Name
AND External_App_Id=@P_App_Id
AND Is_Deleted=0
END
ELSE
BEGIN
 INSERT INTO capspay.external_app_properties
(
External_App_Name,
External_App_Id,
Property_Name,
Property_Value,
Is_Deleted,
Requested_By,
Expiry_Date_Time)
VALUES
(
@P_App_Name,@P_App_Id,
'Token',
@P_App_Property_Value,
0,
@P_Requested_By,
@V_Exp_Time)
END

 END TRY  
  
      BEGIN CATCH  
          THROW;  
      END CATCH  
END;