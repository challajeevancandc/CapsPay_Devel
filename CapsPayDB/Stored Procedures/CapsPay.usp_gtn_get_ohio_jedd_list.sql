SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_ohio_jedd_list]
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          SELECT concat(loccodestate, '-', loccodecounty, '-', loccodefeatureid) AS geoCodeOhioJedd,
                 SUBSTRING(utaxid, 18, LEN(utaxid) - 17) AS ohioJeddId
          FROM   Symmetrytaxes.Dbo.Tax_Info WITH (Nolock)
          WHERE  utaxid LIKE '%JEDD%'
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END





GO
