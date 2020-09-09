CREATE PROCEDURE [CapsPay].[rp_notes]     @P_Batch_Id        BIGINT, 
										  @P_User_Id         BIGINT      
AS
  BEGIN
  SET NOCOUNT ON;
  SET TRAN ISOLATION LEVEL READ UNCOMMITTED;
    DECLARE @V_Username VARCHAR(255);
	 
	 SET @V_Username = (SELECT concat(isnull(Usr.first_name, ''), ' ', isnull(Usr.last_name, ''))
                         FROM   Capspay.Sys_Security_User usr
                         WHERE  Usr.security_user_id = @P_User_Id);


			  SELECT  DISTINCT txt.text_id,  CONCAT(clemp.First_Name, ', ', clemp.last_name) AS 'Name',
			             FORMAT(hed.Start_Of_Week,'MM/dd/yyyy') AS 'SOW',
						 txt.Comment AS 'Notes',
						 hed.Timecard_Header_Id AS Timecard_Id,
						 @V_Username AS UserName
              FROM       capspay.Pa_Batch bat
              INNER JOIN capspay.Tc_Timecard_Header hed ON bat.batch_id = hed.batch_id
                                                           AND bat.is_deleted = 0
                                                           AND hed.is_deleted = 0
              INNER JOIN CapsPay.Su_Text txt ON hed.Timecard_Header_Id = txt.Parent_Key
															AND txt.Is_Deleted = 0
              INNER JOIN CapsPay.Tc_Timecard_Type tctype ON tctype.Timecard_Type_Id = hed.Timecard_Type_Id
														   AND tctype.Is_Deleted = 0

              INNER JOIN CapsPay.Em_Project_Employee projemp ON hed.Project_Employee_Id = projemp.Project_Employee_Id AND projemp.Is_Deleted = 0
              INNER JOIN CapsPay.Em_Employee clemp ON clemp.Employee_Id = projemp.Employee_Id AND clemp.Is_Deleted = 0
              WHERE      bat.batch_id = @P_Batch_Id AND 
						 NULLIF(txt.Comment, '') IS NOT NULL AND 
						 txt.Parent_Table = 'TCH' AND 
						 tctype.Timecard_Type_Id NOT IN (5,6) 
			  ORDER BY hed.Timecard_Header_Id DESC,txt.Text_Id DESC

  END; 

