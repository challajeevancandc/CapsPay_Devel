SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[usp_get_Symmetry_Taxes_Tax_Info] @P_Invoice_Group_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN TRY
        DECLARE @json VARCHAR(MAX) =
                (
                    SELECT Input_Json
                    FROM CapsPay.Symmetry_Tables
                    WHERE Table_Name = 'Symmetry_Taxes_Tax_Info'
                );

        SELECT id,
               locCodeState,
               locCodeCounty,
               locCodeFeatureID,
               taxDescription,
               cityID,
               cityName,
               countyName,
               schoolID,
               schoolName,
               uTaxID,
               psd_code
        INTO #tmp_tax_info
        FROM
            OPENJSON(@json)
            WITH
            (
                id INT '$.id',
                locCodeState CHAR(2) '$.locCodeState',
                locCodeCounty CHAR(3) '$.locCodeCounty',
                locCodeFeatureID VARCHAR(20) '$.locCodeFeatureID',
                taxDescription VARCHAR(75) '$.taxDescription',
                cityID INT '$.cityID',
                cityName VARCHAR(40) '$.cityName',
                countyName VARCHAR(30) '$.countyName',
                schoolID VARCHAR(10) '$.schoolID',
                schoolName VARCHAR(50) '$.schoolName',
                uTaxID VARCHAR(30) '$.uTaxID',
                psd_code VARCHAR(10) '$.psd_code'
            );

        MERGE CapsPay.Symmetry_Taxes_Tax_Info AS [Target]
        USING #tmp_tax_info AS Source
        ON Source.id = [Target].id

        -- For Inserts
        WHEN NOT MATCHED BY TARGET THEN
            INSERT
            (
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
                uTaxID,
                psd_code
            )
            VALUES
            (Source.id, Source.locCodeState, Source.locCodeCounty, Source.locCodeFeatureID, Source.taxDescription,
             Source.cityID, Source.cityName, Source.countyName, Source.schoolID, Source.schoolName, Source.uTaxID,
             Source.psd_code)

        -- For Updates
        WHEN MATCHED THEN
            UPDATE SET Target.id = Source.id,
                       Target.locCodeState = Source.locCodeState,
                       Target.locCodeCounty = Source.locCodeCounty,
                       Target.locCodeFeatureID = Source.locCodeFeatureID,
                       Target.taxDescription = Source.taxDescription,
                       Target.cityID = Source.cityID,
                       Target.cityName = Source.cityName,
                       Target.countyName = Source.countyName,
                       Target.schoolID = Source.schoolID,
                       Target.schoolName = Source.schoolName,
                       Target.uTaxID = Source.uTaxID,
                       Target.psd_code = Source.psd_code;


    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;

END;

GO