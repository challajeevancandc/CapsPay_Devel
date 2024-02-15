GO
CREATE PROCEDURE [CapsPay].[usp_get_Symmetry_Taxes_Version] 
   @P_Invoice_Group_Id BIGINT
AS

BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN TRY
DECLARE @json VARCHAR(max)=
(
SELECT  Input_Json FROM CapsPay.Symmetry_Tables WHERE Table_Name='Symmetry_Taxes_Version'
)

DROP TABLE IF EXISTS #tmp_version
SELECT product_name,
version_number
INTO #tmp_version
FROM 
OPENJSON(@json)
WITH
(
product_name VARCHAR(10) '$.product_name',
version_number VARCHAR(10)'$.version_number'
)



 MERGE CapsPay.Symmetry_Taxes_Version AS [Target]
    USING #tmp_version	AS Source
    ON Source.version_number = [Target].version_number
    
    -- For Inserts
    WHEN NOT MATCHED BY Target THEN
        INSERT (product_name,version_number,version_date) 
        VALUES (Source.product_name,Source.version_number,GETDATE())
    
    -- For Updates
    WHEN MATCHED THEN UPDATE SET
        Target.product_name	= Source.product_name,
        Target.version_number		= Source.version_number;

		
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
	
END;
 
GO
