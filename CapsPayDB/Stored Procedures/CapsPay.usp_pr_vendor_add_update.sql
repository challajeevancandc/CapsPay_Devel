SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_pr_vendor_add_update]
(			@Eor_Id tinyint
           ,@Am_Vendor_No varchar(20)
           ,@Vendor_Name varchar(100)
           ,@Addr_Line_1 varchar(45)
           ,@Addr_Line_2 varchar(45)
           ,@City varchar(45)
		   ,@State varchar(15)
           ,@Zip varchar(10)
           ,@Country varchar(25)
           ,@Is_Active bit
           ,@Created_On datetime
           ,@Is_Deleted bit
		   ,@Updated_On datetime
		   ,@Updated_By int
)
AS
BEGIN
		  SET Nocount ON;
		  SET TRANSACTION Isolation Level READ Uncommitted;

		   DECLARE C1 CURSOR FOR SELECT eor_id FROM capspay.aa_eor WHERE is_deleted = 0;

		   OPEN C1;
		   FETCH NEXT FROM C1 INTO @Eor_Id;
		   WHILE (@@FETCH_STATUS = 0)
		   BEGIN
		   UPDATE capspay.pr_vendor
		   SET [Vendor_Name] = @Vendor_Name
           ,[Addr_Line_1] = @Addr_Line_1
           ,[Addr_Line_2] = @Addr_Line_2
           ,[City] = @City
           ,[State] = @State
           ,[Zip] = @Zip
           ,[Country] = @Country
           ,[Is_Active] = @Is_Active
           ,[Created_On] = @Created_On
           ,[Is_Deleted] = @Is_Deleted
           ,[Update_Count] = ISNULL(Update_Count, 0) + 1
           ,[Updated_On] = @Updated_On
           ,[Updated_By] = @Updated_By
		   WHERE am_vendor_no = @Am_Vendor_No 
			AND eor_id = @Eor_Id
			AND Is_Deleted = 0;
			IF (ISNULL(@@ROWCOUNT, 0) <= 0)
			BEGIN
				INSERT INTO [CapsPay].[Pr_Vendor]
						   ([Eor_Id]
						   ,[Am_Vendor_No]
						   ,[Vendor_Name]
						   ,[Addr_Line_1]
						   ,[Addr_Line_2]
						   ,[City]
						   ,[State]
						   ,[Zip]
						   ,[Country]
						   ,[Is_Active]
						   ,[Created_On]
						   ,[Is_Deleted]
						   ,[Update_Count]
						   ,[Updated_On]
						   ,[Updated_By])
					 VALUES
						   (@Eor_Id
						   ,@Am_Vendor_No 
						   ,@Vendor_Name
						   ,@Addr_Line_1
						   ,@Addr_Line_2
						   ,@City
						   ,@State
						   ,@Zip
						   ,@Country
						   ,@Is_Active
						   ,@Created_On
						   ,@Is_Deleted
						   ,1
						   ,@Updated_On
						   ,@Updated_By)
				END;
 			    FETCH NEXT FROM C1 INTO @Eor_Id;
			END
			CLOSE C1;
			DEALLOCATE C1;
END

GO
GRANT EXECUTE ON  [CapsPay].[usp_pr_vendor_add_update] TO [db_executor]
GO
