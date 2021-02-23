
/* Data Loading */

SET IDENTITY_INSERT [CapsPay].[Rp_Report_Audit_Pt] ON
GO
INSERT INTO [CapsPay].[Rp_Report_Audit_Pt]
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
SELECT 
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
  FROM [CapsPay].[Rp_Report_Audit] (NOLOCK)
SET IDENTITY_INSERT [CapsPay].[Rp_Report_Audit_Pt] OFF
GO

