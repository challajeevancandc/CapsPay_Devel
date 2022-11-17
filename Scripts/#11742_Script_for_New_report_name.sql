
IF NOT EXISTS ( SELECT  1
                FROM    CapsPay.Rp_Report
                WHERE   Report_Code = 'TJ_INVEMPDTL_UNION'
                        AND Report_Name = 'Fringe Recap Report Union' )
BEGIN
INSERT INTO CapsPay.Rp_Report ( Report_Code,
                                Report_Name,
                                Is_Usercol,
                                Is_Kodak_Report,
                                Export_Dir,
                                Child_Report_Code,
                                Is_Exportpdf,
                                Is_Check,
                                Is_Run_By_Invoice,
                                Is_Run_By_Cpjn,
                                Is_Generic_Disk_Export,
                                Is_Deleted,
                                Update_Count,
                                Updated_On,
                                Updated_By,
                                Is_Crystal,
                                File_Name,
                                Output_File_Name_Style,
                                Is_Database_Connection,
                                Report_Formats,
                                Sproc )
VALUES ( 'TJ_INVEMPDTL_UNION',        -- Report_Code - varchar(50)
         'Fringe Recap Report Union',        -- Report_Name - varchar(100)
         0,      -- Is_Usercol - bit
         0,      -- Is_Kodak_Report - bit
         NULL,        -- Export_Dir - varchar(100)
         NULL,        -- Child_Report_Code - varchar(50)
         0,      -- Is_Exportpdf - bit
         0,      -- Is_Check - bit
         0,      -- Is_Run_By_Invoice - bit
         1,      -- Is_Run_By_Cpjn - bit
         0,      -- Is_Generic_Disk_Export - bit
         0,      -- Is_Deleted - bit
         0,         -- Update_Count - int
         GETDATE(), -- Updated_On - datetime
         30819,         -- Updated_By - int
         0,      -- Is_Crystal - bit
         NULL,        -- File_Name - varchar(100)
         0,         -- Output_File_Name_Style - smallint
         0,      -- Is_Database_Connection - bit
         'PDF',        -- Report_Formats - varchar(45)
         NULL         -- Sproc - varchar(45)
    )
END;

DECLARE @Report_Id INT = (SELECT TOP 1 Report_Id
                                          FROM   CapsPay.Rp_Report
                                          WHERE  Report_Name = 'Fringe Recap Report Union'
												 AND Report_Code = 'TJ_INVEMPDTL_UNION');

IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Rp_Report_Param
               WHERE  Report_Id = @Report_Id)
BEGIN
INSERT INTO CapsPay.Rp_Report_Param ( Report_Id,
                                      Param_Id,
                                      Display_Order,
                                      Param_Code,
                                      Param_Prompt,
                                      Source_Sql,
                                      Default_Sql,
                                      Is_Required,
                                      Is_Ignore_If_Empty,
                                      Is_Deleted,
                                      Update_Count,
                                      Updated_On,
                                      Updated_By )
SELECT  @Report_Id,
		Param_Id,
		Display_Order,
		Param_Code,
		Param_Prompt,
		Source_Sql,
		Default_Sql,
		Is_Required,
		Is_Ignore_If_Empty,
		Is_Deleted,
		0,
		GETDATE(),
		30819 
FROM CapsPay.Rp_Report_Param  (NOLOCK)
WHERE Report_Id = 763 
AND Is_Deleted = 0
UNION
SELECT  @Report_Id,
		36,
		70,
		NULL,
		NULL,
		NULL,
		NULL,
		0,
		NULL,
		0,
		0,
		GETDATE(),
		30819 

END;

/* TESTING 
SELECT * FROM  CapsPay.Rp_Report  WHERE    Report_Name = 'Fringe Recap Report Union'
SELECT * FROM CapsPay.Rp_Report_Param WHERE Report_Id  = 1084 AND Is_Deleted = 0

DELETE FROM CapsPay.Rp_Report_Param 
WHERE Report_Id  = 1084 
AND Is_Deleted = 0

SELECT  Report_Id,
		Param_Id,
		Display_Order,
		Param_Code,
		Param_Prompt,
		Source_Sql,
		Default_Sql,
		Is_Required,
		Is_Ignore_If_Empty,
		Is_Deleted,
		0,
		GETDATE(),
		30819 
FROM CapsPay.Rp_Report_Param  (NOLOCK)
WHERE Param_Id = 36 
AND Is_Deleted = 0

*/