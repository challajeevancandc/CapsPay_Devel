INSERT INTO [CapsPay].[Ps_Payment_Status]
           ([Payment_Status_Type]
           ,[Short_Description]
           ,[Description]
           ,[Sort_Order]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Created_By]
           ,[Updated_On]
           ,[Updated_By])
     VALUES
           ('AP REISSUE'
           ,'REISSUED BY AP'
           ,'REISSUED BY AP'
           ,100
           ,0
           ,0
           ,GETDATE()
           ,707
           ,GETDATE()
           ,707)
GO
INSERT INTO [CapsPay].[Ps_Payment_Status]
           ([Payment_Status_Type]
           ,[Short_Description]
           ,[Description]
           ,[Sort_Order]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Created_By]
           ,[Updated_On]
           ,[Updated_By])
     VALUES
           ('UNCL PROP'
           ,'UNCLAIMED PROPERTY'
           ,'UNCLAIMED PROPERTY'
           , 200
           ,0
           ,0
           ,GETDATE()
           ,707
           ,GETDATE()
           ,707)
GO

