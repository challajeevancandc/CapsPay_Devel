SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_get_Symmetry_Taxes_Tax_Info] 
   @P_Invoice_Group_Id BIGINT
AS

BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN TRY
DECLARE @json VARCHAR(max)=
(
SELECT  Input_Json FROM CapsPay.Symmetry_Tables WHERE Table_Name='Symmetry_Taxes_Tax_Info'
)

select id,				
locCodeState,		
locCodeCounty,		
locCodeFeatureID,
taxDescription,
cityID,					
cityName,		
countyName,	
schoolID,		
schoolName,	
uTaxID ,		
psd_code 
 FROM 
 INTO #tmp_tax_info
 OPENJSON (@json)
 WITH 
 (
id INT							'$.id',
locCodeState char (2) 			'$.locCodeState',
locCodeCounty char (3) 			'$.locCodeCounty',
locCodeFeatureID varchar (20)	'$.locCodeFeatureID',
taxDescription varchar (75) 	'$.taxDescription',
cityID int						'$.cityID',
cityName varchar (40) 			'$.cityName',
countyName varchar (30) 		'$.countyName',
schoolID varchar (10) 			'$.schoolID',
schoolName varchar (50) 		'$.schoolName',
uTaxID varchar (30)				'$.uTaxID',
psd_code varchar (10)			'$.psd_code'
 )

MERGE CapsPay.Symmetry_Taxes_Tax_Info AS [Target]
    USING #tmp_tax_info	AS Source
    ON Source.id = [Target].id
    
    -- For Inserts
    WHEN NOT MATCHED BY Target THEN
        INSERT (
		    id,				
            locCodeState,		
            locCodeCounty,		
            locCodeFeatureID,
            taxDescription,
            cityID,					
            cityName,		
            countyName,	
            schoolID,		
            schoolName,	
            uTaxID ,		
            psd_code ) 
        VALUES (
		    source.id,				
            source.locCodeState,		
            source.locCodeCounty,		
            source.locCodeFeatureID,
            source.taxDescription,
            source.cityID,					
            source.cityName,		
            source.countyName,	
            source.schoolID,		
            source.schoolName,	
            source.uTaxID ,		
            source.psd_code
		)
    
    -- For Updates
    WHEN MATCHED THEN UPDATE SET
            Target.id                      =source.id,				
            Target.locCodeState            =source.locCodeState,		
            Target.locCodeCounty           =source.locCodeCounty,		
            Target.locCodeFeatureID        =source.locCodeFeatureID,
            Target.taxDescription          =source.taxDescription,
            Target.cityID                  =source.cityID,					
            Target.cityName                source.cityName,		
            Target.countyName              =source.countyName,	
            Target.schoolID                =source.schoolID,		
            Target.schoolName              =source.schoolName,	
            Target.uTaxID                  =source.uTaxID ,		
            Target.psd_code                =source.psd_code

				
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
	
END;
 
GO