DECLARE @Report_Id BigInt;
--
-- TICKET #11112 add new Cost Code Export for NEED format
--
-- Deployment script:  copy parameters and options used in the Telemax3 format
-- SELECT * FROM capspay.rp_report where is_deleted = 0 and report_code like '%need%'
/*

select cli.am_customer_num, client_id, client_name, external_client_id, cli.disk_format_id, df.disk_format
from capspay.cl_client cli
LEFT JOIN capspay.ax_disk_format df
on cli.disk_format_id = df.disk_format_id
where cli.is_deleted = 0 and  
(client_name like 'arts%' -- 37
or client_name like 'arcana acad%' 
or client_name like 'astrow r%'
or client_name like 'chromista%'
or client_name like 'digital gi%'
or client_name like 'dummy%' -- 8
or client_name like 'farm leag%' -- 79
or client_name like 'frame stor%' 
or client_name like 'gunpowder%'
or client_name like 'imperial wood%' -- 85
or client_name like 'london all%' -- BLANK
or client_name like 'loveboat%' -- BLANK
or client_name like 'preymaker%' 
or client_name like 'rocket fi%' -- 77
or client_name like 'seeker%' -- 20
or client_name like 'sibling riv%' -- BLANK
or client_name like 'voyager%' -- BLANK
or client_name like 'vella%' -- BLANK
or client_name like 'we are walk%'
or client_name like 'caruso%'
or df.disk_format like '%SHWBIZ%'
)

*/
-- Deployment script:  copy parameters and options used in the Telemax3 format

UPDATE c
SET External_Client_ID = 
CASE 
	-- WHEN am_customer_num IN ('', '') THEN 'AA' -- ARCANA ACADEMY
	WHEN am_customer_num IN ('ARTS01', 'ARTS02') THEN 'AS' -- ARTS & SCIENCES
	-- WHEN am_customer_num IN ('', '') THEN 'AR' -- ASTROW R&C
	-- WHEN am_customer_num IN ('', '') THEN 'CH' -- CHROMISTA
	-- WHEN am_customer_num IN ('', '') THEN 'DG' -- DIGITAL GIANT
	WHEN am_customer_num IN ('DUMM01') THEN 'DU'	-- DUMMY
	WHEN am_customer_num IN ('WDSH01', 'WDSH02') THEN 'FL' -- FARM LEAGUE
	-- WHEN am_customer_num IN ('', '') THEN 'FS' -- FRAME STORE
	-- WHEN am_customer_num IN ('', '') THEN 'GU' -- GUNPOWDER
	WHEN am_customer_num IN ('IMPE02', 'IMPE04', 'IMPE05') THEN 'IW' -- IMPERIAL WOODPECKER
	WHEN am_customer_num IN ('OVEB01') THEN 'LB' -- LOVEBOAT
	-- WHEN am_customer_num IN ('', '') THEN 'PR' -- PREYMAKER
	WHEN am_customer_num IN ('RCKT01', 'RCKT02') THEN 'RF' -- ROCKET FILMS
	WHEN am_customer_num IN ('SEEK01') THEN 'SE' -- SEEKER
	WHEN am_customer_num IN ('SIBL01') THEN 'SF' -- SIBLING RIVALY FILMS
	-- WHEN am_customer_num IN ('', '') THEN 'SS' -- SIBLING RIVALY STUDIOS
	WHEN am_customer_num IN ('VOYA01') THEN 'VO' -- VOYAGER
	-- WHEN am_customer_num IN ('', '') THEN 'WA' -- WE ARE WALKER
	-- WHEN am_customer_num IN ('', '') THEN 'CO' -- CARUSO
	ELSE External_Client_Id
	END
FROM capspay.cl_client c
WHERE is_deleted = 0 and  
(client_name like 'arts%' -- 37
or client_name like 'arcana acad%' 
or client_name like 'astrow r%'
or client_name like 'chromista%'
or client_name like 'digital gi%'
or client_name like 'dummy%' -- 8
or client_name like 'farm leag%' -- 79
or client_name like 'frame stor%' 
or client_name like 'gunpowder%'
or client_name like 'imperial wood%' -- 85
or client_name like 'loveboat%' -- BLANK
or client_name like 'preymaker%' 
or client_name like 'rocket fi%' -- 77
or client_name like 'seeker%' -- 20
or client_name like 'sibling riv%' -- BLANK
or client_name like 'voyager%' -- BLANK
or client_name like 'we are walk%'
or client_name like 'caruso%'
)


IF EXISTS(SELECT 1 FROM CapsPay.Ax_Disk_Format WHERE Disk_Format = 'NEED' AND Is_Deleted = 0)
	BEGIN
		PRINT 'Not adding: NEED already exists in Ax_Disk_Format';
	END
ELSE
	BEGIN
		INSERT INTO [CapsPay].[Ax_Disk_Format]
				   ([Disk_Format]
				   ,[Is_Deleted]
				   ,[Update_Count]
				   ,[Updated_On]
				   ,[Updated_By]
				   ,[Am_Customer_Num])
			 VALUES
				   ('NEED'
				   ,0
				   ,0
				   ,'2021-08-15 01:02:03'
				   ,707
				   ,'');
	END


IF EXISTS(SELECT 1 FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_NEED' AND Is_Deleted = 0)
BEGIN
	PRINT 'Not adding: NEED already exists in rp_report';
END
ELSE
BEGIN
	BEGIN TRANSACTION;
	INSERT INTO [CapsPay].[rp_report]
			   ([Report_Code]
			   ,[Report_Name]
			   ,[Is_Usercol]
			   ,[Is_Kodak_Report]
			   ,[Export_Dir]
			   ,[Child_Report_Code]
			   ,[Is_exportPDF]
			   ,[Is_Check]
			   ,[Is_Run_By_Invoice]
			   ,[Is_Run_By_Cpjn]
			   ,[Is_Generic_disk_export]
			   ,[Is_Deleted]
			   ,[Update_Count]
			   ,[Updated_On]
			   ,[Updated_By]
			   ,[Is_Crystal]
			   ,[File_Name]
			   ,[Output_File_Name_Style]
			   ,[Is_Database_Connection]
			   ,[Report_Formats]
			   ,[Sproc])
	select 'TJ_COST_CODE_EXPORT_NEED'
			   ,'Cost Code Export (NEED)'
			   ,0
			   ,0
			   ,'CLIENTDISK'
			   ,NULL
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,0
			   ,'2021-08-15 01:02:03.000'
			   ,707
			   ,0
			   ,NULL
			   ,3
			   ,0
			   ,'CSV'
			   ,'rp_cost_code_export_need';

			   SELECT @report_id = Report_Id FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_NEED' AND Is_Deleted = 0;
			   IF @Report_Id IS NOT NULL AND EXISTS (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_NEED' AND Is_Deleted = 0)
			   BEGIN
				   INSERT INTO [CapsPay].[rp_report_param]
						   ([Report_Id]
						   ,[Param_Id]
						   ,[Display_Order]
						   ,[Param_Code]
						   ,[Param_Prompt]
						   ,[Source_Sql]
						   ,[Default_Sql]
						   ,[Is_Required]
						   ,[Is_Ignore_If_Empty]
						   ,[Is_Deleted]
						   ,[Update_Count]
						   ,[Updated_On]
						   ,[Updated_By])
					SELECT
							@report_id
						   ,[Param_Id]
						   ,[Display_Order]
						   ,[Param_Code]
						   ,[Param_Prompt]
						   ,[Source_Sql]
						   ,[Default_Sql]
						   ,[Is_Required]
						   ,[Is_Ignore_If_Empty]
						   ,[Is_Deleted]
						   ,0
						   ,'2021-08-15 01:02:03'
						   ,707
					FROM CapsPay.rp_report_param 
					WHERE Report_Id = (SELECT Report_Id FROM CapsPay.rp_report WHERE Report_Code = 'TJ_COST_CODE_EXPORT_TELEMAX3' AND Is_Deleted = 0) AND Is_Deleted = 0;
			   END
	COMMIT;
END;
