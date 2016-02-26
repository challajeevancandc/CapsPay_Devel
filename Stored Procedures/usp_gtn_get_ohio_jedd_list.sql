DROP PROCEDURE [CapsPay].[usp_gtn_get_ohio_jedd_list]
GO
CREATE PROCEDURE [CapsPay].[usp_gtn_get_ohio_jedd_list]
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          SELECT concat(loccodestate, '-', loccodecounty, '-', loccodefeatureid) AS geoCode_Ohio_JEDD,
                 SUBSTRING(utaxid, 18, LEN(utaxid) - 17) AS Ohio_JEDD_Id
          FROM   Symmetrytaxes.Dbo.Tax_Info WITH (Nolock)
          WHERE  utaxid LIKE '%JEDD%'
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
