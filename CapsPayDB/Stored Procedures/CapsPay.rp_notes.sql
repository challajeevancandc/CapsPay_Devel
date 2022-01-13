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


			  SELECT DISTINCT clemp.Last_Name,
                              clemp.First_Name,
                              clemp.Ssn,
                              hed.Start_Of_Week,
                              txt.Text_Id,
                              txt.Updated_On,
                              Concat(clemp.First_Name, ', ', clemp.last_name) AS 'Name',
                              Format(hed.Start_Of_Week, 'MM/dd/yyyy')         AS 'SOW',
                              txt.Comment                                     AS 'Notes',
                              hed.Timecard_Header_Id                          AS Timecard_Id,
                              @V_Username                                     AS UserName 
              
              FROM   capspay.Tc_Timecard_Header hed 
              INNER JOIN CapsPay.Su_Text txt ON hed.Timecard_Header_Id = txt.Parent_Key
															AND txt.Is_Deleted = 0
              INNER JOIN CapsPay.Em_Project_Employee projemp ON hed.Project_Employee_Id = projemp.Project_Employee_Id AND projemp.Is_Deleted = 0
              INNER JOIN CapsPay.Em_Employee clemp ON clemp.Employee_Id = projemp.Employee_Id AND clemp.Is_Deleted = 0
              WHERE      hed.batch_id = @P_Batch_Id AND 
			             hed.Is_Deleted = 0 AND 
						 NULLIF(txt.Comment, '') IS NOT NULL AND 
						 txt.Parent_Table = 'TCH'
				AND CASE WHEN txt.Comment LIKE 'Timecard page number%' AND txt.Comment LIKE '%in payroll file' THEN 1 ELSE 0 END=0
			  ORDER BY clemp.Last_Name  ASC, clemp.First_Name, clemp.Ssn, hed.Start_Of_Week,txt.Updated_On DESC

  END; 

