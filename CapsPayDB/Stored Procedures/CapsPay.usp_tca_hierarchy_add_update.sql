SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_TCA_Hierarchy_add_update]
(	
			@CC_ProdCo [bigint],
			@Production_Company_Name [varchar](100),
			@Producer_Name [varchar](100),
			@Producer_Number [bigint],
			@Major_Client_Name [varchar](100),
			@Major_Client_Number [bigint],
			@Source [varchar] (50) = '',
            @Created_On datetime = NULL,
            @Is_Deleted bit = 0,
		    @Updated_On datetime = NULL,
		    @Updated_By int = 0,
            @Org_Type [varchar] (10)=NULL,
            @Company_ID [varchar] (10)=NULL
)
AS
BEGIN
-- "Production Company Name","Production Company Number","Producer Name","Producer Number","Major Client Name","Major Client Number"
		  SET Nocount ON;
		  SET TRANSACTION Isolation Level READ Uncommitted;

		   UPDATE [CapsPay].[Aa_Tca_Hierarchy]
		   SET 
				[source] = @Source
				,[Is_Deleted] = @Is_Deleted
				-- ,[Created_On] = @Created_On
				,[updated_on] = @Updated_On
				,[updated_by] = @Updated_By
				,[Production_Company_Name] = @Production_Company_Name
				,[Producer_Name] = @Producer_Name
				,[Producer_Number] = @Producer_Number
				,[Major_Client_Name] = @Major_Client_Name
				,[Major_Client_Number] = @Major_Client_Number
				,[Org_Type] = ISNULL(@Org_Type, '')
				,[Company_ID] = ISNULL(@Company_ID, '')
		   WHERE cc_prodco = @CC_ProdCo
			AND Is_Deleted = 0;

			IF (ISNULL(@@ROWCOUNT, 0) <= 0)
			BEGIN
				INSERT INTO [CapsPay].[Aa_Tca_Hierarchy]
						   ([cc_prodco]
						   ,[source]
						   ,[Is_Deleted]
						   ,[created_on]
						   ,[updated_on]
						   ,[updated_by]
						   ,[Production_Company_Name]
						   ,[Producer_Name]
						   ,[Producer_Number]
						   ,[Major_Client_Name]
						   ,[Major_Client_Number]
						   ,[Org_Type]
						   ,[Company_ID])
					 VALUES
						   (@CC_ProdCo
						   ,@Source
						   ,@Is_Deleted
						   ,@Created_On 
						   ,@Updated_On 
						   ,@Updated_By 
						   ,@Production_Company_Name 
						   ,@Producer_Name 
						   ,@Producer_Number
						   ,@Major_Client_Name 
						   ,@Major_Client_Number
						   ,ISNULL(@Org_Type, '')
						   ,ISNULL(@Company_ID, '')
						   )
				END
END

GO