SET IDENTITY_INSERT [CapsPay].[API_URLs] ON 
GO
IF NOT EXISTS (SELECT 1
               FROM   [CapsPay].[Api_Urls]
               WHERE  URL IN ('invoiceController/updateAchDebitUnclick'))
BEGIN
INSERT INTO [CapsPay].[API_URLs]
           ([Api_Url_Id]
		   ,[URL]
           ,[Description]
           ,[Is_Deleted]
           ,[Created_On]
           ,[Created_By]
           ,[Updated_On]
           ,[Updated_By])
     VALUES
           (620
		   ,'invoiceController/updateAchDebitUnclick'
           ,'Update ACH Debit Unclick'
           ,0
           ,GETDATE()
           ,27169
           ,GETDATE()
           ,27169)
END;
GO

SET IDENTITY_INSERT [CapsPay].[API_URLs] OFF 
GO