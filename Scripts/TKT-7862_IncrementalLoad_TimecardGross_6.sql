SET IDENTITY_INSERT [CapsPay].[Rp_Report_Audit_Pt] ON
GO

MERGE [CapsPay].[Rp_Report_Audit_Pt] AS TARGET
USING [CapsPay].[Rp_Report_Audit] AS SOURCE
ON (TARGET.[Report_Audit_Id] = SOURCE.[Report_Audit_Id] )
WHEN MATCHED AND SOURCE.Created_On >= DATEADD(DAY,-3,GETDATE()) 
        and (isnull(TARGET.[File_Name],'')					<> isnull(SOURCE.[File_Name],'')					
		or isnull(TARGET.[File_Ext],'')						<> isnull(SOURCE.[File_Ext],'')					
		or isnull(TARGET.[Report_Id],0)						<> isnull(SOURCE.[Report_Id],0)					
		or isnull(TARGET.[Report_Name_Id],'')				<> isnull(SOURCE.[Report_Name_Id],'')			
		or isnull(TARGET.[Security_User_Id],0)				<> isnull(SOURCE.[Security_User_Id],0)			
		or isnull(TARGET.[Eor_Id],0)						<> isnull(SOURCE.[Eor_Id],0)					
		or isnull(TARGET.[Invoice_Group_Id],0)				<> isnull(SOURCE.[Invoice_Group_Id],0)			
		or isnull(TARGET.[Report_Params],'')				<> isnull(SOURCE.[Report_Params],'')				
		or isnull(TARGET.[Created_On],'')					<> isnull(SOURCE.[Created_On],'')				
		or isnull(TARGET.[Report_Complete_Datetime],'')		<> isnull(SOURCE.[Report_Complete_Datetime],'')	
		or isnull(TARGET.[Build_Elap_Time],'')				<> isnull(SOURCE.[Build_Elap_Time],'')			
		or isnull(TARGET.[Report_Submit_Type],'')			<> isnull(SOURCE.[Report_Submit_Type],'')		
		or isnull(TARGET.[Is_Crystal],0)					<> isnull(SOURCE.[Is_Crystal],0)				
		or isnull(TARGET.[Is_Pdf_Only],0)					<> isnull(SOURCE.[Is_Pdf_Only],0)				
		or isnull(TARGET.[Is_User_Viewable],0)				<> isnull(SOURCE.[Is_User_Viewable],0)			
		or isnull(TARGET.[Viewed_Datetime],'')				<> isnull(SOURCE.[Viewed_Datetime],'')			
		or isnull(TARGET.[Viewer_Id],0)						<> isnull(SOURCE.[Viewer_Id],0)					
		or isnull(TARGET.[Viewed_Count],0)					<> isnull(SOURCE.[Viewed_Count],0)				
		or isnull(TARGET.[Remove_Datetime],'')				<> isnull(SOURCE.[Remove_Datetime],'')			
		or isnull(TARGET.[Report_Group_Id],0)				<> isnull(SOURCE.[Report_Group_Id],0)			
		or isnull(TARGET.[Project_Id],0)					<> isnull(SOURCE.[Project_Id],0)				
		or isnull(TARGET.[Batch_Id],0)						<> isnull(SOURCE.[Batch_Id],0)				
		or isnull(TARGET.[Is_Error],0)						<> isnull(SOURCE.[Is_Error],0))					
THEN
UPDATE 
	SET  			
		TARGET.[File_Name]					= SOURCE.[File_Name]					
		,TARGET.[File_Ext]					= SOURCE.[File_Ext]					
		,TARGET.[Report_Id]					= SOURCE.[Report_Id]					
		,TARGET.[Report_Name_Id]			= SOURCE.[Report_Name_Id]			
		,TARGET.[Security_User_Id]			= SOURCE.[Security_User_Id]			
		,TARGET.[Eor_Id]					= SOURCE.[Eor_Id]					
		,TARGET.[Invoice_Group_Id]			= SOURCE.[Invoice_Group_Id]			
		,TARGET.[Report_Params]				= SOURCE.[Report_Params]				
		,TARGET.[Created_On]				= SOURCE.[Created_On]				
		,TARGET.[Report_Complete_Datetime]	= SOURCE.[Report_Complete_Datetime]	
		,TARGET.[Build_Elap_Time]			= SOURCE.[Build_Elap_Time]			
		,TARGET.[Report_Submit_Type]		= SOURCE.[Report_Submit_Type]		
		,TARGET.[Is_Crystal]				= SOURCE.[Is_Crystal]				
		,TARGET.[Is_Pdf_Only]				= SOURCE.[Is_Pdf_Only]				
		,TARGET.[Is_User_Viewable]			= SOURCE.[Is_User_Viewable]			
		,TARGET.[Viewed_Datetime]			= SOURCE.[Viewed_Datetime]			
		,TARGET.[Viewer_Id]					= SOURCE.[Viewer_Id]					
		,TARGET.[Viewed_Count]				= SOURCE.[Viewed_Count]				
		,TARGET.[Remove_Datetime]			= SOURCE.[Remove_Datetime]			
		,TARGET.[Report_Group_Id]			= SOURCE.[Report_Group_Id]			
		,TARGET.[Project_Id]				= SOURCE.[Project_Id]				
		,TARGET.[Batch_Id]					= SOURCE.[Batch_Id]					
		,TARGET.[Is_Error]					= SOURCE.[Is_Error]					



WHEN NOT MATCHED BY TARGET THEN
INSERT 
	(
       [Report_Audit_Id]			
      ,[File_Name]					
      ,[File_Ext]					
      ,[Report_Id]					
      ,[Report_Name_Id]			
      ,[Security_User_Id]			
      ,[Eor_Id]					
      ,[Invoice_Group_Id]			
      ,[Report_Params]				
      ,[Created_On]				
      ,[Report_Complete_Datetime]	
      ,[Build_Elap_Time]			
      ,[Report_Submit_Type]		
      ,[Is_Crystal]				
      ,[Is_Pdf_Only]				
      ,[Is_User_Viewable]			
      ,[Viewed_Datetime]			
      ,[Viewer_Id]					
      ,[Viewed_Count]				
      ,[Remove_Datetime]			
      ,[Report_Group_Id]			
      ,[Project_Id]				
      ,[Batch_Id]					
      ,[Is_Error]					
	   )
VALUES (
       SOURCE.[Report_Audit_Id]			
      ,SOURCE.[File_Name]					
      ,SOURCE.[File_Ext]					
      ,SOURCE.[Report_Id]					
      ,SOURCE.[Report_Name_Id]			
      ,SOURCE.[Security_User_Id]			
      ,SOURCE.[Eor_Id]					
      ,SOURCE.[Invoice_Group_Id]			
      ,SOURCE.[Report_Params]				
      ,SOURCE.[Created_On]				
      ,SOURCE.[Report_Complete_Datetime]	
      ,SOURCE.[Build_Elap_Time]			
      ,SOURCE.[Report_Submit_Type]		
      ,SOURCE.[Is_Crystal]				
      ,SOURCE.[Is_Pdf_Only]				
      ,SOURCE.[Is_User_Viewable]			
      ,SOURCE.[Viewed_Datetime]			
      ,SOURCE.[Viewer_Id]					
      ,SOURCE.[Viewed_Count]				
      ,SOURCE.[Remove_Datetime]			
      ,SOURCE.[Report_Group_Id]			
      ,SOURCE.[Project_Id]				
      ,SOURCE.[Batch_Id]					
      ,SOURCE.[Is_Error]					
		) ;

SET IDENTITY_INSERT [CapsPay].[Rp_Report_Audit_Pt] OFF
GO
