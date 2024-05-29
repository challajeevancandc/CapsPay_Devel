SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_fee_types_locations] @pFeeType VARCHAR(50)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    /*EXECUTE Capspay.rp_fee_types_locations
	 @Pfeetype = 'FRINGE' */

      IF OBJECT_ID('tempdb..#tmp_tResult') IS NOT NULL
        DROP TABLE #tmp_tresult

      CREATE TABLE #tmp_tresult
        (
           cfeetype  VARCHAR(20),
           cstate    VARCHAR(2),
           ccustno   VARCHAR(10),
           nrate     NUMERIC(9, 0),
           nlimit    NUMERIC(9, 0),
           cratetype VARCHAR(20)
        )
	   
	   --Handling empty string and zeoroes
	   IF @pFeeType='' SET @pFeeType=NULL;

      INSERT INTO #tmp_tresult
                  (cfeetype,
                   cstate,
                   ccustno,
                   nrate,
                   nlimit,
                   cratetype)
      SELECT     fee_type.fee_type AS tjfeestat_cfeetype,
                 loc.loc_state AS tjfeestat_cstate,
                 fee_loc.client_id AS tjfeestat_ccustno,
                 fee_loc.rate AS tjfeestat_nrate,
                 fee_loc.limit AS tjfeestat_nlimit,
                 fee_type.rate_type AS tjfeetype_cratetype
      FROM       Capspay.Cf_Fee_Type fee_type
      INNER JOIN Capspay.Cl_Client_Fee_Loc fee_loc ON fee_loc.fee_type_id = fee_type.fee_type_id
                                                      AND fee_loc.is_deleted = 0
                                                      AND fee_type.is_deleted = 0
      INNER JOIN Capspay.Su_Location loc ON loc.location_id = fee_loc.location_id
                                            AND loc.is_deleted = 0
      WHERE      @pFeeType IS NULL
                  OR @pFeeType = fee_type.fee_type

      SELECT *
      FROM   #tmp_tresult

      IF OBJECT_ID('tempdb..#tmp_tResult') IS NOT NULL
        DROP TABLE #tmp_tresult
  END

GO 
