SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

-- =============================================
-- Author:		Patil
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [CapsPay].[fn_zip_to_geocode] (@p_zipcode VARCHAR(5))
RETURNS VARCHAR(20)
AS
  BEGIN
      -- Declare the return variable here
      DECLARE @returnStr VARCHAR(20);

      SET @returnStr = (SELECT TOP 1 geocode
                        FROM   (SELECT     TOP(1) concat(Gni.state_id, '-', Gni.county_id, '-', Zip.gnis) AS Geocode,
                                                  Zip.gnis
                                FROM       Symmetrylocations.Dbo.Zipcodes zip
                                INNER JOIN Symmetrylocations.Dbo.Gnis gni ON Zip.gnis = Gni.feature_id
                                WHERE      Zip.zip = @p_zipcode
                                UNION
                                SELECT     TOP(1) concat(Gni.state_id, '-', Gni.county_id, '-', Zip.gnis) AS Geocode,
                                                  Zip.gnis
                                FROM       dbo.Symmetry_Locations_Zipcodes zip
                                INNER JOIN dbo.Symmetry_Locations_Gnis gni ON Zip.gnis = Gni.feature_id
                                WHERE      Zip.zip = @p_zipcode) AS a
                        ORDER  BY
                         a.gnis ASC);

      -- Return the result of the function
      RETURN @returnStr
  END

GO 
